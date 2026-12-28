// gen140 - an int returned from a function declared `double` is a double, as
// Dart reads an int in a double context: `double f() => 20;` returns `20.0`.
// Block and expression bodies, top-level functions, getters, methods, static
// members, extension members, `double?` and an async `Future<double>`. A
// function declared `num` keeps the int. An int VALUE (not a literal) is no
// Dart program here; it is in `values.dart.txt`.
//
// Every case function answers a string (`<value> <is double>`). tom_d4rt's
// `test/gen140_double_return_widening_test.dart` imports this file for native
// Dart's answers and runs it from source; tom_ast_generator's
// `write-bundle-fixtures` bundles it for tom_d4rt_ast's
// `test/runtime/gen140_double_return_widening_test.dart`.

String _show(Object? v) => '$v ${v is double}';

double _expression() => 20;

double _block() {
  return 5;
}

double get _getter => 3;

double? _nullable() => 2;

double? _nullableNull() => null;

num _num() => 4;

class G140Box {
  double get side => 4;
  double area() {
    return 9;
  }

  static double unit() => 1;
}

extension G140Ext on String {
  double get unit => 1;
  double scaled() {
    return 3;
  }
}

Future<double> _later() async => 6;

Future<double> _laterBlock() async {
  return 8;
}

String topLevelExpression() => _show(_expression());

String topLevelBlock() => _show(_block());

String topLevelGetter() => _show(_getter);

String nullableReturn() => _show(_nullable());

String nullableNull() => _show(_nullableNull());

String instanceGetter() => _show(G140Box().side);

String instanceMethod() => _show(G140Box().area());

String staticMethod() => _show(G140Box.unit());

String numKeepsInt() => _show(_num());

String localFunction() {
  double inner() => 11;
  return _show(inner());
}

String extensionGetter() => _show('x'.unit);

String extensionMethod() => _show('x'.scaled());

String interpolated() => 'extents: ${_expression()} to $_getter';

Future<String> asyncExpression() async => _show(await _later());

Future<String> asyncBlock() async => _show(await _laterBlock());

const Map<String, Object Function()> cases = {
  'topLevelExpression': topLevelExpression,
  'topLevelBlock': topLevelBlock,
  'topLevelGetter': topLevelGetter,
  'nullableReturn': nullableReturn,
  'nullableNull': nullableNull,
  'instanceGetter': instanceGetter,
  'instanceMethod': instanceMethod,
  'staticMethod': staticMethod,
  'numKeepsInt': numKeepsInt,
  'localFunction': localFunction,
  'extensionGetter': extensionGetter,
  'extensionMethod': extensionMethod,
  'interpolated': interpolated,
  'asyncExpression': asyncExpression,
  'asyncBlock': asyncBlock,
};
