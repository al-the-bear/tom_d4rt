// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ViewPadding, RSTransform (dart_ui).
//
// ViewPadding is the inset a view reports for system UI (notches, bars);
// RSTransform is the rotation-scale-translation transform Canvas.drawAtlas
// takes per sprite. The script reads the zero padding and the current view's
// padding type, turns padding into EdgeInsets, and builds RSTransforms
// directly and from rotation/scale/anchor components.
import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ViewPadding ===');
  const ViewPadding zero = ViewPadding.zero;
  print('zero: ${zero.left} ${zero.top} ${zero.right} ${zero.bottom}');
  print(
    'view padding is ViewPadding: ${View.of(context).padding is ViewPadding}',
  );
  final insets = EdgeInsets.fromViewPadding(zero, 2.0);
  print('EdgeInsets from zero: ${insets.horizontal} ${insets.vertical}');

  print('=== RSTransform ===');
  final plain = RSTransform(1.0, 0.0, 10.0, 20.0);
  print('plain: ${plain.scos} ${plain.ssin} ${plain.tx} ${plain.ty}');
  final rotated = RSTransform.fromComponents(
    rotation: math.pi / 2,
    scale: 2.0,
    anchorX: 5.0,
    anchorY: 5.0,
    translateX: 100.0,
    translateY: 50.0,
  );
  print('rotated scos: ${rotated.scos.toStringAsFixed(3)}');
  print('rotated ssin: ${rotated.ssin.toStringAsFixed(3)}');
  print(
    'rotated tx/ty: ${rotated.tx.toStringAsFixed(1)} '
    '${rotated.ty.toStringAsFixed(1)}',
  );

  return Padding(
    padding: insets,
    child: Text('ssin ${rotated.ssin.toStringAsFixed(1)}'),
  );
}
