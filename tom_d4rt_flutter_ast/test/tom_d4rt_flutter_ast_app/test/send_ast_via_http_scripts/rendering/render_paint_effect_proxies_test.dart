// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderAnimatedOpacity, RenderBackdropFilter,
// RenderShaderMask, RenderCustomPaint (rendering).
//
// Render objects that change how their child is painted: an opacity driven by
// an animation, a backdrop filter, a shader mask, and a custom painter's host.
// The script builds each around a fixed-size child, reads its properties, lays
// it out detached (which works under the interpreter), and mounts one of each
// through a script RenderObjectWidget.
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox box() => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(const Size(40, 20)),
);

Shader stripes(Rect bounds) =>
    const LinearGradient(colors: [Color(0xFF000000), Color(0xFFFFFFFF)])
        .createShader(bounds);

class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderProxyBox Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

String laidOut(RenderBox render) {
  render.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
  return '${render.size.width} x ${render.size.height}';
}

dynamic build(BuildContext context) {
  print('=== RenderAnimatedOpacity ===');
  final opacity = RenderAnimatedOpacity(
    opacity: const AlwaysStoppedAnimation<double>(0.4),
    child: box(),
  );
  print('opacity value: ${opacity.opacity.value}');
  print('alwaysIncludeSemantics: ${opacity.alwaysIncludeSemantics}');
  print('opacity size: ${laidOut(opacity)}');

  print('=== RenderBackdropFilter ===');
  final backdrop = RenderBackdropFilter(
    filter: ui.ImageFilter.blur(sigmaX: 2, sigmaY: 2),
    blendMode: BlendMode.srcOver,
    child: box(),
  );
  print('backdrop blendMode: ${backdrop.blendMode}');
  print('backdrop filter is ImageFilter: ${backdrop.filter is ui.ImageFilter}');
  print('backdrop size: ${laidOut(backdrop)}');

  print('=== RenderShaderMask ===');
  final mask = RenderShaderMask(
    shaderCallback: stripes,
    blendMode: BlendMode.modulate,
    child: box(),
  );
  print('mask blendMode: ${mask.blendMode}');
  print('mask size: ${laidOut(mask)}');

  print('=== RenderCustomPaint ===');
  final custom = RenderCustomPaint(preferredSize: const Size(60, 30));
  print('preferredSize: ${custom.preferredSize}');
  print('isComplex: ${custom.isComplex}, willChange: ${custom.willChange}');
  print('custom size without child: ${laidOut(custom)}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () => RenderAnimatedOpacity(
          opacity: const AlwaysStoppedAnimation<double>(0.4),
        ),
        child: const Text('opacity 0.4'),
      ),
      RenderProbe(
        make: () => RenderShaderMask(
          shaderCallback: stripes,
          blendMode: BlendMode.modulate,
        ),
        child: const Text('shader mask'),
      ),
      RenderProbe(
        make: () => RenderCustomPaint(preferredSize: const Size(60, 30)),
      ),
    ],
  );
}
