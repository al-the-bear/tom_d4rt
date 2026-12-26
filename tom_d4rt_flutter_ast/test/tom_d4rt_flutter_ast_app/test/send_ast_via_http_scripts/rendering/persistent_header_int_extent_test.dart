// ignore_for_file: avoid_print, unnecessary_type_check, prefer_int_literals
// D4rt test script: an int returned from a getter declared `double` (rendering).
//
// A SliverPersistentHeaderDelegate declares `double get minExtent`; writing
// `=> 20` returns 20.0 in Dart, because an int literal in a `double` context is
// a double. Cluster GEN-140: the interpreter returns the int, so the script
// reads `20` and `is double` is false. The header still lays out (the bridge
// widens the value native code reads); only the script's own reads differ.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class IntExtentDelegate extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 20;

  @override
  double get maxExtent => 50;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => const SizedBox.expand(child: Text('header'));

  @override
  bool shouldRebuild(IntExtentDelegate oldDelegate) => false;
}

dynamic build(BuildContext context) {
  print('=== SliverPersistentHeaderDelegate int extents ===');
  final delegate = IntExtentDelegate();
  print('delegate extents: ${delegate.minExtent} to ${delegate.maxExtent}');
  print('minExtent is double: ${delegate.minExtent is double}');
  print('maxExtent == 50.0: ${delegate.maxExtent == 50.0}');

  return SizedBox(
    height: 200,
    child: CustomScrollView(
      slivers: [
        SliverPersistentHeader(pinned: true, delegate: delegate),
        const SliverToBoxAdapter(child: SizedBox(height: 400)),
      ],
    ),
  );
}
