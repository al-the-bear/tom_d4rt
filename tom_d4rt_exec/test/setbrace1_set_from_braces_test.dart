// setbrace1 - `{}` for a declared Set is a set at top level, in a static field,
// as a parameter default, and in a late variable.
//
// Measured 2026-12-12 on tom_d4rt 1.292.0 (found by qr4 while probing
// ghissues77 upstream): native Dart answers a set in every row.
//
//   Set<int> s = {};  main() { s.add(1); }      // Bridged class 'Map' has no
//                                               //   instance method named 'add'
//   final Set<int> s = {};                      // s is Set<int>: false
//   class C { static Set<int> s = {}; }         // false, _Map<Object?, Object?>
//   Object f([Set<int> s = const {}]) => s is Set<int>;   // false
//
// The interpreter has no context type, so `{}` always evaluates to an empty
// Map, and the written type decides at the binding (SCE103). The binding
// check of locals and parameters did that, and ghissues77 gave instance fields
// the same rule; top-level variables, static fields and late variables are
// held by a LateVariable that only knew the `double` widening, and a
// parameter's default value skipped the rule. Now each of them turns an empty
// Map bound to a declared `Set` into a set, on initialization and on
// assignment; an explicit `const {}` becomes an unmodifiable set. A default
// also widens an int bound to `double`, as a field initializer does.
//
// The cases are `test/fixtures/setbrace1/cases.dart`; native Dart's answers
// come from importing it. The same in tom_d4rt_ast
// (test/runtime/setbrace1_set_from_braces_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/setbrace1/cases.dart' as native;

const _cases = 'package:p/cases.dart';

Object? _run(String name) => D4rt().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/setbrace1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('setbrace1: `{}` for a declared Set is a set', () {
    test('SETB-00: native control - every row is a set [2026-12-12]', () {
      expect(native.topLevelVariable(), 'true false 1');
      expect(native.constDefaultCase(), 'unmodifiable');
      expect(native.cases, hasLength(22));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('SETB-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-12]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
