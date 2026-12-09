// nsmset1 - an assignment through `dynamic` to a name nothing declares calls
// noSuchMethod, as native Dart does.
//
// `InterpretedInstance.set` stored any name it found no setter, bridged
// setter or field for in the instance's field map. ghissues92 sent a setter
// the class has only from its interface to noSuchMethod; a name no class,
// superclass, mixin or interface declares was still stored:
//
//   (Plain() as dynamic).other = 1;   // completed, and `other` then read 1
//                                     //   (Dart: NoSuchMethodError)
//
// Now such a write calls noSuchMethod with a setter Invocation (`other=`, the
// value as its one positional argument): a declared or inherited noSuchMethod
// (interpreted, from a mixin, or a bridged superclass's) answers, Object's
// throws NoSuchMethodError. Declared fields - own, inherited, from a mixin,
// late, field formals - and declared setters are assigned as before, and a
// `super.x` parameter is still kept on an instance that has no native
// super-object (Bug-96b, which stored it through the same fallback).
//
// The cases are `test/fixtures/nsmset1/cases.dart`; native Dart's answers
// come from importing it. The same in tom_d4rt_ast
// (test/runtime/nsmset1_dynamic_setter_miss_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/nsmset1/cases.dart' as native;
import 'fixtures/nsmset1/sentinel.dart';

const _cases = 'package:p/cases.dart';

D4rt _interpreter() => D4rt()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Nsm1Sentinel,
      name: 'Nsm1Sentinel',
      isAbstract: true,
      constructors: {
        '': (visitor, positional, named) => const Nsm1NativeSentinel(),
      },
      methods: {
        'noSuchMethod': (visitor, target, positional, named, typeArgs) =>
            (target as Nsm1Sentinel).noSuchMethod(
              positional.single as Invocation,
            ),
      },
    ),
    'package:p/sentinel.dart',
  )
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Nsm1Labelled,
      name: 'Nsm1Labelled',
      isAbstract: true,
      getters: {'label': (visitor, target) => (target as Nsm1Labelled).label},
    ),
    'package:p/sentinel.dart',
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/nsmset1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group(
    'nsmset1: a dynamic write to an undeclared name calls noSuchMethod',
    () {
      test(
        'NSM1-00: native control - Object\'s noSuchMethod throws, a declared '
        'one answers [2026-12-09]',
        () {
          expect(native.objectWrite(), 'NoSuchMethodError');
          expect(native.declaredWrite(), 'setter Symbol("other=") [5]');
          expect(native.cases, hasLength(14));
        },
      );

      var n = 0;
      for (final MapEntry(key: name, value: nativeCase)
          in native.cases.entries) {
        n++;
        test('NSM1-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-09]", () {
          expect(_run(name), nativeCase());
        });
      }
    },
  );
}
