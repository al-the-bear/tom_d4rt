// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: OffsetBase, PathMetricIterator (dart_ui), Vector2
// (vector_math).
//
// Offset and Size share OffsetBase, which orders two values by both axes;
// Path.computeMetrics returns an iterable whose PathMetricIterator walks the
// path's contours; Vector2 is vector_math's two-component vector. The script
// compares offsets and sizes through OffsetBase, walks a path of two contours
// and measures each, and computes with a Vector2. It returns a CustomPaint of
// that path.
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:vector_math/vector_math_64.dart' show Vector2;

class PathPainter extends CustomPainter {
  PathPainter(this.path);

  final Path path;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    path,
    Paint()
      ..style = PaintingStyle.stroke
      ..color = const Color(0xFF2196F3),
  );

  @override
  bool shouldRepaint(PathPainter oldDelegate) => false;
}

dynamic build(BuildContext context) {
  print('=== OffsetBase ===');
  final OffsetBase small = const Size(10, 20);
  final OffsetBase large = const Size(30, 40);
  print('small < large: ${small < large}, large >= small: ${large >= small}');
  print('mixed axes: ${const Offset(5, 50) < const Offset(10, 20)}');
  print('Offset is OffsetBase: ${Offset.zero is OffsetBase}');

  print('=== PathMetricIterator ===');
  final path = Path()
    ..moveTo(0, 0)
    ..lineTo(30, 0)
    ..moveTo(0, 10)
    ..lineTo(0, 50);
  final Iterator<PathMetric> iterator = path.computeMetrics().iterator;
  print('iterator is PathMetricIterator: ${iterator is PathMetricIterator}');
  final contours = iterator as PathMetricIterator;
  final lengths = <double>[];
  while (contours.moveNext()) {
    lengths.add(contours.current.length);
  }
  print('contour lengths: $lengths');

  print('=== Vector2 ===');
  final v = Vector2(3.0, 4.0);
  print('length: ${v.length}');
  print('dot (1, 2): ${v.dot(Vector2(1.0, 2.0))}');
  final unit = v.normalized();
  print('normalized: ${unit.x}, ${unit.y}');

  return CustomPaint(size: const Size(60, 60), painter: PathPainter(path));
}
