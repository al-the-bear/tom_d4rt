// The cases of eqnull1: `==` and `!=` with a null operand on a class that
// overrides `bool operator ==(Object other)`. Dart never calls the override
// when either operand is null - `e1 == e2` is then `identical(e1, e2)` - so
// each case answers what native Dart answers. Tests import this file for
// those answers and interpret it for the interpreter's.

class Eq1Note {
  Eq1Note(this.id);

  final int id;

  /// Counts the calls, so a case can show the override was not reached.
  static int calls = 0;

  @override
  bool operator ==(Object other) {
    calls++;
    return other is Eq1Note && other.id == id;
  }

  @override
  int get hashCode => id;
}

/// A null the analyzer cannot see through.
Eq1Note? none() => null;

/// Some note the analyzer cannot see through.
Eq1Note? some(int id) => Eq1Note(id);

/// `a == null`, `a` a note.
String instanceEqualsNull() {
  Eq1Note.calls = 0;
  final a = some(1);
  return '${a == null} calls=${Eq1Note.calls}';
}

/// `null == a`, `a` a note.
String nullEqualsInstance() {
  Eq1Note.calls = 0;
  final a = some(1);
  return '${null == a} calls=${Eq1Note.calls}';
}

/// `a != null`, `a` a note.
String instanceNotEqualsNull() {
  Eq1Note.calls = 0;
  final a = some(1);
  return '${a != null} calls=${Eq1Note.calls}';
}

/// `a == b`, `b` null only at run time.
String instanceEqualsRuntimeNull() {
  Eq1Note.calls = 0;
  final Eq1Note a = Eq1Note(1);
  final Object? b = none();
  return '${a == b} calls=${Eq1Note.calls}';
}

/// `a != b`, `b` null only at run time.
String instanceNotEqualsRuntimeNull() {
  Eq1Note.calls = 0;
  final Eq1Note a = Eq1Note(1);
  final Object? b = none();
  return '${a != b} calls=${Eq1Note.calls}';
}

/// Both operands null at run time.
String bothNull() {
  Eq1Note.calls = 0;
  final a = none();
  final b = none();
  return '${a == b} ${a != b} calls=${Eq1Note.calls}';
}

/// The shape note_app's editor uses: `note == null || note.id != noteId`.
String guardThenCompare() {
  Eq1Note.calls = 0;
  final selected = none();
  final missing = selected == null || selected.id != 7;
  final present = some(7);
  final stays = present == null || present.id != 7;
  return '$missing $stays calls=${Eq1Note.calls}';
}

/// Control: two notes still compare through the override.
String overrideStillUsed() {
  Eq1Note.calls = 0;
  final equal = Eq1Note(1) == Eq1Note(1);
  final unequal = Eq1Note(1) != Eq1Note(2);
  return '$equal $unequal calls=${Eq1Note.calls}';
}

/// Every case by name, for the tests.
final Map<String, String Function()> cases = {
  'instanceEqualsNull': instanceEqualsNull,
  'nullEqualsInstance': nullEqualsInstance,
  'instanceNotEqualsNull': instanceNotEqualsNull,
  'instanceEqualsRuntimeNull': instanceEqualsRuntimeNull,
  'instanceNotEqualsRuntimeNull': instanceNotEqualsRuntimeNull,
  'bothNull': bothNull,
  'guardThenCompare': guardThenCompare,
  'overrideStillUsed': overrideStillUsed,
};
