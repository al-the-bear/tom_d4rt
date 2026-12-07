// ghissues92 (GitHub #13, setter follow-up) - an interface setter a class
// does not implement reaches the class's noSuchMethod (declared or inherited,
// interpreted or bridged) with a setter Invocation, as Dart's implicit
// noSuchMethod forwarder does.
//
// Every case function answers a string: what the access did (`completed`, the
// sentinel's UnsupportedError message, or the Invocations a recording
// noSuchMethod saw). tom_d4rt's
// `test/ghissues92_nosuchmethod_setter_forwarder_test.dart` imports this file
// for native Dart's answers and runs it from source; tom_ast_generator's
// `tool/write_ghissues92_fixtures.dart` bundles it for tom_d4rt_ast's
// `test/runtime/ghissues92_nosuchmethod_setter_forwarder_test.dart`.
//
// ignore_for_file: prefer_const_constructors, unnecessary_statements, avoid_single_cascade_in_expression_statements

import 'sentinel.dart';

abstract class Contract {
  String read();
  int get amount;
  set amount(int value);
}

/// The issue's class: the interface's members are answered by the
/// noSuchMethod inherited from the bridged `Gh92Sentinel`.
class Sentinel extends Gh92Sentinel implements Contract {}

/// What [body] did: `completed`, or the UnsupportedError's message.
String outcome(void Function() body) {
  try {
    body();
    return 'completed';
  } on UnsupportedError catch (e) {
    return '${e.message}';
  }
}

String describe(Invocation i) {
  final kind = i.isSetter ? 'setter' : (i.isGetter ? 'getter' : 'method');
  return '$kind ${i.memberName} ${i.positionalArguments}';
}

String methodRead() => outcome(() {
  Sentinel().read();
});

String getterRead() => outcome(() {
  Sentinel().amount;
});

String setterWrite() => outcome(() {
  Sentinel().amount = 1;
});

/// The getter runs first and refuses, so the setter is never reached.
String compoundWrite() => outcome(() {
  Sentinel().amount += 1;
});

String cascadeWrite() => outcome(() {
  Sentinel()..amount = 1;
});

String throughInterfaceType() => outcome(() {
  final Contract c = Sentinel();
  c.amount = 2;
});

abstract class Slot {
  int? get slot;
  set slot(int? value);
  int get amount;
  set amount(int value);
}

/// A noSuchMethod the interpreted class declares itself, recording every
/// Invocation; it answers 5 for the `amount` getter, null otherwise.
class Recorder implements Slot {
  final log = <String>[];

  @override
  dynamic noSuchMethod(Invocation i) {
    log.add(describe(i));
    return i.isGetter && i.memberName == Symbol('amount') ? 5 : null;
  }
}

String ownSetter() {
  final r = Recorder();
  r.amount = 1;
  return r.log.join('; ');
}

String ownCascadeNullAwareCompound() {
  final r = Recorder();
  r..amount = 2;
  r.slot ??= 3;
  r.amount += 1;
  return r.log.join('; ');
}

/// The assignment's value is the right-hand side, whatever noSuchMethod
/// answers.
String ownAssignmentValue() {
  final r = Recorder();
  final value = r.amount = 4;
  return '$value; ${r.log.join('; ')}';
}

class RecordingBase {
  final log = <String>[];

  @override
  dynamic noSuchMethod(Invocation i) {
    log.add(describe(i));
    return null;
  }
}

class InheritedRecorder extends RecordingBase implements Contract {}

String inheritedInterpretedSetter() {
  final r = InheritedRecorder();
  r.amount = 6;
  return r.log.join('; ');
}

abstract class Shape {
  int get width;
  set width(int value);
}

/// An abstract setter of the superclass is a forwarder too.
class Box extends Shape {
  final log = <String>[];

  @override
  dynamic noSuchMethod(Invocation i) {
    log.add(describe(i));
    return 0;
  }
}

String abstractSuperSetter() {
  final b = Box();
  b.width = 3;
  b..width = 4;
  return b.log.join('; ');
}

