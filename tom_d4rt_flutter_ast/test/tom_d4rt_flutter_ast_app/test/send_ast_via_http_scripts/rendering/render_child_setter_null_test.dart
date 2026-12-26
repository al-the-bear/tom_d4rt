// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: clearing a render object's child (rendering).
//
// RenderObjectWithChildMixin declares `set child(ChildType? value)`, so a
// render proxy's child can be cleared with null. The script clears the child
// of a RenderMergeSemantics and of a RenderSliverPadding. Cluster GEN-139: the
// generated setters of the concrete subclasses drop the `?` and refuse null.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== RenderObjectWithChildMixin child = null ===');
  final merge = RenderMergeSemantics(
    child: RenderConstrainedBox(
      additionalConstraints: BoxConstraints.tight(const Size(40, 20)),
    ),
  );
  print('child before: ${merge.child is RenderConstrainedBox}');
  merge.child = null;
  print('child after clearing: ${merge.child}');
  final padding = RenderSliverPadding(
    padding: const EdgeInsets.all(4),
    child: RenderSliverToBoxAdapter(),
  );
  padding.child = null;
  print('sliver child after clearing: ${padding.child}');
  return const Text('children cleared');
}
