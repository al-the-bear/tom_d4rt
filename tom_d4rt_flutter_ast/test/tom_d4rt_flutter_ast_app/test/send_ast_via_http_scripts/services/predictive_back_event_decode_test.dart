// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: PredictiveBackEvent (services).
//
// Android's predictive back gesture reports its progress to the framework as
// PredictiveBackEvents, decoded from the platform's message map. The script
// decodes a swipe from the left edge and a button press and reads what each
// event computes; it returns a PopScope, which the back gesture drives.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== PredictiveBackEvent ===');
  final swipe = PredictiveBackEvent.fromMap(<String?, Object?>{
    'touchOffset': <Object?>[12.0, 300.0],
    'progress': 0.25,
    'swipeEdge': 0,
  });
  print('swipe touchOffset: ${swipe.touchOffset}');
  print('swipe progress: ${swipe.progress}, edge: ${swipe.swipeEdge}');
  print('swipe isButtonEvent: ${swipe.isButtonEvent}');

  final button = PredictiveBackEvent.fromMap(<String?, Object?>{
    'progress': 0,
    'swipeEdge': 1,
  });
  print('button touchOffset: ${button.touchOffset}');
  print('button isButtonEvent: ${button.isButtonEvent}');

  return const PopScope(
    canPop: false,
    child: SizedBox(width: 80, height: 40, child: Text('back')),
  );
}
