// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SystemMouseCursor (services).
//
// SystemMouseCursor is a cursor the platform draws, named by its kind; the
// SystemMouseCursors constants are instances of it. The script reads the kind
// and description of a few, compares them, and gives one to a MouseRegion.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SystemMouseCursor ===');
  final cursors = <SystemMouseCursor>[
    SystemMouseCursors.click,
    SystemMouseCursors.text,
    SystemMouseCursors.forbidden,
  ];
  for (final cursor in cursors) {
    print('kind: ${cursor.kind}');
  }
  print('debugDescription: ${SystemMouseCursors.grab.debugDescription}');
  print(
    'click == click: ${SystemMouseCursors.click == SystemMouseCursors.click}',
  );
  print(
    'click == text: ${SystemMouseCursors.click == SystemMouseCursors.text}',
  );
  print('is MouseCursor: ${SystemMouseCursors.move is MouseCursor}');
  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: Text('cursor: ${cursors.first.kind}'),
  );
}
