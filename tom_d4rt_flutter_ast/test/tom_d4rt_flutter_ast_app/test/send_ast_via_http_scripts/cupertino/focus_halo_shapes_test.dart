// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoFocusHalo (cupertino).
//
// CupertinoFocusHalo draws the iOS focus ring around its child while any
// focus node below it has focus: a rectangle with withRect, a rounded
// rectangle with withRRect. The script builds both, reads them back, and
// returns them around focusable children, the second focused, so the halo
// paints.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoFocusHalo ===');
  const square = CupertinoFocusHalo.withRect(
    child: Focus(child: SizedBox(width: 60, height: 30)),
  );
  final rounded = CupertinoFocusHalo.withRRect(
    borderRadius: BorderRadius.circular(8),
    child: const Focus(autofocus: true, child: SizedBox(width: 60, height: 30)),
  );
  print('withRect is a StatefulWidget: ${square is StatefulWidget}');
  print('withRect child is Focus: ${square.child is Focus}');
  print('withRRect child is Focus: ${rounded.child is Focus}');
  print('distinct halos: ${!identical(square, rounded)}');

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [square, const SizedBox(width: 12), rounded],
  );
}
