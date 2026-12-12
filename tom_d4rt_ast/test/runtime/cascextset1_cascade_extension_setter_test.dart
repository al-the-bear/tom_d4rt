// cascextset1 - a cascade section assigns through an extension setter, as a
// plain assignment does: a bridged extension's setter on a bridged class
// (`Cx1Gadget()..labelValue = 'x'` threw "No setter 'labelValue' for
// assignment in cascade."), a script extension's on a bridged class, and a
// script extension's on a script class (stored as a phantom field before). A
// property the class declares itself still wins. A script extension on a
// bridged class also assigns its receiver's bridged property implicitly
// (`label = v` in its body). The AST twin of tom_d4rt's
// `test/cascextset1_cascade_extension_setter_test.dart`.
//
// The cases are tom_d4rt's `test/fixtures/cascextset1/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's
// `tool/write_cascextset1_fixtures.dart`. [_native] is what native Dart
// answers for each case (tom_d4rt's test asserts the same by importing the
// fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _gadget = 'package:p/gadget.dart';

class Cx1Gadget {
  String? label = 'unset';
  int count = 0;
}

extension Cx1GadgetSetters on Cx1Gadget {
  set labelValue(String? v) => label = v;

  int get countValue => count;
  set countValue(int v) => count = v;
}

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/cascextset1_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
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

const Map<String, String> _native = {
  'bridgedCascade': 'x 3',
  'bridgedCascadeNull': 'null',
  'bridgedCascadeCompound': '7',
  'bridgedCascadeStatement': 's 9',
  'bridgedOwnSetter': 'own 1',
  'bridgedPlain': 'p 4',
  'scriptExtensionOnBridged': 'tag:a',
  'scriptExtensionOnBridgedPlain': 'tag:b',
  'scriptExtensionOnScript': '31',
  'ownFieldWins': '1 5',
};

void main() {
  test('CX1A-00: both bundles name every case function the expected answers '
      'list [2026-12-12]', () {
    expect(_native, hasLength(10));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/cascextset1_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('cascextset1/AST ($mode): a cascade assigns through an extension '
        'setter', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('CX1A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-12]", () {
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
