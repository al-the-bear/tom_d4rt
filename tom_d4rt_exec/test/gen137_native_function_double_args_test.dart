// gen137 - an int argument to a native function value's `double` parameter is
// widened, as Dart reads an int literal in a double context.
//
// A script calling `ForcePressGestureRecognizer.interpolation(0, 1, 0.25)` (a
// `double Function(double, double, double)`) passed the evaluated ints
// straight to `Function.apply`, and the native closure refused them: `type
// 'int' is not a subtype of type 'double' of 'min'` (GEN-137 in
// tom_d4rt_flutter_ast/doc/interpreter_issues.md). `D4.applyNativeFunction`
// reads the parameter types from the function's reified type and widens the
// ints that meet a `double` / `double?` parameter; every `Function.apply` of
// the interpreter goes through it. The cases are
// `test/fixtures/gen137/cases.dart`; native Dart's answers come from importing
// it. The same in tom_d4rt_ast
// (test/runtime/gen137_native_function_double_args_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/gen137/cases.dart' as native;
import 'fixtures/gen137/holder.dart';

const _cases = 'package:p/cases.dart';
const _holder = 'package:p/holder.dart';

D4rt _interpreter() => D4rt()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: G137Holder,
      name: 'G137Holder',
      constructors: {'': (visitor, positional, named) => G137Holder()},
      getters: {
        'interpolation': (visitor, target) =>
            (target as G137Holder).interpolation,
        'scale': (visitor, target) => (target as G137Holder).scale,
        'mixed': (visitor, target) => (target as G137Holder).mixed,
        'nullable': (visitor, target) => (target as G137Holder).nullable,
        'anyNum': (visitor, target) => (target as G137Holder).anyNum,
        'optional': (visitor, target) => (target as G137Holder).optional,
      },
      staticGetters: {
        'staticInterpolation': (visitor) => G137Holder.staticInterpolation,
      },
    ),
    _holder,
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {_cases: File('test/fixtures/gen137/cases.dart').readAsStringSync()},
  name: name,
);

void main() {
  group('gen137: D4.parseDoubleParameters reads reified function types', () {
    test('G137-U1: positional, optional and named double parameters '
        '[2026-12-28]', () {
      String f1(double a, int b, double? c) => '';
      String f2(int a, [double b = 0]) => '';
      String f3(int a, {required double x, Object? y, double z = 0}) => '';
      final p1 = D4.parseDoubleParameters(f1.runtimeType.toString())!;
      expect(p1.positional, {0, 2});
      final p2 = D4.parseDoubleParameters(f2.runtimeType.toString())!;
      expect(p2.positional, {1});
      final p3 = D4.parseDoubleParameters(f3.runtimeType.toString())!;
      expect(p3.positional, isEmpty);
      expect(p3.named, {#x, #z});
    });

    test('G137-U2: nested function types, generics and type variables do '
        'not count [2026-12-28]', () {
      String f(
        double Function(double, int) g,
        Map<String, double> m,
        double d,
      ) => '';
      T g<T>(T a, double b) => a;
      expect(
        D4.parseDoubleParameters(f.runtimeType.toString())!.positional,
        {2},
      );
      expect(
        D4.parseDoubleParameters(g.runtimeType.toString())!.positional,
        {1},
      );
    });

    test('G137-U3: text that is no function type widens nothing '
        '[2026-12-28]', () {
      expect(D4.parseDoubleParameters('int'), isNull);
      expect(D4.parseDoubleParameters('Closure'), isNull);
      expect(D4.parseDoubleParameters('(double'), isNull);
    });

    test('G137-U4: applyNativeFunction widens only ints meeting a double '
        '[2026-12-28]', () {
      String f(int n, double x, num y, {double? z}) =>
          '${n.runtimeType} ${x.runtimeType} ${y.runtimeType} '
          '${z.runtimeType}';
      expect(
        D4.applyNativeFunction(f, [1, 2, 3], {#z: 4}),
        'int double int double',
      );
    });
  });

  group('gen137: an int argument meets a double parameter', () {
    test('G137-00: native control - the cases answer as Dart does '
        '[2026-12-28]', () {
      expect(native.getterCalledAsMethod(), '0.25');
      expect(native.numParameterKeepsInt(), 'int');
      expect(native.cases, hasLength(10));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('G137-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-28]", () {
        expect(_run(name), nativeCase());
      });
    }

    // Dart refuses int variables for a double parameter at compile time, so
    // there is no native answer (variables.dart.txt says why).
    test('G137-11: int variables are widened like literals [2026-12-28]', () {
      expect(
        _interpreter().execute(
          library: 'package:p/variables.dart',
          sources: {
            'package:p/variables.dart': File(
              'test/fixtures/gen137/variables.dart.txt',
            ).readAsStringSync(),
          },
          name: 'intVariables',
        ),
        '2.0 4.0',
      );
    });
  });
}
