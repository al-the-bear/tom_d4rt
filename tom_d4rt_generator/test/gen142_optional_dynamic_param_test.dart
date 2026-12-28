// gen142 — an optional `dynamic` parameter without a default is optional
// (GEN-142 in tom_d4rt_flutter_ast/doc/interpreter_issues.md).
//
// `PlatformViewsService.initAndroidView` declares `dynamic creationParams`, an
// optional named parameter without a default. The generator decided
// "optional nullable" by `type.endsWith('?')`, which `dynamic` fails, so the
// bridge read it with `getRequiredNamedArgTodoDefault<dynamic>(...,
// '<default unavailable>')` and threw when a script left it out. `dynamic`
// (and `Null`) admit null without a `?`; such a parameter is read with
// `getOptionalNamedArg` / `getOptionalArg`.

@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  late String code;
  late Directory tempDir;

  setUpAll(() async {
    tempDir = Directory.systemTemp.createTempSync('gen142_');
    final fixtures = p.join(Directory.current.path, 'test', 'fixtures');
    final generator = BridgeGenerator(
      workspacePath: fixtures,
      skipPrivate: true,
      helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
      sourceImport: 'gen142_source.dart',
      packageName: 'test_package',
      verbose: false,
    );
    final result = await generator.generateBridges(
      sourceFiles: [p.join(fixtures, 'gen142_source.dart')],
      outputPath: p.join(tempDir.path, 'gen142.b.dart'),
      moduleName: 'gen142',
    );
    expect(result.errors, isEmpty);
    code = File(result.outputFiles.first).readAsStringSync();
  });

  tearDownAll(() => tempDir.deleteSync(recursive: true));

  group('gen142: an optional dynamic parameter is read as optional', () {
    test('G142-1: no optional dynamic parameter is read as required with an '
        'unavailable default [2026-12-28]', () {
      expect(code, isNot(contains('TodoDefault<dynamic>')));
      expect(code, isNot(contains("'creationParams', '")));
    });

    test('G142-2: a function\'s, a static method\'s and an instance method\'s '
        'optional named dynamic parameter is read with getOptionalNamedArg '
        '[2026-12-28]', () {
      expect(
        "getOptionalNamedArg<dynamic>(named, 'creationParams')"
            .allMatches(code)
            .length,
        3,
        reason: code,
      );
      expect(code, isNot(contains('dynamic?')));
    });

    test('G142-3: an optional positional dynamic parameter is read as '
        'optional [2026-12-28]', () {
      expect(
        code,
        contains("getOptionalArg<dynamic>(positional, 1, 'params')"),
      );
    });
  });
}
