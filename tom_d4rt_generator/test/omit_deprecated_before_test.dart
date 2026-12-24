/// 02_flutterm4: `omitDeprecatedBefore` leaves out what was deprecated before
/// a given SDK version.
///
/// Flutter 3.50 removed `ignoringSemantics` from `IgnorePointer`,
/// `AbsorbPointer`, `SliverIgnorePointer` and their render objects (deprecated
/// after v3.8.0-12.0.pre). Bridges generated on Flutter 3.47 bridge it, so
/// they do not compile on 3.50. With `omitDeprecatedBefore: 3.9.0` the
/// generator leaves out every member, constructor, optional named parameter
/// and top-level element whose `@Deprecated` message says "deprecated after
/// vX" with X before 3.9.0, so bridges generated on 3.47 compile on both.
///
/// Measured on the fixture `omit_deprecated_before_source.dart`, whose
/// `PointerGate` has the shape of Flutter 3.47's `IgnorePointer`.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  late String fixturesDir;
  late String tempDir;

  setUpAll(() {
    fixturesDir = p.join(Directory.current.path, 'test', 'fixtures');
    tempDir = Directory.systemTemp
        .createTempSync('omit_deprecated_before_')
        .path;
  });

  tearDownAll(() {
    try {
      Directory(tempDir).deleteSync(recursive: true);
    } catch (_) {}
  });

  Future<String> generateWith({
    String? omitDeprecatedBefore,
    bool generateDeprecatedElements = false,
    required String outName,
  }) async {
    final generator = BridgeGenerator(
      workspacePath: fixturesDir,
      skipPrivate: true,
      helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
      sourceImport: 'omit_deprecated_before_source.dart',
      packageName: 'test_package',
      verbose: false,
    );
    generator.generateDeprecatedElements = generateDeprecatedElements;
    generator.omitDeprecatedBefore = omitDeprecatedBefore == null
        ? null
        : DeprecationVersion.parse(omitDeprecatedBefore);
    final result = await generator.generateBridges(
      sourceFiles: [p.join(fixturesDir, 'omit_deprecated_before_source.dart')],
      outputPath: p.join(tempDir, outName),
      moduleName: 'test',
    );
    expect(result.errors, isEmpty);
    return File(result.outputFiles.first).readAsStringSync();
  }

  String withoutStamp(String code) =>
      code.split('\n').where((l) => !l.startsWith('// Generated:')).join('\n');

  group('02_flutterm4: omitDeprecatedBefore', () {
    test('ODB-1: without the option every deprecated member stays bridged '
        '[2026-12-24]', () async {
      final code = await generateWith(outName: 'odb_off.dart');
      for (final name in [
        'oldSemanticsFlag',
        'newerHint',
        'unversionedHint',
        'ancientMethod',
        'cutoffPrereleaseMethod',
        'newerMethod',
        'unversionedMethod',
        'stableMethod',
        'requiredOldValue',
      ]) {
        expect(code, contains("'$name'"), reason: name);
      }
    });

    test('ODB-2: 3.9.0 leaves out the members, the optional named parameter '
        'and the inherited members deprecated before it [2026-12-24]', () async {
      final code = await generateWith(
        omitDeprecatedBefore: '3.9.0',
        outName: 'odb_390.dart',
      );
      // Deprecated after v3.8.0-12.0.pre / v3.3.0 / v3.9.0-1.0.pre: before 3.9.0.
      expect(code, isNot(contains('oldSemanticsFlag')));
      expect(code, isNot(contains('ancientMethod')));
      expect(code, isNot(contains('cutoffPrereleaseMethod')));
      // Newer, unversioned and live declarations stay.
      for (final name in [
        'newerHint',
        'unversionedHint',
        'newerMethod',
        'unversionedMethod',
        'stableMethod',
        'ignoring',
      ]) {
        expect(code, contains("'$name'"), reason: name);
      }
      // The inheriting class is still bridged, without the old members.
      expect(code, contains('SliverPointerGate'));
    });

    test('ODB-3: a required deprecated parameter is kept: leaving it out would '
        'make the constructor uncallable [2026-12-24]', () async {
      final code = await generateWith(
        omitDeprecatedBefore: '3.9.0',
        outName: 'odb_required.dart',
      );
      expect(code, contains("'requiredOldValue'"));
    });

    test('ODB-4: the option also leaves out an old deprecated class that '
        'generateDeprecatedElements would bridge [2026-12-24]', () async {
      final withFlag = await generateWith(
        generateDeprecatedElements: true,
        outName: 'odb_flag.dart',
      );
      expect(withFlag, contains('AncientGate'));
      final both = await generateWith(
        generateDeprecatedElements: true,
        omitDeprecatedBefore: '3.9.0',
        outName: 'odb_flag_390.dart',
      );
      expect(both, isNot(contains('AncientGate')));
      expect(both, contains("'newerMethod'"));
    });

    test('ODB-9: a cutoff older than every deprecation changes nothing: the '
        'output equals the output without the option, apart from the stamp '
        '[2026-12-24]', () async {
      final off = await generateWith(outName: 'odb_off_again.dart');
      final ancient = await generateWith(
        omitDeprecatedBefore: '1.0.0',
        outName: 'odb_100.dart',
      );
      expect(withoutStamp(ancient), withoutStamp(off));
    });

    test('ODB-5: an earlier cutoff leaves out less: 3.4.0 keeps the v3.8 '
        'members and drops the v3.3 one [2026-12-24]', () async {
      final code = await generateWith(
        omitDeprecatedBefore: '3.4.0',
        outName: 'odb_340.dart',
      );
      expect(code, contains("'oldSemanticsFlag'"));
      expect(code, isNot(contains('ancientMethod')));
    });
  });

  group('02_flutterm4: DeprecationVersion', () {
    test('ODB-6: parses a cutoff and a Flutter deprecation message; a '
        'prerelease sorts before its release [2026-12-24]', () {
      final cutoff = DeprecationVersion.parse('3.9.0');
      expect(
        DeprecationVersion.fromMessage(
          'Use X. This feature was deprecated after v3.8.0-12.0.pre.',
        )!.isBefore(cutoff),
        isTrue,
      );
      expect(
        DeprecationVersion.fromMessage(
          'This feature was deprecated after v3.9.0-1.0.pre.',
        )!.isBefore(cutoff),
        isTrue,
      );
      expect(
        DeprecationVersion.fromMessage(
          'This feature was deprecated after v3.9.0.',
        )!.isBefore(cutoff),
        isFalse,
      );
      expect(DeprecationVersion.fromMessage('Use X instead.'), isNull);
      expect(DeprecationVersion.fromMessage(null), isNull);
    });

    test('ODB-7: a malformed cutoff is refused with the value named '
        '[2026-12-24]', () {
      expect(
        () => DeprecationVersion.parse('3.9'),
        throwsA(
          isA<FormatException>().having(
            (e) => e.message,
            'message',
            contains('3.9'),
          ),
        ),
      );
    });

    test('ODB-8: BridgeConfig reads and writes omitDeprecatedBefore; a '
        'malformed value is refused when the configuration is read '
        '[2026-12-24]', () {
      final config = BridgeConfig.fromJson({
        'name': 'x',
        'omitDeprecatedBefore': '3.9.0',
        'modules': <Object?>[],
      });
      expect(config.omitDeprecatedBefore, '3.9.0');
      expect(config.toJson()['omitDeprecatedBefore'], '3.9.0');
      expect(
        BridgeConfig.fromJson({
          'name': 'x',
          'modules': <Object?>[],
        }).toJson().containsKey('omitDeprecatedBefore'),
        isFalse,
      );
      expect(
        () => BridgeConfig.fromJson({
          'name': 'x',
          'omitDeprecatedBefore': 'soon',
          'modules': <Object?>[],
        }),
        throwsA(isA<FormatException>()),
      );
    });
  });
}
