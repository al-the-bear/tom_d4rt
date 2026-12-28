// gen141 — a relaxer leaves out a defaulted function parameter the script
// left out (GEN-141 in tom_d4rt_flutter_ast/doc/interpreter_issues.md).
//
// A generic constructor called with a type argument (`TreeSliver<String>(...)`)
// is built by the relaxer's dispatch arm, one constructor call per type
// argument. A non-nullable function parameter with a default value
// (`TreeSliver.treeNodeBuilder = TreeSliver.defaultTreeNodeBuilder`) was
// always passed, wrapped in a closure calling the script value; when the
// script left it out that value is null, and the framework's first call
// failed with `Expected a callable function, got null`. Several defaults are
// private (`_kDefaultSemanticIndexCallback`), so the arm cannot write the
// default itself: it leaves the argument out. A Dart call cannot omit an
// argument conditionally, so the arm of such a constructor calls its tear-off
// through `Function.apply` with `if (x != null)` entries in the named map; a
// constructor without such a parameter keeps its plain call.

@Tags(['generation'])
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  late Directory tempDir;
  setUp(() => tempDir = Directory.systemTemp.createTempSync('gen141_'));
  tearDown(() => tempDir.deleteSync(recursive: true));

  /// `Tree<T>`: a required `tree`, a defaulted non-nullable callback
  /// `builder` (private default), a nullable callback `onTap`, a defaulted
  /// int `depth`. `Box<T>`: no defaulted callback.
  Map<String, ClassInfo> lookup() => {
    'Tree': ClassInfo(
      name: 'Tree',
      sourceFile: 'package:zom_a/src/tree.dart',
      typeParameters: const {'T': null},
      constructors: const [
        ConstructorInfo(
          parameters: [
            ParameterInfo(name: 'tree', type: 'T', isNamed: true),
            ParameterInfo(
              name: 'builder',
              type: 'int Function(T)',
              isNamed: true,
              isRequired: false,
              defaultValue: '_defaultBuilder',
              functionTypeInfo: FunctionTypeInfo(
                returnType: 'int',
                positionalParamTypes: ['T'],
              ),
            ),
            ParameterInfo(
              name: 'onTap',
              type: 'void Function()?',
              isNamed: true,
              isRequired: false,
              functionTypeInfo: FunctionTypeInfo(returnType: 'void'),
            ),
            ParameterInfo(
              name: 'depth',
              type: 'int',
              isNamed: true,
              isRequired: false,
              defaultValue: '3',
            ),
          ],
        ),
      ],
    ),
    'Box': ClassInfo(
      name: 'Box',
      sourceFile: 'package:zom_a/src/box.dart',
      typeParameters: const {'T': null},
      constructors: const [
        ConstructorInfo(
          parameters: [ParameterInfo(name: 'value', type: 'T')],
        ),
      ],
    ),
  };

  Future<String> generate() async {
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
      globalClassLookup: lookup(),
      genericExtractionSites: const [
        GenericExtractionSite(
          baseTypeName: 'Tree',
          typeArg: 'int',
          moduleName: 'a',
        ),
        GenericExtractionSite(
          baseTypeName: 'Box',
          typeArg: 'int',
          moduleName: 'a',
        ),
      ],
      importedNames: ImportedNames(
        nameable: {'Tree', 'Box', 'int', 'String'},
        ambiguous: const {},
      ),
    );
    return File(result.outputFile!).readAsStringSync();
  }

  /// The dispatch arm the relaxer writes for [className]<int>.
  String arm(String code, String className) {
    final match = RegExp(
      "'int' => ((?:Function\\.apply\\()?$className<int>[(.].*)",
    ).allMatches(code).map((m) => m.group(1)!).toList();
    expect(match, isNotEmpty, reason: 'no int arm for $className in:\n$code');
    return match.first;
  }

  group('gen141: an omitted defaulted callback is left out', () {
    test('G141-1: the arm of a constructor with a defaulted non-nullable '
        'callback calls its tear-off and passes the callback only when the '
        'script gave it [2026-12-28]', () async {
      final code = await generate();
      final tree = arm(code, 'Tree');
      expect(tree, startsWith('Function.apply(Tree<int>.new, const [], {'));
      expect(tree, contains('if (builder != null) #builder: ('));
      expect(
        tree,
        contains('D4.callInterpreterCallback(visitor, builder, [p0])'),
      );
      // The others are passed as before.
      expect(tree, contains('#tree: tree as int'));
      expect(tree, contains('#onTap: onTap == null ? null : ('));
      expect(tree, contains('#depth: depth ?? 3'));
    });

    test('G141-2: a constructor without a defaulted non-nullable callback '
        'keeps its plain call [2026-12-28]', () async {
      final code = await generate();
      final box = arm(code, 'Box');
      expect(box, startsWith('Box<int>('));
      expect(code, isNot(contains('Function.apply(Box')));
    });
  });
}
