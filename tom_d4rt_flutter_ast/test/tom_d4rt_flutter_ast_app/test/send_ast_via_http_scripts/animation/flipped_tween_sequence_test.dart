// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: FlippedTweenSequence (animation).
//
// FlippedTweenSequence is a TweenSequence over doubles that runs its items in
// reverse time: its value at t is 1 minus the sequence's value at 1 - t. The
// script builds a ramp-then-hold sequence both ways, compares their values,
// and fades a box with the flipped one.
import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== FlippedTweenSequence ===');
  final items = <TweenSequenceItem<double>>[
    TweenSequenceItem<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      weight: 1,
    ),
    TweenSequenceItem<double>(tween: ConstantTween<double>(1.0), weight: 3),
  ];
  final plain = TweenSequence<double>(items);
  final flipped = FlippedTweenSequence(items);
  for (final t in <double>[0.0, 0.125, 0.5, 1.0]) {
    print('t=$t plain=${plain.transform(t)} flipped=${flipped.transform(t)}');
  }
  print('is TweenSequence: ${flipped is TweenSequence<double>}');
  final animation = flipped.animate(const AlwaysStoppedAnimation<double>(0.9));
  print('animated at 0.9: ${animation.value}');
  return FadeTransition(
    opacity: animation,
    child: const SizedBox(width: 60, height: 20, child: Text('flipped')),
  );
}
