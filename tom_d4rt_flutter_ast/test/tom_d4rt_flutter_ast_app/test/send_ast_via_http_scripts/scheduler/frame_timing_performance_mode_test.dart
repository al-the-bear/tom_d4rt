// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: FrameTiming, FrameData (dart_ui),
// PerformanceModeRequestHandle (scheduler).
//
// The engine reports each frame's phases as a FrameTiming and the frame being
// produced as FrameData; the scheduler hands out a PerformanceModeRequestHandle
// while a Dart performance mode is requested. The script builds a FrameTiming
// from timestamps and reads the durations it computes, reads the dispatcher's
// current FrameData, and requests the latency mode and releases it again.
import 'dart:ui';

import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== FrameTiming ===');
  final timing = FrameTiming(
    vsyncStart: 1000,
    buildStart: 1200,
    buildFinish: 4200,
    rasterStart: 4500,
    rasterFinish: 9500,
    rasterFinishWallTime: 9600,
    frameNumber: 7,
  );
  print('buildDuration: ${timing.buildDuration.inMicroseconds} us');
  print('rasterDuration: ${timing.rasterDuration.inMicroseconds} us');
  print('totalSpan: ${timing.totalSpan.inMicroseconds} us');
  print('vsyncOverhead: ${timing.vsyncOverhead.inMicroseconds} us');
  print('frameNumber: ${timing.frameNumber}');

  print('=== FrameData ===');
  final FrameData frame = PlatformDispatcher.instance.frameData;
  print('frame number is an int: ${frame.frameNumber is int}');

  print('=== PerformanceModeRequestHandle ===');
  final PerformanceModeRequestHandle? handle = SchedulerBinding.instance
      .requestPerformanceMode(DartPerformanceMode.latency);
  print('latency mode granted: ${handle != null}');
  handle?.dispose();

  return const SizedBox(width: 80, height: 40, child: Text('frames'));
}
