import 'bridge/bridged_types.dart';

/// Common interface for types defined at runtime (interpreted or bridged).
abstract class RuntimeType {
  /// The name of the type.
  String get name;

  /// Checks if this type is a subtype of [other].
  bool isSubtypeOf(RuntimeType other, {Object? value});
}

/// True for the names that denote a TOP TYPE — one every value inhabits.
///
/// `dynamic`, `Object`, `Object?` and `void`. Treating them as "matches
/// anything" keeps a comparison permissive exactly where Dart's own
/// assignability is permissive, which matters most on annotations the
/// interpreter can only resolve coarsely.
///
/// **One predicate, so the implementations cannot disagree.** Every
/// implementation of [RuntimeType] answers the question `X <: <top>` through
/// it: `true` for all of `Object` / `dynamic` / `void`, for a
/// [NamedRuntimeType] target as for a `BridgedClass` — including `Object`, the
/// sentinel this very file documents as how `dynamic` is spelled when a
/// richer type object is unavailable. A private copy per implementation is how
/// one of them comes to answer `true` only for a `BridgedClass` named `Object`.
///
/// `Object?` is included although no implementation is known to spell it: a
/// type whose name is literally `Object?` can only be the nullable top type, so
/// admitting it cannot be wrong, and omitting it would be the next asymmetry.
bool isTopTypeName(String n) =>
    n == 'dynamic' || n == 'Object' || n == 'Object?' || n == 'void';

/// Deprecated spelling kept for the structural helpers below, which read better
/// with the old name at their call sites.
bool _isWildcardTypeName(String n) => isTopTypeName(n);

/// Structural field/parameter compatibility used by [FunctionRuntimeType] and
/// [RecordRuntimeType]. Independent of the concrete [RuntimeType] class so it
/// works uniformly across bridged classes, named sentinels, and nested
/// function/record types (where the concrete `isSubtypeOf` implementations do
/// not know about each other).
bool _runtimeTypeCompatible(RuntimeType sub, RuntimeType sup) {
  if (_isWildcardTypeName(sub.name) || _isWildcardTypeName(sup.name)) {
    return true;
  }
  // A field written `T?` admits `Null` and what `T` admits; a
  // nullable type is a subtype of a non-nullable one only through a top type.
  if (sup is NullableRuntimeType) {
    if (sub.name == 'Null') return true;
    return _runtimeTypeCompatible(
      sub is NullableRuntimeType ? sub.inner : sub,
      sup.inner,
    );
  }
  if (sub is NullableRuntimeType) return sub.isSubtypeOf(sup);
  if (sub.name == sup.name) return true;
  // A raw type whose arguments were not recorded (a sync function declared
  // `Future<int>` keeps `Future`) fits an applied type of the same base, as it
  // did before function types kept their return's arguments (GEN-143).
  if (sup is AppliedRuntimeType &&
      sub is! AppliedRuntimeType &&
      sub.name == sup.baseType.name) {
    return true;
  }
  if (_isFutureOrOf(sup) && !_isFutureOrOf(sub)) {
    return _fitsFutureOr(sub, (sup as AppliedRuntimeType).typeArguments.single);
  }
  return sub.isSubtypeOf(sup);
}

/// Whether [type] is `FutureOr<T>`.
bool _isFutureOrOf(RuntimeType type) =>
    type is AppliedRuntimeType &&
    type.baseType.name == 'FutureOr' &&
    type.typeArguments.length == 1;

/// GEN-143: `X` is a `FutureOr<T>` when it is a `T` or a `Future<T>`; a raw
/// `Future` (its argument not recorded) is taken to fit.
bool _fitsFutureOr(RuntimeType sub, RuntimeType t) {
  if (_runtimeTypeCompatible(sub, t)) return true;
  if (sub is AppliedRuntimeType && sub.baseType.name == 'Future') {
    return sub.typeArguments.length != 1 ||
        _runtimeTypeCompatible(sub.typeArguments.single, t);
  }
  return sub.name == 'Future';
}

