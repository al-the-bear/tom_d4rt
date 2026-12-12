// cascextset1 - the native class and the extension the cases assign through.
//
// Native Dart compiles `cases.dart` against this file; the interpreters get
// `Cx1Gadget` as a bridged class and `Cx1GadgetSetters` as a bridged
// extension registered under `package:p/gadget.dart` (tom_d4rt's
// `test/cascextset1_cascade_extension_setter_test.dart`, tom_d4rt_ast's
// `test/runtime/cascextset1_cascade_extension_setter_test.dart`), and
// tom_ast_generator's `tool/write_cascextset1_fixtures.dart` resolves
// against it as a stub.

class Cx1Gadget {
  String? label = 'unset';
  int count = 0;
}

extension Cx1GadgetSetters on Cx1Gadget {
  set labelValue(String? v) => label = v;

  int get countValue => count;
  set countValue(int v) => count = v;
}
