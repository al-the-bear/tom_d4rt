/// 02_flutterm6: every name a generated file writes has its import.
///
/// d4rtgen over `package:material_ui` / `package:cupertino_ui` wrote bridges
/// that did not compile (53 errors), for two reasons:
///
/// 1. The relaxer file imports only the module barrels, but a relaxer repeats
///    a bridged signature whose types may come from libraries no barrel
///    exports (`TextInputFormatter` from `package:flutter/services.dart`,
///    `ImageFilter` from `dart:ui`). It now imports each such name `show`n,
///    through the public library of its package
///    (`BridgeGenerator.publicImportTargetsFor`).
/// 2. A module file used an auxiliary prefix (`$aux_intl_3`) without its
///    import: the prefix was created while a member body was written (a
///    generic method's bound `P extends NumberParserBase<R>`), after the
///    header's imports. Such prefixes are now imported after the body.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

/// A package `zom_fm6` whose `Gate.parseWith` is generic over a bound
/// declared in the `src/` file of the dependency `zom_fm6dep`, which that
/// package's public library exports and `zom_fm6`'s barrel does not.
Directory writeBoundFixture() {
  final root = Directory.systemTemp.createTempSync('flutterm6_');
  final dep = Directory(p.join(root.path, 'zom_fm6dep'));
  Directory(p.join(dep.path, 'lib', 'src')).createSync(recursive: true);
  File(p.join(dep.path, 'pubspec.yaml')).writeAsStringSync(
    "name: zom_fm6dep\nenvironment:\n  sdk: '>=3.0.0 <4.0.0'\n",
  );
  File(p.join(dep.path, 'lib', 'src', 'parser_base.dart')).writeAsStringSync(
    'abstract class ParserBase<T> {\n  T parse(String text);\n}\n',
  );
  File(
    p.join(dep.path, 'lib', 'zom_fm6dep.dart'),
  ).writeAsStringSync("export 'src/parser_base.dart';\n");

  final pkg = Directory(p.join(root.path, 'zom_fm6'));
  Directory(p.join(pkg.path, 'lib', 'src')).createSync(recursive: true);
  File(
    p.join(pkg.path, 'pubspec.yaml'),
  ).writeAsStringSync("name: zom_fm6\nenvironment:\n  sdk: '>=3.0.0 <4.0.0'\n");
  Directory(p.join(pkg.path, '.dart_tool')).createSync();
  File(p.join(pkg.path, '.dart_tool', 'package_config.json')).writeAsStringSync(
    '''
{
  "configVersion": 2,
  "packages": [
    {"name": "zom_fm6", "rootUri": "../", "packageUri": "lib/", "languageVersion": "3.0"},
    {"name": "zom_fm6dep", "rootUri": "../../zom_fm6dep", "packageUri": "lib/", "languageVersion": "3.0"}
  ]
}
''',
  );
  File(p.join(pkg.path, 'lib', 'src', 'gate.dart')).writeAsStringSync('''
import 'package:zom_fm6dep/zom_fm6dep.dart';

class Gate {
  Gate();

  R parseWith<R, P extends ParserBase<R>>(
    P Function(Gate gate, String text) parserGenerator,
    String text,
  ) => parserGenerator(this, text).parse(text);
}
''');
  File(
    p.join(pkg.path, 'lib', 'zom_fm6.dart'),
  ).writeAsStringSync("export 'src/gate.dart';\n");
  return root;
}

