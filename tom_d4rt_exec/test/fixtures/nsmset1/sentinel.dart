// nsmset1 - the native class the cases extend: its noSuchMethod refuses every
// member and names the Invocation it was given, so a test sees which member
// reached it.
//
// Native Dart compiles `cases.dart` against this file; the interpreters get it
// as a bridged class registered under `package:p/sentinel.dart` (tom_d4rt's
// `test/nsmset1_dynamic_setter_miss_test.dart`, tom_d4rt_ast's
// `test/runtime/nsmset1_dynamic_setter_miss_test.dart`), and
// tom_ast_generator's `tool/write_nsmset1_fixtures.dart` resolves against it
// as a stub.

abstract class Nsm1Sentinel {
  const Nsm1Sentinel();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('sentinel: ${_describe(invocation)}');
}

class Nsm1NativeSentinel extends Nsm1Sentinel {
  const Nsm1NativeSentinel();
}

String _describe(Invocation i) {
  final kind = i.isSetter ? 'setter' : (i.isGetter ? 'getter' : 'method');
  return '$kind ${i.memberName} ${i.positionalArguments}';
}

/// A bridged class the interpreters get WITHOUT a constructor adapter, so a
/// script subclass has no native super-object - as with a Flutter
/// `StatelessWidget` - and keeps its `super.label` value itself (Bug-96b).
abstract class Nsm1Labelled {
  const Nsm1Labelled({this.label});

  final String? label;
}
