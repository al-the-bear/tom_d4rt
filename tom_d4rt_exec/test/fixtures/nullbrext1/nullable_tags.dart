// nullbrext1 - the native extensions on nullable on-types the cases call.
//
// Native Dart compiles `cases.dart` against this file; the interpreters get
// the three extensions as bridged extensions registered under
// `package:p/nullable_tags.dart` (`onTypeNullable: true` for the two on
// `T?`), in tom_d4rt's `test/nullbrext1_bridged_nullable_extension_test.dart`
// and tom_d4rt_ast's `test/runtime/nullbrext1_bridged_nullable_extension_test.dart`.
// tom_ast_generator's `tool/write_nullbrext1_fixtures.dart` resolves against
// it as a stub.

extension Nb1ObjectOrNull on Object? {
  String tag() => this == null ? 'null' : 'value';
  String get tagGetter => this == null ? 'null-get' : 'value-get';
}

extension Nb1StringOrNull on String? {
  String orEmpty() => this ?? '';
  int get lengthOrZero => this?.length ?? 0;
}

extension Nb1Object on Object {
  String strict() => 'strict';
}
