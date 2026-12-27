// ignore_for_file: avoid_print
// D4rt test script: AppLifecycleListener, NavigatorPopHandler (widgets).
//
// AppLifecycleListener registers with the binding and calls its callbacks as
// the application moves between lifecycle states; NavigatorPopHandler lets a
// nested Navigator handle the system back gesture. The script creates a
// listener, reads what it registered and disposes it again, and returns a
// NavigatorPopHandler around a nested Navigator.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== AppLifecycleListener ===');
  final states = <AppLifecycleState>[];
  final listener = AppLifecycleListener(
    onResume: () {},
    onStateChange: states.add,
  );
  print(
    'binding is the instance: '
    '${identical(listener.binding, WidgetsBinding.instance)}',
  );
  print(
    'onResume set: ${listener.onResume != null}, '
    'onPause set: ${listener.onPause != null}',
  );
  print('onStateChange set: ${listener.onStateChange != null}');
  // The listener stays registered with the binding until disposed.
  listener.dispose();

  print('=== NavigatorPopHandler ===');
  final nestedKey = GlobalKey<NavigatorState>();
  final handler = NavigatorPopHandler<Object?>(
    onPopWithResult: (Object? result) => nestedKey.currentState?.maybePop(),
    child: Navigator(
      key: nestedKey,
      onGenerateRoute: (RouteSettings settings) => PageRouteBuilder<void>(
        settings: settings,
        pageBuilder: (context, animation, secondaryAnimation) =>
            const Center(child: Text('Nested home')),
      ),
    ),
  );
  print(
    'enabled: ${handler.enabled}, '
    'onPopWithResult set: ${handler.onPopWithResult != null}',
  );

  return SizedBox(width: 240, height: 120, child: handler);
}
