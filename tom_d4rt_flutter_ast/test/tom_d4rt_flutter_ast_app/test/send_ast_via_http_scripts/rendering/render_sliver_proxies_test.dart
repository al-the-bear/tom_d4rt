// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderSliverFillRemaining, RenderSliverIgnorePointer,
// RenderSliverOffstage, RenderSliverAnimatedOpacity (rendering).
//
// Single-child slivers lay out detached under explicit SliverConstraints. The
// script reads the geometry each one reports (the fill fills what is left,
// an offstage sliver takes no space), the hit test an ignoring sliver refuses
// and the opacity animation, then returns a CustomScrollView of the widgets
// that build the same render objects.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox fixed(double width, double height) => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tightFor(width: width, height: height),
);

SliverConstraints sliverConstraints() => const SliverConstraints(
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
);

dynamic build(BuildContext context) {
  print('=== RenderSliverFillRemaining ===');
  final fill = RenderSliverFillRemaining(child: fixed(100, 40));
  fill.layout(sliverConstraints(), parentUsesSize: true);
  print('fill scrollExtent: ${fill.geometry!.scrollExtent}');
  print('fill paintExtent: ${fill.geometry!.paintExtent}');
  print('fill child size: ${fill.child!.size}');

  print('=== RenderSliverOffstage ===');
  final shown = RenderSliverOffstage(
    offstage: false,
    sliver: RenderSliverToBoxAdapter(child: fixed(100, 50)),
  );
  shown.layout(sliverConstraints(), parentUsesSize: true);
  final hidden = RenderSliverOffstage(
    sliver: RenderSliverToBoxAdapter(child: fixed(100, 50)),
  );
  hidden.layout(sliverConstraints(), parentUsesSize: true);
  print('offstage default: ${hidden.offstage}');
  print('shown scrollExtent: ${shown.geometry!.scrollExtent}');
  print('hidden scrollExtent: ${hidden.geometry!.scrollExtent}');

  print('=== RenderSliverIgnorePointer ===');
  RenderSliverIgnorePointer probe(bool ignoring) {
    final sliver = RenderSliverIgnorePointer(
      ignoring: ignoring,
      sliver: RenderSliverToBoxAdapter(
        child: RenderPointerListener(
          behavior: HitTestBehavior.opaque,
          child: fixed(100, 50),
        ),
      ),
    );
    sliver.layout(sliverConstraints(), parentUsesSize: true);
    return sliver;
  }

  bool hits(RenderSliver sliver) => sliver.hitTest(
    SliverHitTestResult(),
    mainAxisPosition: 20,
    crossAxisPosition: 20,
  );
  final ignoring = probe(true);
  print('ignoring: ${ignoring.ignoring}');
  print('hit while ignoring: ${hits(ignoring)}');
  print('hit while not ignoring: ${hits(probe(false))}');

  print('=== RenderSliverAnimatedOpacity ===');
  final opacity = RenderSliverAnimatedOpacity(
    opacity: const AlwaysStoppedAnimation<double>(0.25),
    alwaysIncludeSemantics: true,
  );
  print('opacity value: ${opacity.opacity.value}');
  print('alwaysIncludeSemantics: ${opacity.alwaysIncludeSemantics}');

  return SizedBox(
    height: 300,
    child: CustomScrollView(
      slivers: [
        const SliverIgnorePointer(
          sliver: SliverToBoxAdapter(child: Text('ignored')),
        ),
        const SliverOffstage(
          sliver: SliverToBoxAdapter(child: Text('offstage')),
        ),
        const SliverAnimatedOpacity(
          opacity: 0.5,
          duration: Duration(milliseconds: 100),
          sliver: SliverToBoxAdapter(child: Text('fading')),
        ),
        const SliverFillRemaining(child: Text('rest')),
      ],
    ),
  );
}
