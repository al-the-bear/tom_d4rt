// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: DragGestureRecognizer, BaseTapAndDragGestureRecognizer,
// MultiDragGestureRecognizer, MultiDragPointerState, Drag,
// PositionedGestureDetails (gestures).
//
// The drag recognizers are abstract bases: VerticalDragGestureRecognizer is a
// DragGestureRecognizer, TapAndPanGestureRecognizer a
// BaseTapAndDragGestureRecognizer, DelayedMultiDragGestureRecognizer a
// MultiDragGestureRecognizer. The script configures one of each and reads the
// settings back; drag details implement PositionedGestureDetails. A multi-drag
// recognizer creates a MultiDragPointerState per pointer and asks its onStart
// for a Drag only when a pointer actually moves, which no script pointer does
// here, so those two are named in the callback's types. It returns a
// GestureDetector that recognizes vertical drags.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

Drag? startDrag(Offset position) => null;

dynamic build(BuildContext context) {
  print('=== DragGestureRecognizer ===');
  final DragGestureRecognizer vertical = VerticalDragGestureRecognizer()
    ..dragStartBehavior = DragStartBehavior.down
    ..minFlingDistance = 30;
  print(
    'vertical is DragGestureRecognizer: '
    '${vertical is DragGestureRecognizer}',
  );
  print('dragStartBehavior: ${vertical.dragStartBehavior}');
  print('minFlingDistance: ${vertical.minFlingDistance}');
  vertical.dispose();

  print('=== BaseTapAndDragGestureRecognizer ===');
  final BaseTapAndDragGestureRecognizer tapAndPan = TapAndPanGestureRecognizer()
    ..maxConsecutiveTap = 2
    ..eagerVictoryOnDrag = false;
  print('maxConsecutiveTap: ${tapAndPan.maxConsecutiveTap}');
  print('eagerVictoryOnDrag: ${tapAndPan.eagerVictoryOnDrag}');
  tapAndPan.dispose();

  print('=== MultiDragGestureRecognizer ===');
  final MultiDragGestureRecognizer multi = DelayedMultiDragGestureRecognizer(
    delay: const Duration(milliseconds: 300),
  )..onStart = startDrag;
  print(
    'multi delay: '
    '${(multi as DelayedMultiDragGestureRecognizer).delay}',
  );
  print('onStart kept: ${multi.onStart != null}');
  multi.dispose();

  print('=== MultiDragPointerState ===');
  final states = <MultiDragPointerState>[];
  print('pointer states before any pointer: ${states.length}');
  print('=== Drag ===');
  print(
    'startDrag gives Drag? from Offset: '
    '${startDrag is Drag? Function(Offset)}',
  );

  print('=== PositionedGestureDetails ===');
  final PositionedGestureDetails details = DragStartDetails(
    globalPosition: const Offset(40, 50),
    localPosition: const Offset(4, 5),
  );
  print(
    'details global: ${details.globalPosition}, '
    'local: ${details.localPosition}',
  );

  return GestureDetector(
    onVerticalDragStart: (DragStartDetails details) {},
    child: const SizedBox(width: 80, height: 40, child: Text('drag')),
  );
}
