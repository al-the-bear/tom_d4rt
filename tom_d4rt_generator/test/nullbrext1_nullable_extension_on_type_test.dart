// nullbrext1: an extension on a nullable on-type is written with
// `onTypeNullable: true` and adapters that cast the target to the nullable
// type, so the bridged extension applies to a null receiver, as native Dart
// does.
//
// The generator wrote only the on-type's element name: `extension E on
// Object?` was registered as one on `Object`, its adapters cast the target
// non-null, and a null receiver never reached it. tom_d4rt 1.294.0 added
// `BridgedExtensionDefinition.onTypeNullable` and `Object? target` adapters;
// the generator now writes the flag and the nullable cast. An extension on a
// non-nullable type is written as before.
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

const _package = 'zom_nullbrext';

const _library = r'''
extension Nb1ObjectOrNull on Object? {
  String tag() => this == null ? 'null' : 'value';
  String get tagGetter => this == null ? 'null-get' : 'value-get';
}

extension Nb1StringOrNull on String? {
  String orEmpty() => this ?? '';
  int get lengthOrZero => this?.length ?? 0;
}

extension Nb1Object on Object {
  String strict() => 'strict';
}
''';

const _script = r'''
import 'package:zom_nullbrext/zom_nullbrext.dart';

String attempt(Object? Function() body) {
  try {
    return '${body()}';
  } catch (e) {
    return 'threw';
  }
}

main() {
  Object? n;
  String? s;
  String? t = 'abc';
  return [
    n.tag(),
    n.tagGetter,
    3.tag(),
    '[${s.orEmpty()}]',
    s.lengthOrZero,
    t.orEmpty(),
    t.lengthOrZero,
    3.strict(),
    attempt(() => (null as dynamic).strict()),
  ].join(',');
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
  group('nullbrext1: extensions on nullable on-types', () {
    late Directory root;
    late String code;

    setUpAll(() async {
      root = Directory.systemTemp.createTempSync('nullbrext1_');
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

    test('NBXG-1: a nullable on-type is written with onTypeNullable and a '
        'nullable cast; a non-nullable one as before [2026-12-12]', () {
      final definitions = code.split('BridgedExtensionDefinition(').skip(1);
      String definition(String name) =>
          definitions.firstWhere((d) => d.contains("name: '$name'"));
      expect(definition('Nb1ObjectOrNull'), contains('onTypeNullable: true'));
      expect(definition('Nb1ObjectOrNull'), contains('as Object?'));
      expect(definition('Nb1StringOrNull'), contains('onTypeNullable: true'));
      expect(definition('Nb1StringOrNull'), contains('as String?'));
      expect(definition('Nb1Object'), isNot(contains('onTypeNullable')));
      expect(definition('Nb1Object'), isNot(contains('as Object?')));
    });

    test('NBXG-2: the generated bridges analyze clean [2026-12-12]', () async {
      final fatal = fatalDiagnostics(await analyzeDirectory(root.path));
      expect(fatal, isEmpty, reason: fatal.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('NBXG-3: a script calls each on null and on a value, as native Dart '
        'answers [2026-12-12]', () async {
      final bin = Directory(p.join(root.path, 'bin'))..createSync();
      File(p.join(bin.path, 'run.dart')).writeAsStringSync(_runner);
      final run = await Process.run(Platform.resolvedExecutable, [
        '--packages=${p.join('.dart_tool', 'package_config.json')}',
        p.join('bin', 'run.dart'),
        _script,
      ], workingDirectory: root.path);
      expect(run.exitCode, 0, reason: '${run.stdout}\n${run.stderr}');
      expect(
        (run.stdout as String).trim(),
        'null,null-get,value,[],0,abc,3,strict,threw',
      );
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
