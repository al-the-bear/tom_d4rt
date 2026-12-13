// constdecl1 - a collection literal in a const context is const, written
// `const` or not.
//
// Measured 2026-12-12 on tom_d4rt 1.292.0 (found by setbrace1): native Dart
// answers 'unmodifiable' in every row, the interpreter let the literal grow.
//
//   const List<int> l = [];  main() { l.add(1); }      // grew
//   class C { static const List<int> l = []; }          // grew
//   void f() { const List<int> l = []; l.add(1); }      // grew
//   final b = const Box([]);  b.items.add(1);           // grew
//
// The interpreter made a literal unmodifiable only when it carried the
// `const` keyword. The analyzer decides the const context from the syntax
// (`inConstantContext`: a const declaration, a const literal, a const
// constructor call, a const record, an enum constant's arguments, ...), so a
// list, set or map literal is now const when it is written `const` or sits in
// such a context. tom_d4rt_ast reads the same answer from the mirror AST's
// `inConstantContext` (test/runtime/constdecl1_const_context_literals_test.dart).
//
// The cases are `test/fixtures/constdecl1/cases.dart`; native Dart's answers
// come from importing it.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/constdecl1/cases.dart' as native;

const _cases = 'package:p/cases.dart';

Object? _run(String name) => D4rt().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/constdecl1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('constdecl1: a literal in a const context is const', () {
    test('CDECL-00: native control - const contexts are unmodifiable, the '
        'controls grow [2026-12-13]', () {
      expect(native.topLevelConstList(), 'unmodifiable');
      expect(native.finalListGrows(), 'grew');
      expect(native.cases, hasLength(17));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('CDECL-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-13]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