/// A type written with `?` where the type is part of a structural type — a
/// record field such as the `int?` of `(String, int?)`.
///
/// The resolvers return the class a name stands for, without the
/// annotation's `?` (callers that check a binding read `question` themselves),
/// so a record's nullable field became non-nullable and refused `null`. A
/// record field has no caller of its own to read it, so the record type
/// carries it.
class NullableRuntimeType implements RuntimeType {
  /// The type without the `?`.
  final RuntimeType inner;

  const NullableRuntimeType(this.inner);

  @override
  String get name => '${inner.name}?';

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (other is NullableRuntimeType) {
      return _runtimeTypeCompatible(inner, other.inner);
    }
    return _isWildcardTypeName(other.name);
  }

  /// Structural, as Dart's `Type ==` - `List<String?>` built in
  /// two places is one type.
  @override
  bool operator ==(Object other) =>
      other is NullableRuntimeType && other.inner == inner;

  @override
  int get hashCode => Object.hash(NullableRuntimeType, inner);

  @override
  String toString() => name;
}

/// A minimal, self-contained [RuntimeType] identified purely by name. Used as a
/// sentinel for `dynamic` return/parameter types when a richer type object is
/// unavailable, and as a fallback for parameter types the resolver cannot map
/// to a concrete class.
class NamedRuntimeType implements RuntimeType {
  @override
  final String name;

  const NamedRuntimeType(this.name);

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (_isWildcardTypeName(name) || _isWildcardTypeName(other.name)) {
      return true;
    }
    return name == other.name;
  }

  @override
  String toString() => name;
}

/// Runtime model of a function type such as `int Function(String, [double])` or
/// `void Function({int count})`. Subtyping is structural: return type
/// covariant, parameters contravariant, arities and named-parameter shape must
/// line up.
class FunctionRuntimeType implements RuntimeType {
  final RuntimeType returnType;
  final List<RuntimeType> positionalParameterTypes;
  final List<RuntimeType> optionalPositionalParameterTypes;
  final Map<String, RuntimeType> namedParameterTypes;

  const FunctionRuntimeType({
    required this.returnType,
    this.positionalParameterTypes = const [],
    this.optionalPositionalParameterTypes = const [],
    this.namedParameterTypes = const {},
  });

  /// A function type with no declared shape — used as the default for callables
  /// whose parameter/return annotations could not be resolved. It matches any
  /// other function type.
  factory FunctionRuntimeType.untyped() =>
      const FunctionRuntimeType(returnType: NamedRuntimeType('dynamic'));

  // `dynamic` alone: a `void Function()` is a type, not the absence of one
  // (GEN-144: a host closure `() {}` matched `void Function(int)`).
  bool get _isUntyped =>
      returnType.name == 'dynamic' &&
      positionalParameterTypes.isEmpty &&
      optionalPositionalParameterTypes.isEmpty &&
      namedParameterTypes.isEmpty;

