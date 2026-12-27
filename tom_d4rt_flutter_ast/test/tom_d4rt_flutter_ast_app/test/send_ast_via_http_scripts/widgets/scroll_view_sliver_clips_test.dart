// ignore_for_file: avoid_print
// D4rt test script: ScrollView, SliverClipRect, SliverClipRRect (widgets).
//
// ScrollView is the base of ListView, GridView and CustomScrollView: a
// Scrollable over a Viewport of slivers. SliverClipRect and SliverClipRRect
// clip a sliver to a rectangle or a rounded rectangle. The script reads a
// CustomScrollView through the ScrollView type and both clip slivers'
// settings, and returns the scroll view with the two clipped slivers.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SliverClipRect ===');
  final rect = SliverClipRect(
    sliver: SliverList.list(children: const [Text('Rect A'), Text('Rect B')]),
  );
  print('clipBehavior: ${rect.clipBehavior}, clipOverlap: ${rect.clipOverlap}');

  print('=== SliverClipRRect ===');
  final rounded = SliverClipRRect(
    borderRadius: BorderRadius.circular(12),
    sliver: SliverList.list(children: const [Text('Round A')]),
  );
  print(
    'borderRadius: ${rounded.borderRadius}, '
    'clipBehavior: ${rounded.clipBehavior}',
  );

  print('=== ScrollView ===');
  final ScrollView view = CustomScrollView(
    reverse: true,
    shrinkWrap: true,
    slivers: [rect, rounded],
  );
  print(
    'scrollDirection: ${view.scrollDirection}, reverse: ${view.reverse}, '
    'shrinkWrap: ${view.shrinkWrap}',
  );
  print('clipBehavior: ${view.clipBehavior}, anchor: ${view.anchor}');

  return SizedBox(width: 240, height: 160, child: view);
}