class Holder {
  int count = 0;
}

/// A field of an implemented class is an interface getter and setter.
class HolderSentinel extends Gh92Sentinel implements Holder {}

String interfaceFieldSetter() => outcome(() {
  HolderSentinel().count = 1;
});

abstract class SubContract implements Contract {}

class DeepSentinel extends Gh92Sentinel implements SubContract {}

String superInterfaceSetter() => outcome(() {
  DeepSentinel().amount = 2;
});

mixin Mode {
  set mode(int value);
}

class ModeSentinel extends Gh92Sentinel with Mode {}

String mixinAbstractSetter() => outcome(() {
  ModeSentinel().mode = 5;
});

/// Negative: a declared field implements the setter; noSuchMethod is not
/// asked.
class FieldSentinel extends Gh92Sentinel implements Contract {
  @override
  int amount = 0;
}

String declaredField() {
  final f = FieldSentinel();
  f.amount = 1;
  f.amount += 1;
  f..amount += 1;
  return '${f.amount}';
}

/// Negative: a declared setter is used.
class SetterSentinel extends Gh92Sentinel implements Contract {
  final log = <String>[];

  @override
  set amount(int value) => log.add('set $value');
}

String declaredSetter() {
  final s = SetterSentinel();
  s.amount = 7;
  s..amount = 8;
  return s.log.join('; ');
}

class FieldBase {
  int amount = 0;

  @override
  dynamic noSuchMethod(Invocation i) => null;
}

/// Negative: a field inherited from an interpreted superclass implements
/// the setter.
class FieldChild extends FieldBase implements Contract {}

String inheritedField() {
  final c = FieldChild();
  c.amount = 9;
  return '${c.amount}';
}

class WidthBase {
  final log = <String>[];

  set width(int value) => log.add('base set $value');
  int get width => 1;
  void touch() => log.add('base touch');
}

mixin AbstractWidth on WidthBase {
  @override
  set width(int value);
  @override
  int get width;
  @override
  void touch();
}

/// Negative: an abstract mixin member never hides the superclass's concrete
/// one.
class PlainWidth extends WidthBase with AbstractWidth {}

/// Negative: nor with a noSuchMethod - no forwarder replaces an inherited
/// implementation.
class ForwardingWidth extends WidthBase with AbstractWidth {
  @override
  dynamic noSuchMethod(Invocation i) {
    log.add(describe(i));
    return 0;
  }
}

String widthTrace(WidthBase target) {
  target.width = 3;
  target..width = 4;
  target.log.add('get ${target.width}');
  target.touch();
  return target.log.join('; ');
}

String abstractMixinOverConcreteSuper() => widthTrace(PlainWidth());

String abstractMixinOverConcreteSuperWithNoSuchMethod() =>
    widthTrace(ForwardingWidth());

/// Every case, by the name the interpreters run it under.
final Map<String, String Function()> cases = {
  'methodRead': methodRead,
  'getterRead': getterRead,
  'setterWrite': setterWrite,
  'compoundWrite': compoundWrite,
  'cascadeWrite': cascadeWrite,
  'throughInterfaceType': throughInterfaceType,
  'ownSetter': ownSetter,
  'ownCascadeNullAwareCompound': ownCascadeNullAwareCompound,
  'ownAssignmentValue': ownAssignmentValue,
  'inheritedInterpretedSetter': inheritedInterpretedSetter,
  'abstractSuperSetter': abstractSuperSetter,
  'interfaceFieldSetter': interfaceFieldSetter,
  'superInterfaceSetter': superInterfaceSetter,
  'mixinAbstractSetter': mixinAbstractSetter,
  'declaredField': declaredField,
  'declaredSetter': declaredSetter,
  'inheritedField': inheritedField,
  'abstractMixinOverConcreteSuper': abstractMixinOverConcreteSuper,
  'abstractMixinOverConcreteSuperWithNoSuchMethod':
      abstractMixinOverConcreteSuperWithNoSuchMethod,
};