  @override
  String get name {
    final params = <String>[
      ...positionalParameterTypes.map((t) => t.name),
      if (optionalPositionalParameterTypes.isNotEmpty)
        '[${optionalPositionalParameterTypes.map((t) => t.name).join(', ')}]',
      if (namedParameterTypes.isNotEmpty)
        '{${namedParameterTypes.entries.map((e) => '${e.value.name} ${e.key}').join(', ')}}',
    ];
    return '${returnType.name} Function(${params.join(', ')})';
  }

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (other is FunctionRuntimeType) {
      // An untyped function type matches any function and vice-versa.
      if (_isUntyped || other._isUntyped) return true;
      // Return type is covariant.
      if (!_runtimeTypeCompatible(returnType, other.returnType)) return false;
      // Required positional parameters must line up 1:1 (contravariant).
      if (positionalParameterTypes.length !=
          other.positionalParameterTypes.length) {
        return false;
      }
      for (var i = 0; i < positionalParameterTypes.length; i++) {
        if (!_runtimeTypeCompatible(
          other.positionalParameterTypes[i],
          positionalParameterTypes[i],
        )) {
          return false;
        }
      }
      // Named parameters: every named parameter the supertype declares must be
      // present here with a contravariant-compatible type.
      for (final entry in other.namedParameterTypes.entries) {
        final mine = namedParameterTypes[entry.key];
        if (mine == null) return false;
        if (!_runtimeTypeCompatible(entry.value, mine)) return false;
      }
      return true;
    }
    // GEN-125 — a function TYPEDEF is bridged as
    // `BridgedClass(nativeType: Function, name: typedef.name)`, so its name is
    // `VoidCallback`, never `Function`. The name is the one property of that
    // bridge deliberately not `Function`, so the nominal test below can
    // never match one, and on its own it would refuse every Flutter callback:
    //
    //     type 'dynamic Function()' is not a subtype of type 'VoidCallback?'
    //
    // Ask what the bridge IS rather than what it is called. This subsumes the
    // nominal test — `dart:core`'s own `Function` bridge carries
    // `nativeType: Function` too — and because the argument check, the return
    // check and `is`/`as` all route through here, one rule repairs all three.
    //
    // WHY THIS FILE MAY KNOW ABOUT `BridgedClass`, given that it is the
    // interface file everything else depends on: it knows already. The line
    // below is a STRING GUESS about how bridges are named, which is the same
    // coupling in its worst form. Replacing a guess about an implementor with
    // a typed question to it removes knowledge from this file rather than
    // adding it.
    //
    // Arity-blind where the bridge carries no signature, exactly as the
    // nominal test it subsumes is: a bridged typedef without one carries
    // `nativeType: Function` and nothing else, so there is no signature to
    // check a closure against, and the posture is the documented one — be
    // permissive rather than reject working callbacks.
    if (other is BridgedClass && other.nativeType == Function) {
      // When the bridge carries the typedef's positional arity, a
      // callable that PROVABLY cannot be invoked is refused here instead of
      // throwing later at the call, with a message that names neither the
      // parameter nor the typedef.
      //
      // The rule is deliberately the conservative one. Only the typedef's
      // REQUIRED count is checked: that is the one invocation shape it
      // guarantees, and rejecting on a possibility is how a working callback
      // gets refused. Optional positionals on the callable side count toward
      // what it can accept, so `(a, [b]) {}` serves a one-argument typedef.
      //
      // No arity means no opinion — the arity-blind acceptance above. A
      // `.b.dart` generated without signatures is in that state.
      final required = other.typedefRequiredPositional;
      if (required == null) return true;
      final minAccepted = positionalParameterTypes.length;
      final maxAccepted = minAccepted + optionalPositionalParameterTypes.length;
      return minAccepted <= required && required <= maxAccepted;
    }
    // Every function is a `Function` and an `Object`.
    return _isWildcardTypeName(other.name) || other.name == 'Function';
  }

  @override
  String toString() => name;
}

/// Runtime model of a record type such as `(int, String)` or
/// `(int, {String label})`. Subtyping requires an identical shape (same
/// positional arity, same named keys) with each field compatible.
class RecordRuntimeType implements RuntimeType {
  final List<RuntimeType> positionalFieldTypes;
  final Map<String, RuntimeType> namedFieldTypes;

  const RecordRuntimeType({
    this.positionalFieldTypes = const [],
    this.namedFieldTypes = const {},
  });

  @override
  String get name {
    final parts = <String>[
      ...positionalFieldTypes.map((t) => t.name),
      if (namedFieldTypes.isNotEmpty)
        '{${namedFieldTypes.entries.map((e) => '${e.value.name} ${e.key}').join(', ')}}',
    ];
    return '(${parts.join(', ')})';
  }

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (other is RecordRuntimeType) {
      if (positionalFieldTypes.length != other.positionalFieldTypes.length) {
        return false;
      }
      if (namedFieldTypes.length != other.namedFieldTypes.length) return false;
      for (var i = 0; i < positionalFieldTypes.length; i++) {
        if (!_runtimeTypeCompatible(
          positionalFieldTypes[i],
          other.positionalFieldTypes[i],
        )) {
          return false;
        }
      }
      for (final entry in other.namedFieldTypes.entries) {
        final mine = namedFieldTypes[entry.key];
        if (mine == null) return false;
        if (!_runtimeTypeCompatible(mine, entry.value)) return false;
      }
      return true;
    }
    // Every record is a `Record` and an `Object`.
    return _isWildcardTypeName(other.name) || other.name == 'Record';
  }

  @override
  String toString() => name;
}

