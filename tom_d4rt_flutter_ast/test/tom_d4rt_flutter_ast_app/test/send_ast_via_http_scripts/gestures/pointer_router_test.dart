// ignore_for_file: avoid_print
// D4rt test script: PointerRouter (gestures).
//
// A PointerRouter sends each pointer event to the routes registered for its
// pointer, then to the global routes. The script uses its own router (not the
// binding's), registers a route for pointer 7 and a global route, routes events
// for pointers 7 and 8, removes the routes and routes again.
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== PointerRouter ===');
  final router = PointerRouter();
  final seen = <String>[];
  void pointerRoute(PointerEvent event) =>
      seen.add('route ${event.pointer} ${event.runtimeType}');
  void globalRoute(PointerEvent event) => seen.add('global ${event.pointer}');
  router.addRoute(7, pointerRoute);
  router.addGlobalRoute(globalRoute);
  router.route(const PointerDownEvent(pointer: 7));
  router.route(const PointerDownEvent(pointer: 8));
  print('routed: ${seen.join(', ')}');
  router.removeRoute(7, pointerRoute);
  router.removeGlobalRoute(globalRoute);
  seen.clear();
  router.route(const PointerUpEvent(pointer: 7));
  print('after removal: ${seen.length} calls');
  print('debugGlobalRouteCount: ${router.debugGlobalRouteCount}');
  return Text('PointerRouter: ${router.debugGlobalRouteCount} global routes');
}
