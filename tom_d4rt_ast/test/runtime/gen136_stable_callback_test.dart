// gen136 - a bridged remove*(callback) removes what add*(callback) registered.
// The AST twin of tom_d4rt's `test/gen136_stable_callback_test.dart`.
//
// `D4.stableCallback(callback, wrapper)` answers the wrapper registered before
// for the same script function and the same native function type; the
// generator emits it around every callback wrapper under
// `stableCallbackWrappers`, and the adapters below have that shape (GEN-136
// in tom_d4rt_flutter_ast/doc/interpreter_issues.md).
//
// The cases are tom_d4rt's `test/fixtures/gen136/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's `write-bundle-fixtures`.
// [_native] is what native Dart answers for each case (tom_d4rt's test
// asserts the same by importing the fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _notifier = 'package:p/notifier.dart';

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

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
      File('test/runtime/fixtures/gen136_$mode.bundle.json').readAsStringSync(),
    ) as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: G136Notifier,
      name: 'G136Notifier',
      constructors: {'': (visitor, positional, named) => G136Notifier()},
      getters: {
        'listenerCount': (visitor, target) =>
            (target as G136Notifier).listenerCount,
      },
      methods: {
        'addListener': (visitor, target, positional, named, typeArgs) {
          final listenerRaw = positional[0];
          return (target as G136Notifier).addListener(
            D4.stableCallback(listenerRaw, () async {
              D4.callInterpreterCallback(visitor, listenerRaw, []);
              await Future<void>.value();
            }),
          );
        },
        'removeListener': (visitor, target, positional, named, typeArgs) {
          final listenerRaw = positional[0];
          return (target as G136Notifier).removeListener(
            D4.stableCallback(listenerRaw, () async {
              D4.callInterpreterCallback(visitor, listenerRaw, []);
              await Future<void>.value();
            }),
          );
        },
        'notify': (visitor, target, positional, named, typeArgs) =>
            (target as G136Notifier).notify(),
      },
    ),
    _notifier,
  )
  ..registerBridgedClass(
    BridgedClass(
      nativeType: G136Router,
      name: 'G136Router',
      constructors: {'': (visitor, positional, named) => G136Router()},
      getters: {
        'routeCount': (visitor, target) => (target as G136Router).routeCount,
      },
      methods: {
        'addRoute': (visitor, target, positional, named, typeArgs) {
          final routeRaw = positional[1];
          return (target as G136Router).addRoute(
            positional[0] as int,
            D4.stableCallback(routeRaw, (int p0) async {
              D4.callInterpreterCallback(visitor, routeRaw, [p0]);
              await Future<void>.value();
            }),
          );
        },
        'removeRoute': (visitor, target, positional, named, typeArgs) {
          final routeRaw = positional[1];
          return (target as G136Router).removeRoute(
            positional[0] as int,
            D4.stableCallback(routeRaw, (int p0) async {
              D4.callInterpreterCallback(visitor, routeRaw, [p0]);
              await Future<void>.value();
            }),
          );
        },
        'route': (visitor, target, positional, named, typeArgs) =>
            (target as G136Router).route(
              positional[0] as int,
              positional[1] as int,
            ),
      },
    ),
    _notifier,
  );

const Map<String, String> _native = {
  'namedFunction': '1 0',
  'closureVariable': '1 0',
  'methodTearOff': '1 0',
  'addedTwice': '1 1',
  'twoFunctions': '0 1 1',
  'routeWithParameter': '[1] 0',
  'routeNeverAdded': 'refused 1',
};

void main() {
  group('gen136: D4.stableCallback', () {
    test('G136-U1: the same callback and wrapper type answer the first '
        'wrapper [2026-12-27]', () {
      final callback = Object();
      void first() {}
      void second() {}
      expect(identical(D4.stableCallback(callback, first), first), isTrue);
      expect(identical(D4.stableCallback(callback, second), first), isTrue);
    });

    test('G136-U2: another wrapper type or another callback gets its own '
        'wrapper [2026-12-27]', () {
      final callback = Object();
      void noArgs() {}
      void oneArg(int x) {}
      int returns() => 1;
      expect(identical(D4.stableCallback(callback, noArgs), noArgs), isTrue);
      expect(identical(D4.stableCallback(callback, oneArg), oneArg), isTrue);
      expect(identical(D4.stableCallback(callback, returns), returns), isTrue);
      void other() {}
      expect(identical(D4.stableCallback(Object(), other), other), isTrue);
    });

    test('G136-U3: a callback no Expando can key on (null, a string, a '
        'number) passes its wrapper through [2026-12-27]', () {
      void a() {}
      void b() {}
      for (final callback in <Object?>[null, 'name', 3]) {
        expect(identical(D4.stableCallback(callback, a), a), isTrue);
        expect(identical(D4.stableCallback(callback, b), b), isTrue);
      }
    });
  });

  test('G136A-00: both bundles name every case function the expected '
      'answers list [2026-12-27]', () {
    expect(_native, hasLength(7));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File('test/runtime/fixtures/gen136_$mode.bundle.json')
          .readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('gen136/AST ($mode): remove*(f) removes what add*(f) registered', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('G136A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-27]", () {
          final runner = _runner();
          try {
            expect(runner.executeBundle(bundle, name: name), expected);
          } finally {
            runner.dispose();
          }
        });
      }
    });
  }
}