/// Runtime model of a generic type applied to concrete type arguments, such as
/// `Box<int>` or `List<String>`. Preserves the applied type arguments at
/// runtime so `is Box<int>` and generic/collection return-type checks can
/// compare the arguments element-wise instead of collapsing to the raw base
/// type. Ports the applied-runtime-types half of upstream 1042fff.
///
/// Subtyping is base-then-arguments: the [baseType]s must be compatible
/// (wildcard / name-equality / base `isSubtypeOf`), then each declared type
/// argument on [other] is matched against the corresponding argument here. An
/// `other` argument named `dynamic`/`Object`/`void` acts as a wildcard. When
/// [other] is not itself an [AppliedRuntimeType] (a raw base type or a
/// structural function/record type), the comparison falls back to the base type
/// only — a `Box<int>` is still a `Box`, an `Object`, etc. Differing arities
/// also stay permissive, so coarsely-resolved (partially-applied) annotations
/// don't regress.
class AppliedRuntimeType implements RuntimeType {
  final RuntimeType baseType;
  final List<RuntimeType> typeArguments;

  AppliedRuntimeType(this.baseType, List<RuntimeType> typeArguments)
    : typeArguments = List.unmodifiable(typeArguments);

  @override
  String get name =>
      '${baseType.name}<${typeArguments.map((t) => t.name).join(', ')}>';

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (other is AppliedRuntimeType) {
      if (!_runtimeTypeCompatible(baseType, other.baseType)) return false;
      // Only compare arguments when both sides declare the same arity; a
      // mismatch stays permissive so partially-applied annotations don't fail.
      if (typeArguments.length != other.typeArguments.length) return true;
      for (var i = 0; i < typeArguments.length; i++) {
        final theirs = other.typeArguments[i];
        if (_isWildcardTypeName(theirs.name)) continue;
        if (!_runtimeTypeCompatible(typeArguments[i], theirs)) return false;
      }
      return true;
    }
    // Comparing an applied type against a raw base / structural type: match on
    // the base type only.
    return _runtimeTypeCompatible(baseType, other);
  }

  /// GitHub #24: structural, as Dart's `Type ==`. Serverpod's
  /// generated `deserialize<T>` asks `T == List<String>`; the `T` a call bound
  /// and the literal are built separately, so identity answered false. The
  /// same base and equal arguments, in order, are the same type - equality,
  /// never subtyping (`List<int>`, `List<String>?` and `List<List<String>>`
  /// are not `List<String>`). Equal to the `runtimeType` of a collection a
  /// script wrote the same type arguments for ([WrittenCollectionType]).
  @override
  bool operator ==(Object other) {
    if (other is WrittenCollectionType) return other.toString() == name;
    if (other is! AppliedRuntimeType || other.baseType != baseType) {
      return false;
    }
    if (other.typeArguments.length != typeArguments.length) return false;
    for (var i = 0; i < typeArguments.length; i++) {
      if (other.typeArguments[i] != typeArguments[i]) return false;
    }
    return true;
  }

  @override
  // The spelling: equal applied types spell the same, and an equal
  // [WrittenCollectionType] hashes the same spelling.
  int get hashCode => name.hashCode;

  @override
  String toString() => name;
}

/// Common interface for values defined at runtime (interpreted or bridged instances).
abstract class RuntimeValue {
  /// The runtime type of this value.
  RuntimeType get valueType;

  /// Accesses a property or method of this value.
  Object? get(String name);

  /// Sets a property of this value.
  void set(String name, Object? value);
}

/// Marker for native objects produced by an interface-proxy factory that
/// wrap an [InterpretedInstance].
///
/// **Why this exists:** When a script subclasses a bridged type whose
/// downstream native API (e.g., `RenderObject.parentData = _MyParentData()`)
/// requires a native instance, a runtime registration produces a
/// `_InterpretedX` proxy that satisfies the native `is`-check. The original
/// [InterpretedInstance] is cached on the proxy.
///
/// On the way back, the script may cast that proxy to its scripted subtype
/// (e.g., `child.parentData! as _MyParentData`) and access user-defined
/// fields/methods on it. Without unwrap support the cast returns the bridged
/// proxy, and field access fails because the bridge knows nothing about the
/// scripted members.
///
/// Proxies that hold a back-reference to an interpreted instance should
/// implement this marker. `visitAsExpression` checks for it and unwraps
/// to [d4rtInstance] when the cast target name matches a class/mixin/
/// interface in the instance's class chain.
abstract class D4InterpretedProxy {
  /// The interpreted instance wrapped by this native proxy.
  Object get d4rtInstance;
}

