// ignore_for_file: avoid_print
// D4rt test script: Matrix3, Quaternion, Vector4 (vector_math).
//
// Matrix3 is a 3x3 matrix (2D affine transforms, 3D rotations), Quaternion a
// rotation without gimbal lock, Vector4 a homogeneous coordinate. The script
// rotates the x axis a quarter turn about z with a Matrix3 and with a
// Quaternion (vector_math's Quaternion.rotated turns the opposite way to
// Matrix3.rotationZ for the same angle, natively too), computes with Vector4s,
// and returns a box transformed by a Matrix4 composed from a quaternion.
import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:vector_math/vector_math_64.dart';

String fmt(Vector3 v) =>
    '(${v.x.toStringAsFixed(2)}, '
    '${v.y.toStringAsFixed(2)}, ${v.z.toStringAsFixed(2)})';

dynamic build(BuildContext context) {
  print('=== Matrix3 ===');
  final rotation = Matrix3.rotationZ(math.pi / 2);
  print('rotated x axis: ${fmt(rotation.transformed(Vector3(1, 0, 0)))}');
  print('determinant: ${rotation.determinant().toStringAsFixed(2)}');
  final scale = Matrix3(2, 0, 0, 0, 3, 0, 0, 0, 4);
  print('scale determinant: ${scale.determinant()}');

  print('=== Quaternion ===');
  final quaternion = Quaternion.axisAngle(Vector3(0, 0, 1), math.pi / 2);
  print(
    'quaternion rotates x axis: '
    '${fmt(quaternion.rotated(Vector3(1, 0, 0)))}',
  );
  print('length: ${quaternion.length.toStringAsFixed(2)}');

  print('=== Vector4 ===');
  final a = Vector4(1, 2, 3, 4);
  final b = Vector4(4, 3, 2, 1);
  print('dot: ${a.dot(b)}, sum: ${(a + b).storage.toList()}');
  print('length of (3, 4, 0, 0): ${Vector4(3, 4, 0, 0).length}');

  final transform = Matrix4.compose(
    Vector3(20, 10, 0),
    Quaternion.axisAngle(Vector3(0, 0, 1), math.pi / 12),
    Vector3(1, 1, 1),
  );
  return Transform(
    transform: transform,
    child: const SizedBox(width: 60, height: 40, child: Text('rotated')),
  );
}
