// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ClipRSuperellipseLayer, TextureLayer, PlatformViewLayer,
// PerformanceOverlayLayer, LayerHandle (rendering).
//
// Layers are what painting produces. The script builds each kind and reads
// back what it records and computes: the superellipse clip and its bounds,
// the texture and platform view rectangles and ids, the overlay options, and a
// LayerHandle that holds and releases a layer. Texture and platform-view
// layers need an engine texture or a platform view to show anything, so they
// are built, not composited; the script returns a ClipRSuperellipse, which
// pushes a ClipRSuperellipseLayer when it paints.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ClipRSuperellipseLayer ===');
  final shape = RSuperellipse.fromRectAndRadius(
    const Rect.fromLTWH(0, 0, 80, 40),
    const Radius.circular(10),
  );
  final clip = ClipRSuperellipseLayer(
    clipRSuperellipse: shape,
    clipBehavior: Clip.hardEdge,
  );
  print('clip bounds: ${clip.describeClipBounds()}');
  print('clip behavior: ${clip.clipBehavior}');
  print('clip kept: ${clip.clipRSuperellipse == shape}');

  print('=== TextureLayer ===');
  final texture = TextureLayer(
    rect: const Rect.fromLTWH(0, 0, 64, 32),
    textureId: 7,
    freeze: true,
    filterQuality: FilterQuality.medium,
  );
  print(
    'texture: ${texture.textureId} ${texture.rect} '
    'freeze ${texture.freeze} ${texture.filterQuality}',
  );

  print('=== PlatformViewLayer ===');
  // A platform view needs a device; the layer itself only records the id.
  final platformView = PlatformViewLayer(
    rect: const Rect.fromLTWH(10, 10, 100, 50),
    viewId: 3,
  );
  print('platform view: ${platformView.viewId} ${platformView.rect}');

  print('=== PerformanceOverlayLayer ===');
  final overlay = PerformanceOverlayLayer(
    overlayRect: const Rect.fromLTWH(0, 0, 200, 80),
    optionsMask:
        1 << PerformanceOverlayOption.displayRasterizerStatistics.index,
  );
  print('overlay rect: ${overlay.overlayRect}');
  print('overlay options: ${overlay.optionsMask}');

  print('=== LayerHandle ===');
  final handle = LayerHandle<ContainerLayer>();
  print('empty handle: ${handle.layer}');
  handle.layer = OffsetLayer(offset: const Offset(4, 2));
  print('handle holds OffsetLayer: ${handle.layer is OffsetLayer}');
  print('held offset: ${(handle.layer! as OffsetLayer).offset}');
  handle.layer = null;
  print('released: ${handle.layer}');

  return ClipRSuperellipse(
    borderRadius: BorderRadius.circular(10),
    child: const SizedBox(width: 80, height: 40, child: Text('clipped')),
  );
}
