// ignore_for_file: avoid_print
// D4rt test script: ReorderableList, Feedback (widgets).
//
// ReorderableList is the bare scrolling list whose items the user drags into
// a new order; Feedback gives platform haptic or acoustic feedback and wraps
// tap and long-press callbacks so they play it first. The script builds a
// three-item list and reads its settings, wraps callbacks with Feedback, and
// returns the list, in an Overlay, behind a wrapped tap handler.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ReorderableList ===');
  final items = <String>['Alpha', 'Beta', 'Gamma'];
  final list = ReorderableList(
    itemCount: items.length,
    itemExtent: 40,
    itemBuilder: (BuildContext context, int index) =>
        ReorderableDragStartListener(
          key: ValueKey<String>(items[index]),
          index: index,
          child: Text(items[index]),
        ),
    onReorderItem: (int oldIndex, int newIndex) {},
  );
  print('itemCount: ${list.itemCount}, itemExtent: ${list.itemExtent}');
  print('scrollDirection: ${list.scrollDirection}, reverse: ${list.reverse}');
  print('has onReorderItem: ${list.onReorderItem != null}');

  print('=== Feedback ===');
  final tap = Feedback.wrapForTap(() {}, context);
  // GEN-144: `tap is GestureTapCallback` reads false for a native closure;
  // widgets/native_function_value_type_test.dart records it.
  print('wrapForTap gives a callback: ${tap != null}');
  print(
    'wrapForTap(null) is null: ${Feedback.wrapForTap(null, context) == null}',
  );
  final longPress = Feedback.wrapForLongPress(() {}, context);
  print('wrapForLongPress gives a callback: ${longPress != null}');

  // A reorderable list lifts the dragged item into an Overlay; the script
  // brings its own. Its WidgetsLocalizations come from the host app.
  return SizedBox(
    width: 240,
    height: 160,
    child: Overlay(
      initialEntries: [
        OverlayEntry(
          builder: (BuildContext context) =>
              GestureDetector(onTap: tap, child: list),
        ),
      ],
    ),
  );
}
