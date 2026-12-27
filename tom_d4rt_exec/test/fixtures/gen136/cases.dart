// gen136 - a script function handed to a native add*(callback) is removed by
// the native remove*(callback) given the same function: the interpreter hands
// native code one wrapper per script function and callback type
// (`D4.stableCallback`), so the native side finds what it registered. Named
// functions, closures held in a variable and method tear-offs; a route with a
// parameter, as `PointerRouter` takes; two different functions stay apart.
//
// Every case function answers a string. tom_d4rt's
// `test/gen136_stable_callback_test.dart` imports this file for native Dart's
// answers and runs it from source; tom_ast_generator's `write-bundle-fixtures`
// bundles it for tom_d4rt_ast's
// `test/runtime/gen136_stable_callback_test.dart`.

import 'notifier.dart';

int _calls = 0;

void _onChange() => _calls++;

class G136Counter {
  int calls = 0;

  void onChange() => calls++;
}

/// The reported shape: add, notify, remove, notify.
String namedFunction() {
  _calls = 0;
  final n = G136Notifier()..addListener(_onChange);
  n.notify();
  n.removeListener(_onChange);
  n.notify();
  return '$_calls ${n.listenerCount}';
}

String closureVariable() {
  var calls = 0;
  // A closure held in a variable, not a declaration: the case under test.
  // ignore: prefer_function_declarations_over_variables
  void Function() listener = () => calls++;
  final n = G136Notifier()..addListener(listener);
  n.notify();
  n.removeListener(listener);
  n.notify();
  return '$calls ${n.listenerCount}';
}

String methodTearOff() {
  final counter = G136Counter();
  final n = G136Notifier()..addListener(counter.onChange);
  n.notify();
  n.removeListener(counter.onChange);
  n.notify();
  return '${counter.calls} ${n.listenerCount}';
}

/// Added twice, removed once: one registration stays, as in Dart.
String addedTwice() {
  _calls = 0;
  final n = G136Notifier()
    ..addListener(_onChange)
    ..addListener(_onChange);
  n.removeListener(_onChange);
  n.notify();
  return '$_calls ${n.listenerCount}';
}

/// Removing one function leaves another in place.
String twoFunctions() {
  var a = 0;
  var b = 0;
  void onA() => a++;
  void onB() => b++;
  final n = G136Notifier()
    ..addListener(onA)
    ..addListener(onB);
  n.removeListener(onA);
  n.notify();
  return '$a $b ${n.listenerCount}';
}

/// A callback with a parameter, removed as `PointerRouter.removeRoute` does.
String routeWithParameter() {
  final seen = <int>[];
  void onEvent(int event) => seen.add(event);
  final r = G136Router()..addRoute(7, onEvent);
  r.route(7, 1);
  r.removeRoute(7, onEvent);
  r.route(7, 2);
  return '$seen ${r.routeCount}';
}

/// A function that was never added is still refused.
String routeNeverAdded() {
  void onEvent(int event) {}
  void other(int event) {}
  final r = G136Router()..addRoute(7, onEvent);
  try {
    r.removeRoute(7, other);
    return 'removed';
  } on StateError {
    return 'refused ${r.routeCount}';
  }
}

const Map<String, String Function()> cases = {
  'namedFunction': namedFunction,
  'closureVariable': closureVariable,
  'methodTearOff': methodTearOff,
  'addedTwice': addedTwice,
  'twoFunctions': twoFunctions,
  'routeWithParameter': routeWithParameter,
  'routeNeverAdded': routeNeverAdded,
};
