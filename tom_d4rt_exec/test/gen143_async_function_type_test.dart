// gen143 - an async function has its written `Future<T>` function type.
//
// In Dart `Future<int> f(bool b) async` is a `Future<int> Function(bool)`. The
// interpreter answered `f is Future<int> Function(bool)` false and
// `f is int Function(bool)` true (GEN-143 in
// tom_d4rt_flutter_ast/doc/interpreter_issues.md): an async function's
// declared type is recorded as the inner `T` its returns are checked against,
// and its function type was built from that, and a function type annotation
// dropped its return type's arguments (`FutureOr` was not found at all). Now
// the function type wraps `T` back as written (`Future`, `FutureOr`, `Stream`
// for `async*`), an annotation's `Future<T>` / `FutureOr<T>` / `Stream<T>`
// return keeps its argument, and `X` fits `FutureOr<T>` as a `T` or a
// `Future<T>`. The cases are `test/fixtures/gen143/cases.dart`; native
// Dart's answers come from importing it. The same in tom_d4rt_exec
// (test/gen143_async_function_type_test.dart), which runs tom_d4rt_ast.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/gen143/cases.dart' as native;

const _cases = 'package:p/cases.dart';

Object? _run(String name) => D4rt().execute(
  library: _cases,
  sources: {_cases: File('test/fixtures/gen143/cases.dart').readAsStringSync()},
  name: name,
);

void main() {
  group('gen143: an async function has its written function type', () {
    test('G143-00: native control - the cases answer as Dart does '
        '[2026-12-28]', () {
      expect(native.asyncMatches(), 'true');
      expect(native.asyncNotSync(), 'false');
      expect(native.asyncFutureOrNotFuture(), 'false');
      expect(native.cases, hasLength(19));
    });

    var n = 0;
    for (final MapEntry(key: name, value: nativeCase) in native.cases.entries) {
      n++;
      test('G143-${n.toString().padLeft(2, '0')}: $name answers native '
          "Dart's result [2026-12-28]", () {
        expect(_run(name), nativeCase());
      });
    }
  });
}
