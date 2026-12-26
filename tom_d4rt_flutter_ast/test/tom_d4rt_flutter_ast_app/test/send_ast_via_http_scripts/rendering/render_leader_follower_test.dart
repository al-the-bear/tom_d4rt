// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderLeaderLayer, RenderFollowerLayer (rendering).
//
// The render objects behind CompositedTransformTarget and
// CompositedTransformFollower share a LayerLink. Laid out detached, the leader
// reports its size through the link; the follower takes its child's size and,
// with showWhenUnlinked off and no leader painting, refuses hits. The script
// then returns the two widgets, which build the same render objects.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox fixed(double width, double height) => RenderPointerListener(
  behavior: HitTestBehavior.opaque,
  child: RenderConstrainedBox(
    additionalConstraints: BoxConstraints.tight(Size(width, height)),
  ),
);

dynamic build(BuildContext context) {
  print('=== RenderLeaderLayer ===');
  final link = LayerLink();
  final leader = RenderLeaderLayer(link: link, child: fixed(60, 30));
  leader.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  print('leader size: ${leader.size}');
  print('link leaderSize: ${link.leaderSize}');
  print('same link: ${identical(leader.link, link)}');

  print('=== RenderFollowerLayer ===');
  final follower = RenderFollowerLayer(
    link: link,
    showWhenUnlinked: false,
    offset: const Offset(10, 5),
    child: fixed(40, 20),
  );
  follower.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  print('follower size: ${follower.size}');
  print('follower offset: ${follower.offset}');
  print('showWhenUnlinked: ${follower.showWhenUnlinked}');
  print(
    'unlinked hit: '
    '${follower.hitTest(BoxHitTestResult(), position: const Offset(5, 5))}',
  );

  final shared = LayerLink();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      CompositedTransformTarget(
        link: shared,
        child: const SizedBox(width: 60, height: 30, child: Text('target')),
      ),
      CompositedTransformFollower(
        link: shared,
        offset: const Offset(0, 30),
        child: const Text('follower'),
      ),
    ],
  );
}
