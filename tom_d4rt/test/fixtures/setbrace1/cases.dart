// setbrace1 - `{}` is a set wherever the declared type it initializes or is
// assigned to is a `Set` (Dart's context-type rule): top-level variables,
// static fields, late variables, parameter defaults, and later assignments to
// them. Instance fields and locals had it already (ghissues77, SCE103).
//
// Every case function answers a string. tom_d4rt's
// `test/setbrace1_set_from_braces_test.dart` (and its port in tom_d4rt_exec)
// imports this file for native Dart's answers and runs it from source;
// tom_ast_generator's `tool/write_setbrace1_fixtures.dart` bundles it for
// tom_d4rt_ast's `test/runtime/setbrace1_set_from_braces_test.dart`.
//
// ignore_for_file: prefer_final_fields, prefer_const_declarations, unnecessary_type_check, prefer_collection_literals, unnecessary_late

String describe(Object? s) =>
    '${s is Set<int>} ${s is Map} ${s is Set ? s.length : '-'}';

Set<int> topLevel = {};
final Set<int> topLevelFinal = {};
const Set<int> topLevelConst = {};
Set<int>? topLevelNullable = {};
late Set<int> topLevelLate = {};
Set<int> topLevelAssigned = {1};

class C {
  static Set<int> staticField = {};
  static final Set<int> staticFinal = {};
  static const Set<int> staticConst = {};
  static Set<int>? staticNullable = {};
  static late Set<int> staticLate = {};
  static Set<int> staticAssigned = {1};

  Set<int> instanceField = {};
}

String positionalDefault([Set<int> s = const {}]) => describe(s);
String namedDefault({Set<int> s = const {}}) => describe(s);
String nullableDefault([Set<int>? s = const {}]) => describe(s);

String topLevelVariable() {
  topLevel.add(1);
  return describe(topLevel);
}

String topLevelFinalVariable() => describe(topLevelFinal);

String topLevelConstVariable() => describe(topLevelConst);

String topLevelNullableVariable() => describe(topLevelNullable);

String topLevelLateVariable() {
  topLevelLate.add(2);
  return describe(topLevelLate);
}

String topLevelAssignment() {
  topLevelAssigned = {};
  topLevelAssigned.add(3);
  return describe(topLevelAssigned);
}

String staticFieldCase() {
  C.staticField.add(1);
  return describe(C.staticField);
}

String staticFinalCase() => describe(C.staticFinal);

String staticConstCase() => describe(C.staticConst);

String staticNullableCase() => describe(C.staticNullable);

String staticLateCase() => describe(C.staticLate);

String staticAssignment() {
  C.staticAssigned = {};
  C.staticAssigned.add(4);
  return describe(C.staticAssigned);
}

String positionalDefaultCase() => positionalDefault();

String namedDefaultCase() => namedDefault();

String nullableDefaultCase() => nullableDefault();

/// An explicit `const {}` default stays unmodifiable as a set. (A const
/// DECLARATION's literal, `static const Set<int> s = {};`, is mutable in the
/// interpreters for lists and maps too: todo constdecl1.)
String constDefaultCannotGrow([Set<int> s = const {}]) {
  try {
    s.add(1);
    return 'grew';
  } on UnsupportedError {
    return 'unmodifiable';
  }
}

String constDefaultCase() => constDefaultCannotGrow();

/// A default binds like a field initializer: an int widens to `double`.
String doubleDefault([double d = 1]) => '${d is double} $d';

String doubleDefaultCase() => doubleDefault();

String lateLocal() {
  late Set<int> s = {};
  s.add(5);
  return describe(s);
}

/// Controls that worked before (ghissues77, SCE103).
String instanceFieldCase() => describe(C().instanceField);

String localCase() {
  final Set<int> s = {};
  return describe(s);
}

String localAssignment() {
  Set<int> s = {1};
  s = {};
  return describe(s);
}

/// `{}` for a declared Map stays a map, and an untyped `{}` too.
String mapControl() {
  final Map<int, int> m = {};
  final untyped = {};
  return '${m is Map<int, int>} ${untyped is Map}';
}

final Map<String, String Function()> cases = {
  'topLevelVariable': topLevelVariable,
  'topLevelFinalVariable': topLevelFinalVariable,
  'topLevelConstVariable': topLevelConstVariable,
  'topLevelNullableVariable': topLevelNullableVariable,
  'topLevelLateVariable': topLevelLateVariable,
  'topLevelAssignment': topLevelAssignment,
  'staticFieldCase': staticFieldCase,
  'staticFinalCase': staticFinalCase,
  'staticConstCase': staticConstCase,
  'staticNullableCase': staticNullableCase,
  'staticLateCase': staticLateCase,
  'staticAssignment': staticAssignment,
  'positionalDefaultCase': positionalDefaultCase,
  'namedDefaultCase': namedDefaultCase,
  'nullableDefaultCase': nullableDefaultCase,
  'constDefaultCase': constDefaultCase,
  'doubleDefaultCase': doubleDefaultCase,
  'lateLocal': lateLocal,
  'instanceFieldCase': instanceFieldCase,
  'localCase': localCase,
  'localAssignment': localAssignment,
  'mapControl': mapControl,
};
