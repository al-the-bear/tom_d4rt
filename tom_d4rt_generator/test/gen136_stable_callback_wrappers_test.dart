/// GEN-136 — one native wrapper per script function and callback type.
///
/// Every generated adapter that hands a script function to native code built
/// a new closure around it, so `addListener(f)` and `removeListener(f)` passed
/// two different native functions and the removal found nothing
/// (`ChangeNotifier.removeListener` silently, `PointerRouter.removeRoute` by
/// assertion). Under the `stableCallbackWrappers` switch (default off) the
/// generator emits each wrapper as `D4.stableCallback(<callback>, <wrapper>)`,
/// which answers the wrapper registered before for the same script function
/// and the same native function type (tom_d4rt 1.298.0, tom_d4rt_ast
/// 0.279.0).
///
/// These tests pin the contract:
///   • OFF (default) ⇒ no `D4.stableCallback` — byte-identical to prior output.
///   • ON ⇒ every callback wrapper (void, returning, nullable, named, with
///     the B.14 yield) goes through it, keyed by its own callback variable.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

import 'support/generated_code.dart';

void main() {
  late String testFixturesDir;
  late String tempOutputDir;
  late String sourceFile;

  setUpAll(() {
    testFixturesDir = p.join(Directory.current.path, 'test', 'fixtures');
    tempOutputDir = Directory.systemTemp.createTempSync('gen136_').path;
    sourceFile = p.join(testFixturesDir, 'callback_test_source.dart');
  });

  tearDownAll(() {
    try {
      Directory(tempOutputDir).deleteSync(recursive: true);
    } catch (_) {}
  });

  Future<String> generate({
    required bool stable,
    bool yieldVoid = false,
  }) async {
    final generator =
        BridgeGenerator(
            // The generator package itself: the switch is emitted only when
            // the project resolves an interpreter with D4.stableCallback
            // (G136-G6), and this package resolves the one it depends on;
            // test/fixtures has no resolution of its own.
            workspacePath: Directory.current.path,
            skipPrivate: true,
            helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
            sourceImport: 'callback_test_source.dart',
            packageName: 'test_package',
            verbose: false,
          )
          ..stableCallbackWrappers = stable
          ..yieldVoidCallbacks = yieldVoid;
    final name = 'gen136_${stable ? 'on' : 'off'}_${yieldVoid ? 'y' : 'n'}';
    final result = await generator.generateBridges(
      sourceFiles: [sourceFile],
      outputPath: p.join(tempOutputDir, '$name.dart'),
      moduleName: name,
    );
    expect(result.errors, isEmpty, reason: 'Should generate without errors');
    return readGeneratedCode(result.outputFiles.first);
  }

  test('G136-G6: the switch is emitted only for an interpreter with '
      'D4.stableCallback (tom_d4rt 1.298.0, tom_d4rt_ast 0.279.0) '
      '[2026-12-27]', () {
    final root = Directory.systemTemp.createTempSync('gen136_floor_');
    addTearDown(() => root.deleteSync(recursive: true));
    bool supportedAt(String package, String version) {
      final interpreter = Directory(p.join(root.path, '$package-$version'))
        ..createSync(recursive: true);
      File(p.join(interpreter.path, 'pubspec.yaml'))
          .writeAsStringSync('name: $package\nversion: $version\n');
      final project = Directory(p.join(root.path, 'project_$version'))
        ..createSync();
      File(p.join(project.path, '.dart_tool', 'package_config.json'))
        ..parent.createSync(recursive: true)
        ..writeAsStringSync(
          '{"configVersion": 2, "packages": [{"name": "$package", '
          '"rootUri": "${interpreter.uri}", "packageUri": "lib/"}]}',
        );
      return interpreterAtLeast(
        project.path,
        'package:$package/d4rt.dart',
        stableCallbackInterpreterFloors,
      );
    }

    expect(supportedAt('tom_d4rt', '1.297.1'), isFalse);
    expect(supportedAt('tom_d4rt', '1.298.0'), isTrue);
    expect(supportedAt('tom_d4rt_ast', '0.278.1'), isFalse);
    expect(supportedAt('tom_d4rt_ast', '0.279.0'), isTrue);
  });

  group('GEN-136 stableCallbackWrappers generator switch', () {
    late String off;
    late String on;
    late String onYield;

    setUpAll(() async {
      off = await generate(stable: false);
      on = await generate(stable: true);
      onYield = await generate(stable: true, yieldVoid: true);
    });

    test('G136-G1: default (off) emits no D4.stableCallback [2026-12-27]', () {
      expect(off, isNot(contains('D4.stableCallback(')));
      expect(off, contains('D4.callInterpreterCallback(visitor!,'));
    });

    test('G136-G2: on ⇒ every callback wrapper goes through '
        'D4.stableCallback keyed by its callback variable [2026-12-27]', () {
      final wrappers = 'D4.callInterpreterCallback('.allMatches(on).length;
      final stable = RegExp(r'D4\.stableCallback\((\w+), ')
          .allMatches(on)
          .toList();
      expect(stable, isNotEmpty);
      expect(
        stable.length,
        wrappers,
        reason: 'one D4.stableCallback per callback wrapper',
      );
      // Each wrapper is keyed by the variable its body calls back.
      for (final m in stable) {
        final rest = on.substring(m.end);
        final call = RegExp(r'D4\.callInterpreterCallback\(visitor!?, (\w+)')
            .firstMatch(rest)!;
        expect(
          call.group(1),
          m.group(1),
          reason: on.substring(m.start, m.end + 120),
        );
      }
    });

    test('G136-G3: on ⇒ a nullable callback stays null, the wrapper sits '
        'behind the null check [2026-12-27]', () {
      expect(
        on,
        matches(RegExp(r'(\w+) == null \? null : D4\.stableCallback\(\1, ')),
      );
    });

    test('G136-G4: on with the B.14 yield ⇒ the async void wrapper is the one '
        'kept [2026-12-27]', () {
      expect(
        onYield,
        matches(
          RegExp(
            r'D4\.stableCallback\(\w+, \([^)]*\) async \{ D4\.callInterpreterCallback',
          ),
        ),
      );
    });

    test('G136-G5: on and off differ only by the D4.stableCallback wrapping '
        '[2026-12-27]', () {
      final unwrapped = on.replaceAllMapped(
        RegExp(r'D4\.stableCallback\(\w+, '),
        (_) => '\u0000',
      );
      // Removing each `D4.stableCallback(x, ` and its matching `)` gives the
      // off output back.
      final buffer = StringBuffer();
      var depth = <int>[];
      var level = 0;
      for (final ch in unwrapped.split('')) {
        if (ch == '\u0000') {
          depth.add(level);
          continue;
        }
        if (ch == '(') level++;
        if (ch == ')') {
          if (depth.isNotEmpty && depth.last == level) {
            depth.removeLast();
            continue;
          }
          level--;
        }
        buffer.write(ch);
      }
      String normalised(String s) => s
          .split('\n')
          .where((line) => !line.contains('Generated: '))
          .join('\n')
          .replaceAll(RegExp(r'gen136_o(n|ff)_n'), 'X');
      expect(normalised(buffer.toString()), normalised(off));
    });
  });
}
