// constdecl1 - a collection literal in a const context is const, whether or
// not it is written `const`: a const declaration (top-level, static, local),
// a literal nested in a const literal, a const constructor's arguments, an
// enum constant's arguments, a const record. Growing it throws
// UnsupportedError in Dart.
//
// Not observable at run time, so not rowed here: an annotation's arguments
// (read only through reflection) and a const pattern's literal (only matched,
// never handed out).
//
// Every case function answers a string. tom_d4rt's
// `test/constdecl1_const_context_literals_test.dart` (and its port in
// tom_d4rt_exec) imports this file for native Dart's answers and runs it from
// source; tom_ast_generator's `tool/write_constdecl1_fixtures.dart` bundles it
// for tom_d4rt_ast's `test/runtime/constdecl1_const_context_literals_test.dart`.
//
// ignore_for_file: prefer_const_declarations, prefer_const_constructors, prefer_const_literals_to_create_immutables

String grow(void Function() f) {
  try {
    f();
    return 'grew';
  } on UnsupportedError {
    return 'unmodifiable';
  }
}

const List<int> topLevelList = [];
const Map<String, int> topLevelMap = {};
const Set<int> topLevelSet = {1};
const topLevelMapWithEntries = {'a': 1};
final List<int> topLevelFinalList = [];

class C {
  static const List<int> staticList = [];
  static const Set<int> staticSet = {};
}

class Box {
  final List<int> items;
  const Box(this.items);
}

enum E {
  a([1]);

  final List<int> items;
  const E(this.items);
}

String topLevelConstList() => grow(() => topLevelList.add(1));

String topLevelConstMap() => grow(() => topLevelMap['a'] = 1);

String topLevelConstSetWithElements() => grow(() => topLevelSet.add(2));

String topLevelConstMapWithEntries() =>
    grow(() => topLevelMapWithEntries['b'] = 2);

String staticConstList() => grow(() => C.staticList.add(1));

String staticConstSetFromBraces() => grow(() => C.staticSet.add(1));

String localConstList() {
  const List<int> l = [];
  return grow(() => l.add(1));
}

String localConstMap() {
  const Map<String, int> m = {};
  return grow(() => m['a'] = 1);
}

String nestedInConstLiteral() {
  final outer = const [<int>[]];
  return grow(() => outer[0].add(1));
}

String constConstructorArgument() {
  final box = const Box([]);
  return grow(() => box.items.add(1));
}

String enumConstantArgument() => grow(() => E.a.items.add(2));

String constRecordField() {
  final r = const (<int>[], 1);
  return grow(() => r.$1.add(1));
}

Map<String, int> _localConstMapInstance() {
  const Map<String, int> m = {};
  return m;
}

List<int> _localConstListInstance() {
  const List<int> l = [];
  return l;
}

String localConstMapIsCanonical() =>
    '${identical(_localConstMapInstance(), _localConstMapInstance())}';

String localConstListIsCanonical() =>
    '${identical(_localConstListInstance(), _localConstListInstance())}';

// Controls.
String explicitConstList() => grow(() => const <int>[].add(1));

String finalListGrows() => grow(() => topLevelFinalList.add(1));

String nonConstConstructorArgumentGrows() {
  final box = Box([]);
  return grow(() => box.items.add(1));
}

final Map<String, String Function()> cases = {
  'topLevelConstList': topLevelConstList,
  'topLevelConstMap': topLevelConstMap,
  'topLevelConstSetWithElements': topLevelConstSetWithElements,
  'topLevelConstMapWithEntries': topLevelConstMapWithEntries,
  'staticConstList': staticConstList,
  'staticConstSetFromBraces': staticConstSetFromBraces,
  'localConstList': localConstList,
  'localConstMap': localConstMap,
  'nestedInConstLiteral': nestedInConstLiteral,
  'constConstructorArgument': constConstructorArgument,
  'enumConstantArgument': enumConstantArgument,
  'constRecordField': constRecordField,
  'localConstMapIsCanonical': localConstMapIsCanonical,
  'localConstListIsCanonical': localConstListIsCanonical,
  'explicitConstList': explicitConstList,
  'finalListGrows': finalListGrows,
  'nonConstConstructorArgumentGrows': nonConstConstructorArgumentGrows,
};
