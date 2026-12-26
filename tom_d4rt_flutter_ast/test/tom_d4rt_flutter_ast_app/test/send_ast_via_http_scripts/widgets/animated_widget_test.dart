// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: AnimatedWidget (widgets).
//
// AnimatedWidget rebuilds whenever its listenable notifies; SlideTransition,
// RotationTransition and SizeTransition are framework AnimatedWidgets. The
// script builds them over stopped animations and reads their listenables.
// A script's own AnimatedWidget subclass is animated_widget_subclass_test.dart
// (cluster GEN-138).
import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== AnimatedWidget ===');
  final widgets = <String, AnimatedWidget>{
    'slide': SlideTransition(
      position: const AlwaysStoppedAnimation<Offset>(Offset(0.5, 0)),
      child: const Text('slide'),
    ),
    'rotation': RotationTransition(
      turns: const AlwaysStoppedAnimation<double>(0.125),
      child: const Text('rotation'),
    ),
    'size': SizeTransition(
      sizeFactor: const AlwaysStoppedAnimation<double>(1.0),
      child: const Text('size'),
    ),
  };
  for (final entry in widgets.entries) {
    final listenable = entry.value.listenable as Animation<Object?>;
    print('${entry.key}: ${listenable.value}');
  }
  print(
    'all AnimatedWidget: '
    '${widgets.values.every((w) => w is AnimatedWidget)}',
  );
  print('is StatefulWidget: ${widgets['slide'] is StatefulWidget}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: widgets.values.toList(),
  );
}
