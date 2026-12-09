// d4genspeed2: generated files above a size limit are written unformatted.
//
// Formatting was 74-97 % of a large d4rtgen run (`--timings`), most of it on a
// few files of tens of megabytes. A file whose emitted code is longer than
// `formatMaxBytes` (default 10 MB; zero or less: no limit) is written as
// emitted, behind a first line saying so; every other file is formatted as
// before.
@Tags(['generation'])
@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/build_config_loader.dart';
import 'package:tom_d4rt_generator/src/generated_code_formatter.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

/// Emitted the way the generator emits: valid, and not formatted.
const _emitted = 'class A{int f(int x){return x+1;}}\n';

void _write(String path, String content) => File(path)
  ..createSync(recursive: true)
  ..writeAsStringSync(content);

/// A small resolved package `tp` with one module, [formatMaxBytes] in its
/// buildkit.yaml when given.
Future<Directory> _package({int? formatMaxBytes}) async {
  final root = await Directory.systemTemp.createTemp('d4genspeed2_');
  _write(p.join(root.path, 'pubspec.yaml'), '''
name: tp
publish_to: none
environment:
  sdk: ^3.12.0
''');
  _write(p.join(root.path, 'lib', 'src', 'shapes.dart'), '''
class Shape {
  Shape(this.name, {this.sides = 0, this.label = 'shape'});
  final String name;
  final int sides;
  final String label;
  double area(double scale, {bool rounded = false}) => 0;
}
''');
  _write(p.join(root.path, 'lib', 'tp.dart'), "export 'src/shapes.dart';\n");
  _write(p.join(root.path, 'buildkit.yaml'), '''
d4rtgen:
  name: tp
${formatMaxBytes == null ? '' : '  formatMaxBytes: $formatMaxBytes\n'}  modules:
    - name: shapes
      barrelFiles: [lib/tp.dart]
      barrelImport: tp.dart
      outputPath: lib/src/d4rt_bridges/tp_bridges.b.dart
''');
  final get = await Process.run('dart', [
    'pub',
    'get',
    '--offline',
  ], workingDirectory: root.path);
  expect(get.exitCode, 0, reason: '${get.stdout}\n${get.stderr}');
  return root;
}

String _bridgeFile(Directory root) => File(
  p.join(root.path, 'lib', 'src', 'd4rt_bridges', 'tp_bridges.b.dart'),
).readAsStringSync();

void main() {
  group('d4genspeed2: the formatting size limit', () {
    test('FMAX-1: code longer than the limit is returned as emitted behind '
        'the note; code within it is formatted [2026-12-09]', () {
      final out = p.join(Directory.systemTemp.path, 'x.b.dart');
      final skipped = formatGeneratedDart(
        _emitted,
        outputPath: out,
        maxBytes: _emitted.length - 1,
      );
      expect(skipped, '${unformattedNote(_emitted.length - 1)}\n$_emitted');
      final formatted = formatGeneratedDart(
        _emitted,
        outputPath: out,
        maxBytes: _emitted.length,
      );
      expect(formatted, isNot(contains('Not formatted')));
      expect(formatted, contains('int f(int x) {\n'));
    });

    test('FMAX-2: the limit comes from withFormatMaxBytes, else the default; '
        'zero or less formats everything [2026-12-09]', () async {
      final out = p.join(Directory.systemTemp.path, 'x.b.dart');
      expect(currentFormatMaxBytes, defaultFormatMaxBytes);
      expect(defaultFormatMaxBytes, 10 * 1000 * 1000);
      await withFormatMaxBytes(5, () async {
        expect(currentFormatMaxBytes, 5);
        expect(
          formatGeneratedDart(_emitted, outputPath: out),
          startsWith(unformattedNote(5)),
        );
      });
      await withFormatMaxBytes(0, () async {
        expect(
          formatGeneratedDart(_emitted, outputPath: out),
          isNot(contains('Not formatted')),
        );
      });
      expect(currentFormatMaxBytes, defaultFormatMaxBytes);
    });

    test('FMAX-3: BridgeConfig reads and writes formatMaxBytes, the default '
        'left out [2026-12-09]', () {
      final plain = BridgeConfig.fromJson({'name': 'x', 'modules': []});
      expect(plain.formatMaxBytes, defaultFormatMaxBytes);
      expect(plain.toJson().containsKey('formatMaxBytes'), isFalse);
      final set = BridgeConfig.fromJson({
        'name': 'x',
        'modules': [],
        'formatMaxBytes': 0,
      });
      expect(set.formatMaxBytes, 0);
      expect(set.toJson()['formatMaxBytes'], 0);
      expect(plain.copyWith(formatMaxBytes: 7).formatMaxBytes, 7);
    });

    test('FMAX-4: a generation run writes the files above the configured limit '
        'unformatted, the rest formatted, and reports them in --timings '
        '[2026-12-09]', () async {
      final formatted = await _package();
      final limited = await _package(formatMaxBytes: 100);
      try {
        for (final root in [formatted, limited]) {
          final result = await generateBridges(
            config: BuildConfigLoader.loadFromTomBuildYaml(root.path)!,
            projectPath: root.path,
            runPubGet: false,
          );
          expect(result.errors, isEmpty);
        }
        final normal = _bridgeFile(formatted);
        expect(normal, isNot(contains('Not formatted')));

        final timings = GenerationTimings();
        await timings.run(
          () => generateBridges(
            config: BuildConfigLoader.loadFromTomBuildYaml(limited.path)!,
            projectPath: limited.path,
            runPubGet: false,
          ),
        );
        final raw = _bridgeFile(limited);
        expect(raw.split('\n').first, unformattedNote(100));
        expect(raw, isNot(normal));
        // The provenance stamp is still found in the head of the file.
        expect(parseGeneratedStamp(raw), isNotNull);
        // The same code, laid out differently: it parses and formats back
        // to the formatted file (apart from the note and the stamp).
        String body(String s) => s
            .split('\n')
            .where(
              (l) =>
                  !l.startsWith('// Generated:') &&
                  !l.startsWith('// Not formatted:'),
            )
            .join('\n');
        expect(
          body(
            formatGeneratedDart(
              raw,
              outputPath: p.join(limited.path, 'lib', 'x.b.dart'),
              maxBytes: 0,
            ),
          ),
          body(normal),
        );
        final skipped = timings.passes[TimingPass.formattingSkipped]!;
        expect(
          skipped.files,
          contains(endsWith(p.join('d4rt_bridges', 'tp_bridges.b.dart'))),
        );
        expect(timings.report(), contains('written unformatted'));
      } finally {
        formatted.deleteSync(recursive: true);
        limited.deleteSync(recursive: true);
      }
    });
  });
}