/// A receiver proxy whose overridable members forward to the
/// script instance it stands for. A script's `super.m()` that reaches it must
/// run the native member, not forward to the script's override again, so the
/// interpreter runs such a call inside [d4rtSuperCall].
abstract class D4ReceiverProxy {
  /// Runs [call] - the native [member] (`name`, or `get name` for a getter) -
  /// with [member] not forwarded to the script.
  R d4rtSuperCall<R>(String member, R Function() call);
}

// ---------------------------------------------------------------------------
// The written type arguments of a collection a script creates.
//
// A script's `<String, int>{}` or `List<String>.empty()` is a native
// `Map<Object?, Object?>` / `List<Object?>`: the interpreter cannot
// instantiate a native collection with a script class as its type argument,
// and bridged code is written against the objects it receives today. So the
// collection stays as it is, and the type arguments it was written with are
// recorded beside it, for `is` / `as`, `runtimeType` and extension
// type-parameter binding to read. A collection without written type
// arguments has no record and is answered from the collection alone.
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// GitHub #18: where an extension's type arguments came from.
// ---------------------------------------------------------------------------

/// Where [InterpreterVisitor.bindExtensionTypeParametersWithSource] took one
/// extension type parameter's binding from, in the order it tries them.
enum ExtensionTypeSource {
  /// Written in an extension override: `Kind<String, int>(m).kind()`.
  explicit,

  /// The type Dart inferred for this access, from a resolved bundle's static
  /// facts (tom_d4rt_ast only; `AstBundlerConfig(resolve: true)`).
  staticFact,

  /// The receiver's written type: a typed local, parameter or field
  /// (`Map<dynamic, dynamic> wide = m; wide.kind()` binds `dynamic` on
  /// purpose).
  writtenType,

  /// The receiver's runtime type arguments: a collection the script wrote
  /// type arguments for (`<String, int>{}`), an interpreted generic instance
  /// constructed with written ones (`Box<int>()`), or a native generic object
  /// whose type argument is not `dynamic` / `Object?`.
  runtimeTypeArguments,

  /// Nothing above determined it: the binding is the interpreter's guess
  /// (limitations doc, Lim-13), where Dart might infer another type. An
  /// untyped literal (`{'a': null}`), a call result, a generic instance
  /// constructed without type arguments, a parameter the `on` type leaves
  /// unmatched, and - conservatively - a `dynamic` or `Object?` type argument
  /// of a native object (a bridge's `Map<dynamic, dynamic>` reads as this
  /// too, since it cannot be told from a script collection's erased one).
  fallback,
}

/// An extension's type parameters as bound for one call, with the source of
/// each binding: [InterpreterVisitor.bindExtensionTypeParametersWithSource].
class ExtensionTypeBinding {
  /// [types] with the source of each in [sources] (the same names).
  ExtensionTypeBinding(this.types, Map<String, ExtensionTypeSource> sources)
    : sources = Map.unmodifiable(sources);

  /// [types], every one taken from [source].
  ExtensionTypeBinding.uniform(
    Map<String, RuntimeType> types,
    ExtensionTypeSource source,
  ) : this(types, {for (final name in types.keys) name: source});

  /// Each type parameter's binding, as
  /// [InterpreterVisitor.bindExtensionTypeParameters] returns it.
  final Map<String, RuntimeType> types;

  /// Where each type parameter's binding came from.
  final Map<String, ExtensionTypeSource> sources;

  /// Whether no binding is the [ExtensionTypeSource.fallback] guess.
  bool get isExact => !sources.containsValue(ExtensionTypeSource.fallback);

  @override
  String toString() => [
    for (final MapEntry(key: name, value: type) in types.entries)
      '$name=${type.name} (${sources[name]?.name})',
  ].join(', ');
}

final Expando<List<RuntimeType>> _writtenCollectionTypeArguments = Expando(
  'd4rt.writtenCollectionTypeArguments',
);

