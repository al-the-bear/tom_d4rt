// gen140 - an int returned from a function declared `double` is a double, as
// Dart reads an int in a double context: `double f() => 20;` returns `20.0`.
// Block and expression bodies, top-level functions, getters, methods, static
// members, extension members, `double?` and an async `Future<double>`. A
// function declared `num` keeps the int. A closure that declares no return
// type takes it from where it is bound: a local, top-level variable, field or
// parameter declared `double Function(...)`. An int VALUE (not a literal) is
// no Dart program here; it is in `values.dart.txt`.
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

// Closures typed by their context: the variable, field or parameter they are
// bound to declares the function type; the closure itself declares nothing.
// ignore: prefer_function_declarations_over_variables
final double Function() _topLevelClosure = () => 16;

class G140Holder {
  G140Holder(this.make);

  final double Function() make;

  // ignore: prefer_function_declarations_over_variables
  final double Function() fixed = () => 19;

  // ignore: prefer_function_declarations_over_variables
  static final double Function() shared = () => 22;
}

String _callParameter(double Function() f) => _show(f());

String _callCallback(double Function(int) f) => _show(f(2));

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

String closureLocal() {
  // ignore: prefer_function_declarations_over_variables
  final double Function() f = () => 12;
  return _show(f());
}

String closureNullable() {
  // ignore: prefer_function_declarations_over_variables
  final double? Function() f = () => 18;
  return _show(f());
}

String closureTopLevel() => _show(_topLevelClosure());

String closureFieldFormal() => _show(G140Holder(() => 13).make());

String closureFieldInitializer() => _show(G140Holder(() => 0).fixed());

String closureStaticField() => _show(G140Holder.shared());

String closureParameter() => _callParameter(() => 14);

String closureCallback() => _callCallback((n) => 15);

String closureBlockBody() => _callParameter(() {
  return 20;
});

Future<String> closureAsync() async {
  // ignore: prefer_function_declarations_over_variables
  final Future<double> Function() f = () async => 17;
  return _show(await f());
}

String closureUntypedKeepsInt() {
  // ignore: prefer_function_declarations_over_variables
  final f = () => 21;
  return _show(f());
}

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
  'closureLocal': closureLocal,
  'closureNullable': closureNullable,
  'closureTopLevel': closureTopLevel,
  'closureFieldFormal': closureFieldFormal,
  'closureFieldInitializer': closureFieldInitializer,
  'closureStaticField': closureStaticField,
  'closureParameter': closureParameter,
  'closureCallback': closureCallback,
  'closureBlockBody': closureBlockBody,
  'closureAsync': closureAsync,
  'closureUntypedKeepsInt': closureUntypedKeepsInt,
  'interpolated': interpolated,
  'asyncExpression': asyncExpression,
  'asyncBlock': asyncBlock,
};
