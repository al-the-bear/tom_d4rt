// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderObjectElement, RootElement, RenderObjectWidget,
// SingleChildRenderObjectElement, MultiChildRenderObjectElement,
// LeafRenderObjectElement (widgets).
//
// A RenderObjectWidget mounts a RenderObjectElement that owns a render
// object; its kind follows how many children the widget has. The script walks
// up from its build context to the RootElement at the top and reads the first
// RenderObjectElement above it. Below, Builders check their parents: one under
// a Column (multi child), which also finds the leaf element of the RawImage
// before it through its key, and one under a Padding (single child). Output
// printed there is not captured, so a wrong element throws, which the run
// reports.
import 'package:flutter/widgets.dart';

Element parentOf(BuildContext context) {
  late Element parent;
  context.visitAncestorElements((element) {
    parent = element;
    return false;
  });
  return parent;
}

dynamic build(BuildContext context) {
  print('=== RootElement ===');
  Element? top;
  RenderObjectElement? firstRenderElement;
  context.visitAncestorElements((element) {
    top = element;
    if (firstRenderElement == null && element is RenderObjectElement) {
      firstRenderElement = element;
    }
    return true;
  });
  print('top is RootElement: ${top is RootElement}');

  print('=== RenderObjectElement ===');
  final RenderObjectElement renderElement = firstRenderElement!;
  print(
    'render element owns a render object: '
    '${renderElement.renderObject is RenderObject}',
  );

  print('=== RenderObjectWidget ===');
  print(
    'its widget is RenderObjectWidget: '
    '${renderElement.widget is RenderObjectWidget}',
  );
  print(
    'SizedBox is RenderObjectWidget: '
    '${const SizedBox() is RenderObjectWidget}',
  );
  print('Text is RenderObjectWidget: ${const Text('x') is RenderObjectWidget}');

  print('=== SingleChildRenderObjectElement ===');
  print('=== MultiChildRenderObjectElement ===');
  print('=== LeafRenderObjectElement ===');
  print('checked in the Builders below');

  final leafKey = GlobalKey();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RawImage(key: leafKey, width: 10, height: 10),
      Builder(
        builder: (inner) {
          final column = parentOf(inner);
          if (column is! MultiChildRenderObjectElement) {
            throw StateError('Column element: ${column.runtimeType}');
          }
          // The Column's child list is set only after all children mounted,
          // so the earlier sibling is reached through its GlobalKey.
          final leaf = leafKey.currentContext;
          if (leaf is! LeafRenderObjectElement) {
            throw StateError('RawImage element: ${leaf.runtimeType}');
          }
          return const Text('multi');
        },
      ),
      Padding(
        padding: const EdgeInsets.all(2),
        child: Builder(
          builder: (inner) {
            final padding = parentOf(inner);
            if (padding is! SingleChildRenderObjectElement) {
              throw StateError('Padding element: ${padding.runtimeType}');
            }
            return const Text('single');
          },
        ),
      ),
    ],
  );
}
