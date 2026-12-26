// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderBlockSemantics, RenderExcludeSemantics,
// RenderIndexedSemantics, RenderMergeSemantics, RenderSemanticsAnnotations,
// SemanticsAnnotationsMixin, RenderObjectWithChildMixin (rendering).
//
// The render objects behind BlockSemantics, ExcludeSemantics,
// IndexedSemantics, MergeSemantics and Semantics. Each describes its
// semantics into a SemanticsConfiguration; the script hands each a fresh
// configuration and reads back what it set. It uses the two mixins in type
// positions, and mounts each proxy through a script RenderObjectWidget.
// Clearing a child (`child = null`) is render_child_setter_null_test.dart
// (cluster GEN-139).
import 'package:flutter/rendering.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

RenderBox box() => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(const Size(40, 20)),
);

class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderProxyBox Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

SemanticsConfiguration described(RenderObject render) {
  final config = SemanticsConfiguration();
  render.describeSemanticsConfiguration(config);
  return config;
}

dynamic build(BuildContext context) {
  print('=== RenderBlockSemantics ===');
  final block = RenderBlockSemantics(blocking: true, child: box());
  print('blocking: ${block.blocking}');
  print(
    'blocks previous nodes: '
    '${described(block).isBlockingSemanticsOfPreviouslyPaintedNodes}',
  );

  print('=== RenderExcludeSemantics ===');
  final exclude = RenderExcludeSemantics(excluding: true, child: box());
  print('excluding: ${exclude.excluding}');

  print('=== RenderIndexedSemantics ===');
  final indexed = RenderIndexedSemantics(index: 3, child: box());
  print('index: ${indexed.index}');
  print('indexInParent: ${described(indexed).indexInParent}');

  print('=== RenderMergeSemantics ===');
  final merge = RenderMergeSemantics(child: box());
  final mergeConfig = described(merge);
  print('merge boundary: ${mergeConfig.isSemanticBoundary}');
  print('merges descendants: ${mergeConfig.isMergingSemanticsOfDescendants}');

  print('=== RenderSemanticsAnnotations ===');
  final annotations = RenderSemanticsAnnotations(
    properties: const SemanticsProperties(
      label: 'Save draft',
      hint: 'stores it',
    ),
    container: true,
    textDirection: TextDirection.ltr,
    child: box(),
  );
  final annotated = described(annotations);
  print('properties label: ${annotations.properties.label}');
  print('container: ${annotations.container}');
  print('described label: ${annotated.label}');
  print('described hint: ${annotated.hint}');
  print('described boundary: ${annotated.isSemanticBoundary}');

  print('=== SemanticsAnnotationsMixin ===');
  final SemanticsAnnotationsMixin mixin = annotations;
  print('is SemanticsAnnotationsMixin: ${mixin is SemanticsAnnotationsMixin}');

  print('=== RenderObjectWithChildMixin ===');
  final RenderObjectWithChildMixin<RenderBox> withChild = merge;
  print(
    'is RenderObjectWithChildMixin: '
    '${withChild is RenderObjectWithChildMixin<RenderBox>}',
  );
  print('child is the box: ${withChild.child is RenderConstrainedBox}');
  final replacement = box();
  withChild.child = replacement;
  print('child replaced: ${identical(withChild.child, replacement)}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () => RenderMergeSemantics(),
        child: const Text('merged'),
      ),
      RenderProbe(
        make: () => RenderIndexedSemantics(index: 3),
        child: const Text('indexed'),
      ),
      RenderProbe(
        make: () => RenderSemanticsAnnotations(
          properties: const SemanticsProperties(label: 'Save draft'),
          textDirection: TextDirection.ltr,
        ),
        child: const Text('annotated'),
      ),
    ],
  );
}
