// gen149 - a dependency's version bump reaches its bridge, through the
// analyzer summary cache, without `--force`.
//
// A hosted dependency is read from a cached analyzer summary named by its
// version and the versions of its closure (tom_analyzer_shared's
// `SummaryCacheManager.getCachePath`). When the dependency moves to a version
// that adds a member, the next run builds the new version's summary beside
// the old one, and both `d4rtgen` (without `--force`) and
// `checkBridgeFreshness` see the new member.
//
// The project is laid out by hand as pub would leave it: the dependency
// `zom_gen149_dep` sits in a scratch pub cache under
// `hosted/pub.dev/zom_gen149_dep-<version>/`, the project's `pubspec.lock`
// records it as hosted at that version, and its package config points at
// that folder. The generator and the freshness check run as subprocesses
// with `PUB_CACHE` and `TOM_TOOL_CACHE` set to scratch folders, so the shared
// tool cache never holds a bundle of this made-up package.
@Tags(['generation'])
@TestOn('vm')
// Compiling the generator to kernel and five generation runs: a factor of
// the 30 s default, which the generation tag multiplies.
@Timeout.factor(10)
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

const _dep = 'zom_gen149_dep';
const _output = 'lib/src/dep_bridges.b.dart';

void _write(String path, String content) => File(path)
  ..createSync(recursive: true)
  ..writeAsStringSync(content);

void main() {
  final generatorRoot = Directory.current.path;
  final packages = p.join(generatorRoot, '.dart_tool', 'package_config.json');
  // The generator and the freshness helper, compiled to kernel once: each of
  // the five runs then starts in seconds instead of compiling from source.
  late Directory kernels;
  late String d4rtgenKernel;
  late String freshnessKernel;
  late Directory root;
  late String app;
  late String pubCache;
  late String toolCache;

  /// The dependency at [version] in the scratch pub cache, holding [source]
  /// as `lib/dep.dart`.
  void publish(String version, String source) {
    final dir = p.join(pubCache, 'hosted', 'pub.dev', '$_dep-$version');
    _write(
      p.join(dir, 'pubspec.yaml'),
      'name: $_dep\nversion: $version\nenvironment:\n  sdk: ^3.12.0\n',
    );
    _write(p.join(dir, 'lib', 'dep.dart'), source);
  }

  /// Resolve the project onto [version], as `pub get` would.
  void resolve(String version) {
    _write(p.join(app, 'pubspec.lock'), '''
packages:
  $_dep:
    dependency: "direct main"
    description:
      name: $_dep
      sha256: "${'0' * 64}"
      url: "https://pub.dev"
    source: hosted
    version: "$version"
sdks:
  dart: ">=3.12.0 <4.0.0"
''');
    final depRoot = Uri.directory(
      p.join(pubCache, 'hosted', 'pub.dev', '$_dep-$version'),
    );
    _write(p.join(app, '.dart_tool', 'package_config.json'), '''
{"configVersion": 2, "packages": [
  {"name": "$_dep", "rootUri": "$depRoot", "packageUri": "lib/", "languageVersion": "3.12"},
  {"name": "zom_gen149_app", "rootUri": "../", "packageUri": "lib/", "languageVersion": "3.12"}
]}
''');
  }

  Map<String, String> environment() => {
    ...Platform.environment,
    'PUB_CACHE': pubCache,
    'TOM_TOOL_CACHE': toolCache,
  };

  Future<void> generate() async {
    final r = await Process.run(
      Platform.resolvedExecutable,
      [d4rtgenKernel, '--no-verify-output'],
      workingDirectory: app,
      environment: environment(),
    );
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
  }

  /// The freshness check's report: `stale: <path>` lines and `fresh: <bool>`.
  Future<String> freshness() async {
    final r = await Process.run(Platform.resolvedExecutable, [
      freshnessKernel,
      app,
    ], environment: environment());
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    return '${r.stdout}';
  }

  String bridge() => File(p.join(app, _output)).readAsStringSync();

  Iterable<String> cachedBundles() =>
      Directory(toolCache)
          .listSync(recursive: true)
          .whereType<File>()
          .map((f) => p.basename(f.path))
          .where((name) => name.startsWith('$_dep@'));

  /// [script] compiled to a kernel file named [name] under [kernels].
  Future<String> compileKernel(String script, String name) async {
    final out = p.join(kernels.path, name);
    final r = await Process.run(Platform.resolvedExecutable, [
      'compile',
      'kernel',
      '--packages=$packages',
      script,
      '-o',
      out,
    ]);
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    return out;
  }

  setUpAll(() async {
    kernels = Directory.systemTemp.createTempSync('gen149_kernels_');
    d4rtgenKernel = await compileKernel(
      p.join(generatorRoot, 'bin', 'd4rtgen.dart'),
      'd4rtgen.dill',
    );
    freshnessKernel = await compileKernel(
      p.join(
        generatorRoot,
        'test',
        'fixtures',
        'gen149',
        'freshness_main.dart',
      ),
      'freshness.dill',
    );
  });
  tearDownAll(() => kernels.deleteSync(recursive: true));

  setUp(() {
    root = Directory.systemTemp.createTempSync('gen149_');
    app = p.join(root.path, 'app');
    pubCache = p.join(root.path, 'pub_cache');
    toolCache = p.join(root.path, 'tool_cache');
    _write(p.join(app, 'pubspec.yaml'), '''
name: zom_gen149_app
publish_to: none
environment:
  sdk: ^3.12.0
dependencies:
  $_dep: ^1.0.0
''');
    _write(p.join(app, 'lib', 'app.dart'), 'const app = 1;\n');
    _write(p.join(app, 'buildkit.yaml'), '''
d4rtgen:
  name: zom_gen149_app
  modules:
    - name: dep
      barrelFiles: [package:$_dep/dep.dart]
      barrelImport: package:$_dep/dep.dart
      outputPath: $_output
''');
    publish('1.0.0', 'class Box {\n  Box(this.a);\n  final int a;\n}\n');
    publish(
      '1.0.1',
      'class Box {\n  Box(this.a, {this.b});\n  final int a;\n  final int? b;\n}\n',
    );
  });
  tearDown(() => root.deleteSync(recursive: true));

  test(
    'G149-1: after the dependency moves to a version that adds a member, '
    'the freshness check reports the bridge stale and d4rtgen without '
    '--force writes the member, from a new cached summary [2026-12-29]',
    () async {
      resolve('1.0.0');
      await generate();
      expect(bridge(), isNot(contains("'b'")));
      expect(await freshness(), contains('fresh: true'));
      expect(cachedBundles(), [startsWith('$_dep@1.0.0+')]);

      resolve('1.0.1');
      final report = await freshness();
      expect(report, contains('stale: $_output'));
      expect(report, contains('fresh: false'));

      await generate();
      expect(bridge(), contains("'b'"));
      expect(await freshness(), contains('fresh: true'));
      expect(cachedBundles().toList()..sort(), [
        startsWith('$_dep@1.0.0+'),
        startsWith('$_dep@1.0.1+'),
      ]);
    },
  );
}
