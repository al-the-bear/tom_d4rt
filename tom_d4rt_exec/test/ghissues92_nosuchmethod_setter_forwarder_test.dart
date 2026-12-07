// ghissues92 - GitHub #13 (setter follow-up): an interface setter a class
// does not implement reaches the noSuchMethod it declares or inherits.
//
// ghissues46 made a class whose interface members are answered by a
// noSuchMethod inherited from a bridged superclass satisfy the interface, and
// sent a missing method or getter to that noSuchMethod. The setter did not
// go there. Measured 2026-12-02 on tom_d4rt 1.280.0 with the issue's
// `class Sentinel extends NativeSentinel implements Contract {}`:
//
//   value.amount = 1;   // completed (Dart: the implicit setter forwarder
//                       //   calls noSuchMethod with `amount=`, and the
//                       //   sentinel throws UnsupportedError)
//
// `InterpretedInstance.set` found no declared setter, bridged setter or
// field and stored `amount` in the instance's field map. An abstract setter
// of a superclass or mixin was run as if it had a body, and a cascade
// (`..amount = 1`) called it directly. Now a setter the class only has from
// its interfaces or as an abstract declaration reaches noSuchMethod with a
// setter Invocation (`amount=`, the value as its one positional argument).
// A declared field or setter is still used; a class relying on Object's
// noSuchMethod is still refused at construction.
//
// The cases also showed that an abstract mixin member hid the superclass's
// concrete one (`mixin M on Base { set width(int v); }` answered "Cannot
// call abstract method"); the member finders now look past an abstract
// declaration for a concrete one.
//
// The cases are `test/fixtures/ghissues92/cases.dart`; native Dart's answers
// come from importing it. The same in tom_d4rt_ast
// (test/runtime/ghissues92_nosuchmethod_setter_forwarder_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues92/cases.dart' as native;
import 'fixtures/ghissues92/sentinel.dart';

const _cases = 'package:p/cases.dart';
const _sentinelLibrary = 'package:p/sentinel.dart';

D4rt _interpreter() => D4rt()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Gh92Sentinel,
      name: 'Gh92Sentinel',
      isAbstract: true,
      constructors: {
        '': (visitor, positional, named) => const Gh92NativeSentinel(),
      },
      methods: {
        'noSuchMethod': (visitor, target, positional, named, typeArgs) =>
            (target as Gh92Sentinel).noSuchMethod(
              positional.single as Invocation,
            ),
      },
    ),
    _sentinelLibrary,
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/ghissues92/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('ghissues92: an interface setter reaches noSuchMethod', () {
    test('GH92-00: native control - the issue\'s setter reaches the '
        'sentinel\'s noSuchMethod [2026-12-07]', () {
      expect(native.setterWrite(), 'sentinel: setter Symbol("amount=") [1]');
      expect(native.cases, hasLength(19));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('GH92-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-07]", () {
        expect(_run(name), nativeCase());
      });
    }

    test('GH92-20: Object\'s noSuchMethod satisfies no interface setter - the '
        'class is still refused at construction [2026-12-07]', () {
      expect(
        () => _interpreter().execute(
          library: _cases,
          sources: {
            _cases:
                'abstract class Contract { set amount(int value); }\n'
                'class Plain implements Contract {}\n'
                'Object main() => Plain();',
          },
        ),
        throwsA(
          predicate(
            (Object e) =>
                e.toString().contains('Missing concrete implementation'),
            'refused as incomplete',
          ),
        ),
      );
    });
  });
}
