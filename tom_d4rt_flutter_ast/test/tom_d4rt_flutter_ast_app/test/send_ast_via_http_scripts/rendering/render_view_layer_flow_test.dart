// ignore_for_file: avoid_print
// D4rt test script: RenderView, ViewConfiguration, Layer, RenderFlow
// (rendering, addtests1).
//
// RenderView is built for the current FlutterView, not attached: the root
// render view belongs to the binding. Layer is abstract; the script builds a
// concrete OffsetLayer and uses it as a Layer.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Mounts the container render object [make] returns over child widgets.
class MultiRenderProbe extends MultiChildRenderObjectWidget {
  const MultiRenderProbe({super.key, required this.make, super.children});

  final RenderObject Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

class _RowFlow extends FlowDelegate {
  @override
  void paintChildren(FlowPaintingContext context) {
    for (var i = 0; i < context.childCount; i++) {
      context.paintChild(
        i,
        transform: Matrix4.translationValues(i * 24.0, 0, 0),
      );
    }
  }

  @override
  bool shouldRepaint(covariant FlowDelegate oldDelegate) => false;
}

dynamic build(BuildContext context) {
  print('=== ViewConfiguration / RenderView ===');
  const configuration = ViewConfiguration(
    logicalConstraints: BoxConstraints(maxWidth: 400, maxHeight: 300),
    devicePixelRatio: 2,
  );
  print('dpr: ${configuration.devicePixelRatio}');
  print('logical max: ${configuration.logicalConstraints.maxWidth}');
  final renderView = RenderView(
    view: View.of(context),
    configuration: configuration,
  );
  print('render view config dpr: ${renderView.configuration.devicePixelRatio}');

  print('=== Layer ===');
  final Layer layer = OffsetLayer(offset: const Offset(3, 4));
  print('layer is offset layer: ${layer is OffsetLayer}');
  print('layer attached: ${layer.attached}');

  print('=== RenderFlow ===');
  final flow = RenderFlow(delegate: _RowFlow());
  print('flow children: ${flow.childCount}');
  print('flow clip: ${flow.clipBehavior}');
  // RenderView belongs to the binding and a Layer to compositing; neither
  // can be mounted by a widget, so the RenderFlow is what the tree consumes.
  return MultiRenderProbe(
    make: () => RenderFlow(delegate: _RowFlow()),
    children: const [
      SizedBox(width: 20, height: 20),
      SizedBox(width: 20, height: 20),
    ],
  );
}