/// Records [typeArguments] as the written type arguments of [collection]
/// (a native `List`, `Set` or `Map`); one argument for a list or set, two for
/// a map. Any other value, or an argument count that does not fit, records
/// nothing.
void recordWrittenCollectionTypeArguments(
  Object? collection,
  List<RuntimeType> typeArguments,
) {
  final arity = collection is Map
      ? 2
      : (collection is List || collection is Set)
      ? 1
      : 0;
  if (arity == 0 || typeArguments.length != arity) return;
  _writtenCollectionTypeArguments[collection!] = List.unmodifiable(
    typeArguments,
  );
}

/// The written type arguments recorded for [collection], or null.
List<RuntimeType>? writtenCollectionTypeArgumentsOf(Object? collection) =>
    (collection is List || collection is Set || collection is Map)
    ? _writtenCollectionTypeArguments[collection!]
    : null;

/// Whether a collection written with the type argument [sub] is one with
/// the type argument [sup] (`List<sub>` is a `List<sup>`): Dart's subtype
/// rule, stricter than [_runtimeTypeCompatible], which takes a top type on
/// EITHER side as a match. A recorded argument is what the script wrote, so
/// `<dynamic>[] is List<int>` and `<int?>[] is List<Object>` are false as in
/// Dart.
bool writtenTypeArgumentIsSubtype(RuntimeType sub, RuntimeType sup) {
  final supName = sup.name;
  if (supName == 'dynamic' || supName == 'void' || supName == 'Object?') {
    return true;
  }
  final subName = sub.name;
  final subTop =
      subName == 'dynamic' || subName == 'void' || subName == 'Object?';
  if (supName == 'Object') {
    return !subTop && sub is! NullableRuntimeType && subName != 'Null';
  }
  if (subTop || subName == 'Object') return false;
  return _runtimeTypeCompatible(sub, sup);
}

/// The `runtimeType` of a collection a script wrote type arguments for:
/// the native class (`List`, `_Map`, `_Set`, ...) with the written
/// arguments, `List<String>` / `_Map<String, int>` as Dart prints them. A
/// script class can be an argument (`List<Point>`), which no native `Type`
/// the interpreter could construct can hold, so this is a [Type] of its own,
/// equal to another of the same spelling.
class WrittenCollectionType implements Type {
  /// The native class name, `List`, `_Map`, `_Set`, ...
  final String className;

  /// The written type arguments.
  final List<RuntimeType> typeArguments;

  WrittenCollectionType(this.className, this.typeArguments);

  /// [collection]'s written type, or null when it has none recorded.
  static WrittenCollectionType? of(Object? collection) {
    final arguments = writtenCollectionTypeArgumentsOf(collection);
    if (arguments == null) return null;
    final native = collection.runtimeType.toString();
    final open = native.indexOf('<');
    return WrittenCollectionType(
      open < 0 ? native : native.substring(0, open),
      arguments,
    );
  }

  @override
  String toString() =>
      '$className<${typeArguments.map((t) => t.name).join(', ')}>';

  /// Equal to another of the same spelling, and to the
  /// [AppliedRuntimeType] a type literal or a type parameter holds -
  /// `<String>[].runtimeType == List<String>`, as in Dart.
  @override
  bool operator ==(Object other) => switch (other) {
    WrittenCollectionType() => other.toString() == toString(),
    AppliedRuntimeType() => other.name == toString(),
    _ => false,
  };

  @override
  int get hashCode => toString().hashCode;
}

/// GEN-144: the function type a native function value's Dart text spells.
///
/// A native function value - a closure a bridged API returns, a tear-off of a
/// bridged static method or of a stdlib function - has no interpreted
/// declaration to build a [FunctionRuntimeType] from, so `is <function type>`
/// and a function-typed parameter refused it. Its type is read from the text
/// the host gives: a closure's `runtimeType`, e.g.
/// `(Comparable<dynamic>, Comparable<dynamic>) => int`
/// ([fromRuntimeTypeText]), or a bridge's declaration signature, e.g.
/// `int compare(Comparable a, Comparable b)` ([fromSignature]). Names resolve through [resolve]; a name it does not know
/// stays a [NamedRuntimeType] of that name. A generic function (`<T>(T) => T`)
/// and text that does not parse answer null: the caller keeps its fallback.
abstract final class NativeFunctionTypes {
  /// The function type of a host closure's `runtimeType` text.
  static FunctionRuntimeType? fromRuntimeTypeText(
    String text,
    RuntimeType Function(String name) resolve,
  ) {
    final t = text.trim();
    if (!t.startsWith('(')) return null;
    final close = _matchingClose(t, 0);
    if (close < 0) return null;
    final rest = t.substring(close + 1).trim();
    if (!rest.startsWith('=>')) return null;
    return _function(
      t.substring(1, close),
      rest.substring(2).trim(),
      resolve,
      namesWritten: false,
    );
  }

