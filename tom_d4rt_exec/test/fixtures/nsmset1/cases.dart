// nsmset1 - an assignment through `dynamic` to a name no class, superclass,
// mixin or interface declares calls noSuchMethod, as native Dart does: with
// Object's noSuchMethod it throws NoSuchMethodError, with a declared or
// inherited one (interpreted or bridged) that method answers. Declared fields
// and setters are assigned as before.
//
// Every case function answers a string. tom_d4rt's
// `test/nsmset1_dynamic_setter_miss_test.dart` (and its port in tom_d4rt_exec)
// imports this file for native
// Dart's answers and runs it from source; tom_ast_generator's
// `tool/write_nsmset1_fixtures.dart` bundles it for tom_d4rt_ast's
// `test/runtime/nsmset1_dynamic_setter_miss_test.dart`.
//
// ignore_for_file: avoid_dynamic_calls, prefer_const_constructors, avoid_single_cascade_in_expression_statements, unnecessary_null_comparison, invalid_null_aware_operator

import 'sentinel.dart';

/// What [body] did: `completed`, `NoSuchMethodError`, or the
/// UnsupportedError's message.
String outcome(void Function() body) {
  try {
    body();
    return 'completed';
  } on NoSuchMethodError {
    return 'NoSuchMethodError';
  } on UnsupportedError catch (e) {
    return '${e.message}';
  }
}

String describe(Invocation i) {
  final kind = i.isSetter ? 'setter' : (i.isGetter ? 'getter' : 'method');
  return '$kind ${i.memberName} ${i.positionalArguments}';
}

/// Object's noSuchMethod.
class Plain {
  int x = 0;
  int get readOnly => 1;
}

/// Records every Invocation; a getter answers 10.
class Recorder {
  final List<String> seen = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    seen.add(describe(invocation));
    return invocation.isGetter ? 10 : null;
  }
}

class RecorderChild extends Recorder {}

mixin RecordingMixin {
  final List<String> seen = [];

  @override
  dynamic noSuchMethod(Invocation invocation) {
    seen.add(describe(invocation));
    return null;
  }
}

class WithRecordingMixin with RecordingMixin {}

/// noSuchMethod inherited from the bridged `Nsm1Sentinel`.
class Sentinel extends Nsm1Sentinel {}

mixin FieldMixin {
  int fromMixin = 0;
}

class Base {
  int inherited = 0;
}

class Fields extends Base with FieldMixin {
  Fields(this.formal);

  int formal;
  int own = 0;
  late int lateField;
  int _backing = 0;

  int get viaSetter => _backing;
  set viaSetter(int value) => _backing = value * 2;
}

// Object's noSuchMethod: NoSuchMethodError.

String objectWrite() => outcome(() {
  (Plain() as dynamic).other = 1;
});

String objectWriteGetterOnly() => outcome(() {
  (Plain() as dynamic).readOnly = 2;
});

String objectCascade() => outcome(() {
  (Plain() as dynamic)..other = 1;
});

String objectCompound() => outcome(() {
  (Plain() as dynamic).other += 1;
});

String objectNullAware() => outcome(() {
  final dynamic p = Plain();
  p?.other = 1;
});

/// The failed write stored nothing: the name still reads as missing.
String objectWriteThenRead() {
  final dynamic p = Plain();
  final write = outcome(() => p.other = 1);
  final read = outcome(() => p.other);
  return '$write; $read';
}

// A declared or inherited noSuchMethod answers.

String declaredWrite() {
  final r = Recorder();
  (r as dynamic).other = 5;
  return r.seen.join('; ');
}

String declaredCascade() {
  final r = Recorder();
  (r as dynamic)
    ..other = 1
    ..another = 2;
  return r.seen.join('; ');
}

String declaredCompound() {
  final r = Recorder();
  (r as dynamic).other += 1;
  return r.seen.join('; ');
}

String inheritedInterpreted() {
  final r = RecorderChild();
  (r as dynamic).other = 3;
  return r.seen.join('; ');
}

String fromMixin() {
  final r = WithRecordingMixin();
  (r as dynamic).other = 4;
  return r.seen.join('; ');
}

String bridgedSuperclass() => outcome(() {
  (Sentinel() as dynamic).other = 1;
});

// Declared members are assigned as before.

/// Bug-96b: `super.label` with no native super-object - the value is kept on
/// the instance and read back, not refused as an undeclared write.
class Labelled extends Nsm1Labelled {
  const Labelled({super.label});

  String describe() => 'label=$label';
}

String superParameterKept() => Labelled(label: 'a').describe();

String declaredMembers() {
  final f = Fields(1);
  final dynamic d = f;
  d.formal = 2;
  d.own = 3;
  d.lateField = 4;
  d.viaSetter = 5;
  d.fromMixin = 6;
  d.inherited = 7;
  return '${f.formal} ${f.own} ${f.lateField} ${f.viaSetter} '
      '${f.fromMixin} ${f.inherited}';
}

final Map<String, String Function()> cases = {
  'objectWrite': objectWrite,
  'objectWriteGetterOnly': objectWriteGetterOnly,
  'objectCascade': objectCascade,
  'objectCompound': objectCompound,
  'objectNullAware': objectNullAware,
  'objectWriteThenRead': objectWriteThenRead,
  'declaredWrite': declaredWrite,
  'declaredCascade': declaredCascade,
  'declaredCompound': declaredCompound,
  'inheritedInterpreted': inheritedInterpreted,
  'fromMixin': fromMixin,
  'bridgedSuperclass': bridgedSuperclass,
  'declaredMembers': declaredMembers,
  'superParameterKept': superParameterKept,
};
