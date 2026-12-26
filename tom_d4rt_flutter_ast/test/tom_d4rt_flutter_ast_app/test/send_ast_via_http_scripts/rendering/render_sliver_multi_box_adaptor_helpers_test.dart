// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderSliverMultiBoxAdaptor, RenderSliverHelpers
// (rendering).
//
// RenderSliverMultiBoxAdaptor is the abstract base of the list slivers, and
// RenderSliverHelpers the mixin slivers use to hit-test and paint their box
// children. The script mounts a SliverList and a SliverGrid; an item builder's
// context is the sliver element, so its render object is the adaptor. The
// builder checks the base and the mixin and reads the child count the child
// manager reports. Output printed there is not captured, so a wrong value
// throws, which the run reports.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

Widget checkedItem(BuildContext context, int index, String label) {
  final render = context.findRenderObject();
  if (render is! RenderSliverMultiBoxAdaptor) {
    throw StateError('$label: no RenderSliverMultiBoxAdaptor');
  }
  if (render is! RenderSliverHelpers) {
    throw StateError('$label: adaptor is not RenderSliverHelpers');
  }
  final RenderSliverMultiBoxAdaptor adaptor = render;
  if (adaptor.childManager.childCount != 4) {
    throw StateError('$label: childCount ${adaptor.childManager.childCount}');
  }
  return SizedBox(height: 30, child: Text('$label $index'));
}

dynamic build(BuildContext context) {
  print('=== RenderSliverMultiBoxAdaptor ===');
  print('=== RenderSliverHelpers ===');
  final plain = RenderSliverToBoxAdapter();
  print('box adapter is RenderSliverHelpers: ${plain is RenderSliverHelpers}');
  print(
    'box adapter is multi box adaptor: '
    '${plain is RenderSliverMultiBoxAdaptor}',
  );
  print('checked in the item builders');

  return SizedBox(
    height: 300,
    child: CustomScrollView(
      slivers: [
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) => checkedItem(context, index, 'list'),
            childCount: 4,
          ),
        ),
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          delegate: SliverChildBuilderDelegate(
            (context, index) => checkedItem(context, index, 'grid'),
            childCount: 4,
          ),
        ),
      ],
    ),
  );
}
