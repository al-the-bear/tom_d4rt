// ignore_for_file: avoid_print
// D4rt test script: RenderClipRect, RenderClipRRect, RenderClipOval,
// RenderClipPath (rendering, addtests1).
//
// Builds each clip render object around a fixed-size child and reads its
// clip behaviour and dry layout; the clip itself applies when painting, which
// needs an attached render tree.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// Mounts the render object [make] returns, with an optional child widget.
class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderObject Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

RenderBox _box() => RenderConstrainedBox(
  additionalConstraints: const BoxConstraints.tightFor(width: 40, height: 30),
);

dynamic build(BuildContext context) {
  print('=== RenderClip* ===');
  final rect = RenderClipRect(child: _box(), clipBehavior: Clip.hardEdge);
  final rrect = RenderClipRRect(
    child: _box(),
    borderRadius: BorderRadius.circular(8),
    clipBehavior: Clip.antiAlias,
  );
  final oval = RenderClipOval(child: _box());
  final path = RenderClipPath(child: _box());
  const c = BoxConstraints(maxWidth: 100, maxHeight: 100);
  print('rect: ${rect.clipBehavior} ${rect.getDryLayout(c)}');
  print('rrect: ${rrect.clipBehavior} ${rrect.borderRadius}');
  print('oval: ${oval.clipBehavior} ${oval.getDryLayout(c).width}');
  print('path: ${path.clipBehavior} ${path.getDryLayout(c).height}');
  rect.clipBehavior = Clip.none;
  print('rect after: ${rect.clipBehavior}');
  const child = SizedBox(width: 40, height: 30);
  return Wrap(
    spacing: 4,
    children: [
      RenderProbe(
        make: () => RenderClipRect(clipBehavior: Clip.hardEdge),
        child: child,
      ),
      RenderProbe(
        make: () => RenderClipRRect(
          borderRadius: BorderRadius.circular(8),
          clipBehavior: Clip.antiAlias,
        ),
        child: child,
      ),
      RenderProbe(make: RenderClipOval.new, child: child),
      RenderProbe(make: RenderClipPath.new, child: child),
    ],
  );
}
