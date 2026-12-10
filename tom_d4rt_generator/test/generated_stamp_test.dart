// The provenance line on generated files: its format, and reading it back.

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/version.versioner.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  test('G-STAMP-05: the line carries the time and this generator\'s version, '
      'and reads back [2026-09-11] (PASS)', () {
    final at = DateTime.utc(2026, 9, 11, 14, 30);
    final line = generatedStampLine(at: at);
    expect(line, startsWith(generatedStampPrefix));
    expect(
      line,
      endsWith('by tom_d4rt_generator ${D4rtGenVersionInfo.version}'),
    );

    final stamp = parseGeneratedStamp(
      '// D4rt Bridge - Generated file, do not '
      'edit\n$line\n\nimport x;',
    );
    expect(stamp, isNotNull);
    expect(stamp!.generatedAt, at);
    expect(stamp.generatorVersion, D4rtGenVersionInfo.version);
  });

  test('G-STAMP-02: a line written before the version was recorded still '
      'reads, with no version [2026-09-11] (PASS)', () {
    final stamp = parseGeneratedStamp(
      '// D4rt Bridge - Generated file, do not edit\n'
      '// Generated: 2026-08-12T10:17:10.834715\n',
    );
    expect(stamp!.generatorVersion, isNull);
    expect(stamp.generatedAt, DateTime.parse('2026-08-12T10:17:10.834715'));
  });

  test('G-STAMP-03: only the head of the file is searched, so a string in '
      'generated code is not taken for the stamp [2026-09-11] (PASS)', () {
    final body = List.filled(30, 'final x = 1;').join('\n');
    expect(
      parseGeneratedStamp(
        '$body\n// Generated: 2026-01-01T00:00:00 by '
        'tom_d4rt_generator 9.9.9\n',
      ),
      isNull,
    );
  });

  test('G-STAMP-04: the freshness comparison still drops the line, version '
      'and all [2026-09-11] (PASS)', () {
    expect(
      normaliseGeneratedContent(
        'a\n${generatedStampLine(generatorVersion: '1.0.0')}\nb',
      ),
      normaliseGeneratedContent(
        'a\n${generatedStampLine(generatorVersion: '2.0.0')}\nb',
      ),
    );
  });

  group('G-STAMP-G1: writing a generated file over a fresh one '
      '[2026-12-10]', () {
    late Directory dir;
    late String path;
    const body = 'import x;\n\nfinal y = 1;\n';
    final old =
        '// D4rt Bridge - Generated file, do not edit\n'
        '${generatedStampLine(at: DateTime.utc(2026, 12, 8), generatorVersion: '1.72.0')}\n'
        '$body';
    final fresh =
        '// D4rt Bridge - Generated file, do not edit\n'
        '${generatedStampLine()}\n'
        '$body';

    setUp(() {
      dir = Directory.systemTemp.createTempSync('g_stamp_');
      path = p.join(dir.path, 'a.b.dart');
      File(path).writeAsStringSync(old);
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('G-STAMP-06: content that differs only in its provenance line is '
        'left as it is, stamp and all (PASS)', () async {
      expect(await writeGeneratedFile(path, fresh), isFalse);
      expect(File(path).readAsStringSync(), old);
    });

    test(
      'G-STAMP-07: content that differs in code is written (PASS)',
      () async {
        final changed = fresh.replaceFirst('y = 1', 'y = 2');
        expect(await writeGeneratedFile(path, changed), isTrue);
        expect(File(path).readAsStringSync(), changed);
      },
    );

    test(
      'G-STAMP-08: a missing file is written, its folder created (PASS)',
      () async {
        final nested = p.join(dir.path, 'sub', 'b.b.dart');
        expect(await writeGeneratedFile(nested, fresh), isTrue);
        expect(File(nested).readAsStringSync(), fresh);
      },
    );

    test('G-STAMP-09: forced, the fresh file is written anyway, by argument '
        'or by the zone a forced run sets (PASS)', () async {
      expect(await writeGeneratedFile(path, fresh, force: true), isTrue);
      expect(File(path).readAsStringSync(), fresh);
      File(path).writeAsStringSync(old);
      final wrote = await runForcingGeneratedWrites(
        () => writeGeneratedFile(path, fresh),
      );
      expect(wrote, isTrue);
      expect(File(path).readAsStringSync(), fresh);
    });
  });
}
