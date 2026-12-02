// ghissues84 (GitHub #26) - d4rtgen in a member of a Dart pub workspace.
//
// A workspace keeps the only `.dart_tool/package_config.json` and
// `pubspec.lock` at its root; a member holds just
// `.dart_tool/pub/workspace_ref.json` pointing there. The generator read the
// member's own `.dart_tool/package_config.json` only, so every `package:`
// barrel failed to resolve: `GEN-076: Module b generated 0 classes`, an
// `ERROR: No exports found in barrel files` that still exited 0, and a
// `pubspec.lock not found` warning from the summary stage. Every reader now
// goes through `effectivePackageConfig` / `resolutionRoot`, and a module whose
// barrels resolve to nothing fails the run.
@Tags(['generation'])
@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_build_base/tom_build_base_v2.dart';
import 'package:tom_d4rt_generator/src/build_config_loader.dart';
import 'package:tom_d4rt_generator/src/package_config_locator.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_executor.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void _write(String path, String content) => File(path)
  ..createSync(recursive: true)
  ..writeAsStringSync(content);

/// The issue's layout: `ws/` with members `a` (depends on b) and `b`
/// (`class Thing`), resolved at the root with `dart pub get`. The members sit
/// in different folders (`apps/a`, `libs/b`): as siblings, the generator's
/// sibling-directory fallback would find b by its folder name whenever the
/// project path is absolute, and the test would pass without a fix.
/// [barrel] is the module's barrel in a's buildkit.yaml.
Future<Directory> _workspace({String barrel = 'package:b/b.dart'}) async {
  final ws = await Directory.systemTemp.createTemp('ghissues84_ws_');
  _write(p.join(ws.path, 'pubspec.yaml'), '''
name: ws
publish_to: none
environment:
  sdk: ^3.12.0
workspace:
  - apps/a
  - libs/b
''');
  _write(p.join(ws.path, 'libs', 'b', 'pubspec.yaml'), '''
name: b
publish_to: none
environment:
  sdk: ^3.12.0
resolution: workspace
''');
  _write(
    p.join(ws.path, 'libs', 'b', 'lib', 'b.dart'),
    'class Thing {\n  Thing(this.n);\n  final int n;\n  int twice() => n * 2;\n}\n',
  );
  _write(p.join(ws.path, 'apps', 'a', 'pubspec.yaml'), '''
name: a
publish_to: none
environment:
  sdk: ^3.12.0
resolution: workspace
dependencies:
  b: any
''');
  _write(p.join(ws.path, 'apps', 'a', 'lib', 'a.dart'), 'const a = 1;\n');
  _write(p.join(ws.path, 'apps', 'a', 'buildkit.yaml'), '''
d4rtgen:
  name: a
  modules:
    - name: b
      barrelFiles: [$barrel]
      barrelImport: $barrel
      outputPath: lib/src/d4rt_bridges/b_bridges.b.dart
''');
  final get = await Process.run('dart', [
    'pub',
    'get',
    '--offline',
  ], workingDirectory: ws.path);
  expect(get.exitCode, 0, reason: '${get.stdout}\n${get.stderr}');
  return ws;
}

