// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderPhysicalModel, RenderPhysicalShape, RenderOffstage
// (rendering).
//
// RenderPhysicalModel and RenderPhysicalShape paint their child on an elevated
// material of a given shape and color; RenderOffstage lays its child out but
// takes no space and paints nothing while offstage. The script builds each
// around a fixed-size child, reads its properties, lays it out detached, and
// mounts each through a script RenderObjectWidget.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox box() => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(const Size(40, 20)),
);

class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderProxyBox Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

String laidOut(RenderBox render) {
  render.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  return '${render.size.width} x ${render.size.height}';
}

dynamic build(BuildContext context) {
  print('=== RenderPhysicalModel ===');
  final model = RenderPhysicalModel(
    shape: BoxShape.rectangle,
    borderRadius: BorderRadius.circular(6),
    elevation: 4,
    color: const Color(0xFFFFFFFF),
    child: box(),
  );
  print('model shape: ${model.shape}');
  print('model elevation: ${model.elevation}');
  print('model borderRadius: ${model.borderRadius}');
  print('model size: ${laidOut(model)}');

  print('=== RenderPhysicalShape ===');
  final shape = RenderPhysicalShape(
    clipper: const ShapeBorderClipper(shape: StadiumBorder()),
    elevation: 2,
    color: const Color(0xFF2196F3),
    child: box(),
  );
  print(
    'shape clipper is ShapeBorderClipper: '
    '${shape.clipper is ShapeBorderClipper}',
  );
  print('shape elevation: ${shape.elevation}');
  print('shape size: ${laidOut(shape)}');

  print('=== RenderOffstage ===');
  final offstage = RenderOffstage(offstage: true, child: box());
  print('offstage: ${offstage.offstage}');
  print('offstage size: ${laidOut(offstage)}');
  // A detached render object has no parent to relayout, so changing
  // `offstage` on it asserts; a second, onstage one is laid out instead.
  final onstage = RenderOffstage(offstage: false, child: box());
  print('onstage size: ${laidOut(onstage)}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () => RenderPhysicalModel(
          elevation: 4,
          color: const Color(0xFFFFFFFF),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text('physical model'),
      ),
      RenderProbe(
        make: () => RenderPhysicalShape(
          clipper: const ShapeBorderClipper(shape: StadiumBorder()),
          elevation: 2,
          color: const Color(0xFF2196F3),
        ),
        child: const Text('physical shape'),
      ),
      RenderProbe(
        make: () => RenderOffstage(offstage: true),
        child: const Text('hidden'),
      ),
    ],
  );
}
