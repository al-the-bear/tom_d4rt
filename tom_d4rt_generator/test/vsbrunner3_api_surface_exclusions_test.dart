// vsbrunner3 - a module's class exclusions reach the classes GEN-055 adds as
// API surface dependencies, and the interpreter's own runtime types are never
// bridged (GEN-136).
//
// tom_vscode_bridge's barrel exported `final BridgedClass
// vsCodeBridgeDefinition`. GEN-055 adds the type of every kept global's
// signature to the bridged classes, after the exclusion filters ran, so
// tom_d4rt's `BridgedClass` was bridged and neither `excludeClasses:
// [BridgedClass]` nor `excludeSourcePatterns: ['package:tom_d4rt/**']`
// removed it. A bridge for that type sent every static call down the instance
// path (vsbrunner2). Now one exclusion rule serves the barrel's classes and
// the ones GEN-055 adds, in both generation entries (the CLI's
// `generateBridges` and build_runner's `generateBridgesWithWriter`), and a
// class of tom_d4rt / tom_d4rt_ast that is a `RuntimeType` or `RuntimeValue`
// is left out by default with a GEN-136 warning naming the API that
// referenced it.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/file_writer.dart';
import 'package:tom_d4rt_generator/testing.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

/// A class the barrel does not bridge, used by a kept global's signature.
const _hiddenSources = {
  'lib/src/hidden.dart': '''
class Hidden {
  Hidden();
  int get size => 1;
}
''',
  'lib/src/api.dart': '''
import 'hidden.dart';

final Hidden hidden = Hidden();

Hidden makeHidden() => Hidden();

class Kept {
  Kept();
}
''',
};

/// The interpreter's runtime-type shapes, in a package named `tom_d4rt` so
/// their source URIs are `package:tom_d4rt/src/...` as the real ones are.
const _runtimeSources = {
  'lib/src/runtime.dart': '''
abstract class RuntimeType {
  String get name;
}

abstract class RuntimeValue {}

class BridgedClass implements RuntimeType {
  BridgedClass(this.name);
  @override
  final String name;
}

class BridgedInstance implements RuntimeValue {
  BridgedInstance();
}

class D4rt {
  D4rt();
}
''',
  'lib/src/api.dart': '''
import 'runtime.dart';

final BridgedClass definition = BridgedClass('x');

BridgedInstance wrap() => BridgedInstance();

D4rt interpreter() => D4rt();
''',
};

bool _bridged(String code, String name) => code.contains("name: '$name'");

/// The same generation through build_runner's entry, with a real writer.
Future<String> _generateWithWriter(
  Map<String, String> sources, {
  String packageName = 'test_pkg',
  List<String> excludeClasses = const [],
  List<String> excludeSourcePatterns = const [],
  List<String>? warningsOut,
}) async {
  final root = Directory.systemTemp.createTempSync('vsbrunner3_writer_');
  try {
    for (final entry in sources.entries) {
      File(p.join(root.path, entry.key))
        ..createSync(recursive: true)
        ..writeAsStringSync(entry.value);
    }
    final generator = BridgeGenerator(
      workspacePath: root.path,
      packageName: packageName,
      sourceImport: 'package:$packageName/$packageName.dart',
      helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
    );
    const outPath = 'lib/src/bridges/test_bridges.b.dart';
    final result = await generator.generateBridgesWithWriter(
      sourceFiles: [for (final f in sources.keys) p.join(root.path, f)],
      outputFileId: const FileId('test_pkg', outPath),
      moduleName: 'all',
      excludeClasses: excludeClasses,
      excludeSourcePatterns: excludeSourcePatterns,
      fileWriter: StandaloneFileWriter(root.path),
    );
    warningsOut?.addAll(result.warnings);
    return File(p.join(root.path, outPath)).readAsStringSync();
  } finally {
    root.deleteSync(recursive: true);
  }
}

