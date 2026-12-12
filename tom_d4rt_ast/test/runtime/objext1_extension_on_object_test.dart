// objext1 - an extension on Object applies to every non-null value, one on
// `Object?` or `dynamic` to every value, and the most specific applying
// extension wins, as in Dart. `class Box {} extension X on Object { String
// x() => 'x'; }` answered `Box().x()` with "Undefined property or method
// 'x'": a script class's supertypes never name the bridged core Object.
// Extension methods on null threw for every nullable on-type, record getters
// never reached an extension, and the first applying extension won. The AST
// twin of tom_d4rt's `test/objext1_extension_on_object_test.dart`.
//
// The cases are tom_d4rt's `test/fixtures/objext1/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's
// `tool/write_objext1_fixtures.dart`. [_native] is what native Dart answers
// for each case (tom_d4rt's test asserts the same by importing the fixture).
// The bridged extensions are registered as the generator writes them, the
// on-type by name: `Object` for the one on `Object?` too.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _tagging = 'package:p/tagging.dart';

extension Ob1Tagging on Object {
  String bridgedTag() => 'bridged';
}

extension Ob1NullableTagging on Object? {
  String bridgedOrNull() => this == null ? 'bridged-null' : 'bridged-value';
}

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/objext1_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Ob1Tagging',
      onTypeName: 'Object',
      methods: {
        'bridgedTag': (visitor, target, positional, named, typeArgs) =>
            (target as Object).bridgedTag(),
      },
    ),
    _tagging,
  )
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Ob1NullableTagging',
      onTypeName: 'Object',
      methods: {
        'bridgedOrNull': (visitor, target, positional, named, typeArgs) =>
            target.bridgedOrNull(),
      },
    ),
    _tagging,
  );

const Map<String, String> _native = {
  'onScriptInstance': 'obj obj-get obj-get',
  'onEnumValue': 'obj obj-get',
  'onRecord': 'obj obj-get',
  'onNative': 'obj obj obj-get',
  'specificWins': 'box box int',
  'unnamedSpecificWins': 'sub-u obj-u obj-u',
  'nullableOnValues': 'y yg y yg',
  'nullableOnNull': 'y-null yg-null',
  'dynamicOnEverything': 'z z z z',
  'objectNotOnNull': 'threw',
  'bridgedOnObject': 'bridged bridged bridged bridged bridged',
  'bridgedNullableOnValues':
      'bridged-value bridged-value bridged-value bridged-value',
  'scriptSpecificOverBridged': 'box-tag box-tag bridged',
};

void main() {
  test('OBXA-00: both bundles name every case function the expected answers '
      'list [2026-12-12]', () {
    expect(_native, hasLength(13));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/objext1_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('objext1/AST ($mode): an extension on Object applies to every '
        'value', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('OBXA-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-12]", () {
          final runner = _runner();
          try {
            expect(runner.executeBundle(bundle, name: name), expected);
          } finally {
            runner.dispose();
          }
        });
      }
    });
  }
}
