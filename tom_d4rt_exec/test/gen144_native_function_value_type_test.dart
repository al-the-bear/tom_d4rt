// gen144 - a native function value has its Dart function type.
//
// A native function value - a closure a bridged API returns
// (`Feedback.wrapForTap`), a tear-off of a bridged static method
// (`Comparable.compare`) or of a stdlib function (`identical`) - answered
// false to `is <function type>`, inline or through a typedef, and a script
// parameter typed with a function typedef refused it (GEN-144 in
// tom_d4rt_flutter_ast/doc/interpreter_issues.md). The interpreter had no
// function type for such a value. Now a host closure takes its own from its
// `runtimeType`, a bridged static tear-off from its bridge's signature, and a
// stdlib native function from the signature it is registered with. The cases
// are `test/fixtures/gen144/cases.dart`; native Dart's answers come from
// importing it. The same in tom_d4rt_exec
// (test/gen144_native_function_value_type_test.dart), which runs
// tom_d4rt_ast.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/gen144/cases.dart' as native;
import 'fixtures/gen144/holder.dart';

const _cases = 'package:p/cases.dart';
const _holder = 'package:p/holder.dart';

D4rt _interpreter() => D4rt()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: G144Holder,
      name: 'G144Holder',
      constructors: {'': (visitor, positional, named) => G144Holder()},
      getters: {
        'tap': (visitor, target) => (target as G144Holder).tap,
        'compare': (visitor, target) => (target as G144Holder).compare,
        'same': (visitor, target) => (target as G144Holder).same,
        'labelled': (visitor, target) => (target as G144Holder).labelled,
      },
    ),
    _holder,
  )
  ..registerFunctionTypedef(
    'G144Tap',
    _holder,
    requiredPositional: 0,
    maxPositional: 0,
  )
  ..registerFunctionTypedef(
    'G144Pair',
    _holder,
    requiredPositional: 2,
    maxPositional: 2,
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {_cases: File('test/fixtures/gen144/cases.dart').readAsStringSync()},
  name: name,
);

void main() {
  group('gen144: a native function value has its Dart function type', () {
    test('G144-00: native control - the cases answer as Dart does '
        '[2026-12-29]', () {
      expect(native.compareMatchesInline(), 'true');
      expect(native.compareWrongReturn(), 'false');
      expect(native.closureMatchesBridgedTypedef(), 'true');
      expect(native.cases, hasLength(23));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('G144-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-29]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
