// gen144closure - a script closure passed to a native function value is
// accepted as the parameter's function type.
//
// A script calling a native function value (a closure a bridged API returns,
// such as the framework's `TweenVisitor`) with a script closure for one of
// its function-typed parameters handed the closure on as an untyped
// `(dynamic) => Object?` wrapper, which the native function refused:
// `type '(dynamic) => Object?' is not a subtype of type '(dynamic) =>
// Tween<dynamic>'`. `D4.applyNativeFunctionTyped` now reads the parameter's
// function type from the native function's reified type and wraps the
// closure with the registered adapter for its return type
// (`D4.registerCallbackReturnType`; the primitives are built in). The cases
// are `test/fixtures/gen144closure/cases.dart`; native Dart's answers come
// from importing it. The same in tom_d4rt_exec
// (test/gen144closure_native_function_callback_test.dart), which runs
// tom_d4rt_ast.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/gen144closure/cases.dart' as native;
import 'fixtures/gen144closure/holder.dart';

const _cases = 'package:p/cases.dart';
const _holder = 'package:p/holder.dart';

D4rt _interpreter() => D4rt()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: G144cBox,
      name: 'G144cBox',
      constructors: {
        '': (visitor, positional, named) => G144cBox(positional[0] as int),
      },
      getters: {'value': (visitor, target) => (target as G144cBox).value},
    ),
    _holder,
  )
  ..registerBridgedClass(
    BridgedClass(
      nativeType: G144cHolder,
      name: 'G144cHolder',
      constructors: {'': (visitor, positional, named) => G144cHolder()},
      getters: {
        'applyTwice': (visitor, target) => (target as G144cHolder).applyTwice,
        'shout': (visitor, target) => (target as G144cHolder).shout,
        'half': (visitor, target) => (target as G144cHolder).half,
        'boxed': (visitor, target) => (target as G144cHolder).boxed,
        'loose': (visitor, target) => (target as G144cHolder).loose,
        'stepped': (visitor, target) => (target as G144cHolder).stepped,
      },
    ),
    _holder,
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/gen144closure/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  // An embedder registers the class return types its native callbacks use,
  // as the Flutter twins register `Tween<dynamic>`.
  setUpAll(() => D4.registerCallbackReturnType<G144cBox>('G144cBox'));

  group('gen144closure: a script closure passed to a native function', () {
    test('G144C-00: native control - the cases answer as Dart does '
        '[2026-12-29]', () {
      expect(native.intCallback(), '5');
      expect(native.doubleCallback(), '2.0 true');
      expect(native.cases, hasLength(6));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('G144C-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-29]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
