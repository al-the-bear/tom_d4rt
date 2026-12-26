// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderRotatedBox, RenderIndexedStack (rendering).
//
// RenderRotatedBox turns its child by quarter turns before layout, so a
// rotated child's width and height swap; RenderIndexedStack sizes like a stack
// but paints and hit-tests only the child at its index. The script lays both
// out detached, reads sizes and hit results, and mounts them through script
// RenderObjectWidgets.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox fixed(double width, double height) => RenderPointerListener(
  behavior: HitTestBehavior.opaque,
  child: RenderConstrainedBox(
    additionalConstraints: BoxConstraints.tight(Size(width, height)),
  ),
);

class RotatedProbe extends SingleChildRenderObjectWidget {
  const RotatedProbe({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderRotatedBox(quarterTurns: 1);
}

dynamic build(BuildContext context) {
  print('=== RenderRotatedBox ===');
  final rotated = RenderRotatedBox(quarterTurns: 1, child: fixed(40, 20));
  rotated.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  print('quarterTurns: ${rotated.quarterTurns}');
  print('rotated size: ${rotated.size}');
  final three = RenderRotatedBox(quarterTurns: 2, child: fixed(40, 20));
  three.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  print('half turn size: ${three.size}');

  print('=== RenderIndexedStack ===');
  final stack = RenderIndexedStack(
    index: 0,
    textDirection: TextDirection.ltr,
    children: [fixed(40, 20), fixed(60, 30)],
  );
  stack.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  print('index: ${stack.index}');
  print('stack size: ${stack.size}');
  print(
    'hit at (50, 25) with index 0: '
    '${stack.hitTest(BoxHitTestResult(), position: const Offset(50, 25))}',
  );
  final second = RenderIndexedStack(
    index: 1,
    textDirection: TextDirection.ltr,
    children: [fixed(40, 20), fixed(60, 30)],
  );
  second.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  print(
    'hit at (50, 25) with index 1: '
    '${second.hitTest(BoxHitTestResult(), position: const Offset(50, 25))}',
  );

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const RotatedProbe(child: Text('rotated')),
      IndexedStack(index: 1, children: const [Text('first'), Text('second')]),
    ],
  );
}
