// gen136 - a bridged remove*(callback) removes what add*(callback) registered.
//
// Every generated adapter that hands a script function to native code wrapped
// it in a new closure, so `addListener(f)` and `removeListener(f)` passed two
// different native functions: `ChangeNotifier.removeListener` removed nothing
// (the listener kept firing and leaked) and `PointerRouter.removeRoute`
// asserted (GEN-136 in tom_d4rt_flutter_ast/doc/interpreter_issues.md).
//
// `D4.stableCallback(callback, wrapper)` answers the wrapper registered before
// for the same script function and the same native function type, and the
// generator emits it around every callback wrapper under
// `stableCallbackWrappers`. The adapters below have that shape. The cases are
// `test/fixtures/gen136/cases.dart`; native Dart's answers come from importing
// it. The same in tom_d4rt_ast (test/runtime/gen136_stable_callback_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/gen136/cases.dart' as native;
import 'fixtures/gen136/notifier.dart';

const _cases = 'package:p/cases.dart';
const _notifier = 'package:p/notifier.dart';

D4rt _interpreter() => D4rt()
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

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {_cases: File('test/fixtures/gen136/cases.dart').readAsStringSync()},
  name: name,
);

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

  group('gen136: remove*(f) removes what add*(f) registered', () {
    test('G136-00: native control - the cases answer as Dart does '
        '[2026-12-27]', () {
      expect(native.namedFunction(), '1 0');
      expect(native.routeNeverAdded(), 'refused 1');
      expect(native.cases, hasLength(7));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('G136-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-27]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
