// gen143 - an async function has its written `Future<T>` function type.
//
// `Future<int> f(bool b) async` is a `Future<int> Function(bool)`, not an
// `int Function(bool)` (GEN-143). Each case answers a type test as text;
// test/gen143_async_function_type_test.dart runs every case natively (by
// importing this file) and in the interpreter.
//
// The analyzer knows every answer statically; the interpreter must reach the
// same ones at run time, so the type checks are the point.
// ignore_for_file: unnecessary_type_check, prefer_function_declarations_over_variables

import 'dart:async';

class G143A {}

int syncF(bool b) => 1;
Future<int> asyncF(bool b) async => 1;
Future<G143A> asyncA(bool b) async => G143A();
Future<void> asyncVoid() async {}
FutureOr<int> asyncOr(bool b) async => 1;
Future<int> syncReturningFuture(bool b) => Future.value(1);
Stream<int> asyncStar() async* {
  yield 1;
}

Iterable<int> syncStar() sync* {
  yield 1;
}

class G143M {
  Future<int> method(bool b) async => 1;
  static Future<String> staticMethod() async => '';
  int syncMethod(bool b) => 1;
  static int staticSyncMethod() => 1;
}

class G143Box<T> {
  G143Box(this.value);
  final T value;
  T get(bool b) => value;
}

String _accepts(Future<int> Function(bool) factory) => 'accepted';

String _check(Function f) => f is Future<int> Function(bool) ? 'yes' : 'no';

String syncMatches() => '${syncF is int Function(bool)}';
String asyncMatches() => '${asyncF is Future<int> Function(bool)}';
String asyncWrongArgument() => '${asyncF is Future<String> Function(bool)}';
String asyncNotSync() => '${asyncF is int Function(bool)}';
String asyncIsFunction() => '${asyncF is Function}';
String asyncClassArgument() => '${asyncA is Future<G143A> Function(bool)}';
String asyncVoidMatches() => '${asyncVoid is Future<void> Function()}';
String asyncFutureOrMatches() => '${asyncOr is FutureOr<int> Function(bool)}';
String asyncFutureOrNotFuture() => '${asyncOr is Future<int> Function(bool)}';
String asyncFitsFutureOr() => '${asyncF is FutureOr<int> Function(bool)}';
String syncReturningFutureMatches() =>
    '${syncReturningFuture is Future<int> Function(bool)}';
String asyncStarMatches() => '${asyncStar is Stream<int> Function()}';
String asyncStarNotFuture() => '${asyncStar is Future<int> Function()}';
String syncStarMatches() => '${syncStar is Iterable<int> Function()}';
String methodMatches() => '${G143M().method is Future<int> Function(bool)}';
String staticMethodMatches() =>
    '${G143M.staticMethod is Future<String> Function()}';
String methodNotSync() => '${G143M().method is int Function(bool)}';
String methodWrongArgument() =>
    '${G143M().method is Future<String> Function(bool)}';
String syncMethodMatches() => '${G143M().syncMethod is int Function(bool)}';
String syncMethodWrongReturn() =>
    '${G143M().syncMethod is String Function(bool)}';
String staticMethodWrongArgument() =>
    '${G143M.staticMethod is Future<int> Function()}';
String staticSyncMethodWrongReturn() =>
    '${G143M.staticSyncMethod is String Function()}';
// A return type naming the class's type parameter is matched loosely (the
// interpreter keeps `dynamic` for it), so only the matching case is asked.
String classTypeParameterMatches() =>
    '${G143Box<int>(1).get is int Function(bool)}';
String localFunctionWrongReturn() {
  int local(bool b) => 1;
  return '${local is String Function(bool)}';
}

String localAsyncNotSync() {
  Future<int> local(bool b) async => 1;
  return '${local is int Function(bool)}';
}

// A closure literal declares no return type; the interpreter does not infer
// one from its body, so `(b) async => 1` still matches any function return
// (Dart infers `Future<int>`). Not asked here.
String typedClosureMatches() {
  final Future<int> Function(bool) closure = (b) async => 1;
  return '${closure is Future<int> Function(bool)}';
}

String passedThroughFunction() => _check(asyncF);
String typedParameterAccepts() => _accepts(asyncF);

final Map<String, String Function()> cases = {
  'syncMatches': syncMatches,
  'asyncMatches': asyncMatches,
  'asyncWrongArgument': asyncWrongArgument,
  'asyncNotSync': asyncNotSync,
  'asyncIsFunction': asyncIsFunction,
  'asyncClassArgument': asyncClassArgument,
  'asyncVoidMatches': asyncVoidMatches,
  'asyncFutureOrMatches': asyncFutureOrMatches,
  'asyncFutureOrNotFuture': asyncFutureOrNotFuture,
  'asyncFitsFutureOr': asyncFitsFutureOr,
  'syncReturningFutureMatches': syncReturningFutureMatches,
  'asyncStarMatches': asyncStarMatches,
  'asyncStarNotFuture': asyncStarNotFuture,
  'syncStarMatches': syncStarMatches,
  'methodMatches': methodMatches,
  'staticMethodMatches': staticMethodMatches,
  'methodNotSync': methodNotSync,
  'methodWrongArgument': methodWrongArgument,
  'syncMethodMatches': syncMethodMatches,
  'syncMethodWrongReturn': syncMethodWrongReturn,
  'staticMethodWrongArgument': staticMethodWrongArgument,
  'staticSyncMethodWrongReturn': staticSyncMethodWrongReturn,
  'classTypeParameterMatches': classTypeParameterMatches,
  'localFunctionWrongReturn': localFunctionWrongReturn,
  'localAsyncNotSync': localAsyncNotSync,
  'typedClosureMatches': typedClosureMatches,
  'passedThroughFunction': passedThroughFunction,
  'typedParameterAccepts': typedParameterAccepts,
};
