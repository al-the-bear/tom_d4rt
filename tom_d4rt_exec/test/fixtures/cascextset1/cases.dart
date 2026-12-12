// cascextset1 - a cascade section assigns through an extension setter, as a
// plain assignment does: a bridged extension's setter on a bridged class
// (`Cx1Gadget()..labelValue = 'x'`), a script extension's on a bridged class,
// and a script extension's on a script class. A setter the class declares
// itself still wins.
//
// Every case function answers a string. tom_d4rt's
// `test/cascextset1_cascade_extension_setter_test.dart` (and its port in
// tom_d4rt_exec) imports this file for native Dart's answers and runs it from
// source; tom_ast_generator's `tool/write_cascextset1_fixtures.dart` bundles
// it for tom_d4rt_ast's
// `test/runtime/cascextset1_cascade_extension_setter_test.dart`.
//
// ignore_for_file: avoid_single_cascade_in_expression_statements

import 'gadget.dart';

/// A script extension on the bridged class.
extension Cx1Script on Cx1Gadget {
  set tagValue(String v) => label = 'tag:$v';
}

class Cx1Box {
  int v = 1;
  int w = 0;
}

/// A script extension on a script class; `w` is the class's own and wins.
extension Cx1BoxExt on Cx1Box {
  int get ten => v * 10;
  set ten(int x) => v = x;
  set w(int x) => v = -1;
}

/// The reported shape: a bridged extension setter in a cascade.
String bridgedCascade() {
  final g = Cx1Gadget()
    ..labelValue = 'x'
    ..countValue = 3;
  return '${g.label} ${g.count}';
}

/// The null the report assigned.
String bridgedCascadeNull() {
  final g = Cx1Gadget()..labelValue = null;
  return '${g.label}';
}

/// A compound section reads the extension getter and writes its setter.
String bridgedCascadeCompound() {
  final g = Cx1Gadget()
    ..countValue = 2
    ..countValue += 5;
  return '${g.count}';
}

/// A cascade on an existing receiver, as a statement.
String bridgedCascadeStatement() {
  final g = Cx1Gadget();
  g
    ..labelValue = 's'
    ..countValue = 9;
  return '${g.label} ${g.count}';
}

/// The class's own setter in the same cascade.
String bridgedOwnSetter() {
  final g = Cx1Gadget()
    ..label = 'own'
    ..countValue = 1;
  return '${g.label} ${g.count}';
}

/// Control: the plain assignment.
String bridgedPlain() {
  final g = Cx1Gadget();
  g.labelValue = 'p';
  g.countValue += 4;
  return '${g.label} ${g.count}';
}

/// A script extension's setter on the bridged class.
String scriptExtensionOnBridged() {
  final g = Cx1Gadget()..tagValue = 'a';
  return '${g.label}';
}

/// Control: a script extension's setter on the bridged class, plainly.
String scriptExtensionOnBridgedPlain() {
  final g = Cx1Gadget();
  g.tagValue = 'b';
  return '${g.label}';
}

/// A script extension's setter on a script class, plain and compound.
String scriptExtensionOnScript() {
  // = 3: v 3; += 1: 30 + 1 -> v 31.
  final b = Cx1Box()
    ..ten = 3
    ..ten += 1;
  return '${b.v}';
}

/// The class's own field wins over the extension setter of its name.
String ownFieldWins() {
  final b = Cx1Box()..w = 5;
  return '${b.v} ${b.w}';
}

final Map<String, String Function()> cases = {
  'bridgedCascade': bridgedCascade,
  'bridgedCascadeNull': bridgedCascadeNull,
  'bridgedCascadeCompound': bridgedCascadeCompound,
  'bridgedCascadeStatement': bridgedCascadeStatement,
  'bridgedOwnSetter': bridgedOwnSetter,
  'bridgedPlain': bridgedPlain,
  'scriptExtensionOnBridged': scriptExtensionOnBridged,
  'scriptExtensionOnBridgedPlain': scriptExtensionOnBridgedPlain,
  'scriptExtensionOnScript': scriptExtensionOnScript,
  'ownFieldWins': ownFieldWins,
};
