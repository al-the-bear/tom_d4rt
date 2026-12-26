// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoDialogRoute, CupertinoModalPopupRoute,
// CupertinoRouteTransitionMixin (cupertino).
//
// The iOS-style routes: CupertinoDialogRoute shows an alert-style dialog,
// CupertinoModalPopupRoute slides a sheet up from the bottom, and
// CupertinoRouteTransitionMixin gives CupertinoPageRoute its swipe-back page
// transition. The script builds each without pushing it and reads what the
// routes report.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoDialogRoute ===');
  final dialog = CupertinoDialogRoute<void>(
    context: context,
    builder: (context) => const Text('dialog'),
    barrierDismissible: true,
    barrierLabel: 'Close dialog',
  );
  print('dialog opaque: ${dialog.opaque}');
  print('dialog barrierDismissible: ${dialog.barrierDismissible}');
  print('dialog barrierLabel: ${dialog.barrierLabel}');
  print('dialog is PopupRoute: ${dialog is PopupRoute<void>}');

  print('=== CupertinoModalPopupRoute ===');
  final popup = CupertinoModalPopupRoute<void>(
    builder: (context) => const Text('sheet'),
    barrierLabel: 'Close sheet',
    semanticsDismissible: true,
  );
  print('popup barrierLabel: ${popup.barrierLabel}');
  print('popup barrierDismissible: ${popup.barrierDismissible}');
  print(
    'popup transitionDuration: '
    '${popup.transitionDuration.inMilliseconds} ms',
  );

  print('=== CupertinoRouteTransitionMixin ===');
  final CupertinoRouteTransitionMixin<void> page = CupertinoPageRoute<void>(
    builder: (context) => const Text('page'),
    title: 'Settings',
  );
  print('page title: ${page.title}');
  print(
    'page is CupertinoRouteTransitionMixin: '
    '${page is CupertinoRouteTransitionMixin<void>}',
  );
  print(
    'page transitionDuration: '
    '${page.transitionDuration.inMilliseconds} ms',
  );
  print('page opaque: ${page.opaque}');

  return Text(
    'routes: ${dialog.barrierLabel}, ${popup.barrierLabel}, '
    '${page.title}',
  );
}
