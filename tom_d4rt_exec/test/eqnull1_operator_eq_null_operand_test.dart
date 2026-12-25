// eqnull1 - `==` / `!=` with a null operand never call a script's
// `operator ==`.
//
// Measured 2026-12-25 on tom_d4rt 1.297.0: on a class overriding
// `bool operator ==(Object other)`, `note == null` with a non-null `note`
// called the override with `null`, and its parameter check threw
//
//   Error executing class operator '==': type 'Null' is not a subtype of
//   type 'Object' of 'other'
//
// (seven note_app tests of tom_d4rt_flutter_test failed on it). Dart decides a
// comparison with a null operand without the override: `e1 == e2` is
// `identical(e1, e2)` then, `!=` its negation.
//
// The cases are `test/fixtures/eqnull1/cases.dart`; native Dart's answers
// come from importing it. The same in tom_d4rt_exec and tom_d4rt_ast
// (test/runtime/eqnull1_operator_eq_null_operand_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/eqnull1/cases.dart' as native;

const _cases = 'package:p/cases.dart';

Object? _run(String name) => D4rt().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/eqnull1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('eqnull1: a null operand of == / != never reaches operator ==', () {
    test('EQN1-00: native control - no case with a null operand calls the '
        'override, two notes do [2026-12-25]', () {
      expect(native.instanceEqualsNull(), 'false calls=0');
      expect(native.overrideStillUsed(), 'true true calls=2');
      expect(native.cases, hasLength(8));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('EQN1-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-25]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
