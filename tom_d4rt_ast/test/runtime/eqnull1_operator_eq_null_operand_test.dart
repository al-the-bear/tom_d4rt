// eqnull1 - `==` / `!=` with a null operand never call a script's
// `operator ==`, in the analyzer-free tree.
//
// Measured 2026-12-25 on tom_d4rt_ast 0.278.0: on a class overriding
// `bool operator ==(Object other)`, `note == null` called the override with
// `null` and its parameter check threw ("type 'Null' is not a subtype of type
// 'Object' of 'other'"). Dart decides a comparison with a null operand
// without the override: `e1 == e2` is `identical(e1, e2)` then.
//
// The bundles are tom_d4rt's `test/fixtures/eqnull1/cases.dart`, written by
// tom_ast_generator's `tool/write_eqnull1_fixtures.dart` parse-only and
// resolved; the expected answers are native Dart's, as tom_d4rt's
// test/eqnull1_operator_eq_null_operand_test.dart measures them by importing
// the fixture.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
      File('test/runtime/fixtures/eqnull1_$mode.bundle.json')
          .readAsStringSync(),
    ) as Map<String, dynamic>,
  ).toBytes(),
);

const Map<String, String> _native = {
  'instanceEqualsNull': 'false calls=0',
  'nullEqualsInstance': 'false calls=0',
  'instanceNotEqualsNull': 'true calls=0',
  'instanceEqualsRuntimeNull': 'false calls=0',
  'instanceNotEqualsRuntimeNull': 'true calls=0',
  'bothNull': 'true false calls=0',
  'guardThenCompare': 'true false calls=0',
  'overrideStillUsed': 'true true calls=2',
};

void main() {
  test('EQN1A-00: both bundles name every case function the expected answers '
      'list [2026-12-25]', () {
    expect(_native, hasLength(8));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File('test/runtime/fixtures/eqnull1_$mode.bundle.json')
          .readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('eqnull1/AST ($mode): a null operand of == / != never reaches '
        'operator ==', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('EQN1A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-25]", () {
          final runner = D4rtRunner();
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
