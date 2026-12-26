// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderConstrainedOverflowBox, RenderSizedOverflowBox,
// RenderFractionallySizedOverflowBox, RenderConstraintsTransformBox
// (rendering).
//
// Render objects that give their child different constraints than they
// received and align the result, letting the child overflow. The script lays
// each out detached under a fixed constraint, reads its size and where it put
// its child, and mounts each through a script RenderObjectWidget.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox filler() =>
    RenderConstrainedBox(additionalConstraints: const BoxConstraints.expand());

RenderBox fixed(double width, double height) => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(Size(width, height)),
);

class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderObject Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

String report(RenderBox render, RenderBox child, BoxConstraints constraints) {
  render.layout(constraints, parentUsesSize: true);
  final offset = (child.parentData! as BoxParentData).offset;
  return 'size ${render.size}, child ${child.size} at $offset';
}

BoxConstraints widen(BoxConstraints constraints) =>
    constraints.loosen().copyWith(maxWidth: 300);

dynamic build(BuildContext context) {
  print('=== RenderConstrainedOverflowBox ===');
  final c1 = filler();
  final constrained = RenderConstrainedOverflowBox(
    minWidth: 0,
    maxWidth: 300,
    minHeight: 0,
    maxHeight: 50,
    alignment: Alignment.center,
    textDirection: TextDirection.ltr,
    child: c1,
  );
  print(report(constrained, c1, BoxConstraints.tight(const Size(100, 100))));
  print('maxWidth: ${constrained.maxWidth}');

  print('=== RenderSizedOverflowBox ===');
  final c2 = fixed(80, 30);
  final sized = RenderSizedOverflowBox(
    requestedSize: const Size(50, 50),
    alignment: Alignment.center,
    textDirection: TextDirection.ltr,
    child: c2,
  );
  print(report(sized, c2, BoxConstraints.loose(const Size(200, 200))));
  print('requestedSize: ${sized.requestedSize}');

  print('=== RenderFractionallySizedOverflowBox ===');
  final c3 = filler();
  final fractional = RenderFractionallySizedOverflowBox(
    widthFactor: 0.5,
    heightFactor: 0.25,
    alignment: Alignment.center,
    textDirection: TextDirection.ltr,
    child: c3,
  );
  print(report(fractional, c3, BoxConstraints.tight(const Size(200, 100))));
  print('factors: ${fractional.widthFactor} ${fractional.heightFactor}');

  print('=== RenderConstraintsTransformBox ===');
  final c4 = fixed(250, 20);
  final transform = RenderConstraintsTransformBox(
    constraintsTransform: widen,
    alignment: Alignment.topLeft,
    textDirection: TextDirection.ltr,
    clipBehavior: Clip.hardEdge,
    child: c4,
  );
  print(report(transform, c4, BoxConstraints.loose(const Size(100, 100))));
  print('clipBehavior: ${transform.clipBehavior}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () => RenderSizedOverflowBox(
          requestedSize: const Size(50, 30),
          textDirection: TextDirection.ltr,
        ),
        child: const Text('sized overflow'),
      ),
      RenderProbe(
        make: () => RenderFractionallySizedOverflowBox(
          widthFactor: 0.5,
          textDirection: TextDirection.ltr,
        ),
        child: const Text('fractional'),
      ),
    ],
  );
}
