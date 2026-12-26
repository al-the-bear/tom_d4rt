// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderViewportBase, RenderShrinkWrappingViewport,
// RenderSliverWithKeepAliveMixin, RenderTreeSliver (rendering).
//
// RenderViewportBase is the abstract base of RenderViewport and
// RenderShrinkWrappingViewport. The script lays both out detached with a fixed
// offset: the shrink-wrapping one sizes itself to its slivers, the plain one
// fills its constraints and writes each sliver's paint offset. The keep-alive
// mixin (on the list slivers) and RenderTreeSliver (behind TreeSliver) need
// their sliver elements, so a SliverList item builder and a TreeSliver node
// builder check their render sliver; a wrong value throws, which the run
// reports.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderSliver boxSliver(double height) => RenderSliverToBoxAdapter(
  child: RenderConstrainedBox(
    additionalConstraints: BoxConstraints.tightFor(height: height),
  ),
);

Widget keepAliveItem(BuildContext context, int index) {
  final render = context.findRenderObject();
  if (render is! RenderSliverWithKeepAliveMixin) {
    throw StateError('list sliver is not RenderSliverWithKeepAliveMixin');
  }
  return Text('item $index');
}

Widget treeRow(
  BuildContext context,
  TreeSliverNode<Object?> node,
  AnimationStyle toggleAnimationStyle,
) {
  final render = context.findRenderObject();
  if (render is! RenderTreeSliver) {
    throw StateError('no RenderTreeSliver: ${render.runtimeType}');
  }
  if (render.indentation != 12) {
    throw StateError('tree indentation: ${render.indentation}');
  }
  return Text('${node.content}');
}

dynamic build(BuildContext context) {
  print('=== RenderShrinkWrappingViewport ===');
  final shrink = RenderShrinkWrappingViewport(
    crossAxisDirection: AxisDirection.right,
    offset: ViewportOffset.zero(),
    children: [boxSliver(30), boxSliver(45)],
  );
  shrink.layout(const BoxConstraints(maxWidth: 100), parentUsesSize: true);
  print('shrink-wrapped size: ${shrink.size}');
  print('shrink is RenderViewportBase: ${shrink is RenderViewportBase}');

  print('=== RenderViewportBase ===');
  final viewport = RenderViewport(
    crossAxisDirection: AxisDirection.right,
    offset: ViewportOffset.zero(),
    children: [boxSliver(30), boxSliver(45)],
  );
  viewport.layout(BoxConstraints.tight(const Size(100, 200)));
  final RenderViewportBase base = viewport;
  print('viewport size: ${base.size}');
  print('axis: ${base.axis}');
  final second = viewport.lastChild!.parentData! as SliverPhysicalParentData;
  print('second sliver paintOffset: ${second.paintOffset}');

  print('=== RenderSliverWithKeepAliveMixin ===');
  print('=== RenderTreeSliver ===');
  print('checked in the item and node builders');

  return SizedBox(
    height: 300,
    child: CustomScrollView(
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(keepAliveItem, childCount: 2),
        ),
        TreeSliver<String>(
          indentation: TreeSliverIndentationType.custom(12),
          treeNodeBuilder: treeRow,
          // Passed explicitly: built with a type argument, TreeSliver goes
          // through a relaxer that calls an omitted defaulted builder as null
          // (GEN-141, widgets/tree_sliver_default_builders_test.dart).
          treeRowExtentBuilder: TreeSliver.defaultTreeRowExtentBuilder,
          semanticIndexCallback: (Widget widget, int index) => index,
          tree: [
            TreeSliverNode<String>(
              'root',
              expanded: true,
              children: [TreeSliverNode<String>('leaf')],
            ),
          ],
        ),
      ],
    ),
  );
}
