// ghissues92 (GitHub #13, setter follow-up) - the native class the cases
// extend. Serverpod's `UndefinedSentinel`, reduced: its noSuchMethod refuses
// every member and names the Invocation it was given (kind, member name,
// positional arguments), so a test sees exactly which forwarder ran.
//
// Native Dart compiles `cases.dart` against this file; the interpreters get it
// as a bridged class registered under the library URI `package:p/sentinel.dart`
// (tom_d4rt's `test/ghissues92_nosuchmethod_setter_forwarder_test.dart`,
// tom_d4rt_ast's `test/runtime/ghissues92_nosuchmethod_setter_forwarder_test.dart`,
// which declares the same class), and tom_ast_generator's
// `tool/write_ghissues92_fixtures.dart` resolves against it as a stub.

abstract class Gh92Sentinel {
  const Gh92Sentinel();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('sentinel: ${_describe(invocation)}');
}

class Gh92NativeSentinel extends Gh92Sentinel {
  const Gh92NativeSentinel();
}

String _describe(Invocation i) {
  final kind = i.isSetter ? 'setter' : (i.isGetter ? 'getter' : 'method');
  return '$kind ${i.memberName} ${i.positionalArguments}';
}
