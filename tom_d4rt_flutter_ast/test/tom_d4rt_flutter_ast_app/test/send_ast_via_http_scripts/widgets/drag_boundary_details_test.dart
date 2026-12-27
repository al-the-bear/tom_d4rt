// ignore_for_file: avoid_print
// D4rt test script: DragBoundary, DragTargetDetails, DraggableDetails
// (widgets).
//
// A Draggable reports where and how fast it was dropped in DraggableDetails;
// a DragTarget receives the dropped data with its position in
// DragTargetDetails. DragBoundary gives its descendants a delegate that keeps
// a dragged rectangle inside the boundary's box. The script builds both
// details objects and reads them back. The boundary's box is known only after
// layout, so BoundaryProbe asks the delegate in its second build and throws a
// StateError on a wrong answer (prints there are not captured).
import 'package:flutter/widgets.dart';

class BoundaryProbe extends StatefulWidget {
  const BoundaryProbe({super.key});

  @override
  State<BoundaryProbe> createState() => BoundaryProbeState();
}

class BoundaryProbeState extends State<BoundaryProbe> {
  var laidOut = false;

  @override
  void initState() {
    super.initState();
    // The DragBoundary is laid out only after the first frame; the second
    // build asks its delegate.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => laidOut = true);
    });
  }

  void checkBoundary() {
    final delegate = DragBoundary.forRectOf(context, useGlobalPosition: false);
    final inside = delegate.isWithinBoundary(
      const Rect.fromLTWH(10, 10, 20, 20),
    );
    if (!inside) throw StateError('a rect inside the boundary is outside');
    const sticking = Rect.fromLTWH(190, 10, 20, 20);
    if (delegate.isWithinBoundary(sticking)) {
      throw StateError('a rect past the right edge is inside');
    }
    final moved = delegate.nearestPositionWithinBoundary(sticking);
    if (moved != const Rect.fromLTWH(180, 10, 20, 20)) {
      throw StateError('nearest position: $moved');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (laidOut) checkBoundary();
    return Text(laidOut ? 'Boundary checked' : 'Laying out');
  }
}

dynamic build(BuildContext context) {
  print('=== DraggableDetails ===');
  final dropped = DraggableDetails(
    wasAccepted: true,
    velocity: const Velocity(pixelsPerSecond: Offset(120, -40)),
    offset: const Offset(30, 60),
  );
  print('wasAccepted: ${dropped.wasAccepted}, offset: ${dropped.offset}');
  print('speed: ${dropped.velocity.pixelsPerSecond.distance.round()}');

  print('=== DragTargetDetails ===');
  final received = DragTargetDetails<String>(
    data: 'card-7',
    offset: const Offset(12, 34),
  );
  print('data: ${received.data}, offset: ${received.offset}');

  print('=== DragBoundary ===');
  // Align lets the boundary keep its own 200 x 150 size under any parent.
  return const Align(
    alignment: Alignment.topLeft,
    child: DragBoundary(
      child: SizedBox(width: 200, height: 150, child: BoundaryProbe()),
    ),
  );
}
