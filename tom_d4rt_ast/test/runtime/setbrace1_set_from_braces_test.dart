// setbrace1 - `{}` for a declared Set is a set at top level, in a static field,
// as a parameter default, and in a late variable, as in Dart. Before, the
// LateVariable holding top-level variables, static fields and late variables
// knew only the `double` widening, and a parameter's default skipped the
// binding rule, so `{}` stayed an empty Map (`Set<int> s = {}; s.add(1)`
// threw "Bridged class 'Map' has no instance method named 'add'"). A default
// now also widens an int bound to `double`. The AST twin of tom_d4rt's
// `test/setbrace1_set_from_braces_test.dart`.
//
// The cases are tom_d4rt's `test/fixtures/setbrace1/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's
// `tool/write_setbrace1_fixtures.dart`. [_native] is what native Dart answers
// for each case (tom_d4rt's test asserts the same by importing the fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/setbrace1_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

const Map<String, String> _native = {
  'topLevelVariable': 'true false 1',
  'topLevelFinalVariable': 'true false 0',
  'topLevelConstVariable': 'true false 0',
  'topLevelNullableVariable': 'true false 0',
  'topLevelLateVariable': 'true false 1',
  'topLevelAssignment': 'true false 1',
  'staticFieldCase': 'true false 1',
  'staticFinalCase': 'true false 0',
  'staticConstCase': 'true false 0',
  'staticNullableCase': 'true false 0',
  'staticLateCase': 'true false 0',
  'staticAssignment': 'true false 1',
  'positionalDefaultCase': 'true false 0',
  'namedDefaultCase': 'true false 0',
  'nullableDefaultCase': 'true false 0',
  'constDefaultCase': 'unmodifiable',
  'doubleDefaultCase': 'true 1.0',
  'lateLocal': 'true false 1',
  'instanceFieldCase': 'true false 0',
  'localCase': 'true false 0',
  'localAssignment': 'true false 0',
  'mapControl': 'true true',
};

void main() {
  test('SETBA-00: both bundles name every case function the expected answers '
      'list [2026-12-12]', () {
    expect(_native, hasLength(22));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/setbrace1_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('setbrace1/AST ($mode): `{}` for a declared Set is a set', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('SETBA-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-12]", () {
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
