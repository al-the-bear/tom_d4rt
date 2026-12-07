// ghissues90 (GitHub #33) - `await f(await g())` in an async function ran the
// inner call, then skipped the outer call `f` and its await.
//
// `await apply(await confirm(events), events); events.add('after');` answered
// `confirm,after` instead of `confirm,apply/receipt,after`. When the inner
// await resolved, the state machine took its value for the statement's own
// (outer) await and moved on; splitting the statement in two, or dropping the
// outer `await`, gave the right answer. The resumption now re-runs the
// statement when the await that resolved sits inside another await's operand,
// so the outer call runs and its await suspends for real. Two neighbours
// failed on the way:
// - a bridged constructor, a function expression and a callable object with an
//   await in their arguments threw a record-cast TypeError (their arguments
//   went through the evaluation that cannot hand a suspension up);
// - a `for` condition holding a call with an await in its arguments left the
//   loop after the first pass (the invocation branch claimed the resumption
//   before the for-condition re-entry).
//
// The cases are `test/fixtures/ghissues90/cases.dart`, imported here to give
// native Dart's answers and run from source by the interpreter: the issue's
// four shapes, every kind of invocation under the outer await (function,
// method, bridged and interpreted constructor, function expression,
// function-typed variable, callable object), two inner awaits, a nesting depth
// of three, and the shape in a return, an arrow body, a variable initializer,
// an assignment, an `if`, a `for`, a `while` and a `do` condition. The AST twin runs
// the same file as bundles:
// `tom_d4rt_ast/test/runtime/ghissues90_nested_await_outer_call_test.dart`.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues90/cases.dart' as native;

Future<Object?> _run(String name) async {
  final result = D4rt().execute(
    library: 'package:p/cases.dart',
    sources: {
      'package:p/cases.dart': File(
        'test/fixtures/ghissues90/cases.dart',
      ).readAsStringSync(),
    },
    name: name,
  );
  return result is Future ? await result : result;
}

void main() {
  group('ghissues90: an awaited call with an await in its arguments', () {
    test('GH90-00: native control - the issue\'s direct shape answers '
        'confirm,apply/receipt,after [2026-12-06]', () async {
      expect(await native.direct(), 'confirm,apply/receipt,after');
      expect(native.cases, hasLength(23));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('GH90-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-06]", () async {
        final expected = await nativeCase();
        expect(await _run(name), expected);
      });
    }
  });
}
