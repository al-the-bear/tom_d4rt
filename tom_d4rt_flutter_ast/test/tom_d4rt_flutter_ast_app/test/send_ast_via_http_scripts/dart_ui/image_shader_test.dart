// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ImageShader (dart_ui).
//
// An ImageShader paints with an image, tiled or clamped, through a transform.
// The script draws a 4x4 checker image with a PictureRecorder, makes a
// repeating ImageShader from it, and masks a box with it.
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

ui.Image checker() {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final dark = Paint()..color = const Color(0xFF000000);
  final light = Paint()..color = const Color(0xFFFFFFFF);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 4, 4), light);
  canvas.drawRect(const Rect.fromLTWH(0, 0, 2, 2), dark);
  canvas.drawRect(const Rect.fromLTWH(2, 2, 2, 2), dark);
  final picture = recorder.endRecording();
  final image = picture.toImageSync(4, 4);
  picture.dispose();
  return image;
}

dynamic build(BuildContext context) {
  print('=== ImageShader ===');
  final image = checker();
  print('image: ${image.width} x ${image.height}');
  final transform = Float64List.fromList(<double>[
    2, 0, 0, 0, //
    0, 2, 0, 0, //
    0, 0, 1, 0, //
    0, 0, 0, 1, //
  ]);
  final shader = ui.ImageShader(
    image,
    TileMode.repeated,
    TileMode.repeated,
    transform,
  );
  print('is Shader: ${shader is Shader}');
  print('is ImageShader: ${shader is ui.ImageShader}');
  print('disposed: ${shader.debugDisposed}');

  return ShaderMask(
    shaderCallback: (bounds) => shader,
    blendMode: BlendMode.srcATop,
    child: const SizedBox(
      width: 64,
      height: 32,
      child: ColoredBox(color: Color(0xFF3366CC)),
    ),
  );
}