  /// The function type of a bridge's declaration signature, e.g.
  /// `static int compare(Comparable a, Comparable b)`.
  static FunctionRuntimeType? fromSignature(
    String signature,
    RuntimeType Function(String name) resolve,
  ) {
    var s = signature.trim();
    for (final keyword in const ['static ', 'external ']) {
      if (s.startsWith(keyword)) s = s.substring(keyword.length).trim();
    }
    if (!s.endsWith(')')) return null;
    final open = _matchingOpen(s, s.length - 1);
    if (open <= 0) return null;
    final head = s.substring(0, open).trim();
    final split = _lastTopLevelSpace(head);
    final name = split < 0 ? head : head.substring(split + 1);
    if (name.contains('<')) return null;
    final returnText = split < 0 ? 'dynamic' : head.substring(0, split);
    return _function(
      s.substring(open + 1, s.length - 1),
      returnText,
      resolve,
      namesWritten: true,
    );
  }

  /// [paramsText] the text between a parameter list's parentheses;
  /// [namesWritten]: a positional parameter's text is `Type name` (a
  /// signature) rather than a bare type (a `runtimeType`).
  static FunctionRuntimeType? _function(
    String paramsText,
    String returnText,
    RuntimeType Function(String name) resolve, {
    required bool namesWritten,
  }) {
    final positional = <RuntimeType>[];
    final optional = <RuntimeType>[];
    final named = <String, RuntimeType>{};
    var required = paramsText.trim();
    String? group;
    var groupKind = '';
    final groupStart = _topLevelIndexOfAny(required, const ['[', '{']);
    if (groupStart >= 0) {
      groupKind = required[groupStart];
      final groupEnd = required.lastIndexOf(groupKind == '[' ? ']' : '}');
      if (groupEnd < groupStart) return null;
      group = required.substring(groupStart + 1, groupEnd);
      required = required.substring(0, groupStart);
    }
    for (final item in _splitTopLevel(required)) {
      positional.add(_parameterType(item, resolve, namesWritten: namesWritten));
    }
    if (group != null) {
      for (final item in _splitTopLevel(group)) {
        if (groupKind == '[') {
          optional.add(
            _parameterType(item, resolve, namesWritten: namesWritten),
          );
        } else {
          final (type, name) = _typeAndName(item);
          if (name == null) return null;
          named[name] = typeFromText(type, resolve);
        }
      }
    }
    return FunctionRuntimeType(
      returnType: typeFromText(returnText, resolve),
      positionalParameterTypes: positional,
      optionalPositionalParameterTypes: optional,
      namedParameterTypes: named,
    );
  }

  static RuntimeType _parameterType(
    String item,
    RuntimeType Function(String name) resolve, {
    required bool namesWritten,
  }) {
    if (!namesWritten) return typeFromText(item, resolve);
    final (type, name) = _typeAndName(item);
    return name == null
        ? const NamedRuntimeType('dynamic')
        : typeFromText(type, resolve);
  }

  /// `required Type name = default` as its type and name; a lone token is a
  /// name without a type.
  static (String, String?) _typeAndName(String item) {
    var t = item.trim();
    final equals = _topLevelIndexOfAny(t, const ['=']);
    if (equals >= 0) t = t.substring(0, equals).trim();
    for (final keyword in const ['required ', 'covariant ', 'final ']) {
      if (t.startsWith(keyword)) t = t.substring(keyword.length).trim();
    }
    final split = _lastTopLevelSpace(t);
    if (split < 0) return ('dynamic', t.isEmpty ? null : t);
    return (t.substring(0, split).trim(), t.substring(split + 1).trim());
  }

