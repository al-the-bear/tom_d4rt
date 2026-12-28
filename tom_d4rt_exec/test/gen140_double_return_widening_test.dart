// gen140 - an int returned from a function declared `double` is a double.
//
// Dart reads an int literal in a `double` context as a double: `double f() =>
// 20;` returns `20.0`, and `f() is double` holds. The interpreter returned the
// int from expression bodies, getters, methods, static and extension members
// and async functions (GEN-140 in
// tom_d4rt_flutter_ast/doc/interpreter_issues.md): `visitReturnStatement`'s
// widening sat in the failure branch of a type check that accepts an int for
// `double`, and an expression body never passes through it. Now every result
// of a function declared `double` / `double?` (`Future<double>` when async)
// is widened where the callable returns it (`widenReturnValue`), a method's by
// its written return type. The cases are `test/fixtures/gen140/cases.dart`;
// native Dart's answers come from importing it. The same in tom_d4rt_ast
// (test/runtime/gen140_double_return_widening_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/gen140/cases.dart' as native;

const _cases = 'package:p/cases.dart';

Future<Object?> _run(String library, String file, String name) async {
  final result = D4rt().execute(
    library: library,
    sources: {library: File(file).readAsStringSync()},
    name: name,
  );
  return result is Future ? await result : result;
}

void main() {
  group('gen140: an int returned from a function declared double', () {
    test('G140-00: native control - the cases answer as Dart does '
        '[2026-12-28]', () {
      expect(native.topLevelExpression(), '20.0 true');
      expect(native.numKeepsInt(), '4 false');
      expect(native.cases, hasLength(26));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('G140-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-28]", () async {
        final expected = nativeCase();
        expect(
          await _run(_cases, 'test/fixtures/gen140/cases.dart', name),
          expected is Future ? await expected : expected,
        );
      });
    }

    // Dart refuses an int VALUE returned as `double` at compile time, so
    // there is no native answer (values.dart.txt says why).
    test(
      'G140-16: an int value is widened like a literal [2026-12-28]',
      () async {
        expect(
          await _run(
            'package:p/values.dart',
            'test/fixtures/gen140/values.dart.txt',
            'intValues',
          ),
          '7.0 true 3.0 true',
        );
      },
    );
  });
}
