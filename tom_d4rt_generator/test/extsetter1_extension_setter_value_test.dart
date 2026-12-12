// extsetter1: a bridged extension setter converts the script's value to the
// setter's parameter type, as a class setter's adapter does.
//
// The extension adapter assigned the raw `value` (`Object?`):
// `(target as Widgetish).countValue = value`, so a generated file holding any
// extension setter typed other than `dynamic` / `Object?` did not analyze
// (`A value of type 'Object?' can't be assigned to a variable of type 'int'`)
// and `d4rtgen --verify-output` failed. The extension records its setters'
// parameter types now, and the adapter goes through the class setters'
// conversion: `D4.extractBridgedArg<int>`, `D4.coerceList<int>`, ... A type the
// adapter cannot name (a type parameter of the extension) falls back to
// `dynamic`.
@Tags(['generation'])
@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/bridge_api.dart' as api;
import 'package:tom_d4rt_generator/src/bridge_config.dart';
import 'package:tom_d4rt_generator/src/verification/generated_output_analysis.dart';

import 'synthesised_package.dart';

const _package = 'zom_extsetter';

const _library = r'''
class Gadget {
  Gadget(this.name);
  final String name;
}

class Widgetish {
  int count = 0;
  String? label = 'unset';
  Gadget? gadget;
  List<int> numbers = const [];
  Object? extra;
  dynamic anything;
}

extension WidgetishSetters on Widgetish {
  set countValue(int v) => count = v;
  set labelValue(String? v) => label = v;
  set gadgetValue(Gadget v) => gadget = v;
  set numbersValue(List<int> v) => numbers = v;
  set anythingValue(dynamic v) => anything = v;
}

extension TypedExtra<T> on Widgetish {
  set extraValue(T v) => extra = v;
}
''';

const _script = r'''
import 'package:zom_extsetter/zom_extsetter.dart';

main() {
  final w = Widgetish();
  w.countValue = 3;
  w.labelValue = 'x';
  final cleared = Widgetish();
  cleared.labelValue = null;
  w.gadgetValue = Gadget('g');
  w.numbersValue = [1, 2];
  w.anythingValue = 'any';
  w.extraValue = 7;
  // cascextset1: the same setters in a cascade.
  final cascaded = Widgetish()
    ..countValue = 4
    ..labelValue = null
    ..numbersValue = [3];
  return '${w.count}|${w.label}|${cleared.label}|${w.gadget!.name}|'
      '${w.numbers}|${w.numbers is List<int>}|${w.anything}|${w.extra}|'
      '${cascaded.count}|${cascaded.label}|${cascaded.numbers}';
}
''';

const _runner =
    '''
import 'package:tom_d4rt/d4rt.dart';
import 'package:$_package/src/bridges/all_bridges.b.dart';

void main(List<String> args) {
  final d4rt = D4rt();
  AllBridge.registerBridges(d4rt, 'package:$_package/$_package.dart');
  print(d4rt.execute(source: args.single, name: 'main'));
}
''';

void main() {
  group('extsetter1: typed extension setters', () {
    late Directory root;
    late String code;

    setUpAll(() async {
      root = Directory.systemTemp.createTempSync('extsetter1_');
      File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
        'name: $_package\n'
        'environment:\n'
        "  sdk: '>=3.0.0 <4.0.0'\n",
      );
      final lib = Directory(p.join(root.path, 'lib'))..createSync();
      File(p.join(lib.path, '$_package.dart')).writeAsStringSync(_library);
      writeSynthesisedPackageConfig(
        root: root,
        generatorRoot: Directory.current.path,
        packageName: _package,
      );
      final result = await api.generateBridges(
        projectPath: root.path,
        config: BridgeConfig(
          name: _package,
          helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
          d4rtImport: 'package:tom_d4rt/d4rt.dart',
          modules: [
            ModuleConfig(
              name: 'all',
              barrelFiles: ['lib/$_package.dart'],
              outputPath: 'lib/src/bridges/all_bridges.b.dart',
              barrelImport: 'package:$_package/$_package.dart',
            ),
          ],
        ),
      );
      expect(result.errors, isEmpty);
      code = File(
        p.join(root.path, 'lib', 'src', 'bridges', 'all_bridges.b.dart'),
      ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
    });

    tearDownAll(() {
      try {
        root.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('EXTS-1: each setter converts the value to its parameter type '
        '[2026-12-09]', () {
      for (final expected in [
        "countValue = D4.extractBridgedArg<int>(value, 'countValue')",
        "labelValue = D4.extractBridgedArgOrNull<String>(value, 'labelValue')",
        "gadgetValue = D4.extractBridgedArg<",
        "numbersValue = D4.coerceList<int>(value, 'numbersValue')",
        'anythingValue = value as dynamic',
        'extraValue = value as dynamic',
      ]) {
        expect(code, contains(expected), reason: expected);
      }
      expect(code, isNot(contains('Value = value,')));
    });

    test('EXTS-2: the generated bridges analyze clean [2026-12-09]', () async {
      final fatal = fatalDiagnostics(await analyzeDirectory(root.path));
      expect(fatal, isEmpty, reason: fatal.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('EXTS-3: a script assigns through every setter, plainly and in a '
        'cascade [2026-12-12]', () async {
      final bin = Directory(p.join(root.path, 'bin'))..createSync();
      File(p.join(bin.path, 'run.dart')).writeAsStringSync(_runner);
      // Not `dart run`: it re-resolves the package, whose pubspec names no
      // dependency, and drops the borrowed tom_d4rt from the config.
      final run = await Process.run(Platform.resolvedExecutable, [
        '--packages=${p.join('.dart_tool', 'package_config.json')}',
        p.join('bin', 'run.dart'),
        _script,
      ], workingDirectory: root.path);
      expect(run.exitCode, 0, reason: '${run.stdout}\n${run.stderr}');
      expect(
        (run.stdout as String).trim(),
        '3|x|null|g|[1, 2]|true|any|7|4|null|[3]',
      );
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
