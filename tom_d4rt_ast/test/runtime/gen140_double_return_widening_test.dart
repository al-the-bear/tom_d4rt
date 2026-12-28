// gen140 - an int returned from a function declared `double` is a double. The
// AST twin of tom_d4rt's `test/gen140_double_return_widening_test.dart`.
//
// Dart reads an int literal in a `double` context as a double: `double f() =>
// 20;` returns `20.0`. Every result of a function declared `double` /
// `double?` (`Future<double>` when async) is widened where the callable
// returns it (`widenReturnValue`), a method's by its written return type
// (GEN-140 in tom_d4rt_flutter_ast/doc/interpreter_issues.md).
//
// The cases are tom_d4rt's `test/fixtures/gen140/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's `write-bundle-fixtures`, and
// its `values.dart.txt`, bundled parse-only. [_native] is what native Dart
// answers for each case (tom_d4rt's test asserts the same by importing the
// fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

AstBundle _bundle(String name) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
      File('test/runtime/fixtures/$name.bundle.json').readAsStringSync(),
    ) as Map<String, dynamic>,
  ).toBytes(),
);

const Map<String, String> _native = {
  'topLevelExpression': '20.0 true',
  'topLevelBlock': '5.0 true',
  'topLevelGetter': '3.0 true',
  'nullableReturn': '2.0 true',
  'nullableNull': 'null false',
  'instanceGetter': '4.0 true',
  'instanceMethod': '9.0 true',
  'staticMethod': '1.0 true',
  'numKeepsInt': '4 false',
  'localFunction': '11.0 true',
  'extensionGetter': '1.0 true',
  'extensionMethod': '3.0 true',
  'closureLocal': '12.0 true',
  'closureNullable': '18.0 true',
  'closureTopLevel': '16.0 true',
  'closureFieldFormal': '13.0 true',
  'closureFieldInitializer': '19.0 true',
  'closureStaticField': '22.0 true',
  'closureParameter': '14.0 true',
  'closureCallback': '15.0 true',
  'closureBlockBody': '20.0 true',
  'closureAsync': '17.0 true',
  'closureUntypedKeepsInt': '21 false',
  'interpolated': 'extents: 20.0 to 3.0',
  'asyncExpression': '6.0 true',
  'asyncBlock': '8.0 true',
};

Future<Object?> _run(AstBundle bundle, String name) async {
  final runner = D4rtRunner();
  try {
    final result = runner.executeBundle(bundle, name: name);
    return result is Future ? await result : result;
  } finally {
    runner.dispose();
  }
}

void main() {
  test('G140A-00: both bundles name every case function the expected '
      'answers list [2026-12-28]', () {
    expect(_native, hasLength(26));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File('test/runtime/fixtures/gen140_$mode.bundle.json')
          .readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('gen140/AST ($mode): an int returned from a function declared '
        'double', () {
      final bundle = _bundle('gen140_$mode');
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('G140A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-28]", () async {
          expect(await _run(bundle, name), expected);
        });
      }
    });
  }

  // Dart refuses an int VALUE returned as `double` at compile time, so there
  // is no native answer (values.dart.txt says why).
  test(
    'G140A-16: an int value is widened like a literal [2026-12-28]',
    () async {
      expect(
        await _run(_bundle('gen140_values_parse_only'), 'intValues'),
        '7.0 true 3.0 true',
      );
    },
  );
}
