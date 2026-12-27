// ignore_for_file: avoid_print
// D4rt test script: RenderStack, StackParentData, RenderPositionedBox
// (rendering, addtests1).
//
// Builds a RenderStack whose children carry StackParentData, positions one,
// and asks a RenderPositionedBox for its dry layout with a width factor.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Mounts the render object [make] returns, with an optional child widget.
class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderObject Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

// Mounts the container render object [make] returns over child widgets.
class MultiRenderProbe extends MultiChildRenderObjectWidget {
  const MultiRenderProbe({super.key, required this.make, super.children});

  final RenderObject Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

RenderBox _box(double w, double h) => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tightFor(width: w, height: h),
);

dynamic build(BuildContext context) {
  print('=== RenderStack ===');
  final small = _box(20, 20);
  final big = _box(60, 40);
  final stack = RenderStack(
    alignment: Alignment.center,
    textDirection: TextDirection.ltr,
    children: [small, big],
  );
  final data = small.parentData as StackParentData;
  print('positioned before: ${data.isPositioned}');
  data.left = 5;
  data.top = 7;
  print('positioned after: ${data.isPositioned}');
  print('stack children: ${stack.childCount}');
  final size = stack.getDryLayout(
    const BoxConstraints(maxWidth: 200, maxHeight: 200),
  );
  print('stack dry size: ${size.width} x ${size.height}');

  print('=== RenderPositionedBox ===');
  final positioned = RenderPositionedBox(
    alignment: Alignment.topLeft,
    widthFactor: 2,
    heightFactor: 3,
    child: _box(10, 10),
  );
  final p = positioned.getDryLayout(
    const BoxConstraints(maxWidth: 500, maxHeight: 500),
  );
  print('positioned dry size: ${p.width} x ${p.height}');
  print('widthFactor: ${positioned.widthFactor}');
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      MultiRenderProbe(
        make: () => RenderStack(
          alignment: Alignment.center,
          textDirection: TextDirection.ltr,
        ),
        children: const [
          Positioned(left: 5, top: 7, child: SizedBox(width: 20, height: 20)),
          SizedBox(width: 60, height: 40),
        ],
      ),
      RenderProbe(
        make: () => RenderPositionedBox(
          alignment: Alignment.topLeft,
          widthFactor: 2,
          heightFactor: 3,
        ),
        child: const SizedBox(width: 10, height: 10),
      ),
    ],
  );
}
