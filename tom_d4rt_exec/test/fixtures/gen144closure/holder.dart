// gen144closure - native function values that take a function: a script
// calls them with a script closure for the function-typed parameter.

class G144cBox {
  G144cBox(this.value);
  final int value;
}

class G144cHolder {
  /// An `int` callback.
  int Function(int Function(int)) get applyTwice =>
      (f) => f(f(1));

  /// A `String` callback.
  String Function(String Function(String)) get shout =>
      (f) => f('hi');

  /// A `double` callback; the script's closure returns an int literal.
  double Function(double Function(int)) get half =>
      (f) => f(4);

  /// A class callback, the `TweenConstructor` shape.
  int Function(G144cBox Function(dynamic)) get boxed =>
      (f) => f(5).value;

  /// A callback the native side takes untyped.
  String Function(Object? Function(int)) get loose =>
      (f) => '${f(2)}';

  /// A named function-typed parameter.
  int Function({required int Function(int) step}) get stepped =>
      ({required step}) => step(10);
}
