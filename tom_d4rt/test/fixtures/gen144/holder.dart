// gen144 - native function values a script reads from a bridged object: a
// tear-off of an SDK function and closures (GEN-144).

/// A bridged function typedef of no parameters, the `GestureTapCallback`
/// shape.
typedef G144Tap = void Function();

/// A bridged function typedef of two parameters.
typedef G144Pair = int Function(Comparable, Comparable);

class G144Holder {
  /// The `Feedback.wrapForTap` shape: a closure a bridged API returns.
  void Function() get tap => () {};

  /// A tear-off of an SDK static method.
  int Function(Comparable, Comparable) get compare => Comparable.compare;

  /// A tear-off of an SDK top-level function.
  bool Function(Object?, Object?) get same => identical;

  /// A closure with a named parameter.
  String Function(int, {required String label}) get labelled =>
      (n, {required label}) => '$label $n';
}
