// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderSliverFixedExtentList, RenderSliverVariedExtentList,
// RenderSliverFillViewport (rendering).
//
// These list slivers need a child manager that only their sliver elements
// provide, so the script mounts SliverFixedExtentList, SliverVariedExtentList
// and SliverFillViewport and each item builder finds its render sliver from
// its context (a type argument does not reach native code, interpreter_unfixable
// E3, so the walk checks with `is`). Output printed there is not captured, so
// a wrong value throws, which the run reports.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// A builder delegate's context is the sliver element itself, so its own render
// object is checked before the ancestors.
T? sliverAbove<T>(BuildContext context, bool Function(RenderObject) test) {
  final own = context.findRenderObject();
  if (own != null && test(own)) return own as T;
  RenderObject? found;
  context.visitAncestorElements((element) {
    final render = element.renderObject;
    if (render != null && test(render)) {
      found = render;
      return false;
    }
    return true;
  });
  return found as T?;
}

double variedExtent(int index, SliverLayoutDimensions dimensions) =>
    20.0 + index * 10;

Widget fixedItem(BuildContext context, int index) {
  final sliver = sliverAbove<RenderSliverFixedExtentList>(
    context,
    (r) => r is RenderSliverFixedExtentList,
  );
  if (sliver == null) throw StateError('no RenderSliverFixedExtentList');
  if (sliver.itemExtent != 30) {
    throw StateError('fixed itemExtent: ${sliver.itemExtent}');
  }
  return Text('fixed $index');
}

Widget variedItem(BuildContext context, int index) {
  final sliver = sliverAbove<RenderSliverVariedExtentList>(
    context,
    (r) => r is RenderSliverVariedExtentList,
  );
  if (sliver == null) throw StateError('no RenderSliverVariedExtentList');
  final extent = sliver.itemExtentBuilder(
    2,
    const SliverLayoutDimensions(
      scrollOffset: 0,
      precedingScrollExtent: 0,
      viewportMainAxisExtent: 300,
      crossAxisExtent: 100,
    ),
  );
  if (extent != 40) throw StateError('varied extent of item 2: $extent');
  return Text('varied $index');
}

Widget viewportItem(BuildContext context, int index) {
  final sliver = sliverAbove<RenderSliverFillViewport>(
    context,
    (r) => r is RenderSliverFillViewport,
  );
  if (sliver == null) throw StateError('no RenderSliverFillViewport');
  if (sliver.viewportFraction != 0.5) {
    throw StateError('viewportFraction: ${sliver.viewportFraction}');
  }
  return Text('page $index');
}

dynamic build(BuildContext context) {
  print('=== RenderSliverFixedExtentList ===');
  print(
    'varied extent function for item 3: '
    '${variedExtent(3, const SliverLayoutDimensions(scrollOffset: 0, precedingScrollExtent: 0, viewportMainAxisExtent: 300, crossAxisExtent: 100))}',
  );
  print('=== RenderSliverVariedExtentList ===');
  print('=== RenderSliverFillViewport ===');
  print('checked in the item builders');

  return SizedBox(
    height: 300,
    child: CustomScrollView(
      slivers: [
        SliverFixedExtentList(
          itemExtent: 30,
          delegate: SliverChildBuilderDelegate(fixedItem, childCount: 3),
        ),
        SliverVariedExtentList(
          itemExtentBuilder: variedExtent,
          delegate: SliverChildBuilderDelegate(variedItem, childCount: 3),
        ),
        SliverFillViewport(
          viewportFraction: 0.5,
          delegate: SliverChildBuilderDelegate(viewportItem, childCount: 2),
        ),
      ],
    ),
  );
}
