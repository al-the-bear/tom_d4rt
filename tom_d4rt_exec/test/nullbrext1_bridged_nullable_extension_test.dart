// nullbrext1 - a bridged extension on a nullable on-type applies to null.
//
// Found 2026-12-12 by objext1: since tom_d4rt 1.292.0 an INTERPRETED
// extension on `Object?`, `String?` or `dynamic` applies to null, a BRIDGED
// one did not. `BridgedExtensionDefinition` named its on-type without the
// `?` and called every adapter with `target!`, whose `Object target` could
// not take null. Now the definition carries `onTypeNullable` (registered as
// the extension's `isOnNullableType`), its adapters take `Object? target`
// (`BridgedExtensionGetterAdapter`, `BridgedExtensionSetterAdapter`,
// `BridgedExtensionMethodAdapter`), and the extension applies to null; one on
// `Object` still does not.
//
// The cases are `test/fixtures/nullbrext1/cases.dart`; native Dart's answers
// come from importing it. The same in tom_d4rt_ast
// (test/runtime/nullbrext1_bridged_nullable_extension_test.dart).
//
// Name resolution: a member on a null receiver now resolves to a bridged
// extension on a nullable on-type.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/nullbrext1/cases.dart' as native;
import 'fixtures/nullbrext1/nullable_tags.dart';

const _cases = 'package:p/cases.dart';
const _tags = 'package:p/nullable_tags.dart';

/// The bridged extensions as the generator writes them: the on-type by name,
/// `onTypeNullable` for `T?`, every adapter casting its target.
D4rt _interpreter() => D4rt()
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

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/nullbrext1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('nullbrext1: a bridged extension on a nullable on-type', () {
    test('NBX-00: native control - the nullable ones apply to null '
        '[2026-12-12]', () {
      expect(native.objectNullableOnNull(), 'null null-get');
      expect(native.objectNotOnNull(), 'threw');
      expect(native.cases, hasLength(6));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('NBX-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-12]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
