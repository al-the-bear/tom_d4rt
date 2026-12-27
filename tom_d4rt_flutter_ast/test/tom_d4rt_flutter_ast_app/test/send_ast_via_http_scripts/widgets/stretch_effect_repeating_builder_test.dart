// ignore_for_file: avoid_print
// D4rt test script: StretchEffect, RepeatingAnimationBuilder (widgets).
//
// StretchEffect stretches its child along an axis as Android's overscroll
// does; RepeatingAnimationBuilder drives an Animatable over and over and
// rebuilds with each value. The script reads both widgets' settings and
// returns a stretched box whose opacity a paused repeating animation sets
// (paused, so no ticker keeps running after the script).
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== StretchEffect ===');
  const stretch = StretchEffect(
    stretchStrength: 0.5,
    axis: Axis.vertical,
    child: SizedBox(width: 80, height: 80),
  );
  print('stretchStrength: ${stretch.stretchStrength}, axis: ${stretch.axis}');

  print('=== RepeatingAnimationBuilder ===');
  final repeating = RepeatingAnimationBuilder<double>(
    animatable: Tween<double>(begin: 0.2, end: 1.0),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeInOut,
    repeatMode: RepeatMode.reverse,
    paused: true,
    builder: (BuildContext context, double value, Widget? child) =>
        Opacity(opacity: value, child: child),
    child: stretch,
  );
  print('duration: ${repeating.duration}, repeatMode: ${repeating.repeatMode}');
  print(
    'paused: ${repeating.paused}, curve is easeInOut: '
    '${repeating.curve == Curves.easeInOut}',
  );
  print('animatable at 0.5: ${repeating.animatable.transform(0.5)}');

  return SizedBox(width: 120, height: 120, child: Center(child: repeating));
}
