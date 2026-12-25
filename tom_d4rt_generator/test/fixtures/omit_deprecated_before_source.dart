// The generator bridges this source as a library written before Dart 3.14's
// private named initializing formals would write it, so its constructors keep
// the `Type x` + `_x = x` form.
// ignore_for_file: prefer_initializing_formals

// Fixture for omit_deprecated_before_test.dart (02_flutterm4).
//
// The deprecation messages follow Flutter's form ("This feature was deprecated
// after vX.Y.Z[-pre]."), which is what `omitDeprecatedBefore` reads. The
// shape of `PointerGate` is Flutter 3.47's `IgnorePointer`: an optional named
// constructor parameter, a getter and a setter of one deprecated property.
// ignore_for_file: unused_field

class PointerGate {
  PointerGate({
    this.ignoring = true,
    @Deprecated(
      'Use something else instead. '
      'This feature was deprecated after v3.8.0-12.0.pre.',
    )
    bool? oldSemanticsFlag,
    @Deprecated(
      'Use the other parameter. '
      'This feature was deprecated after v3.30.0-0.1.pre.',
    )
    int? newerHint,
    @Deprecated('Will go away some day.') String? unversionedHint,
  }) : _oldSemanticsFlag = oldSemanticsFlag;

  bool ignoring;

  @Deprecated(
    'Use something else instead. '
    'This feature was deprecated after v3.8.0-12.0.pre.',
  )
  bool? get oldSemanticsFlag => _oldSemanticsFlag;
  bool? _oldSemanticsFlag;

  // As in Flutter, only the getter carries the annotation; the setter of the
  // same property is deprecated (and removed) with it.
  set oldSemanticsFlag(bool? value) => _oldSemanticsFlag = value;

  @Deprecated(
    'Use stableMethod instead. '
    'This feature was deprecated after v3.3.0.',
  )
  void ancientMethod() {}

  @Deprecated(
    'Use stableMethod instead. '
    'This feature was deprecated after v3.9.0-1.0.pre.',
  )
  void cutoffPrereleaseMethod() {}

  @Deprecated(
    'Use stableMethod instead. '
    'This feature was deprecated after v3.30.0.',
  )
  void newerMethod() {}

  @Deprecated('Use stableMethod instead.')
  void unversionedMethod() {}

  void stableMethod() {}
}

/// Inherits [PointerGate.oldSemanticsFlag] and [PointerGate.ancientMethod].
class SliverPointerGate extends PointerGate {
  SliverPointerGate({super.ignoring});
}

class StrictGate {
  StrictGate({
    @Deprecated(
      'Required, so it cannot be left out. '
      'This feature was deprecated after v3.8.0.',
    )
    required int requiredOldValue,
  }) : _value = requiredOldValue;

  final int _value;
}

@Deprecated(
  'Use PointerGate instead. '
  'This feature was deprecated after v3.7.0-0.0.pre.',
)
class AncientGate {
  AncientGate();
}
