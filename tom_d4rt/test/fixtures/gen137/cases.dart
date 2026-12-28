// gen137 - an int literal passed to a native function value's `double`
// parameter is a double, as Dart reads it: `interpolation(0, 1, 0.25)` against
// a `double Function(double, double, double)` means `0.0` and `1.0`. The
// interpreter widens it from the function's parameter types
// (`D4.applyNativeFunction`); a `num` parameter keeps the int.
//
// Every case function answers a string. tom_d4rt's
// `test/gen137_native_function_double_args_test.dart` imports this file for
// native Dart's answers and runs it from source; tom_ast_generator's
// `write-bundle-fixtures` bundles it for tom_d4rt_ast's
// `test/runtime/gen137_native_function_double_args_test.dart`.

import 'holder.dart';

/// The reported shape: a getter's function value called as a method.
String getterCalledAsMethod() => '${G137Holder().interpolation(0, 1, 0.25)}';

String localVariable() {
  final f = G137Holder().interpolation;
  return '${f(0, 2, 0.5)}';
}

String parenthesized() => '${(G137Holder().interpolation)(0, 1, 0.5)}';

String staticGetter() => '${G137Holder.staticInterpolation(1, 3, 0.5)}';

String namedParameter() => '${G137Holder().scale(2, factor: 3)}';

String mixedParameters() => G137Holder().mixed(2, 3);

String nullableParameter() => G137Holder().nullable(1);

String numParameterKeepsInt() => G137Holder().anyNum(1);

String optionalParameter() => G137Holder().optional(2);

String doubleArgumentsUnchanged() =>
    '${G137Holder().interpolation(0.0, 1.0, 0.25)}';

const Map<String, String Function()> cases = {
  'getterCalledAsMethod': getterCalledAsMethod,
  'localVariable': localVariable,
  'parenthesized': parenthesized,
  'staticGetter': staticGetter,
  'namedParameter': namedParameter,
  'mixedParameters': mixedParameters,
  'nullableParameter': nullableParameter,
  'numParameterKeepsInt': numParameterKeepsInt,
  'optionalParameter': optionalParameter,
  'doubleArgumentsUnchanged': doubleArgumentsUnchanged,
};
