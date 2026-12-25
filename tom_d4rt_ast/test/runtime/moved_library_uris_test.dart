/// The analyzer-free tree's mirror of `tom_d4rt/test/bridge/
/// moved_library_uris_test.dart`: Flutter 3.50 moved the Material and
/// Cupertino libraries into `package:material_ui` and `package:cupertino_ui`,
/// and a script that still imports `package:flutter/material.dart` or
/// `package:flutter/cupertino.dart` loads the library that replaced it, when
/// no bridge declares the old URI, with one warning per script naming both
/// URIs.
///
/// Each script is a hand-built bundle, as in
/// `scd5a_script_level_ambiguity_test.dart`: bridges are registered on a
/// `D4rtRunner` under the NEW URI and the bundle imports the OLD one.
library;

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

class _MaterialProbe {}

class _CupertinoProbe {}

class _OldMaterialProbe {}

void main() {
  const oldMaterial = 'package:flutter/material.dart';
  const newMaterial = 'package:material_ui/material_ui.dart';
  const oldCupertino = 'package:flutter/cupertino.dart';
  const newCupertino = 'package:cupertino_ui/cupertino_ui.dart';
  const entry = 'package:t/main.dart';
  const widgets = 'package:t/widgets.dart';

  var offset = 0;
  int next() => offset += 5;

  /// A bridged class whose static `origin()` names which declaration it is.
  BridgedClass declaring(String name, Type nativeType, String origin) =>
      BridgedClass(
        nativeType: nativeType,
        name: name,
        staticMethods: {
          'origin': (visitor, positional, named, typeArgs) => origin,
        },
      );

  /// A runner with `Probe` bridged in the new Material library and
  /// `CupertinoProbe` in the new Cupertino library; [warnings] collects what
  /// it warns.
  D4rtRunner runner(List<String> warnings) => D4rtRunner()
    ..onWarning = warnings.add
    ..registerBridgedClass(
      declaring('Probe', _MaterialProbe, 'material_ui'),
      newMaterial,
      sourceUri: newMaterial,
    )
    ..registerBridgedClass(
      declaring('CupertinoProbe', _CupertinoProbe, 'cupertino_ui'),
      newCupertino,
      sourceUri: newCupertino,
    );

  SImportDirective importOf(String uri) => SImportDirective(
    offset: next(),
    length: 1,
    uri: SSimpleStringLiteral(offset: next(), length: 1, value: uri),
  );

  SSimpleIdentifier id(String name) =>
      SSimpleIdentifier(offset: next(), length: name.length, name: name);

  /// `<target>.<method>()`, or `<method>()` without a target.
  SMethodInvocation call(String method, {String? target}) => SMethodInvocation(
    offset: next(),
    length: 1,
    target: target == null ? null : id(target),
    operator: target == null ? null : '.',
    methodName: id(method),
    argumentList: SArgumentList(offset: next(), length: 2),
  );

  /// `<name>() { return <result>; }`
  SFunctionDeclaration function(String name, SExpression result) =>
      SFunctionDeclaration(
        offset: next(),
        length: 4,
        name: id(name),
        functionExpression: SFunctionExpression(
          offset: next(),
          length: 1,
          parameters: SFormalParameterList(offset: next(), length: 1),
          body: SBlockFunctionBody(
            offset: next(),
            length: 1,
            block: SBlock(
              offset: next(),
              length: 1,
              statements: [
                SReturnStatement(offset: next(), length: 1, expression: result),
              ],
            ),
          ),
        ),
      );

  SCompilationUnit unit(
    List<String> imports,
    List<SCompilationUnitMember> decls,
  ) => SCompilationUnit(
    offset: 0,
    length: 0,
    directives: [for (final uri in imports) importOf(uri)],
    declarations: decls,
  );

  /// `main() => <className>.origin();` under [imports].
  AstBundle probing(List<String> imports, {String className = 'Probe'}) =>
      AstBundle(
        entryPointUri: entry,
        modules: {
          entry: unit(imports, [
            function('main', call('origin', target: className)),
          ]),
        },
      );

  group('Moved Material / Cupertino URIs (AST)', () {
    test('MOVED-AST-1: the old Material URI loads package:material_ui, with '
        'one warning naming both URIs [2026-12-25]', () {
      final warnings = <String>[];
      expect(
        runner(warnings).executeBundleAs<Object?>(probing([oldMaterial])),
        'material_ui',
      );
      expect(warnings, hasLength(1));
      expect(warnings.single, contains("'$oldMaterial'"));
      expect(warnings.single, contains("'$newMaterial'"));
      expect(warnings.single, contains('deprecated'));
    });

    test('MOVED-AST-2: the old Cupertino URI loads package:cupertino_ui '
        '[2026-12-25]', () {
      final warnings = <String>[];
      expect(
        runner(warnings).executeBundleAs<Object?>(
          probing([oldCupertino], className: 'CupertinoProbe'),
        ),
        'cupertino_ui',
      );
      expect(warnings.single, contains("'$newCupertino'"));
    });

    test('MOVED-AST-3: a module of the bundle may import the old URI too; '
        'the warning stays one per script [2026-12-25]', () {
      final warnings = <String>[];
      final bundle = AstBundle(
        entryPointUri: entry,
        modules: {
          entry: unit(
            [widgets, oldMaterial],
            [function('main', call('probe'))],
          ),
          widgets: unit(
            [oldMaterial],
            [function('probe', call('origin', target: 'Probe'))],
          ),
        },
      );
      expect(runner(warnings).executeBundleAs<Object?>(bundle), 'material_ui');
      expect(warnings, hasLength(1));
    });

    test('MOVED-AST-4: a bridge that declares the old URI is used as it is, '
        'without a warning [2026-12-25]', () {
      final warnings = <String>[];
      final r = runner(warnings)
        ..registerBridgedClass(
          declaring('Probe', _OldMaterialProbe, 'flutter'),
          oldMaterial,
          sourceUri: oldMaterial,
        );
      expect(r.executeBundleAs<Object?>(probing([oldMaterial])), 'flutter');
      expect(warnings, isEmpty);
    });

    test('MOVED-AST-5: without a bridge at the new URI the old one is not '
        'redirected [2026-12-25]', () {
      final warnings = <String>[];
      final r = D4rtRunner()..onWarning = warnings.add;
      expect(
        () => r.executeBundleAs<Object?>(probing([oldMaterial])),
        throwsA(
          isA<Object>().having(
            (e) => e.toString(),
            'toString',
            contains('flutter/material.dart'),
          ),
        ),
      );
      expect(warnings, isEmpty);
    });
  });
}
