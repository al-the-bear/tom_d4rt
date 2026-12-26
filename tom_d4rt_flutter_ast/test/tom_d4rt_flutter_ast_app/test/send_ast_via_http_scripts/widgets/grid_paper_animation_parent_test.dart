// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: GridPaper (widgets), AnimationWithParentMixin
// (animation).
//
// GridPaper draws a grid of major lines with divisions and subdivisions, a
// layout aid; a CurvedAnimation is an AnimationWithParentMixin, forwarding
// listeners and status to the animation it wraps. The script reads the grid's
// configuration and the curved animation's parent and value, and returns the
// grid.
import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== GridPaper ===');
  const grid = GridPaper(
    color: Color(0x7F2196F3),
    interval: 50,
    divisions: 2,
    subdivisions: 4,
    child: SizedBox(width: 120, height: 60),
  );
  print(
    'interval: ${grid.interval}, divisions: ${grid.divisions}, '
    'subdivisions: ${grid.subdivisions}',
  );

  print('=== AnimationWithParentMixin ===');
  const parent = AlwaysStoppedAnimation<double>(0.5);
  final curved = CurvedAnimation(parent: parent, curve: Curves.linear);
  print(
    'curved is AnimationWithParentMixin: '
    '${curved is AnimationWithParentMixin<double>}',
  );
  final AnimationWithParentMixin<double> withParent = curved;
  print('parent kept: ${identical(withParent.parent, parent)}');
  print('status from parent: ${curved.status}, value: ${curved.value}');
  curved.dispose();

  return grid;
}
