// objext1 - an extension on Object applies to an interpreted instance.
//
// Measured 2026-12-07 on tom_d4rt 1.289.0 (ghissues93's first draft bridged an
// extension on Object):
//
//   class Box<T> {}  extension X on Object { String x() => 'x'; }
//   String main() => Box().x();
//   // threw: Undefined property or method 'x' on instance of 'Box'
//
// `3.x()` answered 'x'; `on Object?` and a bridged extension registered with
// `onTypeName: 'Object'` failed the same way. A script class's supertypes
// never name the bridged core Object, so the on-type check refused it. Now an
// extension on Object applies to every non-null value, one on `Object?` or
// `dynamic` to every value. Measured with it: extension methods and getters
// on null threw `Cannot invoke method 'y' on null` for every nullable on-type,
// and the FIRST extension that applied won (`extension on Object` before
// `extension on int` made `3.x()` the Object one). A method call on null now
// reaches the nullable extensions, and the most specific applying extension
// wins, as in Dart; two that neither is more specific than keep the first.
//
// The cases are `test/fixtures/objext1/cases.dart`; native Dart's answers come
// from importing it. The same in tom_d4rt_ast
// (test/runtime/objext1_extension_on_object_test.dart).
//
// Name resolution: an extension on Object / Object? / dynamic now resolves on
// script values and null, and the most specific extension wins.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/objext1/cases.dart' as native;
import 'fixtures/objext1/tagging.dart';

const _cases = 'package:p/cases.dart';
const _tagging = 'package:p/tagging.dart';

/// The bridged extensions as the generator writes them: the on-type by name,
/// `Object` for the one on `Object?` too.
D4rt _interpreter() => D4rt()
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

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/objext1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('objext1: an extension on Object applies to every value', () {
    test('OBX-00: native control - the reported shape and specificity '
        '[2026-12-12]', () {
      expect(native.onScriptInstance(), 'obj obj-get obj-get');
      expect(native.specificWins(), 'box box int');
      expect(native.cases, hasLength(13));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('OBX-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-12]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
