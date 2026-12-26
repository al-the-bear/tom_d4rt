// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: a generic widget's defaulted function parameters
// (widgets).
//
// TreeSliver declares `treeRowExtentBuilder` and `semanticIndexCallback` with
// default values, so a script may leave them out. Cluster GEN-141: built with
// an explicit type argument (`TreeSliver<String>`), the constructor goes
// through a generated relaxer that wraps an omitted defaulted callback anyway,
// and the wrapper calls null when the tree lays out.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== TreeSliver<String> with default builders ===');
  final tree = [
    TreeSliverNode<String>(
      'root',
      expanded: true,
      children: [TreeSliverNode<String>('leaf')],
    ),
  ];
  print('root expanded: ${tree.first.isExpanded}');
  print('root children: ${tree.first.children.length}');
  print(
    'default row extent: '
    '${TreeSliver.defaultTreeRowExtentBuilder(tree.first, const SliverLayoutDimensions(scrollOffset: 0, precedingScrollExtent: 0, viewportMainAxisExtent: 300, crossAxisExtent: 100))}',
  );

  return SizedBox(
    height: 200,
    child: CustomScrollView(slivers: [TreeSliver<String>(tree: tree)]),
  );
}
