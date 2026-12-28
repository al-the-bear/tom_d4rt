// gen137 - an int argument to a native function value's `double` parameter is
// widened, as Dart reads an int literal in a double context. The AST twin of
// tom_d4rt's `test/gen137_native_function_double_args_test.dart`.
//
// `D4.applyNativeFunction` reads the parameter types from the function's
// reified type and widens the ints that meet a `double` / `double?`
// parameter; every `Function.apply` of the interpreter goes through it
// (GEN-137 in tom_d4rt_flutter_ast/doc/interpreter_issues.md).
//
// The cases are tom_d4rt's `test/fixtures/gen137/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's `write-bundle-fixtures`, and
// its `variables.dart.txt`, bundled parse-only. [_native] is what native Dart
// answers for each case (tom_d4rt's test asserts the same by importing the
// fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _holder = 'package:p/holder.dart';

double _lerp(double min, double max, double t) => min + (max - min) * t;

/// Native function values of several shapes, as tom_d4rt's fixture holds them.
class G137Holder {
  double Function(double, double, double) get interpolation => _lerp;

  static double Function(double, double, double) get staticInterpolation =>
      _lerp;

  double Function(double, {double factor}) get scale =>
      (x, {factor = 1.0}) => x * factor;

  String Function(int, double) get mixed => (n, x) => '$n ${x.runtimeType}';

  String Function(double?) get nullable => (x) => '${x.runtimeType}';

  String Function(num) get anyNum => (x) => '${x.runtimeType}';

  String Function([double]) get optional =>
      ([x = 0.5]) => '$x ${x.runtimeType}';
}

AstBundle _bundle(String name) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File('test/runtime/fixtures/$name.bundle.json').readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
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

const Map<String, String> _native = {
  'getterCalledAsMethod': '0.25',
  'localVariable': '1.0',
  'parenthesized': '0.5',
  'staticGetter': '2.0',
  'namedParameter': '6.0',
  'mixedParameters': '2 double',
  'nullableParameter': 'double',
  'numParameterKeepsInt': 'int',
  'optionalParameter': '2.0 double',
  'doubleArgumentsUnchanged': '0.25',
};

void main() {
  group('gen137: D4.parseDoubleParameters reads reified function types', () {
    test('G137A-U1: positional, optional and named double parameters '
        '[2026-12-28]', () {
      String f1(double a, int b, double? c) => '';
      String f3(int a, {required double x, Object? y, double z = 0}) => '';
      expect(
        D4.parseDoubleParameters(f1.runtimeType.toString())!.positional,
        {0, 2},
      );
      expect(
        D4.parseDoubleParameters(f3.runtimeType.toString())!.named,
        {#x, #z},
      );
      expect(D4.parseDoubleParameters('int'), isNull);
    });

    test('G137A-U2: applyNativeFunction widens only ints meeting a double '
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

  test('G137A-00: both bundles name every case function the expected '
      'answers list [2026-12-28]', () {
    expect(_native, hasLength(10));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/gen137_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('gen137/AST ($mode): an int argument meets a double parameter', () {
      final bundle = _bundle('gen137_$mode');
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('G137A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-28]", () {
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

  // Dart refuses int variables for a double parameter at compile time, so
  // there is no native answer (variables.dart.txt says why).
  test('G137A-11: int variables are widened like literals [2026-12-28]', () {
    final runner = _runner();
    try {
      expect(
        runner.executeBundle(
          _bundle('gen137_variables_parse_only'),
          name: 'intVariables',
        ),
        '2.0 4.0',
      );
    } finally {
      runner.dispose();
    }
  });
}
