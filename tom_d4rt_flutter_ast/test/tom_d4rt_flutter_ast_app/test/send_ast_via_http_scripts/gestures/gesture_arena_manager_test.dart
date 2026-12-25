// ignore_for_file: avoid_print
// D4rt test script: GestureArenaManager, GestureArenaEntry, GestureArenaMember
// (gestures).
//
// The gesture arena decides which recognizer wins a pointer. The script lets a
// tap and a horizontal drag recognizer compete for one pointer in the
// binding's arena: a sweep gives the win to the first member, and a rejected
// GestureArenaEntry hands it to the other. A script class cannot be the member
// (GestureArenaMember has no proxy, generator issue C.1), so the members are
// native recognizers, named through GestureArenaMember.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

const _at = Offset(10, 10);

dynamic build(BuildContext context) {
  print('=== GestureArenaManager ===');
  final GestureArenaManager arena = GestureBinding.instance.gestureArena;
  final router = GestureBinding.instance.pointerRouter;
  final log = <String>[];

  // A sweep: the first member wins, the other is rejected.
  final tap = TapGestureRecognizer()
    ..onTapDown = (_) {
      log.add('tap down');
    }
    ..onTap = () {
      log.add('tap');
    }
    ..onTapCancel = () {
      log.add('tap cancel');
    };
  final drag = HorizontalDragGestureRecognizer()
    ..onDown = (_) {
      log.add('drag down');
    }
    ..onEnd = (_) {
      log.add('drag end');
    };
  final members = <GestureArenaMember>[tap, drag];
  print(
    'members: ${members.length}, all GestureArenaMember: '
    '${members.every((m) => m is GestureArenaMember)}',
  );
  tap.addPointer(const PointerDownEvent(pointer: 9001, position: _at));
  drag.addPointer(const PointerDownEvent(pointer: 9001, position: _at));
  arena.close(9001);
  arena.sweep(9001);
  router.route(const PointerUpEvent(pointer: 9001, position: _at));
  print('sweep: ${log.join(', ')}');

  print('=== GestureArenaEntry ===');
  log.clear();
  final tap2 = TapGestureRecognizer()
    ..onTapDown = (_) {
      log.add('tap down');
    }
    ..onTapCancel = () {
      log.add('tap cancel');
    };
  final drag2 = HorizontalDragGestureRecognizer()
    ..onDown = (_) {
      log.add('drag down');
    }
    ..onStart = (_) {
      log.add('drag start');
    }
    ..onEnd = (_) {
      log.add('drag end');
    };
  tap2.addPointer(const PointerDownEvent(pointer: 9002, position: _at));
  drag2.addPointer(const PointerDownEvent(pointer: 9002, position: _at));
  final GestureArenaEntry entry = arena.add(9002, tap2);
  entry.resolve(GestureDisposition.rejected);
  arena.close(9002);
  router.route(const PointerUpEvent(pointer: 9002, position: _at));
  print('entry rejected: ${log.join(', ')}');

  for (final r in [tap, drag, tap2, drag2]) {
    r.dispose();
  }
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text('arena members: ${members.length}'),
      Text('last log: ${log.join(', ')}'),
    ],
  );
}
