// cascextset1 - a cascade section assigns through an extension setter, as a
// plain assignment does.
//
// Measured 2026-12-09 on tom_d4rt 1.289.0 (extsetter1's fixture): a bridged
// extension setter worked when assigned plainly (`w.labelValue = 'x'`) but
// not in a cascade:
//
//   final cleared = Widgetish()..labelValue = null;
//   // threw: No setter 'labelValue' for assignment in cascade.
//
// The cascade's property section looked only at the target's own setters
// (a script class's, a bridged class's adapter); with none it threw on a
// bridged target and stored a phantom field on a script one, so a script
// extension's setter was skipped there too. It now tries the extension
// setter first when the target declares no such property, as the plain
// assignment does (ghissues56): the bridged target's extension receives the
// native object, a compound section reads the extension getter. A property
// the class declares itself still wins.
//
// The cases are `test/fixtures/cascextset1/cases.dart`; native Dart's answers
// come from importing it. The same in tom_d4rt_ast
// (test/runtime/cascextset1_cascade_extension_setter_test.dart).

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/cascextset1/cases.dart' as native;
import 'fixtures/cascextset1/gadget.dart';

const _cases = 'package:p/cases.dart';
const _gadget = 'package:p/gadget.dart';

D4rt _interpreter() => D4rt()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Cx1Gadget,
      name: 'Cx1Gadget',
      constructors: {'': (visitor, positional, named) => Cx1Gadget()},
      getters: {
        'label': (visitor, target) => (target as Cx1Gadget).label,
        'count': (visitor, target) => (target as Cx1Gadget).count,
      },
      setters: {
        'label': (visitor, target, value) =>
            (target as Cx1Gadget).label = value as String?,
        'count': (visitor, target, value) =>
            (target as Cx1Gadget).count = value as int,
      },
    ),
    _gadget,
  )
  ..registerBridgedExtension(
    BridgedExtensionDefinition(
      name: 'Cx1GadgetSetters',
      onTypeName: 'Cx1Gadget',
      getters: {
        'countValue': (visitor, target) => (target as Cx1Gadget).countValue,
      },
      setters: {
        'labelValue': (visitor, target, value) =>
            (target as Cx1Gadget).labelValue = value as String?,
        'countValue': (visitor, target, value) =>
            (target as Cx1Gadget).countValue = value as int,
      },
    ),
    _gadget,
  );

Object? _run(String name) => _interpreter().execute(
  library: _cases,
  sources: {
    _cases: File('test/fixtures/cascextset1/cases.dart').readAsStringSync(),
  },
  name: name,
);

void main() {
  group('cascextset1: a cascade assigns through an extension setter', () {
    test('CX1-00: native control - every case answers [2026-12-12]', () {
      expect(native.bridgedCascade(), 'x 3');
      expect(native.ownFieldWins(), '1 5');
      expect(native.cases, hasLength(10));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('CX1-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-12]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
