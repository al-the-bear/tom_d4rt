// objext1 - a native extension on `Object` (and one on `Object?`), which the
// interpreters get as bridged extensions registered under
// `package:p/tagging.dart` with `onTypeName: 'Object'`: the generator writes
// the on-type's name, so an extension on `Object?` is registered as one on
// `Object` (tom_d4rt's `test/objext1_extension_on_object_test.dart`,
// tom_d4rt_ast's `test/runtime/objext1_extension_on_object_test.dart`).
// tom_ast_generator's `tool/write_objext1_fixtures.dart` resolves against it
// as a stub.

extension Ob1Tagging on Object {
  String bridgedTag() => 'bridged';
}

extension Ob1NullableTagging on Object? {
  String bridgedOrNull() => this == null ? 'bridged-null' : 'bridged-value';
}
