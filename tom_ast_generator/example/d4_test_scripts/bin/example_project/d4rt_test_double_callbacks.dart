// GEN-140: a script closure returning an int literal, passed to a native
// `double Function(...)` parameter, reaches native code as a double.

import 'package:d4_example/example_project.dart';

void check(String name, String actual, String expected) {
  if (actual != expected) {
    throw StateError('$name: expected "$expected", got "$actual"');
  }
  print('$name: $actual');
}

void main() {
  final callbacks = DoubleCallbacks();
  check('expression', callbacks.apply(() => 12), '12.0 double');
  check(
    'block',
    callbacks.apply(() {
      return 7;
    }),
    '7.0 double',
  );
  check('double', callbacks.apply(() => 2.5), '2.5 double');
  check('nullable', callbacks.applyNullable((i) => i * 4), '8.0 double');
  check('nullableNull', callbacks.applyNullable((i) => null), 'null Null');
  check('named', callbacks.applyNamed(scale: (i) => i + 1), '4.0 double');
  check('static', DoubleCallbacks.applyStatic(() => 5), '5.0 double');
  print('ALL_TESTS_PASSED');
}