void main() {
  group('ghissues84: the effective package config', () {
    late Directory ws;
    setUpAll(() async => ws = await _workspace());
    tearDownAll(() => ws.deleteSync(recursive: true));

    test('GHI84-1: a member resolves through the workspace root, and its '
        'relative rootUris against the root\'s .dart_tool [2026-12-02]', () {
      final member = p.join(ws.path, 'apps', 'a');
      expect(
        File(p.join(member, '.dart_tool', 'package_config.json')).existsSync(),
        isFalse,
        reason: 'the issue\'s premise: a member has no config of its own',
      );
      final config = effectivePackageConfig(member)!;
      expect(
        p.canonicalize(config.path),
        p.canonicalize(p.join(ws.path, '.dart_tool', 'package_config.json')),
      );
      expect(p.canonicalize(resolutionRoot(member)), p.canonicalize(ws.path));
      final roots = packageRootsFromConfig(config);
      expect(
        p.canonicalize(roots['b']!),
        p.canonicalize(p.join(ws.path, 'libs', 'b')),
      );
    });

    test('GHI84-2: a member resolves through `resolution: workspace` even '
        'without pub\'s workspace_ref.json [2026-12-02]', () {
      final copy = Directory.systemTemp.createTempSync('ghissues84_nowsref_');
      try {
        _write(
          p.join(copy.path, '.dart_tool', 'package_config.json'),
          '{"configVersion": 2, "packages": []}',
        );
        final member = p.join(copy.path, 'pkgs', 'm');
        _write(
          p.join(member, 'pubspec.yaml'),
          'name: m\nresolution: workspace\n',
        );
        expect(
          p.canonicalize(effectivePackageConfig(member)!.path),
          p.canonicalize(
            p.join(copy.path, '.dart_tool', 'package_config.json'),
          ),
        );
      } finally {
        copy.deleteSync(recursive: true);
      }
    });

    test('GHI84-3 (control): a package resolves through its own config; an '
        'unresolved non-member resolves through nothing above it '
        '[2026-12-02]', () {
      final parent = Directory.systemTemp.createTempSync('ghissues84_own_');
      try {
        _write(
          p.join(parent.path, '.dart_tool', 'package_config.json'),
          '{"configVersion": 2, "packages": []}',
        );
        final own = p.join(parent.path, 'own');
        _write(p.join(own, 'pubspec.yaml'), 'name: own\n');
        _write(
          p.join(own, '.dart_tool', 'package_config.json'),
          '{"configVersion": 2, "packages": '
          '[{"name": "own", "rootUri": "../", "packageUri": "lib/"}]}',
        );
        expect(
          p.canonicalize(effectivePackageConfig(own)!.path),
          p.canonicalize(p.join(own, '.dart_tool', 'package_config.json')),
        );
        expect(
          p.canonicalize(
            packageRootsFromConfig(effectivePackageConfig(own)!)['own']!,
          ),
          p.canonicalize(own),
        );
        final stray = p.join(parent.path, 'stray');
        _write(p.join(stray, 'pubspec.yaml'), 'name: stray\n');
        expect(effectivePackageConfig(stray), isNull);
      } finally {
        parent.deleteSync(recursive: true);
      }
    });
  });

  group('ghissues84: d4rtgen in a workspace member', () {
    test('GHI84-4: the issue - generateBridges in a member bridges b\'s Thing '
        '[2026-12-02]', () async {
      final ws = await _workspace();
      try {
        final member = p.join(ws.path, 'apps', 'a');
        final result = await generateBridges(
          config: BuildConfigLoader.loadFromTomBuildYaml(member)!,
          projectPath: member,
          runPubGet: false,
        );
        expect(result.errors, isEmpty);
        expect(result.totalClasses, 1);
        final out = File(
          p.join(member, 'lib', 'src', 'd4rt_bridges', 'b_bridges.b.dart'),
        );
        expect(out.readAsStringSync(), contains("name: 'Thing'"));
      } finally {
        ws.deleteSync(recursive: true);
      }
    });

    test('GHI84-5: a module whose barrel resolves to nothing fails the d4rtgen '
        'run instead of generating 0 classes [2026-12-02]', () async {
      final ws = await _workspace(barrel: 'package:nowhere/nowhere.dart');
      try {
        final member = p.join(ws.path, 'apps', 'a');
        final result = await D4rtgenExecutor().execute(
          CommandContext(
            fsFolder: FsFolder(path: member),
            natures: [],
            executionRoot: ws.path,
          ),
          const CliArgs(),
        );
        expect(result.success, isFalse);
        expect(result.error, contains('No exports found in barrel files'));
      } finally {
        ws.deleteSync(recursive: true);
      }
    });
  });
}
