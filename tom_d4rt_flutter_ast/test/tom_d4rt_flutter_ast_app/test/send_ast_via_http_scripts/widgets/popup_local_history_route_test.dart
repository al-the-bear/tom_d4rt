// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: PopupRoute, LocalHistoryRoute (widgets).
//
// PopupRoute is a modal route that is not opaque and dims what lies beneath
// with a barrier; LocalHistoryRoute is the mixin that lets a route hold local
// history entries a back press removes first. RawDialogRoute is both. The
// script builds one without pushing it and reads what the two types report.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== PopupRoute ===');
  final PopupRoute<void> popup = RawDialogRoute<void>(
    pageBuilder: (context, animation, secondaryAnimation) =>
        const Text('dialog'),
    barrierDismissible: true,
    barrierLabel: 'Dismiss',
    barrierColor: const Color(0x80000000),
    transitionDuration: const Duration(milliseconds: 150),
  );
  print('opaque: ${popup.opaque}');
  print('barrierDismissible: ${popup.barrierDismissible}');
  print('barrierLabel: ${popup.barrierLabel}');
  print('barrierColor: ${popup.barrierColor}');
  print('transitionDuration: ${popup.transitionDuration.inMilliseconds} ms');
  print('is ModalRoute: ${popup is ModalRoute<void>}');

  print('=== LocalHistoryRoute ===');
  final LocalHistoryRoute<void> history = popup as LocalHistoryRoute<void>;
  print('is LocalHistoryRoute: ${popup is LocalHistoryRoute<void>}');
  print('willHandlePopInternally: ${history.willHandlePopInternally}');
  print('is active: ${history.isActive}');

  return Text('popup barrier: ${popup.barrierLabel}');
}
