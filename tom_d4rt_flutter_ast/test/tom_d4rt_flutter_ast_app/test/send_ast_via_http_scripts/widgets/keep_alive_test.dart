// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: KeepAlive, AutomaticKeepAlive (widgets).
//
// KeepAlive marks a lazy list child to be kept when it scrolls out of view;
// AutomaticKeepAlive lets the child decide through KeepAliveNotification.
// The script builds both, reads their fields, and puts them directly into a
// ListView's sliver (no automatic keep-alives, repaint boundaries or
// semantic indexes in between).
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== KeepAlive ===');
  const kept = KeepAlive(keepAlive: true, child: Text('kept row'));
  const dropped = KeepAlive(keepAlive: false, child: Text('dropped row'));
  print('kept.keepAlive: ${kept.keepAlive}');
  print('dropped.keepAlive: ${dropped.keepAlive}');
  print('is ParentDataWidget: ${kept is ParentDataWidget}');
  print('typical ancestors: ${kept.debugTypicalAncestorWidgetDescription}');

  print('=== AutomaticKeepAlive ===');
  const automatic = AutomaticKeepAlive(child: Text('automatic row'));
  print('automatic child is Text: ${automatic.child is Text}');
  print('is StatefulWidget: ${automatic is StatefulWidget}');

  return SizedBox(
    height: 200,
    child: ListView(
      addAutomaticKeepAlives: false,
      addRepaintBoundaries: false,
      addSemanticIndexes: false,
      children: const [kept, dropped, automatic],
    ),
  );
}
