// objext1 - an extension on `Object` applies to every non-null value, one on
// `Object?` or `dynamic` to every value, and among the extensions that apply
// the most specific one wins: script instances, enum values, records and
// native values alike, interpreted and bridged extensions alike.
//
// Every receiver's static type is its runtime type (or `Object?` holding
// null), so Dart's choice by static type is the choice the interpreters make
// by runtime type. Every case function answers a string. tom_d4rt's
// `test/objext1_extension_on_object_test.dart` (and its port in
// tom_d4rt_exec) imports this file for native Dart's answers and runs it from
// source; tom_ast_generator's `tool/write_objext1_fixtures.dart` bundles it
// for tom_d4rt_ast's `test/runtime/objext1_extension_on_object_test.dart`.

import 'tagging.dart';

class Plain {}

class Box<T> {}

class Sub extends Box<int> {}

enum Colour { red }

/// Declared before the more specific ones, so the first match is the wrong
/// one wherever specificity is not applied.
extension ObjX on Object {
  String x() => 'obj';
  String get xg => 'obj-get';
}

extension NullableX on Object? {
  String y() => this == null ? 'y-null' : 'y';
  String get yg => this == null ? 'yg-null' : 'yg';
}

extension DynX on dynamic {
  String z() => 'z';
}

extension BoxX on Box {
  String x() => 'box';
}

extension IntX on int {
  String x() => 'int';
}

/// A script extension more specific than the bridged one of the same name.
extension BoxTag on Box {
  String bridgedTag() => 'box-tag';
}

extension on Object {
  String u() => 'obj-u';
}

extension on Sub {
  String u() => 'sub-u';
}

String _all(List<Object> values, String Function(Object) call) =>
    values.map(call).join(' ');

/// The reported shape: `Box().x()` through an extension on Object.
String onScriptInstance() => '${Plain().x()} ${Box().xg} ${Sub().xg}';

String onEnumValue() => '${Colour.red.x()} ${Colour.red.xg}';

String onRecord() => '${(1, 2).x()} ${(a: 1).xg}';

String onNative() => "${'s'.x()} ${2.5.x()} ${[1].xg}";

/// `x` on Box, Sub and int: the more specific extension wins.
String specificWins() => '${Box().x()} ${Sub().x()} ${3.x()}';

/// Unnamed extensions: the one on Sub wins on Sub, the one on Object elsewhere.
String unnamedSpecificWins() => '${Sub().u()} ${Box().u()} ${'s'.u()}';

String nullableOnValues() =>
    '${Box().y()} ${Colour.red.yg} ${(1,).y()} ${3.yg}';

String nullableOnNull() {
  Object? n;
  return '${n.y()} ${n.yg}';
}

String dynamicOnEverything() {
  Object? n;
  return '${Box().z()} ${Colour.red.z()} ${3.z()} ${n.z()}';
}

/// An extension on Object (not nullable) does not apply to null.
String objectNotOnNull() {
  try {
    (null as dynamic).x();
    return 'called';
  } catch (_) {
    return 'threw';
  }
}

/// Receivers no script extension of that name applies to (the list's static
/// type is Object, which an interpreter choosing by runtime type cannot see).
String bridgedOnObject() =>
    _all(<Object>[Plain(), Colour.red, (1, 2), 3, 's'], (v) => v.bridgedTag());

/// The bridged extension on `Object?`, on non-null values.
String bridgedNullableOnValues() =>
    _all(<Object>[Plain(), Colour.red, (1,), 3], (v) => v.bridgedOrNull());

/// The script extension on Box wins over the bridged one on Object.
String scriptSpecificOverBridged() =>
    '${Box().bridgedTag()} ${Sub().bridgedTag()} ${3.bridgedTag()}';

final Map<String, String Function()> cases = {
  'onScriptInstance': onScriptInstance,
  'onEnumValue': onEnumValue,
  'onRecord': onRecord,
  'onNative': onNative,
  'specificWins': specificWins,
  'unnamedSpecificWins': unnamedSpecificWins,
  'nullableOnValues': nullableOnValues,
  'nullableOnNull': nullableOnNull,
  'dynamicOnEverything': dynamicOnEverything,
  'objectNotOnNull': objectNotOnNull,
  'bridgedOnObject': bridgedOnObject,
  'bridgedNullableOnValues': bridgedNullableOnValues,
  'scriptSpecificOverBridged': scriptSpecificOverBridged,
};
