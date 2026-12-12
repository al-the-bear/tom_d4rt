// nullbrext1 - a bridged extension on a nullable on-type (`on Object?`,
// `on String?`) applies to null, as native Dart does; one on `Object` does
// not. Every case function answers a string. tom_d4rt's
// `test/nullbrext1_bridged_nullable_extension_test.dart` (and its port in
// tom_d4rt_exec) imports this file for native Dart's answers and runs it from
// source; tom_ast_generator's `tool/write_nullbrext1_fixtures.dart` bundles it
// for tom_d4rt_ast's
// `test/runtime/nullbrext1_bridged_nullable_extension_test.dart`.
//
// ignore_for_file: avoid_dynamic_calls

import 'nullable_tags.dart';

String objectNullableOnNull() {
  Object? n;
  return '${n.tag()} ${n.tagGetter}';
}

String objectNullableOnValue() => '${3.tag()} ${'s'.tagGetter}';

String stringNullableOnNull() {
  String? s;
  return '[${s.orEmpty()}] ${s.lengthOrZero}';
}

String stringNullableOnValue() {
  String? s = 'abc';
  return '[${s.orEmpty()}] ${s.lengthOrZero}';
}

/// An extension on `Object` (not nullable) does not apply to null.
String objectNotOnNull() {
  try {
    (null as dynamic).strict();
    return 'called';
  } catch (_) {
    return 'threw';
  }
}

String objectOnValue() => 3.strict();

final Map<String, String Function()> cases = {
  'objectNullableOnNull': objectNullableOnNull,
  'objectNullableOnValue': objectNullableOnValue,
  'stringNullableOnNull': stringNullableOnNull,
  'stringNullableOnValue': stringNullableOnValue,
  'objectNotOnNull': objectNotOnNull,
  'objectOnValue': objectOnValue,
};
