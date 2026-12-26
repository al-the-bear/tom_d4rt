// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: AnimatedWidget, subclassed by a script (widgets).
//
// The way an app uses AnimatedWidget: a subclass whose build reads the
// listenable. The script subclasses it with a widget that shows an
// animation's value, drives it through a ProxyAnimation whose parent it swaps,
// and also reads the listenable of SlideTransition. Cluster GEN-138: a script
// cannot extend AnimatedWidget, whose constructor the bridges do not carry.
import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

class ProgressLabel extends AnimatedWidget {
  const ProgressLabel({super.key, required Animation<double> progress})
    : super(listenable: progress);

  Animation<double> get progress => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    return Text('progress ${(progress.value * 100).round()}%');
  }
}

dynamic build(BuildContext context) {
  print('=== AnimatedWidget ===');
  final controller = ProxyAnimation(const AlwaysStoppedAnimation<double>(0.25));
  final label = ProgressLabel(progress: controller);
  print('is AnimatedWidget: ${label is AnimatedWidget}');
  print(
    'listenable is the controller: '
    '${identical(label.listenable, controller)}',
  );
  print('progress value: ${label.progress.value}');
  controller.parent = const AlwaysStoppedAnimation<double>(0.75);
  print('after update: ${label.progress.value}');

  final AnimatedWidget slide = SlideTransition(
    position: const AlwaysStoppedAnimation<Offset>(Offset(0.5, 0)),
    child: const Text('slide'),
  );
  print('SlideTransition is AnimatedWidget: ${slide is AnimatedWidget}');
  print(
    'slide listenable value: '
    '${(slide.listenable as Animation<Offset>).value}',
  );

  return Column(mainAxisSize: MainAxisSize.min, children: [label, slide]);
}
