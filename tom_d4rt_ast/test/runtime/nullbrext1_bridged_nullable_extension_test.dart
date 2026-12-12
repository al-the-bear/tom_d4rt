// nullbrext1 - a bridged extension on a nullable on-type (`on Object?`,
// `on String?`) applies to null, as native Dart does; one on `Object` does
// not. `BridgedExtensionDefinition` carries `onTypeNullable` (registered as
// the extension's `isOnNullableType`) and its adapters take `Object? target`.
// The AST twin of tom_d4rt's
// `test/nullbrext1_bridged_nullable_extension_test.dart`.
//
// The cases are tom_d4rt's `test/fixtures/nullbrext1/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's
// `tool/write_nullbrext1_fixtures.dart`. [_native] is what native Dart
// answers for each case (tom_d4rt's test asserts the same by importing the
// fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _tags = 'package:p/nullable_tags.dart';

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

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/nullbrext1_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Nb1ObjectOrNull',
      onTypeName: 'Object',
      onTypeNullable: true,
      getters: {'tagGetter': (visitor, target) => target.tagGetter},
      methods: {
        'tag': (visitor, target, positional, named, typeArgs) => target.tag(),
      },
    ),
    _tags,
  )
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Nb1StringOrNull',
      onTypeName: 'String',
      onTypeNullable: true,
      getters: {
        'lengthOrZero': (visitor, target) => (target as String?).lengthOrZero,
      },
      methods: {
        'orEmpty': (visitor, target, positional, named, typeArgs) =>
            (target as String?).orEmpty(),
      },
    ),
    _tags,
  )
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Nb1Object',
      onTypeName: 'Object',
      methods: {
        'strict': (visitor, target, positional, named, typeArgs) =>
            (target as Object).strict(),
      },
    ),
    _tags,
  );

const Map<String, String> _native = {
  'objectNullableOnNull': 'null null-get',
  'objectNullableOnValue': 'value value-get',
  'stringNullableOnNull': '[] 0',
  'stringNullableOnValue': '[abc] 3',
  'objectNotOnNull': 'threw',
  'objectOnValue': 'strict',
};

void main() {
  test('NBXA-00: both bundles name every case function the expected answers '
      'list [2026-12-12]', () {
    expect(_native, hasLength(6));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/nullbrext1_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('nullbrext1/AST ($mode): a bridged extension on a nullable '
        'on-type', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('NBXA-${n.toString().padLeft(2, '0')}: $name answers native '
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
