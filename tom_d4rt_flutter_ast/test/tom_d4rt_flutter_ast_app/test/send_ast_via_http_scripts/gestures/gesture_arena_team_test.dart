// ignore_for_file: avoid_print
// D4rt test script: GestureArenaTeam (gestures).
//
// A GestureArenaTeam enters its recognizers into the arena as one member, so
// they never compete with each other; when the team wins, its captain takes
// the pointer. The script puts a tap and a drag recognizer in one team with
// the drag as captain and sweeps the arena.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

const _at = Offset(20, 20);

dynamic build(BuildContext context) {
  print('=== GestureArenaTeam ===');
  final log = <String>[];
  final team = GestureArenaTeam();
  final tap = TapGestureRecognizer()
    ..team = team
    ..onTapDown = (_) {
      log.add('tap down');
    }
    ..onTapCancel = () {
      log.add('tap cancel');
    };
  final drag = HorizontalDragGestureRecognizer()
    ..team = team
    ..onDown = (_) {
      log.add('drag down');
    }
    ..onEnd = (_) {
      log.add('drag end');
    };
  team.captain = drag;
  print('captain is the drag: ${identical(team.captain, drag)}');
  print('tap team is the team: ${identical(tap.team, team)}');
  tap.addPointer(const PointerDownEvent(pointer: 9101, position: _at));
  drag.addPointer(const PointerDownEvent(pointer: 9101, position: _at));
  GestureBinding.instance.gestureArena.close(9101);
  GestureBinding.instance.gestureArena.sweep(9101);
  GestureBinding.instance.pointerRouter.route(
    const PointerUpEvent(pointer: 9101, position: _at),
  );
  print('team sweep: ${log.join(', ')}');
  tap.dispose();
  drag.dispose();
  return Text('team sweep: ${log.join(', ')}');
}
