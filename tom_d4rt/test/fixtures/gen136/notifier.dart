// gen136 - the native classes the cases hand script functions to.
//
// Native Dart compiles `cases.dart` against this file; the interpreters get
// `G136Notifier` and `G136Router` as bridged classes registered under
// `package:p/notifier.dart` (tom_d4rt's
// `test/gen136_stable_callback_test.dart`, tom_d4rt_ast's
// `test/runtime/gen136_stable_callback_test.dart`), with adapters of the
// shape the generator emits under `stableCallbackWrappers`, and
// tom_ast_generator's `write-bundle-fixtures` resolves against it as a stub.

/// Holds listeners by identity, as `ChangeNotifier` does.
class G136Notifier {
  final List<void Function()> _listeners = [];

  void addListener(void Function() listener) => _listeners.add(listener);

  void removeListener(void Function() listener) => _listeners.remove(listener);

  int get listenerCount => _listeners.length;

  void notify() {
    for (final listener in List.of(_listeners)) {
      listener();
    }
  }
}

/// Holds routes per pointer by identity and refuses to remove one it does not
/// hold, as `PointerRouter.removeRoute` asserts.
class G136Router {
  final Map<int, List<void Function(int event)>> _routes = {};

  void addRoute(int pointer, void Function(int event) route) =>
      (_routes[pointer] ??= []).add(route);

  void removeRoute(int pointer, void Function(int event) route) {
    final routes = _routes[pointer];
    if (routes == null || !routes.remove(route)) {
      throw StateError('route not registered for pointer $pointer');
    }
    if (routes.isEmpty) _routes.remove(pointer);
  }

  void route(int pointer, int event) {
    for (final route in List.of(_routes[pointer] ?? const [])) {
      route(event);
    }
  }

  int get routeCount => _routes.values.fold(0, (n, r) => n + r.length);
}
