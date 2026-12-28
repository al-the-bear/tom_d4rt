// gen137 - native function values a script reads from a bridged object and
// calls: their parameters are `double`, `double?`, `num` or `int`, positional,
// optional or named (GEN-137).

double _lerp(double min, double max, double t) => min + (max - min) * t;

class G137Holder {
  /// The `GestureForceInterpolation` shape:
  /// `ForcePressGestureRecognizer.interpolation`.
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
