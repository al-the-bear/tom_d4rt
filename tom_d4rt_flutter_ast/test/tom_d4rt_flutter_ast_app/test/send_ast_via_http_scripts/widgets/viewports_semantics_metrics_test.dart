// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: Viewport, ShrinkWrappingViewport, SliverSemantics,
// FixedExtentMetrics (widgets).
//
// Viewport and ShrinkWrappingViewport are the widgets a scroll view builds
// around its slivers; SliverSemantics annotates a sliver for accessibility;
// FixedExtentMetrics are the scroll metrics of a list wheel, which add the
// selected item index. The script reads each one's configuration and what the
// metrics compute, and mounts both viewports with a fixed offset, one sliver
// wrapped in SliverSemantics.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SliverSemantics ===');
  final labelled = SliverSemantics(
    label: 'first rows',
    container: true,
    sliver: const SliverToBoxAdapter(child: SizedBox(height: 40)),
  );
  print('label: ${labelled.properties.label}');
  print('container: ${labelled.container}');

  print('=== Viewport ===');
  final viewport = Viewport(
    offset: ViewportOffset.zero(),
    anchor: 0.25,
    slivers: [
      labelled,
      const SliverToBoxAdapter(child: SizedBox(height: 40)),
    ],
  );
  print('viewport axisDirection: ${viewport.axisDirection}');
  print('viewport anchor: ${viewport.anchor}');
  print('viewport slivers: ${viewport.children.length}');

  print('=== ShrinkWrappingViewport ===');
  final shrink = ShrinkWrappingViewport(
    offset: ViewportOffset.zero(),
    axisDirection: AxisDirection.right,
    slivers: const [SliverToBoxAdapter(child: SizedBox(width: 30))],
  );
  print('shrink axisDirection: ${shrink.axisDirection}');

  print('=== FixedExtentMetrics ===');
  final metrics = FixedExtentMetrics(
    minScrollExtent: 0,
    maxScrollExtent: 400,
    pixels: 120,
    viewportDimension: 200,
    axisDirection: AxisDirection.down,
    itemIndex: 3,
    devicePixelRatio: 2,
  );
  print('itemIndex: ${metrics.itemIndex}');
  print('extentBefore: ${metrics.extentBefore}');
  print('copied itemIndex: ${metrics.copyWith(itemIndex: 5).itemIndex}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SizedBox(height: 100, child: viewport),
      SizedBox(height: 30, child: shrink),
    ],
  );
}
