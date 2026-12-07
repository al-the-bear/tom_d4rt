// ghissues93 - GitHub #18 follow-up: a bridged extension adapter sees where
// each of its type arguments came from.
//
// An adapter binds an extension's type parameters with
// `visitor.bindExtensionTypeParameters(['K', 'V'], onMap, target)`. Without
// static types (tom_d4rt runs source; a parse-only bundle in tom_d4rt_ast)
// the issue's `probe()` -
//
//   final inferred = {'a': null};
//   Map<dynamic, dynamic> explicitWide = inferred;
//   return [inferred.kind(), explicitWide.kind()];
//
// - bound `K = dynamic, V = dynamic` for both calls, so an adapter could not
// tell a written `Map<dynamic, dynamic>` from the documented fallback
// (Lim-13). The binding knew which it used and threw that away.
// `bindExtensionTypeParametersWithSource` returns an `ExtensionTypeBinding`:
// the same types, the `ExtensionTypeSource` of each (explicit, staticFact,
// writtenType, runtimeTypeArguments, fallback) and `isExact`.
// `bindExtensionTypeParameters` delegates to it, so its types are unchanged.
//
// The cases are `test/fixtures/ghissues93/cases.dart`; its `kind.dart` is the
// bridged library, registered below with adapters that answer the binding.
// The same in tom_d4rt_ast
// (test/runtime/ghissues93_extension_binding_source_test.dart), which also
// has the resolved bundle's `staticFact`.

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:test/test.dart';
import 'package:tom_ast_generator/tom_d4rt_astgen.dart' show AstConverter;
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues93/cases.dart' as native;

const _cases = 'package:p/cases.dart';
const _kindLibrary = 'package:p/kind.dart';

/// The type annotation [type] as an adapter would hand it over: the `on` type
/// of the extension it bridges.
///
/// Exec's visitor takes the mirror AST, so the annotation is parsed with the
/// analyzer and converted as exec's front end converts a script (the only
/// difference from the reference copy, `_Divergence.necessary`).
STypeAnnotation _annotation(String type) =>
    (AstConverter()
                .convertCompilationUnit(parseString(content: '$type x;').unit)
                .declarations
                .single
            as STopLevelVariableDeclaration)
        .variables!
        .type!;

final _onMap = _annotation('Map<K, V>');
final _onBox = _annotation('Box<T>');

String _answer(ExtensionTypeBinding binding) =>
    '$binding; exact=${binding.isExact}';

D4rt _interpreter() => D4rt()
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Kind',
      onTypeName: 'Map',
      methods: {
        'kind': (visitor, target, positional, named, typeArgs) => _answer(
          visitor.bindExtensionTypeParametersWithSource(
            ['K', 'V'],
            _onMap,
            target,
          ),
        ),
      },
    ),
    _kindLibrary,
  )
  ..registertopLevelFunction(
    'boxKind',
    (visitor, positional, named, typeArgs) => _answer(
      visitor.bindExtensionTypeParametersWithSource(
        ['T'],
        _onBox,
        positional.single,
      ),
    ),
    _kindLibrary,
  )
  ..registertopLevelFunction(
    'nativeWide',
    (visitor, positional, named, typeArgs) => <dynamic, dynamic>{'a': 1},
    _kindLibrary,
  )
  ..registertopLevelFunction(
    'nativeTyped',
    (visitor, positional, named, typeArgs) => <String, int>{'a': 1},
    _kindLibrary,
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/ghissues93/cases.dart').readAsStringSync(),
  },
  name: name,
);

const _fallback = 'K=dynamic (fallback), V=dynamic (fallback); exact=false';
const _wide = 'K=dynamic (writtenType), V=dynamic (writtenType); exact=true';
const _writtenStringInt =
    'K=String (writtenType), V=int (writtenType); exact=true';
const _reifiedStringInt =
    'K=String (runtimeTypeArguments), V=int (runtimeTypeArguments); '
    'exact=true';

/// What each case answers without static types (both trees, and
/// tom_d4rt_ast's parse-only bundle).
const Map<String, Object?> expectedWithoutFacts = {
  'probe': [_fallback, _wide],
  'inferred': _fallback,
  'explicitWide': _wide,
  'typedLiteral': _reifiedStringInt,
  'typedLocal': _writtenStringInt,
  'typedParameter': _writtenStringInt,
  'override': 'K=String (explicit), V=Null (explicit); exact=true',
  'callResult': _fallback,
  'nativeWideMap': _fallback,
  'nativeTypedMap': _reifiedStringInt,
  'boxUnwritten': 'T=dynamic (fallback); exact=false',
  'boxWritten': 'T=int (runtimeTypeArguments); exact=true',
  'boxWrittenDynamic': 'T=dynamic (runtimeTypeArguments); exact=true',
  // The interpreted extension binds as before ghissues93 (ghissues49).
  'sourceExtension': ['dynamic, dynamic', 'dynamic, dynamic', 'String, int'],
};

void main() {
  group('ghissues93: an extension binding says where it came from', () {
    test('GH93-00: native control - the issue\'s probe() and the cases '
        '[2026-12-07]', () {
      expect(native.probe(), ['String, Null', 'dynamic, dynamic']);
      expect(native.sourceExtension(), [
        'String, Null',
        'dynamic, dynamic',
        'String, int',
      ]);
      expect(native.cases.keys, expectedWithoutFacts.keys);
    });

    var n = 0;
    for (final MapEntry(key: name, value: expected)
        in expectedWithoutFacts.entries) {
      n++;
      test('GH93-${n.toString().padLeft(2, '0')}: $name [2026-12-07]', () {
        expect(_run(name), expected);
      });
    }

    test('GH93-15: bindExtensionTypeParameters returns the types of '
        'bindExtensionTypeParametersWithSource [2026-12-07]', () {
      final seen = <Object?>[];
      final interpreter = D4rt()
        ..registerBridgedExtension(
          BridgedExtensionDefinition(
            name: 'Kind',
            onTypeName: 'Map',
            methods: {
              'kind': (visitor, target, positional, named, typeArgs) {
                final types = visitor.bindExtensionTypeParameters(
                  ['K', 'V'],
                  _onMap,
                  target,
                );
                seen.add({
                  for (final MapEntry(:key, :value) in types.entries)
                    key: value.name,
                });
                return '';
              },
            },
          ),
          _kindLibrary,
        );
      interpreter.execute(
        library: _cases,
        sources: {
          _cases: "import 'package:p/kind.dart';\n"
              'void main() {\n'
              "  final inferred = {'a': null};\n"
              '  Map<dynamic, dynamic> wide = inferred;\n'
              '  final Map<String, int> typed = {};\n'
              '  inferred.kind(); wide.kind(); typed.kind();\n'
              '  Kind<int, bool>(inferred).kind();\n'
              '}\n',
        },
      );
      expect(seen, [
        {'K': 'dynamic', 'V': 'dynamic'},
        {'K': 'dynamic', 'V': 'dynamic'},
        {'K': 'String', 'V': 'int'},
        {'K': 'int', 'V': 'bool'},
      ]);
    });
  });
}
