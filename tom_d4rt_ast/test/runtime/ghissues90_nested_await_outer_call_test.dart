// ghissues90/AST (GitHub #33) - `await f(await g())` in an async function,
// in the analyzer-free tree.
//
// `await apply(await confirm(events), events); events.add('after');` answered
// `confirm,after`: when the inner await resolved, the state machine took its
// value for the statement's own (outer) await and never called `apply`. The
// resumption now re-runs the statement when the await that resolved sits
// inside another await's operand. The same change lets a bridged constructor,
// a function expression and a callable object hand an await in their
// arguments up (they threw a record-cast TypeError), and re-enters a `for`
// condition holding a call with an await in its arguments (the loop ended
// after its first pass).
//
// The fixtures are tom_d4rt's `test/fixtures/ghissues90/cases.dart`, bundled
// by tom_ast_generator (`tool/write_ghissues90_fixtures.dart` there),
// parse-only and resolved. The expected values are native Dart's, which
// `tom_d4rt/test/ghissues90_nested_await_outer_call_test.dart` checks by
// importing the same file.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/ghissues90_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

/// Native Dart's answer for each case function (measured 2026-12-06).
const Map<String, String> _native = {
  'direct': 'confirm,apply/receipt,after',
  'directThenReturn': 'confirm,apply/receipt',
  'split': 'confirm,apply/receipt,after',
  'noOuterAwait': 'confirm,after,apply/receipt',
  'methodCall': 'confirm,post/receipt,after',
  'constructorCall': 'confirm,value/receipt,after',
  'functionExpression': 'confirm,fx/receipt,after',
  'functionVariable': 'confirm,apply/receipt,after',
  'interpretedConstructor': 'confirm,receipt/receipt,after',
  'callableObject': 'confirm,poster/receipt,after',
  'twoInner': 'confirm,second,apply2/receipt/two,after',
  'depthThree': 'c,b/c,a/b(c),a(b(c))',
  'depthThreeStatement': 'c,b/c,a/b(c),after',
  'inReturn': 'confirm,stamp/receipt,stamped/receipt',
  'inInitializer': 'confirm,stamp/receipt,stamped/receipt',
  'inAssignment': 'confirm,stamp/receipt,stamped/receipt',
  'inArrowBody': 'confirm,stamp/receipt,stamped/receipt',
  'inIf': 'confirm,check/receipt,then,after',
  'inFor': 'count,lt/0/2,body/0,count,lt/1/2,body/1,count,lt/2/2,after',
  'inWhile': 'count,lt/0/2,body/0,count,lt/1/2,body/1,count,lt/2/2,after',
  'inDoWhile': 'body/0,count,lt/1/2,body/1,count,lt/2/2,after',
  'inForSyncCall':
      'count,below/0/2,body/0,count,below/1/2,body/1,count,below/2/2,after',
  'inWhileSyncCall':
      'count,below/0/2,body/0,count,below/1/2,body/1,count,below/2/2,after',
};

void main() {
  test('GH90A-00: both bundles name every case function the expected answers '
      'list [2026-12-06]', () {
    expect(_native, hasLength(23));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/ghissues90_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('ghissues90/AST ($mode): an awaited call with an await in its '
        'arguments', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('GH90A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-06]", () async {
          final runner = D4rtRunner();
          try {
            final result = runner.executeBundle(bundle, name: name);
            expect(result is Future ? await result : result, expected);
          } finally {
            runner.dispose();
          }
        });
      }
    });
  }
}
