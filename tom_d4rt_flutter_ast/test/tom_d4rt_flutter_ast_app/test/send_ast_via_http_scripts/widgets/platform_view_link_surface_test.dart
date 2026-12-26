// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: PlatformViewLink, PlatformViewSurface (widgets).
//
// PlatformViewLink embeds a native view: when it is laid out it calls its
// create callback for a PlatformViewController and builds the widget its
// surface factory returns, typically a PlatformViewSurface for that
// controller. A controller needs the platform to create a native view, which
// a test run does not have, so the script builds the link without mounting it
// and reads its configuration; the factory names PlatformViewSurface and is
// never called.
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

Widget surfaceFor(BuildContext context, PlatformViewController controller) {
  return PlatformViewSurface(
    controller: controller,
    hitTestBehavior: PlatformViewHitTestBehavior.opaque,
    gestureRecognizers: const <Factory<OneSequenceGestureRecognizer>>{},
  );
}

PlatformViewController createController(PlatformViewCreationParams params) {
  throw StateError('a native view cannot be created in a test run');
}

dynamic build(BuildContext context) {
  print('=== PlatformViewLink ===');
  final link = PlatformViewLink(
    viewType: 'corpus/native-view',
    surfaceFactory: surfaceFor,
    onCreatePlatformView: createController,
  );
  print('viewType: ${link.viewType}');
  print('is StatefulWidget: ${link is StatefulWidget}');

  print('=== PlatformViewSurface ===');
  print('surface factory kept: ${surfaceFor is PlatformViewSurfaceFactory}');
  print('hit test behaviors: ${PlatformViewHitTestBehavior.values.length}');

  return const SizedBox(width: 40, height: 20, child: Text('no native view'));
}