void main() {
  group('vsbrunner3: exclusions reach API surface dependencies', () {
    test('VSB3-0: the control - a class used by a kept global is added by '
        'GEN-055 [2026-12-02]', () async {
      final result = await runGenerationTest(
        issueId: 'VSB3',
        sourceFiles: _hiddenSources,
        barrelContent: "export 'src/api.dart';",
      );
      expect(result.generationSucceeded, isTrue);
      expect(_bridged(result.generatedCode!, 'Hidden'), isTrue);
      expect(_bridged(result.generatedCode!, 'Kept'), isTrue);
    });

    test('VSB3-1: excludeClasses keeps it out, the global still bridged '
        '[2026-12-02]', () async {
      final result = await runGenerationTest(
        issueId: 'VSB3',
        sourceFiles: _hiddenSources,
        barrelContent: "export 'src/api.dart';",
        moduleConfig: const TestModuleConfig(excludeClasses: ['Hidden']),
      );
      expect(result.generationSucceeded, isTrue);
      final code = result.generatedCode!;
      expect(_bridged(code, 'Hidden'), isFalse);
      expect(_bridged(code, 'Kept'), isTrue);
      expect(code, contains("'hidden'"), reason: 'the variable stays');
    });

    test(
      'VSB3-2: excludeSourcePatterns keeps it out too [2026-12-02]',
      () async {
        final result = await runGenerationTest(
          issueId: 'VSB3',
          sourceFiles: _hiddenSources,
          barrelContent: "export 'src/api.dart';",
          moduleConfig: const TestModuleConfig(
            excludeSourcePatterns: ['package:test_pkg/src/hidden.dart'],
          ),
        );
        expect(result.generationSucceeded, isTrue);
        expect(_bridged(result.generatedCode!, 'Hidden'), isFalse);
        expect(_bridged(result.generatedCode!, 'Kept'), isTrue);
      },
    );

    test('VSB3-3: the build_runner entry applies the same exclusions '
        '[2026-12-02]', () async {
      expect(
        _bridged(await _generateWithWriter(_hiddenSources), 'Hidden'),
        isTrue,
      );
      expect(
        _bridged(
          await _generateWithWriter(_hiddenSources, excludeClasses: ['Hidden']),
          'Hidden',
        ),
        isFalse,
      );
      expect(
        _bridged(
          await _generateWithWriter(
            _hiddenSources,
            excludeSourcePatterns: ['package:test_pkg/src/hidden.dart'],
          ),
          'Hidden',
        ),
        isFalse,
      );
    });
  });

  group('vsbrunner3: the interpreter\'s runtime types are never bridged', () {
    const runtimeTypes = [
      'RuntimeType',
      'RuntimeValue',
      'BridgedClass',
      'BridgedInstance',
    ];

    void expectRuntimeTypesLeftOut(String code, List<String> warnings) {
      for (final name in runtimeTypes) {
        expect(_bridged(code, name), isFalse, reason: name);
        expect(
          warnings.where((w) => w.startsWith('GEN-136: $name (')),
          hasLength(1),
          reason: 'one GEN-136 warning for $name',
        );
      }
      expect(
        _bridged(code, 'D4rt'),
        isTrue,
        reason: 'D4rt is a native object a script may hold (dcli)',
      );
    }

    test('VSB3-4: a RuntimeType or RuntimeValue of tom_d4rt among the '
        'sources is left out, warned once; D4rt stays [2026-12-02]', () async {
      final result = await runGenerationTest(
        issueId: 'VSB3',
        packageName: 'tom_d4rt',
        sourceFiles: _runtimeSources,
        barrelContent: "export 'src/api.dart';",
        moduleConfig: const TestModuleConfig(barrelFile: 'lib/tom_d4rt.dart'),
      );
      expect(result.generationSucceeded, isTrue);
      expectRuntimeTypesLeftOut(
        result.generatedCode!,
        result.generationWarnings,
      );
    });

    test(
      'VSB3-5: the same through the build_runner entry [2026-12-02]',
      () async {
        final warnings = <String>[];
        final code = await _generateWithWriter(
          _runtimeSources,
          packageName: 'tom_d4rt',
          warningsOut: warnings,
        );
        expectRuntimeTypesLeftOut(code, warnings);
      },
    );

    /// Generates from `api.dart` alone: the runtime types reach the module
    /// only as API surface dependencies (GEN-055 / GEN-057), as tom_d4rt's
    /// `BridgedClass` reached tom_vscode_bridge's.
    Future<(String, List<String>)> apiOnly(String packageName) async {
      final root = Directory.systemTemp.createTempSync('vsbrunner3_api_');
      try {
        for (final entry in _runtimeSources.entries) {
          File(p.join(root.path, entry.key))
            ..createSync(recursive: true)
            ..writeAsStringSync(entry.value);
        }
        // GEN-057 finds a type's file through the package config.
        File(p.join(root.path, '.dart_tool', 'package_config.json'))
          ..createSync(recursive: true)
          ..writeAsStringSync(
            '{"configVersion": 2, "packages": [{"name": "$packageName", '
            '"rootUri": "../", "packageUri": "lib/"}]}',
          );
        final generator = BridgeGenerator(
          workspacePath: root.path,
          packageName: packageName,
          sourceImport: 'package:$packageName/$packageName.dart',
          helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
        );
        final out = p.join(root.path, 'lib/src/bridges/test_bridges.b.dart');
        final result = await generator.generateBridges(
          sourceFiles: [p.join(root.path, 'lib/src/api.dart')],
          outputPath: out,
          moduleName: 'all',
        );
        return (File(out).readAsStringSync(), result.warnings);
      } finally {
        root.deleteSync(recursive: true);
      }
    }

    test('VSB3-6: a runtime type reached only through a kept global is left '
        'out, the warning naming that global [2026-12-02]', () async {
      final (control, _) = await apiOnly('test_pkg');
      expect(
        _bridged(control, 'BridgedClass'),
        isTrue,
        reason: 'control: GEN-057 adds the type from its file',
      );
      final (code, warnings) = await apiOnly('tom_d4rt');
      expect(_bridged(code, 'BridgedClass'), isFalse);
      expect(_bridged(code, 'BridgedInstance'), isFalse);
      expect(code, contains("'definition'"), reason: 'the variable stays');
      expect(
        warnings.singleWhere((w) => w.startsWith('GEN-136: BridgedClass (')),
        contains('referenced by definition'),
      );
      expect(
        warnings.singleWhere((w) => w.startsWith('GEN-136: BridgedInstance (')),
        contains('referenced by wrap()'),
      );
    });

    test('VSB3-7 (control): the same shapes in another package are bridged '
        '[2026-12-02]', () async {
      final result = await runGenerationTest(
        issueId: 'VSB3',
        sourceFiles: _runtimeSources,
        barrelContent: "export 'src/api.dart';",
      );
      expect(result.generationSucceeded, isTrue);
      expect(_bridged(result.generatedCode!, 'BridgedClass'), isTrue);
      expect(
        result.generationWarnings.where((w) => w.contains('GEN-136')),
        isEmpty,
      );
    });
  });
}
