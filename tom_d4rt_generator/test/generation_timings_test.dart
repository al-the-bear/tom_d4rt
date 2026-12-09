// d4genspeed1: `d4rtgen --timings`, the opt-in timing breakdown.
//
// The breakdown measures where a run's time goes (per phase, self and
// inclusive time) and counts how often each source file is resolved and
// walked. It must measure only: the generated files are byte-identical with
// and without it (apart from the `// Generated:` line, whose timestamp differs
// between any two runs), and every hook is a plain call-through when timings
// are off.
@Tags(['generation'])
@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_build_base/tom_build_base_v2.dart';
import 'package:tom_d4rt_generator/src/build_config_loader.dart';
import 'package:tom_d4rt_generator/src/generation_timings.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_executor.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_tool.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void _write(String path, String content) => File(path)
  ..createSync(recursive: true)
  ..writeAsStringSync(content);

/// A small resolved package `tp` with two source libraries and one module.
Future<Directory> _package() async {
  final root = await Directory.systemTemp.createTemp('d4genspeed1_');
  _write(p.join(root.path, 'pubspec.yaml'), '''
name: tp
publish_to: none
environment:
  sdk: ^3.12.0
''');
  _write(p.join(root.path, 'lib', 'src', 'shapes.dart'), '''
class Shape {
  Shape(this.name);
  final String name;
  double area() => 0;
}

class Square extends Shape {
  Square(this.side) : super('square');
  final double side;
  @override
  double area() => side * side;
}
''');
  _write(p.join(root.path, 'lib', 'src', 'helpers.dart'), '''
import 'shapes.dart';

enum Unit { mm, cm }

Shape unitSquare() => Square(1);

const defaultUnit = Unit.mm;
''');
  _write(p.join(root.path, 'lib', 'tp.dart'), '''
export 'src/shapes.dart';
export 'src/helpers.dart';
''');
  _write(p.join(root.path, 'buildkit.yaml'), '''
d4rtgen:
  name: tp
  modules:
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

/// Every generated `*.b.dart` under [root], by relative path, without the
/// `// Generated:` line (a timestamp that differs between any two runs).
Map<String, String> _generated(Directory root) => {
  for (final f in root.listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.b.dart') && !f.path.contains('.dart_tool'))
      p.relative(f.path, from: root.path): f
          .readAsLinesSync()
          .where((line) => !line.startsWith('// Generated:'))
          .join('\n'),
};

void main() {
  group('d4genspeed1: the timing breakdown', () {
    test('GTIM-1: self times add up, inclusive time counts a re-entered '
        'phase once [2026-12-09]', () async {
      final timings = GenerationTimings();
      await timings.run(() async {
        await timedPhase('outer', () async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          await timedPhase('inner', () async {
            await Future<void>.delayed(const Duration(milliseconds: 30));
            await timedPhase('inner', () async {
              await Future<void>.delayed(const Duration(milliseconds: 10));
            });
          });
        });
        countFilePass(TimingPass.parseFile, '/a.dart');
        countFilePass(TimingPass.parseFile, '/a.dart');
        countFilePass(TimingPass.parseFile, '/b.dart');
      });
      final outer = timings.phases['outer']!;
      final inner = timings.phases['inner']!;
      expect(outer.calls, 1);
      expect(inner.calls, 2);
      // inner's inclusive time is its outermost entry only (~40 ms), not the
      // sum of both entries (~50 ms).
      expect(inner.inclusiveMicros, lessThan(outer.inclusiveMicros));
      expect(
        outer.selfMicros + inner.selfMicros,
        closeTo(outer.inclusiveMicros, 1000),
        reason: 'self times are a breakdown of the outermost phase',
      );
      final pass = timings.passes[TimingPass.parseFile]!;
      expect(pass.calls, 3);
      expect(pass.files, hasLength(2));
      final report = timings.report();
      expect(report, contains('outer'));
      expect(report, contains('unattributed'));
      expect(report, contains('parseFile (classes): 3 call(s), 2 distinct'));
    });

    test('GTIM-2: off, every hook just runs its body [2026-12-09]', () async {
      expect(GenerationTimings.current, isNull);
      expect(await timedPhase('x', () async => 7), 7);
      expect(timedPhaseSync('x', () => 8), 8);
      countFilePass(TimingPass.parseFile, '/a.dart'); // no collector, no-op
    });

    test(
      'GTIM-3: a generation run with timings writes byte-identical files '
      'and reports the phases and the per-file passes [2026-12-09]',
      () async {
        final root = await _package();
        try {
          final config = BuildConfigLoader.loadFromTomBuildYaml(root.path)!;
          final plain = await generateBridges(
            config: config,
            projectPath: root.path,
            runPubGet: false,
          );
          expect(plain.errors, isEmpty);
          final without = _generated(root);
          expect(without, isNotEmpty);

          final timings = GenerationTimings();
          final timed = await timings.run(
            () => generateBridges(
              config: config,
              projectPath: root.path,
              runPubGet: false,
            ),
          );
          expect(timed.errors, isEmpty);
          expect(_generated(root), without);

          for (final phase in [
            TimingPhase.summaryCacheStage,
            TimingPhase.moduleGeneration,
            TimingPhase.exportParsing,
            TimingPhase.libraryResolution,
            TimingPhase.elementExtraction,
            TimingPhase.formatting,
            TimingPhase.outputWrite,
          ]) {
            expect(timings.phases, contains(phase), reason: phase);
          }
          expect(timings.passes[TimingPass.parseFile]!.calls, greaterThan(0));
          expect(timings.passes[TimingPass.globals]!.files, isNotEmpty);
          // The globals pass walks the files the class pass walked: the run's
          // extraction cache serves them (one extraction per file).
          final hits = timings.passes[TimingPass.extractionCacheHit]!;
          expect(
            hits.files,
            containsAll(timings.passes[TimingPass.globals]!.files),
          );
          expect(
            timings.phases[TimingPhase.elementExtraction]!.calls,
            timings.passes[TimingPass.parseFile]!.files.length,
            reason: 'one extraction per distinct file',
          );
          final selfSum = timings.phases.values.fold(
            0,
            (sum, s) => sum + s.selfMicros,
          );
          expect(selfSum, lessThanOrEqualTo(timings.totalMicros));
          expect(timings.report(), contains('d4rtgen timings (--timings)'));
        } finally {
          root.deleteSync(recursive: true);
        }
      },
    );

    test('GTIM-4: d4rtgen declares --timings, off unless given '
        '[2026-12-09]', () {
      final flag = d4rtgenTool.globalOptions.firstWhere(
        (o) => o.name == 'timings',
      );
      expect(flag.defaultValue, isNot('true'));
      CliArgs parse(List<String> argv) =>
          CliArgParser(toolDefinition: d4rtgenTool).parse(argv);
      expect(timingsRequested(parse(const [])), isFalse);
      expect(timingsRequested(parse(const ['--timings'])), isTrue);
    });
  });
}
