// constdecl1 - a collection literal in a const context is const, written
// `const` or not, as in Dart: `const List<int> l = []; l.add(1)` throws
// UnsupportedError. Before, a list, set or map literal was unmodifiable only
// when its mirror node said `isConst` (the `const` keyword), so a literal in a
// const declaration, a const constructor call, an enum constant's arguments or
// a const record grew. tom_ast_generator now records the analyzer's
// `inConstantContext` on each literal, and a literal is const when it
// `isConst` or is in a constant context. The AST twin of tom_d4rt's
// `test/constdecl1_const_context_literals_test.dart`.
//
// The cases are tom_d4rt's `test/fixtures/constdecl1/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's
// `tool/write_constdecl1_fixtures.dart`. [_native] is what native Dart answers
// for each case (tom_d4rt's test asserts the same by importing the fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/constdecl1_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

const Map<String, String> _native = {
  'topLevelConstList': 'unmodifiable',
  'topLevelConstMap': 'unmodifiable',
  'topLevelConstSetWithElements': 'unmodifiable',
  'topLevelConstMapWithEntries': 'unmodifiable',
  'staticConstList': 'unmodifiable',
  'staticConstSetFromBraces': 'unmodifiable',
  'localConstList': 'unmodifiable',
  'localConstMap': 'unmodifiable',
  'nestedInConstLiteral': 'unmodifiable',
  'constConstructorArgument': 'unmodifiable',
  'enumConstantArgument': 'unmodifiable',
  'constRecordField': 'unmodifiable',
  'localConstMapIsCanonical': 'true',
  'localConstListIsCanonical': 'true',
  'explicitConstList': 'unmodifiable',
  'finalListGrows': 'grew',
  'nonConstConstructorArgumentGrows': 'grew',
};

void main() {
  test('CDECLA-00: both bundles name every case function the expected answers '
      'list [2026-12-13]', () {
    expect(_native, hasLength(17));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/constdecl1_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('constdecl1/AST ($mode): a literal in a const context is const', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('CDECLA-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-13]", () {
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
