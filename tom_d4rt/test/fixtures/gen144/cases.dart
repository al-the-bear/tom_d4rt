// gen144 - a native function value has its Dart function type (GEN-144).
//
// A native function value (a closure a bridged API returns, a tear-off of a
// bridged or stdlib function) answered false to `is <function type>`, inline
// or through a typedef, where Dart answers true. Each case answers as text;
// test/gen144_native_function_value_type_test.dart runs every case natively
// (by importing this file) and in the interpreter.
//
// The analyzer knows every answer statically; the interpreter must reach the
// same ones at run time, so the type checks are the point.
// ignore_for_file: unnecessary_type_check

import 'holder.dart';

typedef G144Cmp = int Function(Comparable, Comparable);
typedef G144Same = bool Function(Object?, Object?);

int scriptCompare(Comparable a, Comparable b) => 0;

void scriptTap() {}

String _takesTap(G144Tap tap) => 'accepted';
String _takesPair(G144Pair pair) => 'accepted';
String _takesInline(int Function(Comparable, Comparable) compare) => 'accepted';

final _holder = G144Holder();

String closureIsFunction() => '${_holder.tap is Function}';
String closureMatchesInline() => '${_holder.tap is void Function()}';
String closureNotInline() => '${_holder.tap is void Function(int)}';
String closureMatchesBridgedTypedef() => '${_holder.tap is G144Tap}';
String closureNotBridgedTypedef() => '${_holder.tap is G144Pair}';
String compareMatchesInline() =>
    '${_holder.compare is int Function(Comparable, Comparable)}';
String compareWrongReturn() =>
    '${_holder.compare is String Function(Comparable, Comparable)}';
String compareWrongArity() => '${_holder.compare is int Function(Comparable)}';
String compareMatchesScriptTypedef() => '${_holder.compare is G144Cmp}';
String compareMatchesBridgedTypedef() => '${_holder.compare is G144Pair}';
String sameMatchesScriptTypedef() => '${_holder.same is G144Same}';
String sameWrongReturn() => '${_holder.same is int Function(Object?, Object?)}';
String labelledMatches() =>
    '${_holder.labelled is String Function(int, {required String label})}';
String labelledWrongNamed() =>
    '${_holder.labelled is String Function(int, {required String name})}';
String staticTearOffMatches() {
  const compare = Comparable.compare;
  return '${compare is int Function(Comparable, Comparable)}';
}

String staticTearOffWrongReturn() {
  const compare = Comparable.compare;
  return '${compare is String Function(Comparable, Comparable)}';
}

String identicalMatches() => '${identical is G144Same}';
String identicalWrongReturn() =>
    '${identical is int Function(Object?, Object?)}';
String scriptMatches() =>
    '${scriptCompare is int Function(Comparable, Comparable)}';
// A `void Function()` is a type, not "untyped": it fails a function type
// with a parameter.
String scriptVoidNotUnary() => '${scriptTap is void Function(int)}';
String typedParameterBridgedTypedef() => _takesTap(_holder.tap);
String typedParameterPairTypedef() => _takesPair(_holder.compare);
String typedParameterInline() => _takesInline(_holder.compare);

final Map<String, String Function()> cases = {
  'closureIsFunction': closureIsFunction,
  'closureMatchesInline': closureMatchesInline,
  'closureNotInline': closureNotInline,
  'closureMatchesBridgedTypedef': closureMatchesBridgedTypedef,
  'closureNotBridgedTypedef': closureNotBridgedTypedef,
  'compareMatchesInline': compareMatchesInline,
  'compareWrongReturn': compareWrongReturn,
  'compareWrongArity': compareWrongArity,
  'compareMatchesScriptTypedef': compareMatchesScriptTypedef,
  'compareMatchesBridgedTypedef': compareMatchesBridgedTypedef,
  'sameMatchesScriptTypedef': sameMatchesScriptTypedef,
  'sameWrongReturn': sameWrongReturn,
  'labelledMatches': labelledMatches,
  'labelledWrongNamed': labelledWrongNamed,
  'staticTearOffMatches': staticTearOffMatches,
  'staticTearOffWrongReturn': staticTearOffWrongReturn,
  'identicalMatches': identicalMatches,
  'identicalWrongReturn': identicalWrongReturn,
  'scriptMatches': scriptMatches,
  'scriptVoidNotUnary': scriptVoidNotUnary,
  'typedParameterBridgedTypedef': typedParameterBridgedTypedef,
  'typedParameterPairTypedef': typedParameterPairTypedef,
  'typedParameterInline': typedParameterInline,
};
