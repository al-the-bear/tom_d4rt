// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderIgnorePointer, RenderPointerListener,
// RenderMouseRegion, RenderProxyBoxWithHitTestBehavior, RenderProxyBoxMixin
// (rendering).
//
// The render objects behind IgnorePointer, Listener and MouseRegion: a proxy
// that can hide its subtree from hit testing, and two proxies that take part
// in hit testing by their HitTestBehavior. The script lays them out detached,
// hit-tests them at a point, delivers a pointer event to the listener, and
// reads the shared base types RenderProxyBoxWithHitTestBehavior and
// RenderProxyBoxMixin. It mounts each through a script RenderObjectWidget.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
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

bool hits(RenderBox render) {
  render.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  return render.hitTest(BoxHitTestResult(), position: const Offset(5, 5));
}

dynamic build(BuildContext context) {
  print('=== RenderPointerListener ===');
  var downs = 0;
  final listener = RenderPointerListener(
    onPointerDown: (event) {
      downs += 1;
    },
    behavior: HitTestBehavior.opaque,
    child: box(),
  );
  print('listener behavior: ${listener.behavior}');
  print('listener hit: ${hits(listener)}');
  listener.handleEvent(
    const PointerDownEvent(position: Offset(5, 5)),
    BoxHitTestEntry(listener, const Offset(5, 5)),
  );
  print('pointer downs delivered: $downs');

  print('=== RenderProxyBoxWithHitTestBehavior ===');
  final RenderProxyBoxWithHitTestBehavior withBehavior = listener;
  print(
    'is RenderProxyBoxWithHitTestBehavior: '
    '${withBehavior is RenderProxyBoxWithHitTestBehavior}',
  );
  print(
    'translucent listener hit: ${hits(RenderPointerListener(behavior: HitTestBehavior.translucent, child: box()))}',
  );

  print('=== RenderProxyBoxMixin ===');
  final RenderProxyBoxMixin<RenderBox> mixin = listener;
  print('is RenderProxyBoxMixin: ${mixin is RenderProxyBoxMixin<RenderBox>}');
  print('mixin child is the box: ${mixin.child is RenderConstrainedBox}');

  print('=== RenderIgnorePointer ===');
  final ignoring = RenderIgnorePointer(
    ignoring: true,
    child: RenderPointerListener(
      behavior: HitTestBehavior.opaque,
      child: box(),
    ),
  );
  final passing = RenderIgnorePointer(
    ignoring: false,
    child: RenderPointerListener(
      behavior: HitTestBehavior.opaque,
      child: box(),
    ),
  );
  print('ignoring: ${ignoring.ignoring}, hit: ${hits(ignoring)}');
  print('passing: ${passing.ignoring}, hit: ${hits(passing)}');

  print('=== RenderMouseRegion ===');
  final region = RenderMouseRegion(
    cursor: SystemMouseCursors.click,
    opaque: true,
    child: box(),
  );
  print('region cursor: ${region.cursor}');
  print('region opaque: ${region.opaque}');
  print('region hit: ${hits(region)}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () => RenderPointerListener(behavior: HitTestBehavior.opaque),
        child: const Text('listener'),
      ),
      RenderProbe(
        make: () => RenderIgnorePointer(ignoring: true),
        child: const Text('ignored'),
      ),
      RenderProbe(
        make: () => RenderMouseRegion(cursor: SystemMouseCursors.click),
        child: const Text('mouse region'),
      ),
    ],
  );
}
