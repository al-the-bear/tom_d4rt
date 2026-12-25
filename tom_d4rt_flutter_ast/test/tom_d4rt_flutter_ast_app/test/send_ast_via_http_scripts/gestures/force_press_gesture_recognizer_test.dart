// ignore_for_file: avoid_print
// D4rt test script: ForcePressGestureRecognizer (gestures).
//
// ForcePressGestureRecognizer reports presses on pressure-sensitive screens:
// it starts once the pressure passes startPressure and peaks at peakPressure.
// The script reads the thresholds and the interpolation that maps a raw
// pressure into 0..1, and hands the recognizer to a RawGestureDetector.
// Pressure needs a device, so no press is simulated.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ForcePressGestureRecognizer ===');
  final recognizer = ForcePressGestureRecognizer(
    startPressure: 0.3,
    peakPressure: 0.9,
  );
  print('startPressure: ${recognizer.startPressure}');
  print('peakPressure: ${recognizer.peakPressure}');
  print('interpolation(0, 1, 0.25): ${recognizer.interpolation(0, 1, 0.25)}');
  print(
    'interpolation(0.2, 0.6, 0.4): '
    '${recognizer.interpolation(0.2, 0.6, 0.4)}',
  );
  print('debugDescription: ${recognizer.debugDescription}');
  print(
    'is OneSequenceGestureRecognizer: '
    '${recognizer is OneSequenceGestureRecognizer}',
  );
  recognizer.dispose();

  return RawGestureDetector(
    gestures: <Type, GestureRecognizerFactory>{
      ForcePressGestureRecognizer:
          GestureRecognizerFactoryWithHandlers<ForcePressGestureRecognizer>(
            () => ForcePressGestureRecognizer(startPressure: 0.3),
            (instance) {
              instance.onStart = (details) => print('force start');
            },
          ),
    },
    child: const SizedBox(width: 120, height: 40),
  );
}
