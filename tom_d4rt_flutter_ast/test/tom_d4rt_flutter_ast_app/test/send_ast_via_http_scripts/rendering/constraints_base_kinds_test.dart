// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: Constraints (rendering).
//
// Constraints is the abstract base of what a parent passes to a child's
// layout: BoxConstraints for boxes, SliverConstraints for slivers. The script
// reads the base members (isTight, isNormalized) on both kinds and checks a
// box child laid out under a Constraints-typed value. It returns a
// ConstrainedBox, which hands such constraints to its child.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== Constraints ===');
  final Constraints tight = BoxConstraints.tight(const Size(40, 20));
  final Constraints loose = BoxConstraints.loose(const Size(100, 100));
  final Constraints broken = const BoxConstraints(minWidth: 50, maxWidth: 10);
  final Constraints sliver = const SliverConstraints(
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
  print('tight isTight: ${tight.isTight}, loose isTight: ${loose.isTight}');
  print('broken isNormalized: ${broken.isNormalized}');
  print(
    'sliver is Constraints: ${sliver is Constraints}, '
    'isNormalized: ${sliver.isNormalized}',
  );

  final box = RenderConstrainedBox(
    additionalConstraints: const BoxConstraints.tightFor(width: 30, height: 15),
  );
  box.layout(loose, parentUsesSize: true);
  print(
    'laid out under loose: ${box.size}, constraints kept: '
    '${box.constraints == loose}',
  );

  return ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 120, maxHeight: 40),
    child: const Text('constrained'),
  );
}
