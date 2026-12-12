// ghissues93 - GitHub #18 follow-up: a bridged extension adapter sees where
// each of its type arguments came from, in tom_d4rt_ast.
//
// The twin of tom_d4rt's `test/ghissues93_extension_binding_source_test.dart`
// (the request and the API are described there). The cases are tom_d4rt's
// `test/fixtures/ghissues93/cases.dart`, bundled parse-only and resolved by
// tom_ast_generator's `tool/write_ghissues93_fixtures.dart`; their
// `kind.dart` is the bridged library registered below, whose `Kind` adapter
// and `boxKind` function answer `bindExtensionTypeParametersWithSource`.
// Without static facts (parse-only) the answers are tom_d4rt's; with them
// (resolved) every implicit access reads `staticFact`, with the types native
// Dart infers.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _kindLibrary = 'package:p/kind.dart';

SSimpleIdentifier _id(String n) =>
    SSimpleIdentifier(offset: 0, length: n.length, name: n);

/// `<name><<arguments>>`, the `on` type an adapter hands over.
SNamedType _type(String name, [List<String> arguments = const []]) =>
    SNamedType(
      offset: 0,
      length: 0,
      name: _id(name),
      typeArguments: arguments.isEmpty
          ? null
          : STypeArgumentList(
              offset: 0,
              length: 0,
              arguments: [for (final a in arguments) _type(a)],
            ),
    );

final _onMap = _type('Map', ['K', 'V']);
final _onBox = _type('Box', ['T']);

String _answer(ExtensionTypeBinding binding) =>
    '$binding; exact=${binding.isExact}';

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/ghissues93_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner({BridgedExtensionMethodAdapter? kind}) => D4rtRunner()
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Kind',
      onTypeName: 'Map',
      methods: {
        'kind':
            kind ??
            (visitor, target, positional, named, typeArgs) => _answer(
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
  ..registerTopLevelFunction(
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
  ..registerTopLevelFunction(
    'nativeWide',
    (visitor, positional, named, typeArgs) => <dynamic, dynamic>{'a': 1},
    _kindLibrary,
  )
  ..registerTopLevelFunction(
    'nativeTyped',
    (visitor, positional, named, typeArgs) => <String, int>{'a': 1},
    _kindLibrary,
  );

const _fallback = 'K=dynamic (fallback), V=dynamic (fallback); exact=false';
const _wide = 'K=dynamic (writtenType), V=dynamic (writtenType); exact=true';
const _writtenStringInt =
    'K=String (writtenType), V=int (writtenType); exact=true';
const _reifiedStringInt =
    'K=String (runtimeTypeArguments), V=int (runtimeTypeArguments); '
    'exact=true';
const _override = 'K=String (explicit), V=Null (explicit); exact=true';
const _factStringNull = 'K=String (staticFact), V=Null (staticFact); exact=true';
const _factDynamic = 'K=dynamic (staticFact), V=dynamic (staticFact); exact=true';
const _factStringInt = 'K=String (staticFact), V=int (staticFact); exact=true';

/// tom_d4rt's `expectedWithoutFacts`: the parse-only bundle's answers.
const Map<String, Object?> _withoutFacts = {
  'probe': [_fallback, _wide],
  'inferred': _fallback,
  'explicitWide': _wide,
  'typedLiteral': _reifiedStringInt,
  'typedLocal': _writtenStringInt,
  'typedParameter': _writtenStringInt,
  'override': _override,
  'callResult': _fallback,
  'nativeWideMap': _fallback,
  'nativeTypedMap': _reifiedStringInt,
  'boxUnwritten': 'T=dynamic (fallback); exact=false',
  'boxWritten': 'T=int (runtimeTypeArguments); exact=true',
  'boxWrittenDynamic': 'T=dynamic (runtimeTypeArguments); exact=true',
  'sourceExtension': ['dynamic, dynamic', 'dynamic, dynamic', 'String, int'],
};

/// The resolved bundle's answers: the static fact of each implicit access,
/// with native Dart's types; an override's written types stay `explicit`.
/// `Box()` is constructed with the `dynamic` Dart inferred, an exact one.
const Map<String, Object?> _withFacts = {
  'probe': [_factStringNull, _factDynamic],
  'inferred': _factStringNull,
  'explicitWide': _factDynamic,
  'typedLiteral': _factStringInt,
  'typedLocal': _factStringInt,
  'typedParameter': _factStringInt,
  'override': _override,
  'callResult': _factStringInt,
  'nativeWideMap': _factDynamic,
  'nativeTypedMap': _factStringInt,
  'boxUnwritten': 'T=dynamic (runtimeTypeArguments); exact=true',
  'boxWritten': 'T=int (runtimeTypeArguments); exact=true',
  'boxWrittenDynamic': 'T=dynamic (runtimeTypeArguments); exact=true',
  'sourceExtension': ['String, Null', 'dynamic, dynamic', 'String, int'],
};

void main() {
  test('GH93A-00: both bundles name every case the expected answers list '
      '[2026-12-07]', () {
    expect(_withFacts.keys, _withoutFacts.keys);
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/ghissues93_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _withoutFacts.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final (mode, expected) in [
    ('parse_only', _withoutFacts),
    ('resolved', _withFacts),
  ]) {
    group('ghissues93/AST ($mode): an extension binding says where it came '
        'from', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: answer) in expected.entries) {
        n++;
        test('GH93A-${n.toString().padLeft(2, '0')}: $name [2026-12-07]', () {
          final runner = _runner();
          try {
            expect(runner.executeBundle(bundle, name: name), answer);
          } finally {
            runner.dispose();
          }
        });
      }
    });
  }

  test('GH93A-15: bindExtensionTypeParameters returns the types of '
      'bindExtensionTypeParametersWithSource [2026-12-07]', () {
    final seen = <Object?>[];
    final runner = _runner(
      kind: (visitor, target, positional, named, typeArgs) {
        final types = visitor.bindExtensionTypeParameters(
          ['K', 'V'],
          _onMap,
          target,
        );
        seen.add({
          for (final MapEntry(:key, :value) in types.entries) key: value.name,
        });
        return '';
      },
    );
    try {
      final bundle = _bundle('parse_only');
      for (final name in ['inferred', 'explicitWide', 'typedLocal', 'override']) {
        runner.executeBundle(bundle, name: name);
      }
    } finally {
      runner.dispose();
    }
    expect(seen, [
      {'K': 'dynamic', 'V': 'dynamic'},
      {'K': 'dynamic', 'V': 'dynamic'},
      {'K': 'String', 'V': 'int'},
      {'K': 'String', 'V': 'Null'},
    ]);
  });
}
