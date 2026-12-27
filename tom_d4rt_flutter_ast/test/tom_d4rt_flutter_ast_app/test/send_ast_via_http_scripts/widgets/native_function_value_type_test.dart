// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: a native function value tested against a function type
// (widgets).
//
// Feedback.wrapForTap returns a native closure, and `Comparable.compare` is a
// native tear-off. In Dart both match their function types: the closure is a
// GestureTapCallback and the tear-off an `int Function(Comparable,
// Comparable)`. Cluster GEN-144: the interpreter answers false for a native
// function value against any function type, inline or typedef, while
// `is Function` holds and a script function matches the same types.
import 'package:flutter/widgets.dart';

int compareScript(Comparable a, Comparable b) => 0;

dynamic build(BuildContext context) {
  print('=== native function values ===');
  final tap = Feedback.wrapForTap(() {}, context);
  print('wrapForTap is Function: ${tap is Function}');
  print('wrapForTap is GestureTapCallback: ${tap is GestureTapCallback}');
  const compare = Comparable.compare;
  print(
    'compare is int Function(Comparable, Comparable): '
    '${compare is int Function(Comparable, Comparable)}',
  );
  print(
    'script compare is int Function(Comparable, Comparable): '
    '${compareScript is int Function(Comparable, Comparable)}',
  );

  return GestureDetector(
    onTap: tap,
    child: const SizedBox(width: 60, height: 20, child: Text('types')),
  );
}
