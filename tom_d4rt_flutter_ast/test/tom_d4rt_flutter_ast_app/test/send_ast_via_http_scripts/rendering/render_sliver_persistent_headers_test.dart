// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderSliverPersistentHeader,
// RenderSliverPinnedPersistentHeader, RenderSliverFloatingPersistentHeader,
// RenderSliverScrollingPersistentHeader (rendering).
//
// The four are abstract: SliverPersistentHeader builds a private concrete
// subclass of the pinned, floating or scrolling kind. The script mounts one
// header of each kind with a script delegate; the delegate's build context is
// the header element, so its render object is the header itself. The delegate
// checks the kind and the extents it reports. Output printed there is not
// captured, so a wrong value throws, which the run reports.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

enum HeaderKind { pinned, floating, scrolling }

bool hasKind(RenderObject render, HeaderKind kind) {
  switch (kind) {
    case HeaderKind.pinned:
      return render is RenderSliverPinnedPersistentHeader;
    case HeaderKind.floating:
      return render is RenderSliverFloatingPersistentHeader;
    case HeaderKind.scrolling:
      return render is RenderSliverScrollingPersistentHeader;
  }
}

class KindDelegate extends SliverPersistentHeaderDelegate {
  KindDelegate(this.kind);

  final HeaderKind kind;

  // Written as double literals: an int returned from a getter declared
  // `double` stays an int in the interpreter (GEN-140,
  // rendering/persistent_header_int_extent_test.dart).
  @override
  double get minExtent => 20.0;

  @override
  double get maxExtent => 50.0;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final render = context.findRenderObject();
    if (render is! RenderSliverPersistentHeader) {
      throw StateError('${kind.name}: no RenderSliverPersistentHeader');
    }
    if (!hasKind(render, kind)) {
      throw StateError('${kind.name}: wrong header ${render.runtimeType}');
    }
    final RenderSliverPersistentHeader header = render;
    if (header.minExtent != 20 || header.maxExtent != 50) {
      throw StateError(
        '${kind.name}: extents ${header.minExtent} ${header.maxExtent}',
      );
    }
    return SizedBox.expand(child: Text(kind.name));
  }

  @override
  bool shouldRebuild(KindDelegate oldDelegate) => oldDelegate.kind != kind;
}

dynamic build(BuildContext context) {
  print('=== RenderSliverPersistentHeader ===');
  final delegate = KindDelegate(HeaderKind.pinned);
  print('delegate extents: ${delegate.minExtent} to ${delegate.maxExtent}');
  print('=== RenderSliverPinnedPersistentHeader ===');
  print('=== RenderSliverFloatingPersistentHeader ===');
  print('=== RenderSliverScrollingPersistentHeader ===');
  print('checked in KindDelegate.build');

  return SizedBox(
    height: 300,
    child: CustomScrollView(
      slivers: [
        SliverPersistentHeader(pinned: true, delegate: delegate),
        SliverPersistentHeader(
          floating: true,
          delegate: KindDelegate(HeaderKind.floating),
        ),
        SliverPersistentHeader(delegate: KindDelegate(HeaderKind.scrolling)),
        const SliverToBoxAdapter(child: SizedBox(height: 400)),
      ],
    ),
  );
}