void main() {
  group('02_flutterm6: auxiliary prefixes created in a body', () {
    late Directory fixture;
    setUpAll(() => fixture = writeBoundFixture());
    tearDownAll(() {
      try {
        fixture.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('FM6-1: every auxiliary prefix a bridge file uses has its import '
        '[2026-12-24]', () async {
      final pkg = p.join(fixture.path, 'zom_fm6');
      final generator = BridgeGenerator(
        workspacePath: pkg,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
        sourceImport: 'package:zom_fm6/zom_fm6.dart',
        packageName: 'zom_fm6',
        verbose: false,
      );
      final result = await generator.generateBridges(
        sourceFiles: [p.join(pkg, 'lib', 'src', 'gate.dart')],
        outputPath: p.join(pkg, 'lib', 'src', 'zom_fm6_bridges.b.dart'),
        moduleName: 'zom_fm6',
      );
      expect(result.errors, isEmpty);
      expect(result.outputFiles, isNotEmpty, reason: '${result.warnings}');
      final code = File(result.outputFiles.first).readAsStringSync();
      expect(
        code,
        contains('ParserBase'),
        reason: 'the fixture must bridge the bounded generic method',
      );
      final imported = {
        for (final m in RegExp(
          r"^import '[^']+' as (\$\w+);",
          multiLine: true,
        ).allMatches(code))
          m.group(1)!,
      };
      final used = {
        for (final m in RegExp(r'(\$aux_\w+)\.').allMatches(code)) m.group(1)!,
      };
      expect(
        used.difference(imported),
        isEmpty,
        reason: 'prefixes used without an import (imported: $imported)',
      );
      expect(
        code,
        isNot(contains('zom_fm6dep/src/')),
        reason: 'a src/ library is imported through its public library',
      );
    });
  });

  group('02_flutterm6: relaxer signature type imports', () {
    final names = ImportedNames(
      nameable: {'Box', 'Vec', 'int', 'String', 'List'},
      ambiguous: {
        'Shared': ['package:zom_a/zom_a.dart', 'package:zom_b/zom_b.dart'],
      },
    );
    Future<Map<String, String>> publicTargets(Iterable<String> uris) async => {
      for (final uri in uris)
        uri: uri == 'package:zom_c/src/formatter.dart'
            ? 'package:zom_c/services.dart'
            : uri,
    };

    test('FM6-2: a name the imports leave unnameable is imported show-n '
        'through its public library; nameable, ambiguous, quoted, commented, '
        'prefixed and unknown names are not [2026-12-24]', () async {
      final imports = await signatureTypeImports(
        '''
class \$RelaxedBox extends Box {
  List<Formatter> get formatters => const [];
  void blur({ImageFilter? filter, Shared? shared, Vec? vec, Unknown? u}) {}
  // Commented
  final label = 'Quoted';
  final other = p.Prefixed;
}
''',
        importedNames: names,
        declaringLibraries: {
          'Formatter': 'package:zom_c/src/formatter.dart',
          'ImageFilter': 'dart:ui',
          'Shared': 'package:zom_a/src/shared.dart',
          'Vec': 'package:zom_b/src/vec.dart',
          'Commented': 'package:zom_c/src/commented.dart',
          'Quoted': 'package:zom_c/src/quoted.dart',
          'Prefixed': 'package:zom_c/src/prefixed.dart',
        },
        publicImportTargets: publicTargets,
      );
      expect(
        imports,
        "import 'dart:ui' show ImageFilter;\n"
        "import 'package:zom_c/services.dart' show Formatter;\n",
      );
    });

    test('FM6-3: nothing missing, nothing written; a dart:_ library is never '
        'imported [2026-12-24]', () async {
      expect(
        await signatureTypeImports(
          'void f(Box b, Engine e) {}',
          importedNames: names,
          declaringLibraries: {'Engine': 'dart:_engine'},
          publicImportTargets: publicTargets,
        ),
        isEmpty,
      );
    });

    test('FM6-4: generateRelaxers imports the type of an RC-2 factory\'s '
        'parameter that no module barrel exports [2026-12-24]', () async {
      final tempDir = Directory.systemTemp.createTempSync('flutterm6_rlx_');
      addTearDown(() => tempDir.deleteSync(recursive: true));
      final result = await generateRelaxers(
        config: BridgeConfig(
          name: 'zom_a',
          modules: const [
            ModuleConfig(
              name: 'a',
              barrelFiles: ['lib/zom_a.dart'],
              outputPath: 'lib/src/a.b.dart',
              barrelImport: 'package:zom_a/zom_a.dart',
            ),
          ],
          relaxerOutputPath: '${tempDir.path}/relaxers.b.dart',
        ),
        projectPath: tempDir.path,
        globalClassLookup: {
          'Box': ClassInfo(
            name: 'Box',
            sourceFile: 'package:zom_a/src/box.dart',
            typeParameters: const {'T': null},
            constructors: const [
              ConstructorInfo(
                parameters: [
                  ParameterInfo(name: 'value', type: 'T'),
                  ParameterInfo(
                    name: 'formatter',
                    type: 'Formatter?',
                    isRequired: false,
                    isNamed: true,
                    typeToUri: {
                      'Formatter': 'package:zom_c/src/formatter.dart',
                    },
                  ),
                ],
              ),
            ],
          ),
          'Vec': ClassInfo(name: 'Vec', sourceFile: 'package:zom_a/vec.dart'),
        },
        genericExtractionSites: const [
          GenericExtractionSite(
            baseTypeName: 'Box',
            typeArg: 'Vec',
            moduleName: 'a',
          ),
        ],
        importedNames: names,
        publicImportTargets: publicTargets,
      );
      final code = File(result.outputFile!).readAsStringSync();
      expect(code, contains('Formatter'));
      expect(
        code,
        contains("import 'package:zom_c/services.dart' show Formatter;"),
      );
    });
  });
}
