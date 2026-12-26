// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SliverHitTestEntry, MouseTracker, RendererBinding
// (rendering).
//
// A sliver hit test records a SliverHitTestEntry with the main- and cross-axis
// position of the hit, below the box entries of what it hit. The script lays
// a sliver out detached, hits it, and reads the entries back. It then reads
// the RendererBinding the app runs on: its render views, its root pipeline
// owner and its MouseTracker, which has no mouse connected in a test run. It
// returns a MouseRegion, which the MouseTracker serves.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SliverHitTestEntry ===');
  final sliver = RenderSliverToBoxAdapter(
    child: RenderPointerListener(
      behavior: HitTestBehavior.opaque,
      child: RenderConstrainedBox(
        additionalConstraints: const BoxConstraints.tightFor(height: 50),
      ),
    ),
  );
  sliver.layout(
    const SliverConstraints(
      axisDirection: AxisDirection.down,
      growthDirection: GrowthDirection.forward,
      userScrollDirection: ScrollDirection.idle,
      scrollOffset: 0,
      precedingScrollExtent: 0,
      overlap: 0,
      remainingPaintExtent: 300,
      crossAxisExtent: 100,
      crossAxisDirection: AxisDirection.right,
      viewportMainAxisExtent: 300,
      remainingCacheExtent: 300,
      cacheOrigin: 0,
    ),
    parentUsesSize: true,
  );
  final result = SliverHitTestResult();
  final hit = sliver.hitTest(
    result,
    mainAxisPosition: 20,
    crossAxisPosition: 30,
  );
  print('hit: $hit');
  final entries = result.path.whereType<SliverHitTestEntry>().toList();
  print('sliver entries: ${entries.length}');
  final SliverHitTestEntry entry = entries.single;
  print('entry target is the sliver: ${identical(entry.target, sliver)}');
  print(
    'entry positions: ${entry.mainAxisPosition}, '
    '${entry.crossAxisPosition}',
  );
  print(
    'box entries before it: '
    '${result.path.takeWhile((e) => e is! SliverHitTestEntry).length}',
  );

  print('=== RendererBinding ===');
  final binding = RendererBinding.instance;
  print('is RendererBinding: ${binding is RendererBinding}');
  print('has render views: ${binding.renderViews.isNotEmpty}');
  print('root pipeline owner: ${binding.rootPipelineOwner is PipelineOwner}');

  print('=== MouseTracker ===');
  final MouseTracker tracker = binding.mouseTracker;
  print('mouseIsConnected: ${tracker.mouseIsConnected}');

  return MouseRegion(
    cursor: SystemMouseCursors.click,
    child: const SizedBox(width: 80, height: 40, child: Text('hover')),
  );
}
