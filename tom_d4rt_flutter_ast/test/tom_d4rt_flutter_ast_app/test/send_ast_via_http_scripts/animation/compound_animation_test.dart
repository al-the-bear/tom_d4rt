// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CompoundAnimation (animation).
//
// CompoundAnimation combines two animations into one; AnimationMax,
// AnimationMin and AnimationMean are its concrete forms. The script combines
// two stopped animations each way, reads first, next, value and status, and
// fades a box with the mean.
import 'package:flutter/animation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== CompoundAnimation ===');
  const low = AlwaysStoppedAnimation<double>(0.2);
  const high = AlwaysStoppedAnimation<double>(0.8);
  final compounds = <String, CompoundAnimation<double>>{
    'max': AnimationMax<double>(low, high),
    'min': AnimationMin<double>(low, high),
    'mean': AnimationMean(left: low, right: high),
  };
  for (final entry in compounds.entries) {
    print('${entry.key}: ${entry.value.value}');
  }
  final mean = compounds['mean']!;
  print('mean first is low: ${identical(mean.first, low)}');
  print('mean next is high: ${identical(mean.next, high)}');
  print('mean status: ${mean.status}');
  print('is Animation: ${mean is Animation<double>}');

  return FadeTransition(
    opacity: mean,
    child: const SizedBox(width: 60, height: 20, child: Text('mean')),
  );
}