  /// A type written as Dart text: `T?`, `Name<A, B>`, an inline function type
  /// (`R Function(...)`), a host function type (`(...) => R`); a record is
  /// `dynamic`.
  static RuntimeType typeFromText(
    String text,
    RuntimeType Function(String name) resolve,
  ) {
    final t = text.trim();
    if (t.isEmpty) return const NamedRuntimeType('dynamic');
    final functionAt = _topLevelIndexOfAny(t, const [' Function(']);
    if (functionAt >= 0 && !t.endsWith('?')) {
      final open = functionAt + ' Function'.length;
      final close = _matchingClose(t, open);
      if (close == t.length - 1) {
        return _function(
              t.substring(open + 1, close),
              t.substring(0, functionAt),
              resolve,
              namesWritten: false,
            ) ??
            const NamedRuntimeType('dynamic');
      }
    }
    if (t.endsWith('?')) {
      final inner = t.substring(0, t.length - 1);
      return inner == 'dynamic' || inner == 'Object'
          ? const NamedRuntimeType('dynamic')
          : NullableRuntimeType(typeFromText(inner, resolve));
    }
    if (t.startsWith('(')) {
      return fromRuntimeTypeText(t, resolve) ??
          const NamedRuntimeType('dynamic');
    }
    final open = t.indexOf('<');
    if (open > 0 && t.endsWith('>')) {
      return AppliedRuntimeType(resolve(t.substring(0, open)), [
        for (final argument in _splitTopLevel(t.substring(open + 1, t.length - 1)))
          typeFromText(argument, resolve),
      ]);
    }
    return resolve(t);
  }

  static int _matchingClose(String text, int open) {
    var depth = 0;
    for (var i = open; i < text.length; i++) {
      final c = text[i];
      if (c == '(' || c == '<' || c == '[' || c == '{') depth++;
      if (c == ')' || c == '>' || c == ']' || c == '}') {
        if (c == '>' && i > 0 && text[i - 1] == '=') continue;
        depth--;
        if (depth == 0) return c == ')' ? i : -1;
      }
    }
    return -1;
  }

  static int _matchingOpen(String text, int close) {
    var depth = 0;
    for (var i = close; i >= 0; i--) {
      final c = text[i];
      if (c == ')' || c == ']' || c == '}') depth++;
      if (c == '>' && !(i > 0 && text[i - 1] == '=')) depth++;
      if (c == '(' || c == '<' || c == '[' || c == '{') {
        depth--;
        if (depth == 0) return c == '(' ? i : -1;
      }
    }
    return -1;
  }

  static List<String> _splitTopLevel(String text) {
    final parts = <String>[];
    var depth = 0;
    var start = 0;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (c == '(' || c == '<' || c == '[' || c == '{') depth++;
      if (c == ')' || c == ']' || c == '}') depth--;
      if (c == '>' && !(i > 0 && text[i - 1] == '=')) depth--;
      if (c == ',' && depth == 0) {
        parts.add(text.substring(start, i));
        start = i + 1;
      }
    }
    parts.add(text.substring(start));
    return [
      for (final part in parts)
        if (part.trim().isNotEmpty) part.trim(),
    ];
  }

  static int _topLevelIndexOfAny(String text, List<String> needles) {
    var depth = 0;
    for (var i = 0; i < text.length; i++) {
      if (depth == 0) {
        for (final needle in needles) {
          if (text.startsWith(needle, i)) return i;
        }
      }
      final c = text[i];
      if (c == '(' || c == '<' || c == '[' || c == '{') depth++;
      if (c == ')' || c == ']' || c == '}') depth--;
      if (c == '>' && !(i > 0 && text[i - 1] == '=')) depth--;
    }
    return -1;
  }

  static int _lastTopLevelSpace(String text) {
    var depth = 0;
    for (var i = text.length - 1; i >= 0; i--) {
      final c = text[i];
      if (c == ')' || c == ']' || c == '}') depth++;
      if (c == '>' && !(i > 0 && text[i - 1] == '=')) depth++;
      if (c == '(' || c == '<' || c == '[' || c == '{') depth--;
      if (c == ' ' && depth == 0) return i;
    }
    return -1;
  }
}
