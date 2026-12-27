// ignore_for_file: avoid_print
// D4rt test script: Texture, OverflowBoxFit (widgets, rendering).
//
// Texture shows a backend texture by its id (a video frame, a camera
// preview); no texture is registered here, so the box paints nothing, but the
// widget keeps its settings. OverflowBoxFit decides how much space an
// OverflowBox takes when its child does not overflow: all it is allowed
// (max) or just the child's size (deferToChild). The script lays out a
// constrained overflow box with each fit and returns a Texture inside an
// OverflowBox.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

Size overflowSize(OverflowBoxFit fit) {
  final box = RenderConstrainedOverflowBox(
    fit: fit,
    child: RenderConstrainedBox(
      additionalConstraints: BoxConstraints.tight(const Size(40, 30)),
    ),
  )..layout(BoxConstraints.loose(const Size(200, 100)), parentUsesSize: true);
  return box.size;
}

dynamic build(BuildContext context) {
  print('=== Texture ===');
  const texture = Texture(
    textureId: 7,
    freeze: true,
    filterQuality: FilterQuality.medium,
  );
  print('textureId: ${texture.textureId}, freeze: ${texture.freeze}');
  print('filterQuality: ${texture.filterQuality}');

  print('=== OverflowBoxFit ===');
  print('fits: ${OverflowBoxFit.values.map((f) => f.name).join(', ')}');
  print('max: ${overflowSize(OverflowBoxFit.max)}');
  print('deferToChild: ${overflowSize(OverflowBoxFit.deferToChild)}');

  return const SizedBox(
    width: 120,
    height: 80,
    child: OverflowBox(
      fit: OverflowBoxFit.deferToChild,
      child: SizedBox(width: 60, height: 40, child: texture),
    ),
  );
}
