// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SliverGridLayout, SliverGridRegularTileLayout,
// SliverPhysicalParentData (rendering).
//
// A grid delegate turns SliverConstraints into a SliverGridLayout; the regular
// one places tiles of one size in rows. The script builds a
// SliverGridRegularTileLayout directly and asks it where tiles go and which
// tiles a scroll range shows, gets the same layout from a
// SliverGridDelegateWithFixedCrossAxisCount, and sets the paint offset a
// physical viewport writes into a SliverPhysicalParentData. It returns a
// GridView, which lays its tiles out with such a layout.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SliverGridRegularTileLayout ===');
  const regular = SliverGridRegularTileLayout(
    crossAxisCount: 3,
    mainAxisStride: 50,
    crossAxisStride: 40,
    childMainAxisExtent: 45,
    childCrossAxisExtent: 35,
    reverseCrossAxis: false,
  );
  final geometry = regular.getGeometryForChildIndex(4);
  print('tile 4 scrollOffset: ${geometry.scrollOffset}');
  print('tile 4 crossAxisOffset: ${geometry.crossAxisOffset}');
  print(
    'tile 4 extents: ${geometry.mainAxisExtent} x '
    '${geometry.crossAxisExtent}',
  );
  print('first index at 120: ${regular.getMinChildIndexForScrollOffset(120)}');
  print('last index at 120: ${regular.getMaxChildIndexForScrollOffset(120)}');
  print('max scroll offset for 7: ${regular.computeMaxScrollOffset(7)}');

  print('=== SliverGridLayout ===');
  const delegate = SliverGridDelegateWithFixedCrossAxisCount(
    crossAxisCount: 4,
    mainAxisSpacing: 10,
  );
  final SliverGridLayout layout = delegate.getLayout(
    const SliverConstraints(
      axisDirection: AxisDirection.down,
      growthDirection: GrowthDirection.forward,
      userScrollDirection: ScrollDirection.idle,
      scrollOffset: 0,
      precedingScrollExtent: 0,
      overlap: 0,
      remainingPaintExtent: 300,
      crossAxisExtent: 200,
      crossAxisDirection: AxisDirection.right,
      viewportMainAxisExtent: 300,
      remainingCacheExtent: 300,
      cacheOrigin: 0,
    ),
  );
  print(
    'delegate layout is regular: '
    '${layout is SliverGridRegularTileLayout}',
  );
  print(
    'delegate tile 5 crossAxisOffset: '
    '${layout.getGeometryForChildIndex(5).crossAxisOffset}',
  );

  print('=== SliverPhysicalParentData ===');
  final physical = SliverPhysicalParentData()
    ..paintOffset = const Offset(0, 75);
  print('paintOffset: ${physical.paintOffset}');
  print(
    'describes: ${physical.toString().contains('paintOffset=Offset(0.0, 75.0)')}',
  );

  return SizedBox(
    height: 200,
    child: GridView.count(
      crossAxisCount: 3,
      children: [for (var i = 0; i < 6; i++) Text('tile $i')],
    ),
  );
}
