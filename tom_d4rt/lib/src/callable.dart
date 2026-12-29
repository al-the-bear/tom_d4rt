import 'dart:async';
import 'dart:collection';
import 'package:analyzer/dart/ast/ast.dart' hide TypeParameter;
import 'package:analyzer/dart/ast/token.dart';
import 'package:tom_d4rt/d4rt.dart';

/// Represents a yield operation in a generator function
class YieldValue {
  final Object? value;
  final bool isYieldStar;

  YieldValue(this.value, {this.isYieldStar = false});
}

/// Unwraps a BridgedInstance to get the native object if it's an exception
Object _unwrapExceptionForPropagation(Object? thrownValue) {
  if (thrownValue is BridgedInstance) {
    // If it's a bridged instance, return the native object
    return thrownValue.nativeObject;
  }
  // Otherwise, return the value as-is or a default exception
  return thrownValue ?? Exception('Unknown error');
}

// Interface or base class for all "callable" entities
abstract class Callable {
  // Number of expected arguments
  int get arity;
  // Method to execute the callable
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments,
    List<RuntimeType>? typeArguments,
  ]);
}

/// GitHub #13: Dart's implicit noSuchMethod forwarder - an
/// abstract [member] (method, getter or setter) bound to [instance], whose
/// class has a noSuchMethod other than Object's. A call hands noSuchMethod
/// the Invocation the member's kind makes: `Invocation.getter(#name)`,
/// `Invocation.setter(#name=, value)` or `Invocation.method` with the
/// arguments. A setter's call answers what noSuchMethod answers; the
/// assignment expression's value is its right-hand side either way.
class NoSuchMethodForwarder implements Callable {
  NoSuchMethodForwarder(this.instance, this.member);

  /// The receiver.
  final InterpretedInstance instance;

  /// The abstract member it stands in for.
  final InterpretedFunction member;

  @override
  int get arity => member.arity;

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    final name = member._name ?? '';
    final Invocation invocation;
    if (member.isGetter) {
      invocation = Invocation.getter(Symbol(name));
    } else if (member.isSetter) {
      invocation = Invocation.setter(
        Symbol('$name='),
        positionalArguments.single,
      );
    } else {
      invocation = Invocation.method(Symbol(name), positionalArguments, {
        for (final MapEntry(:key, :value) in namedArguments.entries)
          Symbol(key): value,
      });
    }
    return instance.invokeNoSuchMethod(visitor, invocation);
  }
}

/// GitHub #15: a generic function, method or bridged function
/// referenced with explicit type arguments - `typeOf<List<int?>>`,
/// `obj.m<int>` - without being called. A call runs [target] with
/// [typeArguments], as `typeOf<List<int?>>()` would; Dart allows no further
/// type arguments on an instantiated reference.
///
/// Two instantiations are equal when they reference the same callable with
/// type arguments of the same names, which is what Dart's `==` on
/// instantiated tear-offs compares. A reference handed to NATIVE code is
/// converted like any callable (`D4.coerceCallableToFunction`) and still runs
/// with its type arguments when called; native code cannot see them as a Dart
/// generic instantiation.
class InstantiatedCallable implements Callable {
  InstantiatedCallable(this.target, this.typeArguments);

  /// The referenced callable.
  final Callable target;

  /// The resolved type arguments, `?` and nesting kept.
  final List<RuntimeType> typeArguments;

  @override
  int get arity => target.arity;

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    if (typeArguments != null && typeArguments.isNotEmpty) {
      throw RuntimeD4rtException(
        'An instantiated generic function cannot take type arguments again '
        '(it is already instantiated with '
        '<${this.typeArguments.map((t) => t.name).join(', ')}>).',
      );
    }
    return target.call(
      visitor,
      positionalArguments,
      namedArguments,
      this.typeArguments,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is InstantiatedCallable &&
      other.target == target &&
      other.typeArguments.length == typeArguments.length &&
      [
        for (var i = 0; i < typeArguments.length; i++)
          other.typeArguments[i].name == typeArguments[i].name,
      ].every((same) => same);

  @override
  int get hashCode =>
      Object.hash(target, Object.hashAll(typeArguments.map((t) => t.name)));

  @override
  String toString() =>
      '$target<${typeArguments.map((t) => t.name).join(', ')}>';
}

class _ExecutionPreparationResult {
  final Environment environment;
  final bool redirected;
  _ExecutionPreparationResult(this.environment, this.redirected);
}

// Represents a function or method defined by the user
class InterpretedFunction implements Callable {
  final FormalParameterList? _parameters;
  final FunctionBody _body;
  final Environment _closure;
  final String? _name;

  /// The function's declared name; null for a closure. Names the entry when
  /// native code calls it (GitHub #19).
  String? get entryName => _name;
  // Add isInitializer flag for constructors
  final bool isInitializer;
  // Store constructor initializers
  final List<ConstructorInitializer>? _constructorInitializers;
  // Flags for getters and setters
  final bool isGetter;
  final bool isSetter;
  // Store the class/enum where this function/method was defined
  final RuntimeType? ownerType; // Nullable for non-class/enum functions
  // Abstract flag for methods
  final bool isAbstract;
  // Async flag for methods/functions
  final bool isAsync;
  // Generator flags
  final bool isGenerator;
  final bool isAsyncGenerator;
  // Factory flag for constructors
  final bool isFactory;

  // OPEN B.1 — for a redirecting factory (`factory X() = Y`), this holds the
  // redirect target (`Y` / `Y.named`). When set, calling the factory resolves
  // and instantiates the target instead of executing the (empty) body.
  final ConstructorName? redirectedFactoryTarget;

  /// The declared return type; null for none (dynamic).
  RuntimeType? get declaredReturnType => _declaredReturnType;
  RuntimeType? _declaredReturnType;

  /// [value] as this function returns it: an `int` returned from a function
  /// declared `double` or `double?` - `Future<double>` for an async one, whose
  /// declared type is the inner `double` - is a double, as Dart reads an int
  /// in a `double` context (GEN-140: `double f() => 20;` returns `20.0`).
  Object? widenReturnValue(Object? value) {
    final declared = _declaredReturnType;
    if (declared != null) return ResolvedBinding.widen(declared.name, value);
    return writesDoubleReturn ? ResolvedBinding.widen('double', value) : value;
  }

  /// Whether a method's return type is written `double` / `double?`, or
  /// `Future<double>` / `FutureOr<double>` when it is async. A method keeps no
  /// resolved [declaredReturnType]; this is what [widenReturnValue] reads
  /// for it. Also set on a closure literal that declares no return type when
  /// it is bound where its context type returns `double`
  /// ([ResolvedBinding.contextTypedClosure]): each evaluation of the literal
  /// is a new object, so the mark stays with that binding.
  bool writesDoubleReturn;

  /// GitHub #20 — a top-level function's return type may name a class of a
  /// library in the same import cycle that has not declared it yet; the
  /// interpreter builds the function without it and sets it here once the
  /// outermost module load returns.
  void resolveDeferredReturnType(RuntimeType type) {
    _declaredReturnType = type;
    _cachedCallableRuntimeType = null;
  }

  final bool isNullable; // Store if the return type is nullable

  /// How an async function's return type is written: `Future`, `FutureOr`,
  /// or `Stream` for `async*`; null for a sync function or a function whose
  /// [declaredReturnType] is not resolved (a method, a closure). The resolver
  /// records an async function's declared type as the inner `T` of
  /// `Future<T>`, which is what its returns are checked against; its function
  /// type carries the written `Future<T>` (GEN-143: `Future<int> f() async`
  /// is a `Future<int> Function()`, not an `int Function()`).
  final String? asyncReturnWrapper;

  /// A method's written return type, resolved by [callableRuntimeType] when
  /// the function's type is asked for: a method keeps no resolved
  /// [declaredReturnType], and without it the function type's return was
  /// `dynamic`, which matches any (GEN-143 methods: `int m(bool b)` matched
  /// `String Function(bool)`). Null for every other function.
  final TypeAnnotation? _writtenReturnType;

  // Store type parameter names from the original declaration
  final List<String> typeParameterNames; // e.g., ['T', 'U', 'V']

  // Store type parameter bounds (constraints) from the original declaration
  final Map<String, RuntimeType?>
  typeParameterBounds; // e.g., {'T': num, 'U': Object}

  // Public getter for the closure environment
  Environment get closure => _closure;

  // Helper method to extract type parameter names from a TypeParameterList
  static List<String> _extractTypeParameterNames(
    TypeParameterList? typeParameters,
  ) {
    if (typeParameters == null) return [];
    return typeParameters.typeParameters
        .map((param) => param.name.lexeme)
        .toList();
  }

  /// Extract type parameter bounds from a [TypeParameterList].
  ///
  /// [lenient] records an unresolvable bound as `null` instead of
  /// rethrowing. PASS 1 passes it; pass 2 does not, and the asymmetry is the
  /// fix rather than a softening of it.
  ///
  /// Pass 1 ([DeclarationVisitor]) runs before type aliases are registered —
  /// it must, because an alias may name a class whose placeholder pass 1 is
  /// still creating — so `typedef N = num; T pick<T extends N>(T v)` asked the
  /// environment for `N` before anything had defined it and the rethrow turned
  /// a legal program into a hard failure. Pass 1 ALREADY substitutes a
  /// placeholder for an unresolvable RETURN type on the very same declaration,
  /// with a log line saying so; the bound was the one strict thing in an
  /// otherwise lenient pass.
  ///
  /// Nothing is lost by being lenient there, because pass 2 REBUILDS the
  /// function from its declaration after the alias fixpoint has run, and that
  /// build is authoritative and strict. So an alias bound resolves and is
  /// enforced, while a genuinely undefined bound still throws before `main`
  /// runs — both measured, not assumed.
  static Map<String, RuntimeType?> _extractTypeParameterBounds(
    TypeParameterList? typeParameters,
    Environment? resolveEnvironment, {
    bool lenient = false,
  }) {
    final bounds = <String, RuntimeType?>{};
    if (typeParameters == null) return bounds;

    for (final typeParam in typeParameters.typeParameters) {
      final paramName = typeParam.name.lexeme;
      RuntimeType? bound;

      if (typeParam.bound != null && resolveEnvironment != null) {
        // Use dynamic type resolution instead of static hard-coded types
        try {
          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedFunction._extractTypeParameterBounds] Resolving bound for type parameter '$paramName'",
            );
          }

          // Use dynamic resolution to look up the bound type in the environment
          bound = _resolveTypeAnnotationDynamic(
            typeParam.bound!,
            resolveEnvironment,
          );

          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedFunction._extractTypeParameterBounds] Successfully resolved bound for '$paramName' to: ${bound.name}",
            );
          }
        } catch (e) {
          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedFunction._extractTypeParameterBounds] Failed to resolve bound for '$paramName': $e",
            );
          }
          // Lenient in pass 1, strict in pass 2. See the doc above.
          if (!lenient) rethrow;
          bound = null;
        }
      }

      bounds[paramName] = bound;
    }

    return bounds;
  }

  // Helper method for dynamic type resolution (similar to InterpreterVisitor logic)
  static RuntimeType _resolveTypeAnnotationDynamic(
    TypeAnnotation typeNode,
    Environment env,
  ) {
    if (typeNode is NamedType) {
      final typeName = typeNode.name.lexeme;

      if (Logger.isDebug) {
        Logger.debug(
          "[InterpretedFunction._resolveTypeAnnotationDynamic] Resolving NamedType: $typeName",
        );
      }

      // PR #8: `p.Name` is looked up through its prefix; the bare name would
      // bind a same-named local class, or fail and leave the binding
      // unchecked.
      final prefix = typeNode.importPrefix?.name.lexeme;
      final resolved = env.get(prefix == null ? typeName : '$prefix.$typeName');
      if (resolved is RuntimeType) {
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._resolveTypeAnnotationDynamic] Resolved from environment to RuntimeType: ${resolved.name}",
          );
        }
        return resolved;
      } else {
        throw RuntimeD4rtException(
          "Symbol '$typeName' resolved to non-type value: $resolved",
        );
      }
    } else if (typeNode is RecordTypeAnnotation) {
      // Structural record type (also usable as a type-parameter bound).
      // A field keeps its `?` (NullableRuntimeType).
      RuntimeType fieldType(TypeAnnotation type) {
        final resolved = _resolveTypeAnnotationDynamic(type, env);
        return type.question != null ? NullableRuntimeType(resolved) : resolved;
      }

      final positional = <RuntimeType>[
        for (final field in typeNode.positionalFields) fieldType(field.type),
      ];
      final named = <String, RuntimeType>{};
      final namedFields = typeNode.namedFields;
      if (namedFields != null) {
        for (final field in namedFields.fields) {
          named[field.name.lexeme] = fieldType(field.type);
        }
      }
      return RecordRuntimeType(
        positionalFieldTypes: positional,
        namedFieldTypes: named,
      );
    } else if (typeNode is GenericFunctionType) {
      // Structural function type.
      final returnTypeNode = typeNode.returnType;
      final returnType = returnTypeNode == null
          ? const NamedRuntimeType('dynamic')
          : _resolveTypeAnnotationDynamic(returnTypeNode, env);
      final positional = <RuntimeType>[];
      final optionalPositional = <RuntimeType>[];
      final named = <String, RuntimeType>{};
      for (final param in typeNode.parameters.parameters) {
        final paramType = _paramRuntimeType(param, env);
        if (param.isNamed) {
          named[param.name?.lexeme ?? ''] = paramType;
        } else if (param.isOptionalPositional) {
          optionalPositional.add(paramType);
        } else {
          positional.add(paramType);
        }
      }
      return FunctionRuntimeType(
        returnType: returnType,
        positionalParameterTypes: positional,
        optionalPositionalParameterTypes: optionalPositional,
        namedParameterTypes: named,
      );
    } else {
      throw RuntimeD4rtException(
        "Unsupported type annotation for constraint: ${typeNode.runtimeType}",
      );
    }
  }

  /// Resolve a single formal parameter's declared type, falling back to
  /// `dynamic` when unannotated or unresolvable.
  static RuntimeType _paramRuntimeType(FormalParameter param, Environment env) {
    // A function-typed parameter (`int cb(String)`) carries its RETURN type in
    // `type`, so it has no single annotation to resolve here.
    final TypeAnnotation? typeNode =
        param is RegularFormalParameter && param.functionTypedSuffix != null
        ? null
        : param.type;
    if (typeNode == null) {
      return const NamedRuntimeType('dynamic');
    }
    try {
      return _resolveTypeAnnotationDynamic(typeNode, env);
    } catch (_) {
      return const NamedRuntimeType('dynamic');
    }
  }

  /// The value to bind to [paramName], after checking it against the declared
  /// type of [param]. Picks the annotation off whichever parameter shape this
  /// is and defers to [checkBindingType], which owns the check itself.
  ///
  /// Call this only for arguments the *caller* supplied. A value the declaration
  /// produced — an omitted optional's implicit `null`, an evaluated default — is
  /// a case real Dart rejects at compile time, so checking it here can only fire
  /// on programs the analyzer already refuses, while breaking the interpreted
  /// scripts that rely on `[String s]` meaning "may be absent". That restriction
  /// belongs to the CALLER of this method, not to [checkBindingType]: a for-in
  /// loop variable is always a value the iterable supplied, so it has no
  /// equivalent exemption.
  static Object? _checkArgumentType(
    Environment env,
    FormalParameter param,
    String paramName,
    Object? value,
  ) {
    // A function-typed parameter (`void f(int cb(String))`) is a structural
    // shape, handled like the annotation check's own structural exits.
    if (param is RegularFormalParameter && param.functionTypedSuffix != null) {
      return value;
    }
    return checkBindingType(env, param.type, value, describedAs: paramName);
  }

  /// The value to bind to a for-each loop variable for one iteration, checked
  /// against the variable's written type.
  ///
  /// A typed for-each variable used to bind whatever the iterable
  /// produced — `for (final int x in [1, 'two', 3])` ran its body with a String
  /// in a variable its own declaration rules out, and the body then computed a
  /// wrong value rather than failing (`x + 1` concatenated). Real Dart raises
  /// `TypeError` on the offending element, after the earlier iterations have
  /// run, which is what this reproduces.
  ///
  /// [loopVariable] is the loop's own variable node. A `SimpleIdentifier`
  /// (`for (x in xs)`) carries no annotation here — its type was written at its
  /// own declaration, which this node does not reach — so it binds unchecked.
  ///
  /// Every for-each execution path calls this: the visitor's three (statement,
  /// collection-literal element, await-for item list) and the async state
  /// machine's and sync generator's own copies in this file. They are separate
  /// implementations of one construct, so a check added to any subset of them
  /// would hold only for the loops that happen to run on that path — and
  /// whether a given loop runs on the state machine's path depends on nothing
  /// more visible than whether its enclosing function is `async`.
  static Object? checkForEachBinding(
    Environment env,
    AstNode? loopVariable,
    Object? element,
  ) {
    final binding = resolveForEachBinding(env, loopVariable);
    return binding == null ? element : binding.bind(env, element);
  }

  /// [resolveBinding] for a for-each loop variable: the resolved check, or null
  /// when the loop needs none.
  ///
  /// A path with a real loop to hoist out of calls this ONCE before iterating
  /// and then [ResolvedBinding.bind] per element. The async state machine and
  /// the sync generator re-enter per item and have no such place to stand, so
  /// they call [checkForEachBinding] and pay the resolution each time.
  static ResolvedBinding? resolveForEachBinding(
    Environment env,
    AstNode? loopVariable,
  ) {
    if (loopVariable is! DeclaredIdentifier) return null;
    return resolveBinding(env, loopVariable.type);
  }

  /// The value to bind to a written type [typeNode], after checking it and
  /// applying the one conversion Dart applies here.
  ///
  /// Returns the value to bind — normally [value] unchanged, or its `double`
  /// widening — and throws [D4rtTypeError] when the value cannot inhabit the
  /// annotation. A null [typeNode] is an unannotated binding (`var x`), which
  /// admits anything.
  ///
  /// [describedAs] names the binding in the message. The SDK spells a failed
  /// PARAMETER bind `type 'X' is not a subtype of type 'Y' of 'p'` but a failed
  /// for-in bind just `type 'X' is not a subtype of type 'Y'`, so the clause is
  /// appended only when a name is supplied. Matching the SDK wording per
  /// construct is the point of [D4rtTypeError]: an `on TypeError` clause in a
  /// script ported from Dart should see what Dart would have shown it.
  ///
  /// Its callers are parameter binding and the for-each loop variable. It is
  /// deliberately NOT the `is` predicate
  /// (`_valueHasType` in the visitor): `is` is a QUESTION, which must answer
  /// "no" when it cannot resolve the type, while this is a BINDING CHECK, which
  /// must wave through what it cannot resolve — and which has a conversion in
  /// it that `is` has no business performing.
  ///
  /// **Permissive wherever it cannot be sure.** A false positive rejects a
  /// correct program, which is worse than the silent pass this replaces, so
  /// every case the resolver cannot answer confidently is waved through:
  /// unannotated and `dynamic` bindings, annotations that fail to resolve,
  /// type parameters (which resolve to a placeholder rather than to the type
  /// actually supplied), and the structural function/record annotations whose
  /// comparison is a larger question than this check.
  ///
  /// The predicate is [RuntimeType.isSubtypeOf] — the same one the return-type
  /// check uses. Only the presentation differs.
  static Object? checkBindingType(
    Environment env,
    TypeAnnotation? typeNode,
    Object? value, {
    String? describedAs,
  }) {
    final typed = ResolvedBinding.contextTypedClosure(typeNode, value);
    final binding = resolveBinding(env, typeNode, describedAs: describedAs);
    return binding == null ? typed : binding.bind(env, typed);
  }

  /// The value-independent half of a binding check, resolved once.
  ///
  /// Returns null when the annotation admits everything, so the caller can skip
  /// the check entirely rather than call a predicate that always says yes.
  ///
  /// **Permissive wherever it cannot be sure.** A false positive rejects a
  /// correct program, which is worse than the silent pass these checks replace,
  /// so every case the resolver cannot answer confidently returns null here:
  /// unannotated bindings, `dynamic` / `void`, annotations that fail to
  /// resolve, type parameters (which resolve to a placeholder rather than to
  /// the type actually supplied), and the structural function/record
  /// annotations whose comparison is a larger question than this check.
  ///
  /// Kept apart from [checkBindingType] so a for-each loop can resolve
  /// its annotation once and check every element against the result. That is
  /// not a micro-optimisation: on a 200 000-element typed loop the resolution
  /// measured ~86% of the check's total cost (+16% over an unchecked loop, of
  /// which the subtype test itself was ~2%), because resolving a name walks the
  /// environment chain while comparing two resolved types does not.
  static ResolvedBinding? resolveBinding(
    Environment env,
    TypeAnnotation? typeNode, {
    String? describedAs,
  }) {
    // An unannotated binding admits anything.
    if (typeNode == null) return null;
    // A RECORD annotation is checked structurally. A record's
    // runtime type is exact (its fields' values are known), so the comparison
    // cannot reject a correct program the way a function-type check would.
    if (typeNode is RecordTypeAnnotation) {
      final RuntimeType declaredType;
      try {
        declaredType = _resolveTypeAnnotationDynamic(typeNode, env);
      } catch (_) {
        return null;
      }
      return ResolvedBinding._(
        declaredType,
        declaredType.name,
        typeNode.question != null,
        describedAs == null ? '' : " of '$describedAs'",
        null,
      );
    }
    // Function annotations stay unchecked: the interpreter infers no context
    // type for a closure literal, so `(x) => x + 1` passed where an
    // `int Function(int)` is declared has the runtime type
    // `dynamic Function(dynamic)`, and a structural check would reject a
    // correct callback.
    if (typeNode is! NamedType) return null;

    // Cheap spelling-level exit, before the environment lookup below. The same
    // test is repeated on the RESOLVED type, which is the one that matters: a
    // type parameter left unbound by a raw generic (`Box()` rather than
    // `Box<int>()`) is spelled `T` but resolves to `dynamic`.
    if (_isUncheckableTypeName(typeNode.name.lexeme)) return null;

    final RuntimeType declaredType;
    try {
      declaredType = _resolveTypeAnnotationDynamic(typeNode, env);
    } catch (_) {
      // Unresolvable annotation — stay permissive, as the return-type check
      // does.
      return null;
    }
    // A type parameter stands for a type that is not bound at this point, so a
    // comparison would be against the placeholder rather than against what the
    // caller actually supplied.
    if (declaredType is TypeParameter) return null;

    // A type parameter bound to a nullable type - `T` with
    // `T = int?` from `g<int?>(...)` or `typeOf<int?>` - resolves to a
    // NullableRuntimeType; the binding admits null and checks the rest against
    // the inner type, as a written `int?` annotation does.
    if (declaredType is NullableRuntimeType) {
      final inner = declaredType.inner;
      if (inner is TypeParameter) return null;
      return ResolvedBinding._(
        inner,
        inner.name,
        true,
        describedAs == null ? '' : " of '$describedAs'",
        null,
      );
    }

    final declaredName = declaredType.name;
    // No by-name top-type test (`declaredName == 'dynamic' || declaredName ==
    // 'void'`) stands here. A raw generic's unbound `T` is spelled `T` and
    // RESOLVES to `dynamic`, and the predicate treats `dynamic` as a top type
    // itself, for every kind of target, so repeating it here would be a
    // spelling test standing in for a type question. The cheap pre-resolution
    // exit on the ANNOTATION's lexeme stays: it skips an environment walk, and
    // a spelling test is the only thing available before resolution.

    return ResolvedBinding._(
      declaredType,
      declaredName,
      typeNode.question != null,
      describedAs == null ? '' : " of '$describedAs'",
      _appliedDeclaredType(env, typeNode, declaredType),
    );
  }

  /// The declared type with its WRITTEN type arguments resolved, or null
  /// when the annotation carries none the check can act on.
  ///
  /// [resolveBinding]'s own resolution goes through
  /// [_resolveTypeAnnotationDynamic], which reads a `NamedType`'s name and
  /// ignores its `typeArguments` — so `List<String>` resolves to the bare `List`
  /// bridge. Rather than change that resolver, whose result is also a type
  /// parameter's bound and a callable's structural type, the arguments are
  /// resolved here and paired with the base type it already produced.
  ///
  /// Null — no applied check — wherever the arguments carry nothing to compare:
  /// an argument that fails to resolve, a type parameter (which stands for a
  /// type not bound at this point, the same reason a bare `T` annotation is
  /// skipped), and an argument list that is entirely top types, where the
  /// applied check could only repeat the base one.
  static AppliedRuntimeType? _appliedDeclaredType(
    Environment env,
    NamedType typeNode,
    RuntimeType declaredType,
  ) {
    final argNodes = typeNode.typeArguments?.arguments;
    if (argNodes == null || argNodes.isEmpty) return null;
    final args = <RuntimeType>[];
    for (final argNode in argNodes) {
      final RuntimeType arg;
      try {
        arg = _resolveTypeAnnotationDynamic(argNode, env);
      } catch (_) {
        return null;
      }
      if (arg is TypeParameter) return null;
      args.add(arg);
    }
    if (args.every((a) => isTopTypeName(a.name))) return null;
    return AppliedRuntimeType(declaredType, args);
  }

  /// Type names that carry no information the argument check can act on.
  ///
  /// `Object` is absent on purpose: it admits every non-null value but still
  /// rejects `null` when spelled without `?`, so it needs the null branch rather
  /// than an early exit.
  static bool _isUncheckableTypeName(String name) =>
      name == 'dynamic' || name == 'void';

  // Cached structural function type for this function.
  FunctionRuntimeType? _cachedCallableRuntimeType;

  /// The structural function type of this callable, used by `is`/`as`
  /// and return-type checks against `T Function(...)` annotations.
  RuntimeType get callableRuntimeType {
    final cached = _cachedCallableRuntimeType;
    if (cached != null) return cached;
    final declared = declaredReturnType;
    final wrapper = asyncReturnWrapper;
    final written = _writtenReturnType;
    final RuntimeType returnType = declared == null
        ? written == null
              ? const NamedRuntimeType('dynamic')
              : _writtenReturnRuntimeType(written, wrapper)
        : wrapper == null
        ? declared
        : AppliedRuntimeType(asyncWrapperType(wrapper, _closure), [declared]);
    final positional = <RuntimeType>[];
    final optionalPositional = <RuntimeType>[];
    final named = <String, RuntimeType>{};
    final params = _parameters;
    if (params != null) {
      for (final param in params.parameters) {
        final paramType = _paramRuntimeType(param, _closure);
        if (param.isNamed) {
          named[param.name?.lexeme ?? ''] = paramType;
        } else if (param.isOptionalPositional) {
          optionalPositional.add(paramType);
        } else {
          positional.add(paramType);
        }
      }
    }
    return _cachedCallableRuntimeType = FunctionRuntimeType(
      returnType: returnType,
      positionalParameterTypes: positional,
      optionalPositionalParameterTypes: optionalPositional,
      namedParameterTypes: named,
    );
  }

  // Private constructor for bind
  InterpretedFunction._internal(
    this._parameters,
    this._body,
    this._closure,
    this._name, {
    this.isInitializer = false,
    this._constructorInitializers,
    this.isGetter = false,
    this.isSetter = false,
    this.ownerType,
    this.isAbstract = false,
    this.isAsync = false,
    this.isGenerator = false,
    this.isAsyncGenerator = false,
    this.isFactory = false,
    this.redirectedFactoryTarget,
    this._declaredReturnType,
    this.isNullable = false,
    this.writesDoubleReturn = false,
    this.asyncReturnWrapper,
    this._writtenReturnType,
    this.typeParameterNames = const [],
    this.typeParameterBounds = const {},
  }) {
    D4rtDiag.closureAllocs++;
  }

  // Constructor for declared functions (top-level or nested, not methods)
  /// [lenientBounds] is passed by PASS 1 only — see
  /// [_extractTypeParameterBounds] for why the two passes differ.
  InterpretedFunction.declaration(
    FunctionDeclaration declaration,
    Environment closure,
    RuntimeType? declaredReturnType,
    bool isNullable, {
    bool lenientBounds = false,
  }) : this._internal(
         declaration.functionExpression.parameters,
         declaration.functionExpression.body,
         closure,
         declaration.name.lexeme,
         isGetter: declaration.isGetter, // Pass getter flag
         isSetter: declaration.isSetter, // Pass setter flag
         ownerType: null, // Not defined within a class/enum
         isAbstract: false, // Non-method functions cannot be abstract
         isAsync: declaration
             .functionExpression
             .body
             .isAsynchronous, // Pass async flag
         isGenerator: declaration
             .functionExpression
             .body
             .isGenerator, // Pass generator flag
         isAsyncGenerator:
             declaration.functionExpression.body.isAsynchronous &&
             declaration
                 .functionExpression
                 .body
                 .isGenerator, // Pass async generator flag
         declaredReturnType: declaredReturnType,
         isNullable: isNullable,
         asyncReturnWrapper: _asyncReturnWrapper(
           declaration.functionExpression.body,
           declaration.returnType,
         ),
         typeParameterNames: _extractTypeParameterNames(
           declaration.functionExpression.typeParameters,
         ),
         typeParameterBounds: _extractTypeParameterBounds(
           declaration.functionExpression.typeParameters,
           closure,
           lenient: lenientBounds,
         ),
       );

  // Constructor for function expressions (anonymous)
  InterpretedFunction.expression(
    FunctionExpression expression,
    Environment closure,
  ) : this._internal(
        expression.parameters,
        expression.body,
        closure,
        null,
        ownerType: null, // Not defined within a class/enum
        isAbstract: false, // Anonymous functions cannot be abstract
        isAsync: expression.body.isAsynchronous, // Pass async flag
        isGenerator: expression.body.isGenerator, // Pass generator flag
        isAsyncGenerator:
            expression.body.isAsynchronous &&
            expression.body.isGenerator, // Pass async generator flag
        typeParameterNames: _extractTypeParameterNames(
          expression.typeParameters,
        ),
        typeParameterBounds: _extractTypeParameterBounds(
          expression.typeParameters,
          closure,
        ),
      );

  // Constructor for methods. [lenientBounds]: see [resolveTypeParameterBounds].
  InterpretedFunction.method(
    MethodDeclaration declaration,
    Environment closure,
    RuntimeType? owner, {
    bool lenientBounds = false,
  }) : this._internal(
         declaration.parameters,
         declaration.body,
         closure,
         declaration.name.lexeme,
         // Consider factory methods later
         isInitializer: false, // Methods are not initializers (usually)
         isGetter: declaration.isGetter, // Pass getter flag
         isSetter: declaration.isSetter, // Pass setter flag
         ownerType: owner, // Pass the owner type (class or enum)
         isAbstract: declaration.isAbstract, // Set the abstract flag
         isAsync: declaration.body.isAsynchronous, // Pass async flag
         isGenerator: declaration.body.isGenerator, // Pass generator flag
         isAsyncGenerator:
             declaration.body.isAsynchronous &&
             declaration.body.isGenerator, // Pass async generator flag
         writesDoubleReturn: _writesDoubleReturn(
           declaration.returnType,
           isAsync: declaration.body.isAsynchronous,
         ),
         asyncReturnWrapper: _asyncReturnWrapper(
           declaration.body,
           declaration.returnType,
         ),
         writtenReturnType: declaration.returnType,
         typeParameterNames: _extractTypeParameterNames(
           declaration.typeParameters,
         ),
         typeParameterBounds: _extractTypeParameterBounds(
           declaration.typeParameters,
           closure,
           lenient: lenientBounds,
         ),
       );

  /// The function-type return of a method from its written return type
  /// [node]: resolved in the method's environment, the inner type of an
  /// async method wrapped as written ([wrapper]). A name the environment does
  /// not resolve, and the method's own type parameters, stay `dynamic`.
  RuntimeType _writtenReturnRuntimeType(TypeAnnotation node, String? wrapper) {
    RuntimeType resolve(TypeAnnotation? type) {
      if (type == null) return const NamedRuntimeType('dynamic');
      if (type is NamedType &&
          typeParameterNames.contains(type.name.lexeme)) {
        return const NamedRuntimeType('dynamic');
      }
      try {
        return _resolveTypeAnnotationDynamic(type, _closure);
      } catch (_) {
        return const NamedRuntimeType('dynamic');
      }
    }

    if (wrapper == null) return resolve(node);
    final arguments = node is NamedType ? node.typeArguments?.arguments : null;
    return AppliedRuntimeType(asyncWrapperType(wrapper, _closure), [
      arguments != null && arguments.length == 1
          ? resolve(arguments.single)
          : const NamedRuntimeType('dynamic'),
    ]);
  }

  /// The type an async function's return type is written as
  /// ([asyncReturnWrapper]): `Stream` for `async*`, `FutureOr` when written
  /// so, else `Future`; null for a sync [body].
  static String? _asyncReturnWrapper(
    FunctionBody body,
    TypeAnnotation? returnType,
  ) {
    if (!body.isAsynchronous) return null;
    if (body.isGenerator) return 'Stream';
    if (returnType is NamedType && returnType.name.lexeme == 'FutureOr') {
      return 'FutureOr';
    }
    return 'Future';
  }

  /// The runtime type of the async wrapper [name] (`Future`, `FutureOr`,
  /// `Stream`) as [env] knows it; `FutureOr` is no bridged class and stands as
  /// its name, which [AppliedRuntimeType]'s subtyping reads (GEN-143).
  static RuntimeType asyncWrapperType(String name, Environment env) {
    if (name == 'FutureOr') return const NamedRuntimeType('FutureOr');
    final found = env.lookup(name);
    return found is RuntimeType ? found : NamedRuntimeType(name);
  }

  /// Whether [type], a method's written return type, makes an int it returns
  /// a double: `double` / `double?`, or `Future<double>` / `FutureOr<double>`
  /// for an async method.
  static bool _writesDoubleReturn(
    TypeAnnotation? type, {
    required bool isAsync,
  }) {
    if (ResolvedBinding.declaresDouble(type)) return true;
    if (!isAsync || type is! NamedType) return false;
    final name = type.name.lexeme;
    final arguments = type.typeArguments?.arguments;
    return (name == 'Future' || name == 'FutureOr') &&
        arguments != null &&
        arguments.length == 1 &&
        ResolvedBinding.declaresDouble(arguments.first);
  }

  /// The bounds of [typeParameters] resolved STRICTLY in [env]: an undefined
  /// bound throws.
  ///
  /// GitHub #9 — a method created while a module load is in progress is built
  /// with lenient bounds, because its bound may name a class a barrel has not
  /// exported yet (intl's `parseWith<R, P extends NumberParserBase<R>>`, which
  /// reaches `NumberParserBase` only through `intl.dart`). The bounds left
  /// unresolved are filled from this once the outermost load returns.
  static Map<String, RuntimeType?> resolveTypeParameterBounds(
    TypeParameterList? typeParameters,
    Environment env,
  ) => _extractTypeParameterBounds(typeParameters, env);

  // Constructor for constructors
  InterpretedFunction.constructor(
    ConstructorDeclaration declaration,
    Environment closure,
    RuntimeType? owner,
  ) : this._internal(
        declaration.parameters,
        declaration.body,
        closure,
        declaration.name?.lexeme ?? '', // Use '' for unnamed constructor
        isInitializer:
            declaration.factoryKeyword ==
            null, // Factory constructors are not initializers
        constructorInitializers:
            declaration.initializers, // Pass to renamed param
        ownerType: owner, // Pass the owner type (class or enum)
        isAbstract: false, // Constructors cannot be abstract
        isAsync: false, // Constructors cannot be async
        isFactory:
            declaration.factoryKeyword != null, // Detect factory constructors
        // OPEN B.1 — capture the redirect target for `factory X() = Y`.
        redirectedFactoryTarget: declaration.redirectedConstructor,
        // Constructors don't have their own type parameters - they inherit from their class
        typeParameterNames: const [],
        typeParameterBounds: const {},
      );

  @override
  int get arity {
    if (isSetter) return 1; // Setters always take one argument
    // Original logic for required positional parameters
    final params = _parameters?.parameters;
    if (params == null) return 0;
    return params.where((p) => p.isRequiredPositional).length;
  }

  /// The number of positional parameters this function *can* accept — required
  /// and optional together.
  ///
  /// Distinct from [arity], which counts only the **required** positional
  /// parameters. For `(Object e, [StackTrace? st])` [arity] is 1 while this is
  /// 2, and the difference matters whenever a caller must decide how many
  /// arguments to supply: native Dart passes both arguments to that closure,
  /// because `Function(Object, [StackTrace])` is a subtype of
  /// `Function(Object, StackTrace)`. Selecting on [arity] would drop the second
  /// argument for the optional form. See `errorHandlerArgs`.
  int get maxPositionalArity {
    final params = _parameters?.parameters;
    if (params == null) return 0;
    return params.where((p) => p.isPositional).length;
  }

  /// GEN-095 (D8f): true when the function can be called with no arguments,
  /// i.e. it has no required positional parameters and no required-named
  /// parameters. Used by the binary-expression visitor to decide whether to
  /// auto-invoke a function value (legitimate for zero-arg thunks, wrong for
  /// any callback that takes arguments — see semantics_gesture_delegate_test
  /// where `onHorizontalDrag == null` was crashing because the comparison
  /// auto-invoked the `(DragUpdateDetails d) {}` callback with []).
  bool get canCallWithoutArgs {
    final params = _parameters?.parameters;
    if (params == null || params.isEmpty) return true;
    for (final param in params) {
      // Optional positional is fine to omit; required-named
      // (`{required ...}`) is not. A required `super.x` named parameter has
      // never been counted as required here.
      if (param.isOptionalPositional) continue;
      if (param.isNamed) {
        if (param.isRequired && param is! SuperFormalParameter) return false;
        continue;
      }
      // A required positional parameter of any shape.
      return false;
    }
    return true;
  }

  /// Get all positional parameter names (required and optional).
  List<String> get positionalParameterNames {
    final params = _parameters?.parameters;
    if (params == null) return [];
    // `super.x` parameters are not listed, as they never were.
    return params
        .where((p) => p.isPositional && p is! SuperFormalParameter)
        .map((p) => p.name?.lexeme ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
  }

  /// Get all named parameter names.
  List<String> get namedParameterNames {
    final params = _parameters?.parameters;
    if (params == null) return [];
    // `super.x` parameters are not listed, as they never were.
    return params
        .where((p) => p.isNamed && p is! SuperFormalParameter)
        .map((p) => p.name?.lexeme ?? '')
        .where((n) => n.isNotEmpty)
        .toList();
  }

  /// Binds 'this' to a specific instance, returning a new callable
  /// where the closure has 'this' defined.
  Callable bind(RuntimeValue instance) {
    if (ownerType == null) {
      // Check ownerType instead of definingClass
      throw RuntimeD4rtException(
        "Cannot bind 'this' to a non-method function.",
      );
    }
    // In a class with a noSuchMethod other than Object's, Dart
    // implements an abstract member by a forwarder to that noSuchMethod.
    if (isAbstract &&
        instance is InterpretedInstance &&
        instance.klass.hasNonTrivialNoSuchMethod) {
      return NoSuchMethodForwarder(instance, this);
    }
    // Create a new environment that encloses the original function closure,
    // but defines 'this' locally.
    final boundEnvironment = Environment(enclosing: closure);
    boundEnvironment.define('this', instance);

    // Define class type parameters in bound environment
    if (instance is InterpretedInstance && ownerType is InterpretedClass) {
      final klass = ownerType as InterpretedClass;
      final instTypeArgs = instance.typeArguments ?? [];
      for (int i = 0; i < klass.typeParameterNames.length; i++) {
        final paramName = klass.typeParameterNames[i];
        final typeArg = i < instTypeArgs.length
            ? instTypeArgs[i]
            : TypeParameter(paramName);
        boundEnvironment.define(paramName, typeArg);
      }
    }

    // Extension type instances: define the representation field
    // so that `value` (or whatever the field is named) is accessible in the getter/method body
    if (instance is InterpretedExtensionTypeInstance &&
        ownerType is InterpretedExtensionType) {
      final extType = ownerType as InterpretedExtensionType;
      // Define the representation field name (e.g., 'value') to point to the wrapped value
      boundEnvironment.define(
        extType.representationFieldName,
        instance.representationValue,
      );
    }

    // Create a new function *instance* that uses the bound environment
    // Need to ensure all relevant properties (isGetter, isSetter, etc.) are copied.
    final boundFunction = InterpretedFunction._internal(
      _parameters,
      _body,
      boundEnvironment,
      _name,
      isInitializer: isInitializer,
      constructorInitializers: _constructorInitializers,
      isGetter: isGetter,
      isSetter: isSetter,
      ownerType: ownerType, // Pass ownerType
      isAbstract: isAbstract,
      isAsync: isAsync,
      isGenerator: isGenerator,
      isAsyncGenerator: isAsyncGenerator,
      isFactory: isFactory, // Copy the factory flag
      redirectedFactoryTarget: redirectedFactoryTarget, // Copy redirect target
      declaredReturnType: declaredReturnType,
      writesDoubleReturn: writesDoubleReturn,
      asyncReturnWrapper: asyncReturnWrapper,
      writtenReturnType: _writtenReturnType,
      typeParameterNames: typeParameterNames, // Copy type parameter names
      typeParameterBounds: typeParameterBounds, // Copy type parameter bounds
    );
    return boundFunction;
  }

  /// Helper to setup environment, bind args, and run initializers.
  /// Returns the execution environment and whether redirection occurred.
  _ExecutionPreparationResult _prepareExecutionEnvironment(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments,
    Map<String, Object?> namedArguments,
    List<RuntimeType>? typeArguments,
  ) {
    final executionEnvironment = Environment(enclosing: _closure);

    // For static methods, add static members of the owner class to the execution environment
    // This allows static methods to call other static methods without prefixing the class name
    bool hasThis = false;
    try {
      _closure.get('this');
      hasThis = true;
    } on RuntimeD4rtException {
      hasThis = false;
    }

    if (ownerType is InterpretedClass && !isInitializer && !hasThis) {
      final ownerClass = ownerType as InterpretedClass;
      if (Logger.isDebug) {
        Logger.debug(
          "[InterpretedFunction._prepareExecutionEnvironment] Adding static members of class '${ownerClass.name}' to execution environment.",
        );
      }

      // Add all static methods
      for (final entry in ownerClass.staticMethods.entries) {
        final methodName = entry.key;
        final method = entry.value;
        executionEnvironment.define(methodName, method);
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._prepareExecutionEnvironment] Added static method '$methodName' to execution environment.",
          );
        }
      }

      // Add all static getters
      for (final entry in ownerClass.staticGetters.entries) {
        final getterName = entry.key;
        final getter = entry.value;
        executionEnvironment.define(getterName, getter);
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._prepareExecutionEnvironment] Added static getter '$getterName' to execution environment.",
          );
        }
      }

      // Add all static setters
      for (final entry in ownerClass.staticSetters.entries) {
        final setterName = entry.key;
        final setter = entry.value;
        // Under its setter name, `v=`, so a static getter of the same
        // name keeps its binding and a bare `v = x` finds the setter.
        executionEnvironment.define(Environment.setterKey(setterName), setter);
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._prepareExecutionEnvironment] Added static setter '$setterName' to execution environment.",
          );
        }
      }

      // Add all static fields
      for (final entry in ownerClass.staticFields.entries) {
        final fieldName = entry.key;
        final fieldValue = entry.value;
        executionEnvironment.define(fieldName, fieldValue);
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._prepareExecutionEnvironment] Added static field '$fieldName' to execution environment.",
          );
        }
      }

      // OPEN B.9 — mark this scope as the static-field snapshot owner so that a
      // bare-identifier write to a snapshotted field (`value = value + 1`) is
      // propagated back to the class's authoritative static slot, not just the
      // discarded local snapshot. See [Environment.staticFieldSnapshotOwner].
      // The parameters and locals defined after this replace the
      // snapshot binding of their name, and are not propagated.
      executionEnvironment.markStaticFieldSnapshot(
        ownerClass,
        ownerClass.staticFields.keys,
      );
    }

    // Handle type parameters (generics) if provided
    if (typeArguments != null && typeArguments.isNotEmpty) {
      // Use the stored type parameter names from the declaration
      for (
        int i = 0;
        i < typeArguments.length && i < typeParameterNames.length;
        i++
      ) {
        final paramName = typeParameterNames[i];
        final typeArg = typeArguments[i];

        // Define the type parameter in the execution environment
        executionEnvironment.define(paramName, typeArg);

        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._prepareExecutionEnvironment] Defined type parameter '$paramName' = ${typeArg.name}",
          );
        }
      }
    }

    // Also handle declared type parameters without explicit type arguments
    // (needed for cases where a method has type parameters but no explicit type args are provided)
    if (typeParameterNames.isNotEmpty) {
      for (final paramName in typeParameterNames) {
        // Only define if not already defined by type arguments above
        if (!executionEnvironment.isDefinedLocally(paramName)) {
          // Create a placeholder TypeParameter
          final typeParam = TypeParameter(paramName);
          executionEnvironment.define(paramName, typeParam);

          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedFunction._prepareExecutionEnvironment] Defined placeholder type parameter '$paramName'",
            );
          }
        }
      }
    }

    final params = _parameters?.parameters;
    int positionalArgIndex = 0;
    final providedNamedArgs = namedArguments;
    final processedParamNames = <String>{};

    // Bug-96 FIX: Track super.param forwarding values.
    // These are collected during parameter processing and forwarded
    // to the super constructor call.
    final superPositionalForwards = <Object?>[];
    final superNamedForwards = <String, Object?>{};

    if (params != null) {
      for (final param in params) {
        String? paramName;
        Expression? defaultValueExpr;
        bool isRequired = false;
        bool isOptionalPositional = false;
        bool isNamed = false;
        bool isRequiredNamed = false;
        bool isFieldInitializing = false; // NEW flag
        bool isSuperParameter = false; // Bug-96: super.param forwarding

        // Determine parameter info. A default value is the parameter's own
        // default clause.
        final FormalParameter actualParam = param;
        defaultValueExpr = param.defaultClause?.value;
        paramName = actualParam.name?.lexeme;
        isRequired = actualParam.isRequiredPositional;
        isOptionalPositional = actualParam.isOptionalPositional;
        isNamed = actualParam.isNamed;
        isRequiredNamed = actualParam.isRequiredNamed;
        // Check if it's specifically a field-initializing parameter (this.x)
        if (actualParam is FieldFormalParameter) {
          isFieldInitializing = true;
        }
        // Bug-96: Check if it's a super-forwarding parameter (super.x)
        if (actualParam is SuperFormalParameter) {
          isSuperParameter = true;
        }

        if (paramName == null) {
          throw StateD4rtException("Parameter missing name");
        }
        processedParamNames.add(paramName);

        // Find corresponding argument and value
        Object? valueToDefine;
        bool argumentProvided = false;

        if (isOptionalPositional || isRequired) {
          if (positionalArgIndex < positionalArguments.length) {
            valueToDefine = positionalArguments[positionalArgIndex++];
            argumentProvided = true;
          }
        } else if (isNamed) {
          if (providedNamedArgs.containsKey(paramName)) {
            valueToDefine = providedNamedArgs[paramName];
            argumentProvided = true;
          }
        } else {
          // This should not happen if logic above is correct
          throw StateD4rtException(
            "Parameter '$paramName' is neither positional nor named?",
          );
        }

        // Handle defaults and required checks
        if (!argumentProvided) {
          if (defaultValueExpr != null) {
            final previousVisitorEnv = visitor.environment;
            try {
              // Default values evaluated in the *calling* scope (closure of the function)
              visitor.environment = _closure;
              // A default binds like a field initializer - an
              // int to a `double` widens, an empty `{}` to a `Set` is a set.
              valueToDefine = ResolvedBinding.fieldValue(
                actualParam.type,
                defaultValueExpr.accept<Object?>(visitor),
              );
            } finally {
              visitor.environment = previousVisitorEnv;
            }
          } else if (isRequired || isRequiredNamed) {
            throw RuntimeD4rtException(
              "Missing required ${isNamed ? 'named' : ''} argument for '$paramName' in function '${_name ?? '<anonymous>'}'.",
            );
          } else {
            // Optional parameters default to null if no default value specified
            valueToDefine = null;
          }
        }

        // Check the argument against the declared parameter type. Only
        // for values the caller supplied — see [_checkArgumentType] for why an
        // omitted optional and an evaluated default are deliberately outside
        // the check. This is the one point every call shape funnels through, so
        // direct, dynamic, method, constructor and closure calls are all
        // covered by the single site.
        if (argumentProvided) {
          valueToDefine = _checkArgumentType(
            executionEnvironment,
            actualParam,
            paramName,
            valueToDefine,
          );
        }

        // An optional super parameter (`[super.x]` / `{super.x}`) that
        // the caller omits and that carries no default in THIS constructor must
        // not be forwarded — otherwise we pass an explicit `null` to the parent
        // constructor and clobber the parent's own default. Skipping the
        // forward lets the parent apply its declared default (e.g.
        // `Parent(this.name, [this.value = 0])`). Required super params never
        // reach here unprovided (they throw above), so this only affects
        // genuinely omitted optionals.
        final omittedOptionalSuperParam =
            isSuperParameter &&
            !argumentProvided &&
            defaultValueExpr == null &&
            !(isRequired || isRequiredNamed);

        // Define variable in execution scope OR Initialize field
        if (isSuperParameter) {
          // Bug-96: It's a `super.paramName` parameter. Collect the value
          // to forward to the super constructor call.
          if (!omittedOptionalSuperParam) {
            if (isNamed || isRequiredNamed) {
              superNamedForwards[paramName] = valueToDefine;
            } else {
              superPositionalForwards.add(valueToDefine);
            }
          }
          // Also define it in the local scope so it can be referenced in the body
          executionEnvironment.define(paramName, valueToDefine);
          // Bug-96b: also store on `this` so plain `this.<paramName>` access
          // works in the script body when no bridgedSuperObject is realised
          // (typical for `super.key` on Widget subclasses). Mirrors
          // tom_d4rt_ast/lib/src/runtime/callable.dart.
          try {
            final thisValue = _closure.get('this');
            if (thisValue is InterpretedInstance) {
              // No noSuchMethod for the interpreter's own store.
              thisValue.keepSuperParameter(paramName, valueToDefine);
            } else if (thisValue is RuntimeValue) {
              thisValue.set(paramName, valueToDefine);
            }
          } catch (_) {
            // No 'this' in scope; forwarding alone is enough.
          }
        } else if (isFieldInitializing) {
          // It's a `this.fieldName` parameter. Initialize the field directly.
          final thisValue =
              _closure.get('this')
                  as RuntimeValue; // Get 'this' as RuntimeValue
          // Directly call set on the RuntimeValue (works for both Instance and EnumValue)
          // We don't need the visitor here, as field init parameters don't call setters.
          if (Logger.isDebug) {
            Logger.debug(
              "[_prepareEnv] Attempting to set this.$paramName = $valueToDefine for instance ${thisValue.hashCode}",
            );
          }
          // A closure literal bound to a field declared with a function type
          // takes that type's return type (GEN-140 closures).
          if (valueToDefine is InterpretedFunction &&
              thisValue is InterpretedInstance) {
            ResolvedBinding.contextTypedClosure(
              thisValue.klass.fieldTypeAnnotation(paramName),
              valueToDefine,
            );
          }
          thisValue.set(paramName, valueToDefine);
        } else {
          // It's a regular parameter. Define it in the execution environment.
          executionEnvironment.define(paramName, valueToDefine);
          // The written type, for an extension call on it.
          final writtenType = actualParam.type;
          if (writtenType != null) {
            executionEnvironment.declareAnnotation(paramName, writtenType);
          }
        }
      }

      // Final Validation
      if (positionalArgIndex < positionalArguments.length) {
        throw RuntimeD4rtException(
          "Too many positional arguments. Expected at most $maxPositionalArity, got ${positionalArguments.length}.",
        );
      }
      for (final providedName in providedNamedArgs.keys) {
        if (!processedParamNames.contains(providedName)) {
          throw RuntimeD4rtException(
            "Function '${_name ?? '<anonymous>'}' does not have a parameter named '$providedName'.",
          );
        }
      }
    } else if (positionalArguments.isNotEmpty || providedNamedArgs.isNotEmpty) {
      throw RuntimeD4rtException(
        "Function '${_name ?? '<anonymous>'}' takes no arguments, but arguments were provided.",
      );
    }

    bool explicitSuperCalled = false; // Track if super() or this() was called
    bool redirected = false;
    if (isInitializer) {
      // Only run initializers for constructors
      // Determine superclass ONLY if owner is a class
      InterpretedClass? superClass;
      if (ownerType is InterpretedClass) {
        final ownerClass = ownerType as InterpretedClass; // Cast to local var
        superClass = ownerClass.superclass;
      }

      // Get 'this' which could be InterpretedInstance OR InterpretedEnumValue
      final RuntimeValue thisValue = _closure.get('this') as RuntimeValue;

      if (_constructorInitializers != null &&
          _constructorInitializers.isNotEmpty) {
        final originalVisitorEnv = visitor.environment;
        try {
          // Initializers run in the environment of the constructor *body*,
          // which encloses the closure (with 'this') and params.
          visitor.environment = executionEnvironment;

          for (final initializer in _constructorInitializers) {
            if (initializer is ConstructorFieldInitializer) {
              // Handles: this.fieldName = expression
              final fieldName = initializer.fieldName.name;
              final value = initializer.expression.accept<Object?>(visitor);
              if (value is AsyncSuspensionRequest) {
                // Await in constructor field initializers is not allowed in Dart
                // The parser would normally catch this, but if it gets here we should provide guidance
                throw RuntimeD4rtException(
                  "Dart language does not allow 'await' expressions in constructor field initializers. "
                  "Consider using a static async factory method instead: "
                  "static Future<${ownerType?.name ?? 'YourClass'}> create() async { /* await initialization */ }",
                );
              }
              thisValue.set(
                fieldName,
                value,
              ); // No visitor needed for direct field init
            } else if (initializer is SuperConstructorInvocation) {
              // Handles: super(...) or super.named(...)
              if (explicitSuperCalled) {
                throw RuntimeD4rtException(
                  "Cannot call 'super' or 'this' multiple times in a constructor initializer list.",
                );
              }
              if (ownerType is! InterpretedClass) {
                // Should not happen if this is called from a constructor
                throw StateD4rtException(
                  "Super constructor call outside of class context.",
                );
              }
              final ownerClass = ownerType as InterpretedClass;
              final InterpretedClass? dartSuperClass = ownerClass.superclass;
              final BridgedClass? bridgedSuperClass =
                  ownerClass.bridgedSuperclass;

              if (dartSuperClass == null && bridgedSuperClass == null) {
                throw RuntimeD4rtException(
                  "Cannot call 'super' in constructor of class '${ownerType?.name}' because it has no superclass.",
                ); // Use ownerType?.name
              }

              final superConstructorName =
                  initializer.constructorName?.name ?? '';

              if (dartSuperClass != null) {
                final superConstructor = dartSuperClass.findConstructor(
                  superConstructorName,
                );
                if (superConstructor == null) {
                  throw RuntimeD4rtException(
                    "Superclass '${dartSuperClass.name}' does not have a constructor named '$superConstructorName'.",
                  );
                }
                // Evaluate arguments (existing logic)
                final (
                  superPositionalArgs,
                  superNamedArgs,
                ) = _evaluateArgumentsForInvocation(
                  visitor,
                  initializer.argumentList,
                  "super()",
                );
                // Cluster C: merge super-formal parameter forwards (Bug-96)
                // into the explicit super-call argument lists. A constructor
                // like `_AnchorDelegate({required super.config}) :
                // super(modeName: 'anchor')` must forward `config` to the
                // super constructor in addition to the explicit `modeName`.
                // Positional forwards prepend (Dart spec: super-formals
                // occupy the leading positions); named forwards fill in only
                // if not already explicitly supplied.
                final mergedPositional = List<Object?>.from(
                  superPositionalForwards,
                )..addAll(superPositionalArgs);
                final mergedNamed = Map<String, Object?>.from(superNamedArgs);
                for (final entry in superNamedForwards.entries) {
                  mergedNamed.putIfAbsent(entry.key, () => entry.value);
                }
                // Call Dart super constructor (existing logic)
                final superCallResult = superConstructor
                    .bind(thisValue)
                    .call(visitor, mergedPositional, mergedNamed);
                if (superCallResult is AsyncSuspensionRequest) {
                  throw StateD4rtException(
                    "Internal error: Super constructor call returned SuspendedState.",
                  );
                }
              } else if (bridgedSuperClass != null) {
                final constructorAdapter = bridgedSuperClass
                    .findConstructorAdapter(superConstructorName);
                if (constructorAdapter == null) {
                  // Bug-46 FIX (mirrors tom_d4rt_ast/callable.dart):
                  // abstract widget base classes are emitted with empty
                  // `constructors: {}`. When an interface proxy is
                  // registered for the bridged type, skip the super-call
                  // — the proxy will materialize at the bridge boundary,
                  // reading child/key/etc. from the InterpretedInstance.
                  if (D4.hasInterfaceProxy(bridgedSuperClass.name)) {
                    // C7: A small set of opt-in proxies need the script's
                    // `super(...)` argument list captured onto the
                    // InterpretedInstance so their `create()` factory can
                    // forward to the native super-constructor (e.g.
                    // TwoDimensionalScrollView/Viewport/RenderTwoDim..
                    // Viewport, whose constructors are abstract-stripped).
                    // Capturing for *every* registered proxy is unsafe — the
                    // captured `child` / `children` args leak across the
                    // secondary rendering test stream and produce 30 s HTTP
                    // timeouts on `render_error_box_test.dart` onward — so
                    // capture is gated by `D4.proxyCapturesSuperArgs(name)`.
                    // Legacy proxies (Intent / Action / InheritedWidget tag
                    // wrappers, Stateless/StatefulWidget, the RenderObject
                    // widget bases, …) keep the previous behaviour.
                    if (thisValue is InterpretedInstance &&
                        D4.proxyCapturesSuperArgs(bridgedSuperClass.name)) {
                      try {
                        final (p, n) = _evaluateArgumentsForInvocation(
                          visitor,
                          initializer.argumentList,
                          "super()",
                        );
                        final capturedPositional = List<Object?>.from(p);
                        final capturedNamed = Map<String, Object?>.from(n);
                        // Merge in super-formal forwards (super.foo
                        // parameters declared in the user constructor).
                        capturedPositional.insertAll(
                          0,
                          superPositionalForwards,
                        );
                        for (final entry in superNamedForwards.entries) {
                          capturedNamed.putIfAbsent(
                            entry.key,
                            () => entry.value,
                          );
                        }
                        thisValue.superCallPositionalArgs = capturedPositional;
                        thisValue.superCallNamedArgs = capturedNamed;
                      } catch (e) {
                        if (Logger.isDebug) {
                          Logger.debug(
                            "[SuperCall] Argument evaluation failed for proxy-only bridged super '${bridgedSuperClass.name}': $e — proceeding without capture.",
                          );
                        }
                      }
                    }
                    if (Logger.isDebug) {
                      Logger.debug(
                        "[SuperCall] Bridged superclass '${bridgedSuperClass.name}' has no '$superConstructorName' constructor adapter, but an interface proxy is registered — skipping super() call (the proxy will be created at the bridge boundary).",
                      );
                    }
                    explicitSuperCalled = true;
                    continue;
                  }
                  // Plan I (deferred): a broader runtime no-op for abstract
                  // bridged superclasses without constructor adapters caused
                  // cross-test contamination in the gii suite (scripts that
                  // previously aborted at super() now ran through and left
                  // Flutter widget state lingering between tests). The
                  // `isAbstract` flag is still emitted by the generator and
                  // surfaced on `BridgedClass` for future targeted fixes,
                  // but the runtime fallback here intentionally only fires
                  // for explicitly-registered interface proxies (above).
                  // TwoDimensionalScrollView et al. need a dedicated
                  // interface proxy in d4rt_runtime_registrations.dart.
                  throw RuntimeD4rtException(
                    "Bridged superclass '${bridgedSuperClass.name}' does not have a constructor named '$superConstructorName'. Check bridge definition.",
                  );
                }
                // Evaluate arguments (using helper)
                final (
                  superPositionalArgs,
                  superNamedArgs,
                ) = _evaluateArgumentsForInvocation(
                  visitor,
                  initializer.argumentList,
                  "super()",
                );
                // Call the bridged constructor adapter
                try {
                  // Adapter needs the *visitor* and args. It does NOT operate on 'thisValue' directly.
                  // The adapter is responsible for finding/creating the native object.
                  final nativeSuperObject = constructorAdapter(
                    visitor,
                    superPositionalArgs,
                    superNamedArgs,
                  );

                  // We need to associate this new native object with our current instance.
                  if (thisValue is InterpretedInstance) {
                    // Store the returned native object in the public field
                    thisValue.bridgedSuperObject =
                        nativeSuperObject; // Use the public field
                    if (Logger.isDebug) {
                      Logger.debug(
                        "[SuperCall] Stored native object from bridged super constructor '$superConstructorName' ($nativeSuperObject)",
                      );
                    }
                  } else {
                    // This case (e.g., calling super() from an enum constructor?) seems unlikely/invalid.
                    throw StateD4rtException(
                      "Cannot call super() constructor on non-instance 'this'.",
                    );
                  }
                } on RuntimeD4rtException catch (e) {
                  // Carry the preserved trace across the re-wrap.
                  throw RuntimeD4rtException(
                    "Error during bridged super constructor '$superConstructorName': ${e.message}",
                    originalStackTrace: e.originalStackTrace,
                    originalException: e.originalException,
                  );
                } catch (e, s) {
                  throw RuntimeD4rtException(
                    "Native error during bridged super constructor '$superConstructorName': $e",
                    originalException: e,
                    originalStackTrace: s,
                  );
                }
              } else {
                // Should be impossible given the check at the start
                throw StateD4rtException(
                  "Internal error: No superclass found despite initial check.",
                );
              }
              explicitSuperCalled = true;
            } else if (initializer is RedirectingConstructorInvocation) {
              // Handles: this(...)
              if (explicitSuperCalled) {
                throw RuntimeD4rtException(
                  "Cannot call 'super' or 'this' multiple times in a constructor initializer list.",
                );
              }

              final targetConstructorName =
                  initializer.constructorName?.name ?? '';
              InterpretedFunction? targetConstructor;
              if (ownerType is InterpretedClass) {
                final ownerClass =
                    ownerType as InterpretedClass; // Cast to local var
                targetConstructor = ownerClass.findConstructor(
                  targetConstructorName,
                );
              }
              if (targetConstructor == null) {
                throw RuntimeD4rtException(
                  "Class '${ownerType?.name ?? '<unknown>'}' does not have a constructor named '$targetConstructorName' for redirection.",
                ); // Use ownerType?.name
              }

              // Evaluate arguments for this(...) call.
              // Dart 3 permits named arguments anywhere in the argument list,
              // so we no longer enforce a "named must come last" ordering.
              final List<Object?> targetPositionalArgs = [];
              final Map<String, Object?> targetNamedArgs = {};
              for (final arg in initializer.argumentList.arguments) {
                final argValue = arg.accept<Object?>(visitor);
                if (argValue is AsyncSuspensionRequest) {
                  throw RuntimeD4rtException(
                    "Dart language does not allow 'await' expressions in redirecting constructor call arguments. "
                    "Consider using a static async factory method instead: "
                    "static Future<${ownerType?.name ?? 'YourClass'}> create() async { /* await initialization */ }",
                  );
                }

                if (arg is NamedArgument) {
                  final name = arg.name.lexeme;
                  // Use already evaluated value
                  if (targetNamedArgs.containsKey(name)) {
                    throw RuntimeD4rtException(
                      "Named argument '$name' provided multiple times to this().",
                    );
                  }
                  targetNamedArgs[name] = argValue;
                } else {
                  targetPositionalArgs.add(
                    argValue,
                  ); // Use already evaluated value
                }
              }

              // Call the target constructor, bound to the *same* instance
              // NOTE: Redirecting constructor call CANNOT suspend
              final redirectCallResult = targetConstructor
                  .bind(thisValue)
                  .call(visitor, targetPositionalArgs, targetNamedArgs);
              if (redirectCallResult is AsyncSuspensionRequest) {
                // Should not happen as constructors are not async
                throw StateD4rtException(
                  "Internal error: Redirecting constructor call returned SuspendedState.",
                );
              }

              explicitSuperCalled = true;
              redirected = true; // Mark that redirection occurred
            } else if (initializer is AssertInitializer) {
              // Handles: assert(condition) or assert(condition, message)
              final conditionValue = initializer.condition.accept<Object?>(
                visitor,
              );
              if (conditionValue is AsyncSuspensionRequest) {
                throw RuntimeD4rtException(
                  "Dart language does not allow 'await' expressions in constructor assert initializers.",
                );
              }
              if (conditionValue != true) {
                // Evaluate message if provided
                String? messageValue;
                if (initializer.message != null) {
                  final msgResult = initializer.message!.accept<Object?>(
                    visitor,
                  );
                  if (msgResult is AsyncSuspensionRequest) {
                    throw RuntimeD4rtException(
                      "Dart language does not allow 'await' expressions in constructor assert initializers.",
                    );
                  }
                  messageValue = msgResult?.toString();
                }
                // Escapes the `on RuntimeD4rtException` re-wrap in
                // RuntimeType.instantiate ("Error during constructor execution
                // for class 'X': ...") precisely because it is no longer one —
                // so the AssertionError reaches the script intact.
                throw AssertionError(
                  messageValue ??
                      "Assertion failed in constructor initializer: ${initializer.condition.toSource()}",
                );
              }
            } else {
              throw StateD4rtException(
                "Unknown constructor initializer type: ${initializer.runtimeType}",
              );
            }
          }
        } finally {
          visitor.environment =
              originalVisitorEnv; // Restore visitor environment
        }
      }

      // If no explicit super() or this() was called, and there IS a superclass,
      // implicitly call the superclass's unnamed constructor.
      // Bug-96 FIX: Pass any collected super.param forwarding values.
      if (!explicitSuperCalled && superClass != null) {
        final defaultSuperConstructor = superClass.findConstructor('');
        if (defaultSuperConstructor != null) {
          // Call the default super constructor, bound to the *current* instance
          // NOTE: Default super constructor call CANNOT suspend
          final defaultSuperResult = defaultSuperConstructor
              .bind(thisValue)
              .call(visitor, superPositionalForwards, superNamedForwards);
          if (defaultSuperResult is AsyncSuspensionRequest) {
            // Should not happen as constructors are not async
            throw StateD4rtException(
              "Internal error: Implicit super constructor call returned SuspendedState.",
            );
          }
        } else if (superClass.constructors.isNotEmpty) {
          // Superclass has explicit constructors but no default one - error
          throw RuntimeD4rtException(
            "Implicit call to superclass '${superClass.name}' default constructor failed: No default constructor found.",
          );
        }
        // If superclass has NO explicit constructors, it uses the implicit default
        // constructor which does nothing - no need to call it explicitly
      }

      // Implicit super() for bridged superclasses.
      // When an interpreted class extends a bridged class (e.g., `class CounterNotifier extends ChangeNotifier`)
      // and has no explicit super() call, the bridged default constructor must be invoked
      // to initialize `bridgedSuperObject`. Without this, inherited method lookups fail.
      if (!explicitSuperCalled &&
          superClass == null &&
          ownerType is InterpretedClass) {
        final ownerClass = ownerType as InterpretedClass;
        final bridgedSuperClass = ownerClass.bridgedSuperclass;
        if (bridgedSuperClass != null &&
            thisValue is InterpretedInstance &&
            thisValue.bridgedSuperObject == null) {
          final defaultBridgedCtor = bridgedSuperClass.findConstructorAdapter(
            '',
          );
          if (defaultBridgedCtor != null) {
            try {
              final nativeSuperObject = defaultBridgedCtor(visitor, [], {});
              thisValue.bridgedSuperObject = nativeSuperObject;
              if (Logger.isDebug) {
                Logger.debug(
                  "[ImplicitSuperCall] Stored native object from bridged super constructor '' ($nativeSuperObject)",
                );
              }
            } on RuntimeD4rtException catch (e) {
              // Carry the preserved trace across the re-wrap.
              throw RuntimeD4rtException(
                "Error during implicit bridged super constructor: ${e.message}",
                originalStackTrace: e.originalStackTrace,
                originalException: e.originalException,
              );
            } catch (e, s) {
              throw RuntimeD4rtException(
                "Native error during implicit bridged super constructor: $e",
                originalException: e,
                originalStackTrace: s,
              );
            }
          }
        }
      }
    }

    return _ExecutionPreparationResult(executionEnvironment, redirected);
  }

  /// Validate type arguments for generic functions/methods
  void _validateTypeArguments(
    List<RuntimeType>? typeArguments,
    List<Object?> positionalArguments,
    Map<String, Object?> namedArguments,
  ) {
    if (typeArguments == null || typeArguments.isEmpty) {
      return; // No type arguments to validate
    }

    // For factory constructors, type arguments come from the class, not the method
    // Skip validation if this is a factory constructor or regular constructor
    if (isFactory || isInitializer) {
      return; // Factory constructors inherit type parameters from their class
    }

    // Validate that the number of type arguments matches the number of type parameters
    if (typeArguments.length > typeParameterNames.length) {
      throw RuntimeD4rtException(
        "Too many type arguments for function '${_name ?? '<anonymous>'}'. Expected at most ${typeParameterNames.length}, got ${typeArguments.length}.",
      );
    }

    // Check type bounds for each type argument
    _validateTypeBounds(typeArguments);

    // Validate parameter types against type arguments
    _validateParameterTypes(typeArguments, positionalArguments, namedArguments);

    // Check return type constraints (will be validated at return time)
    // Return type validation happens in visitReturnStatement

    if (Logger.isDebug) {
      Logger.debug(
        "[InterpretedFunction._validateTypeArguments] Validated ${typeArguments.length} type arguments for function '${_name ?? '<anonymous>'}'",
      );
    }
  }

  /// Validate that type arguments respect their bounds constraints
  void _validateTypeBounds(List<RuntimeType> typeArguments) {
    for (
      int i = 0;
      i < typeArguments.length && i < typeParameterNames.length;
      i++
    ) {
      final typeArg = typeArguments[i];
      final paramName = typeParameterNames[i];
      final bound = typeParameterBounds[paramName];

      if (Logger.isDebug) {
        Logger.debug(
          "[InterpretedFunction._validateTypeBounds] Type parameter '$paramName' bound check for argument '${typeArg.name}'",
        );
      }

      if (bound != null) {
        // Check if the type argument satisfies the bound constraint
        bool satisfiesBound = _checkTypeSatisfiesBound(typeArg, bound);

        if (!satisfiesBound) {
          throw RuntimeD4rtException(
            "Type argument '${typeArg.name}' for type parameter '$paramName' does not satisfy bound '${bound.name}' in function '${_name ?? '<anonymous>'}'",
          );
        }

        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._validateTypeBounds] Type parameter '$paramName' with argument '${typeArg.name}' satisfies bound '${bound.name}'",
          );
        }
      } else {
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._validateTypeBounds] Type parameter '$paramName' has no bound constraint",
          );
        }
      }

      // Example basic validation - could be extended
      if (typeArg.name == 'Null') {
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._validateTypeBounds] Warning: Null type argument for parameter '$paramName'",
          );
        }
      }
    }
  }

  /// Check if a type argument satisfies a bound constraint
  bool _checkTypeSatisfiesBound(RuntimeType typeArg, RuntimeType bound) {
    // If the type argument is the same as the bound, it satisfies the constraint
    if (typeArg == bound || typeArg.name == bound.name) {
      return true;
    }

    // Special handling for common native types
    if (bound.name == 'num') {
      // Check if typeArg is a numeric type
      if (typeArg is BridgedClass) {
        return typeArg.nativeType == int ||
            typeArg.nativeType == double ||
            typeArg.nativeType == num;
      }
      // For other types, check the name
      return typeArg.name == 'int' ||
          typeArg.name == 'double' ||
          typeArg.name == 'num';
    }

    if (bound.name == 'Object') {
      // Everything extends Object (except possibly void/dynamic)
      return typeArg.name != 'void';
    }

    if (bound.name == 'Comparable') {
      // Check if the type implements Comparable
      if (typeArg is BridgedClass) {
        try {
          // num joins the list of comparable types
          // num is the supertype of int and double and implements Comparable<num>
          return typeArg.nativeType == String ||
              typeArg.nativeType == int ||
              typeArg.nativeType == double ||
              typeArg.nativeType == num ||
              typeArg.nativeType == DateTime;
        } catch (e) {
          return false;
        }
      }
      // num joins the list of comparable types
      return typeArg.name == 'String' ||
          typeArg.name == 'int' ||
          typeArg.name == 'double' ||
          typeArg.name == 'num';
    }

    // Check if the type argument is a subtype of the bound
    try {
      return typeArg.isSubtypeOf(bound);
    } catch (e) {
      if (Logger.isDebug) {
        Logger.debug(
          "[InterpretedFunction._checkTypeSatisfiesBound] Error checking subtype relationship: $e",
        );
      }
      // If we can't determine the relationship, default to allowing it
      // In a stricter implementation, this might default to false
      return true;
    }
  }

  /// Validate that positional and named arguments match the expected types
  void _validateParameterTypes(
    List<RuntimeType> typeArguments,
    List<Object?> positionalArguments,
    Map<String, Object?> namedArguments,
  ) {
    // Basic validation - check if arguments are compatible with function signature
    // This is a simplified implementation

    if (Logger.isDebug) {
      Logger.debug(
        "[InterpretedFunction._validateParameterTypes] Validating ${positionalArguments.length} positional and ${namedArguments.length} named arguments",
      );
    }

    // For each positional argument, try basic type compatibility check
    for (int i = 0; i < positionalArguments.length; i++) {
      final argument = positionalArguments[i];

      if (argument != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._validateParameterTypes] Argument $i: ${argument.runtimeType}",
          );
        }

        // Additional type checking could be implemented here
        // For example, checking against expected parameter types from function signature
      }
    }

    // For each named argument, try basic type compatibility check
    for (final entry in namedArguments.entries) {
      final argName = entry.key;
      final argValue = entry.value;

      if (argValue != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedFunction._validateParameterTypes] Named argument '$argName': ${argValue.runtimeType}",
          );
        }
      }
    }

    // More sophisticated validation would require:
    // 1. Access to the function's parameter type annotations
    // 2. Type substitution logic for generic parameters
    // 3. Runtime type compatibility checking
  }

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    // Establish `D4.activeVisitor` for the duration of every interpreted
    // function call. This makes the visitor available to any native code
    // path that the user function triggers — most importantly the
    // `InterpretedInstance.==` / `.hashCode` overrides, which dispatch
    // through the active visitor when native Dart collections
    // (`Map<UserCell, …>`, `Set<UserCell>`, …) look up keys. Without this
    // wrap, native container operations downstream of a `targetValue[key]`
    // (visitIndexExpression) read `D4.activeVisitor == null` and silently
    // fall back to identity hashing, breaking content-equality lookups.
    //
    // Hot path: push/pop the active visitor directly rather than via
    // `withActiveVisitor`, whose `T Function()` argument allocates a closure on
    // every interpreted function call. The save/set/restore semantics are
    // identical (nesting included).
    final previousActiveVisitor = D4.pushActiveVisitor(visitor);
    // The interpreted call stack (D4rtCallStack): an error leaving this call
    // is snapshotted against the stack as it stood when it was raised.
    final callStack = visitor.callStack;
    callStack.enter(_name ?? '<anonymous>');
    // Until the body's first statement runs, the frame is at the body — which
    // is all an expression-bodied function ever has.
    callStack.current = _body;
    try {
      return _callImpl(
        visitor,
        positionalArguments,
        namedArguments,
        typeArguments,
      );
    } catch (error) {
      callStack.recordEscape(error);
      rethrow;
    } finally {
      callStack.exit();
      D4.popActiveVisitor(previousActiveVisitor);
    }
  }

  Object? _callImpl(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments,
    Map<String, Object?> namedArguments,
    List<RuntimeType>? typeArguments,
  ) {
    if (Logger.isDebug) {
      Logger.debug(
        "[InterpretedFunction.call] Called '${_name ?? 'anonymous'}' with ${positionalArguments.length} positional, ${namedArguments.length} named arguments.",
      );
    }

    final previousFunction = visitor.currentFunction;
    final previousAsyncState = visitor.currentAsyncState;

    D4rtDiag.enterCall();
    try {
      visitor.currentFunction = this;

      // OPEN B.1 — redirecting factory `factory X(..) = Y(.named)`: resolve the
      // redirect target and instantiate it, forwarding the call arguments.
      // The factory body is empty, so this short-circuits normal execution.
      if (isFactory && redirectedFactoryTarget != null) {
        // The outer finally restores visitor.currentFunction.
        return _instantiateRedirectedFactory(
          visitor,
          positionalArguments,
          namedArguments,
        );
      }

      final preparationResult = _prepareExecutionEnvironment(
        visitor,
        positionalArguments,
        namedArguments,
        typeArguments,
      );

      // Validate generic type arguments if provided
      _validateTypeArguments(
        typeArguments,
        positionalArguments,
        namedArguments,
      );

      final executionEnvironment = preparationResult.environment;
      final redirected = preparationResult.redirected;

      final previousCurrentFunction = visitor.currentFunction; // Save previous
      visitor.currentFunction = this; // Set current function
      final previousAsyncState =
          visitor.currentAsyncState; // Save current async state

      try {
        if (isAsyncGenerator) {
          // Handle async* functions - return a Stream
          return _createAsyncGeneratorStream(
            visitor,
            executionEnvironment,
            redirected,
          );
        } else if (isGenerator) {
          // Handle sync* functions - return an Iterable
          return _createSyncGeneratorIterable(
            visitor,
            executionEnvironment,
            redirected,
          );
        } else if (isAsync) {
          final completer = Completer<Object?>();

          // Determine the first state (AST node)
          AstNode? initialStateIdentifier;
          final bodyToExecute = _body;
          if (!redirected) {
            if (bodyToExecute is BlockFunctionBody) {
              initialStateIdentifier =
                  bodyToExecute.block.statements.firstOrNull;
            } else if (bodyToExecute is ExpressionFunctionBody) {
              initialStateIdentifier = bodyToExecute.expression;
            } else if (bodyToExecute is EmptyFunctionBody) {
              initialStateIdentifier =
                  null; // Empty function, completes immediately
            } else {
              throw StateD4rtException(
                "Unhandled function body type for async state machine: ${bodyToExecute.runtimeType}",
              );
            }
          } else {
            // Redirecting constructor, completes with 'this'
            initialStateIdentifier = null;
          }

          // Create the initial state
          final asyncState = AsyncExecutionState(
            environment: executionEnvironment,
            completer: completer,
            nextStateIdentifier: initialStateIdentifier,
            function: this,
          );

          // Handle cases where the function completes immediately
          if (initialStateIdentifier == null) {
            if (redirected) {
              completer.complete(executionEnvironment.get('this'));
            } else {
              completer.complete(null); // Empty function
            }
          } else {
            // The engine will take care of scheduling (ex: via Future.microtask)
            // Put the visitor in the initial state for the engine
            visitor.currentAsyncState = asyncState;
            _startAsyncStateMachine(visitor, asyncState);
          }

          // Return immediately the Future
          return completer.future;
        } else {
          Object? syncResult;
          final previousVisitorEnv = visitor.environment; // Save env
          try {
            if (isAbstract) {
              throw RuntimeD4rtException(
                "Cannot call abstract method '${_name ?? '<abstract>'}'.",
              );
            }

            final bodyToExecute = _body;

            if (!redirected) {
              if (bodyToExecute is BlockFunctionBody) {
                // PR #6: a block body that runs off its end returns null; only
                // `return` yields a value, and it arrives as a
                // ReturnException. executeBlock's own result is the LAST
                // STATEMENT's value, which used to leak (`Object? f() {
                // probe(); }` returned probe's result). A suspension request
                // is kept for the check below.
                final completion = visitor.executeBlock(
                  bodyToExecute.block.statements,
                  executionEnvironment,
                );
                syncResult = completion is AsyncSuspensionRequest
                    ? completion
                    : null;
              } else if (bodyToExecute is ExpressionFunctionBody) {
                visitor.environment = executionEnvironment;
                syncResult = bodyToExecute.expression.accept<Object?>(visitor);
              } else if (bodyToExecute is EmptyFunctionBody) {
                if (!isInitializer && _name != null) {
                  throw RuntimeD4rtException(
                    "Cannot execute non-constructor function $_name' with empty body.",
                  );
                }
                syncResult = null;
              } else {
                throw StateD4rtException(
                  "Unhandled function body type: ${bodyToExecute.runtimeType}",
                );
              }
            } else {
              if (Logger.isDebug) {
                Logger.debug(
                  " [InterpretedFunction.call sync] Body skipped due to redirecting constructor for $_name",
                );
              }
              // If redirected, the value is 'this'
              syncResult = _closure.get('this');
            }
          } on ReturnException catch (returnExc) {
            syncResult = returnExc.value;
          } finally {
            visitor.currentFunction =
                previousCurrentFunction; // Restore function
            visitor.environment = previousVisitorEnv; // Restore environment
          }

          // For initializers (constructors), always return 'this'
          if (isInitializer) {
            try {
              return _closure.get('this');
            } catch (_) {
              throw StateD4rtException(
                "Internal error: 'this' not found in bound constructor environment.",
              );
            }
          } else {
            // Check if the synchronous execution resulted in a suspension (shouldn't happen if await is blocked)
            if (syncResult is AsyncSuspensionRequest) {
              throw StateD4rtException(
                "Internal error: Synchronous function returned SuspendedState.",
              );
            }
            return widenReturnValue(syncResult); // Return sync result
          }
        }
      } on ReturnException catch (e) {
        // Catch return from synchronous functions
        return widenReturnValue(e.value);
      } finally {
        visitor.currentFunction = previousCurrentFunction; // Restore previous

        // Restaurer l'état asynchrone précédent au lieu de l'écraser
        visitor.currentAsyncState = previousAsyncState;
        if (Logger.isDebug) {
          Logger.debug(
            " [InterpretedFunction.call FINALLY] Restored currentFunction and currentAsyncState. AsyncState is now: ${visitor.currentAsyncState?.hashCode}",
          );
        }
      }
    } on ReturnException catch (e) {
      // Catch return from asynchronous functions
      return widenReturnValue(e.value);
    } finally {
      visitor.currentFunction = previousFunction;
      visitor.currentAsyncState = previousAsyncState;
      D4rtDiag.exitCall();
    }
  }

  /// OPEN B.1 — resolve a redirecting factory's target (`factory X(..) = Y` or
  /// `= Y.named`) and instantiate it, forwarding the already-evaluated call
  /// arguments. Supports interpreted and bridged target classes. Generic
  /// redirect targets (`= Y<int>`) instantiate `Y`; explicit type arguments on
  /// the redirect target are not separately bound (rare; covered by the target
  /// class's own type-argument handling).
  Object? _instantiateRedirectedFactory(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments,
    Map<String, Object?> namedArguments,
  ) {
    final target = redirectedFactoryTarget!;
    final NamedType typeNode = target.type;

    // Resolve the target class name and optional named-constructor part. The
    // unresolved parser can place `Y` in importPrefix and the named-ctor part
    // in name for a redirect like `= Circle.r` (mirrors the ambiguity handled
    // in visitInstanceCreationExpression).
    String className;
    String namedCtorPart;
    if (target.name != null) {
      className = typeNode.name.lexeme;
      namedCtorPart = target.name!.name;
    } else if (typeNode.importPrefix != null) {
      final possibleClassName = typeNode.importPrefix!.name.lexeme;
      Object? possibleType;
      try {
        possibleType = _closure.get(possibleClassName);
      } on RuntimeD4rtException {
        possibleType = null;
      }
      if (possibleType is InterpretedClass || possibleType is BridgedClass) {
        className = possibleClassName;
        namedCtorPart = typeNode.name.lexeme;
      } else {
        className = typeNode.name.lexeme;
        namedCtorPart = '';
      }
    } else {
      className = typeNode.name.lexeme;
      namedCtorPart = '';
    }

    Object? typeValue;
    try {
      typeValue = _closure.get(className);
    } on RuntimeD4rtException {
      throw RuntimeD4rtException(
        "Redirecting factory target '$className' not found for '${_name ?? '<factory>'}'.",
      );
    }

    if (typeValue is InterpretedClass) {
      final klass = typeValue;
      final targetConstructor = klass.findConstructor(namedCtorPart);
      if (targetConstructor == null) {
        throw RuntimeD4rtException.resolutionFailure(
          "Redirecting factory target '$className' has no constructor named '$namedCtorPart'.",
        );
      }
      if (targetConstructor.isFactory) {
        return targetConstructor.call(
          visitor,
          positionalArguments,
          namedArguments,
        );
      }
      final instance = klass.createAndInitializeInstance(visitor, null);
      final boundConstructor = targetConstructor.bind(instance);
      boundConstructor.call(visitor, positionalArguments, namedArguments);
      return instance;
    } else if (typeValue is BridgedClass) {
      final bridgedClass = typeValue;
      final constructorAdapter = bridgedClass.findConstructorAdapter(
        namedCtorPart,
      );
      if (constructorAdapter == null) {
        throw RuntimeD4rtException.resolutionFailure(
          "Redirecting factory target bridged class '$className' has no constructor named '$namedCtorPart'.",
        );
      }
      final nativeObject = D4.withActiveVisitor(
        visitor,
        () => constructorAdapter(visitor, positionalArguments, namedArguments),
      );
      if (nativeObject is Future || nativeObject is Stream) {
        return nativeObject;
      }
      if (nativeObject == null) {
        throw RuntimeD4rtException(
          "Redirecting factory target bridged constructor for '$className' returned null unexpectedly.",
        );
      }
      // The bare native, like every other bridged-constructor route.
      return nativeObject;
    }

    throw RuntimeD4rtException(
      "Redirecting factory target '$className' is not a class.",
    );
  }

  // Main engine of the async state machine
  // Scheduled via Future.microtask to start execution
  //
  // An async function resumed after an await runs outside the `call`
  // that started it, so its interpreted frame is no longer on the call stack
  // and an error raised now would leave no trace. Each resumption re-enters
  // the frame for the segment it runs. The segment never awaits (it suspends
  // by returning), so it has finished — and the frame is exited — before
  // anything else can run on this visitor.
  static Future<void> _runStateMachine(
    InterpreterVisitor visitor,
    AsyncExecutionState currentState,
  ) {
    final callStack = visitor.callStack;
    callStack.enter(currentState.function._name ?? '<anonymous>');
    try {
      return _runStateMachineSegment(visitor, currentState);
    } finally {
      callStack.exit();
    }
  }

  static Future<void> _runStateMachineSegment(
    InterpreterVisitor visitor,
    AsyncExecutionState currentState,
  ) async {
    Object? lastResult;
    AstNode? currentNode = currentState.nextStateIdentifier;

    // Main loop of state machine execution
    while (currentNode != null) {
      // Save current visitor environment (in case of error)
      final originalVisitorEnv = visitor.environment;
      final previousAsyncState = visitor.currentAsyncState;

      // Configure the visitor for the current state: the innermost scope the
      // node sits in - a loop's, a catch clause's, an if-case's
      //  or a block's. See [_scopeFor].
      visitor.environment = _scopeFor(currentState, currentNode);
      currentState.lastScopedNode = currentNode;
      visitor.currentAsyncState = currentState;
      // Set currentFunction from the state - important for async callbacks
      // that may run after the original call() returns
      visitor.currentFunction = currentState.function;
      // The position a trace reports for this frame, if an error leaves it.
      visitor.callStack.current = currentNode;

      // An error that was only passing through a `finally` block resumes
      // here, now that the block has finished — see
      // `AsyncExecutionState.errorAfterFinally`. It is re-dispatched from
      // *outside* the try it was held for, so the search for a handler starts at
      // the enclosing try instead of finding the same one again and re-running
      // its finally for ever.
      if (currentState.resumeErrorAfterFinally) {
        currentState.resumeErrorAfterFinally = false;
        final heldTry = currentState.errorAfterFinallyTry!;
        currentState.errorAfterFinallyTry = null;
        currentState.currentError = currentState.errorAfterFinally;
        currentState.currentStackTrace =
            currentState.errorAfterFinallyStackTrace;
        currentState.errorAfterFinally = null;
        currentState.errorAfterFinallyStackTrace = null;
        if (Logger.isDebug) {
          Logger.debug(
            " [StateMachine] Finally block finished; re-raising the error it was "
            "holding: ${currentState.currentError}",
          );
        }
        _handleAsyncError(visitor, currentState, heldTry.parent ?? heldTry);
        visitor.environment = originalVisitorEnv;
        visitor.currentAsyncState = previousAsyncState;
        return;
      }

      if (Logger.isDebug) {
        Logger.debug(
          " [StateMachine] Executing state: ${currentNode.runtimeType} in state env ${currentState.environment.hashCode}, loop stack depth: ${currentState.loopEnvironmentStack.length}. Visitor env set to: ${visitor.environment.hashCode}",
        );
      }

      try {
        // Case: While loop
        if (currentNode is WhileStatement) {
          final whileNode = currentNode;
          Logger.debug("[StateMachine] Handling WhileStatement condition.");
          // Evaluate the condition
          final conditionResult = whileNode.condition.accept<Object?>(visitor);

          if (conditionResult is AsyncSuspensionRequest) {
            // The condition itself is asynchronous, suspend
            Logger.debug(
              " [StateMachine] While condition suspended. Waiting...",
            );
            lastResult =
                conditionResult; // Update lastResult for the processing below
          } else if (conditionResult is bool) {
            _endReplayedEvaluation(currentState);
            // Synchronous condition
            if (conditionResult) {
              // True condition: the next state is the body of the loop
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] While condition TRUE. Next node is body: ${whileNode.body.runtimeType}",
                );
              }
              // If the body is a block, take the first statement
              if (whileNode.body is Block) {
                currentNode = (whileNode.body as Block).statements.firstOrNull;
                // An empty body leaves `currentNode` null, and this
                // machine's own loop is `while (currentNode != null)` — so it
                // would end the FUNCTION, not the loop. Fall back to the loop
                // node, as the do-while entry does.
                // Re-entering the while re-evaluates the condition, which is
                // exactly what `while (c) {}` means.
                currentNode ??= whileNode;
              } else {
                currentNode = whileNode.body;
              }
              currentState.nextStateIdentifier = currentNode;
              continue; // Restart the while loop of the state machine with the new node
            } else {
              // False condition: skip the loop, find the next node after the while
              Logger.debug(
                "[StateMachine] While condition FALSE. Finding node after while.",
              );
              currentNode = _findNextSequentialNode(visitor, whileNode);
              currentState.nextStateIdentifier = currentNode;
              continue; // Restart the while loop of the state machine
            }
          } else {
            // The condition did not return a boolean or suspension
            throw RuntimeD4rtException(
              "While loop condition must evaluate to a boolean, but got ${conditionResult?.runtimeType}.",
            );
          }
        } else if (currentNode is DoStatement) {
          final doNode = currentNode;
          // The logic of DoStatement is particular:
          // 1. If we arrive on the DoStatement the *first time* (or after a true condition),
          //    we need to execute the body.
          // 2. If we arrive on the DoStatement after having executed the *last* instruction of the body
          //    (detected by _findNextSequentialNode returning the DoStatement),
          //    we need to evaluate the condition.

          // The two arrivals are told apart by `doBodiesStarted`. This
          // used to assume the second one always — the comment that stood here
          // said so, and said what it would cost: "if we entered the loop in a
          // non-standard way, this could fail". Arriving from the statement
          // before the loop IS the standard way, and it failed:
          // `do { n++; } while (false);` answered 0 where Dart, and this
          // interpreter's own synchronous visitor, answer 1. A loop whose
          // condition is true on entry was unaffected, which is why it survived.
          if (!currentState.doBodiesStarted.contains(doNode)) {
            Logger.debug(
              "[StateMachine] Entering DoStatement body for the first time.",
            );
            currentState.doBodiesStarted.add(doNode);
            if (doNode.body is Block) {
              currentNode = (doNode.body as Block).statements.firstOrNull;
              // An empty body would leave `currentNode` null and stop the
              // machine, so fall back to the loop itself: the condition then
              // decides, which is what `do {} while (c);` means.
              currentNode ??= doNode;
              if (identical(currentNode, doNode)) {
                currentState.nextStateIdentifier = currentNode;
                continue;
              }
            } else {
              currentNode = doNode.body;
            }
            currentState.nextStateIdentifier = currentNode;
            continue;
          }

          Logger.debug(
            "[StateMachine] Handling DoStatement. Evaluating condition.",
          );
          // Evaluate the condition
          final conditionResult = doNode.condition.accept<Object?>(visitor);

          if (conditionResult is AsyncSuspensionRequest) {
            // The condition is asynchronous, suspend
            Logger.debug(
              " [StateMachine] DoWhile condition suspended. Waiting...",
            );
            lastResult =
                conditionResult; // Update lastResult for the processing below
          } else if (conditionResult is bool) {
            _endReplayedEvaluation(currentState);
            // Synchronous condition
            if (conditionResult) {
              // True condition: the next state is the beginning of the loop body
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] DoWhile condition TRUE. Next node is body: ${doNode.body.runtimeType}",
                );
              }
              if (doNode.body is Block) {
                currentNode = (doNode.body as Block).statements.firstOrNull;
                // An empty body leaves `currentNode` null, and this
                // machine's own loop is `while (currentNode != null)` — so it
                // would end the FUNCTION, not the loop. Fall back to the loop
                // node, as the do-while entry does.
                // `doBodiesStarted` already holds this node, so re-entering it
                // evaluates the condition rather than restarting the body.
                currentNode ??= doNode;
              } else {
                currentNode = doNode.body;
              }
              currentState.nextStateIdentifier = currentNode;
              continue; // Restart the state machine loop with the beginning of the body
            } else {
              // False condition: exit the loop, find the next node after the do-while
              Logger.debug(
                "[StateMachine] DoWhile condition FALSE. Finding node after do-while.",
              );
              // The loop is over, so the next arrival at this node is a
              // fresh entry. A `do` nested in another loop runs again on the
              // outer loop's next iteration, and would otherwise check its
              // condition before its body — the original bug, one level in.
              currentState.doBodiesStarted.remove(doNode);
              currentNode = _findNextSequentialNode(visitor, doNode);
              currentState.nextStateIdentifier = currentNode;
              continue; // Restart the state machine loop
            }
          } else {
            // The condition did not return a boolean or suspension
            throw RuntimeD4rtException(
              "DoWhile loop condition must evaluate to a boolean, but got ${conditionResult?.runtimeType}.",
            );
          }
          // If the condition was suspended, lastResult contains AsyncSuspensionRequest
          // and will be handled by the suspension logic below.
        } else if (currentNode is ForStatement &&
            currentNode.forLoopParts is ForEachParts) {
          final forNode = currentNode;
          final parts = forNode.forLoopParts as ForEachParts;

          // Check if this is an await for loop
          if (forNode.awaitKeyword != null) {
            // This is an await for loop - handle it natively in the state machine
            Logger.debug(
              "[StateMachine] Detected await for loop, handling natively.",
            );

            // `await for` is driven by a StreamIterator — one
            // suspension on `moveNext()` per element — rather than by reading
            // the whole stream into a list and walking it. See
            // AsyncExecutionState.awaitingStreamMoveNext for what that cost.
            //
            // Three cases, and the handler is re-entered for each of them:
            //   1. the loop is not on the stack  -> evaluate the stream, make
            //      an iterator, suspend on moveNext();
            //   2. the loop is on the stack with an element in hand -> bind it
            //      and run the body;
            //   3. the loop is on the stack with no element -> suspend on
            //      moveNext() again.
            // A resumption from moveNext() lands in case 2 or ends the loop,
            // and a resumption from the body's own await lands in case 3.
            final awaitForLoopIndex = currentState.awaitForNodeStack.indexOf(
              forNode,
            );
            final bool isExistingAwaitForLoop = awaitForLoopIndex >= 0;

            if (!isExistingAwaitForLoop) {
              // ── Case 1: first encounter ───────────────────────────────────
              Logger.debug("[StateMachine] AwaitForIn: Evaluating stream.");
              final streamResult = parts.iterable.accept<Object?>(visitor);

              if (streamResult is AsyncSuspensionRequest) {
                // `await for (x in await f())` — the stream expression itself
                // suspends. Resuming re-enters this handler, still in case 1.
                Logger.debug(
                  "[StateMachine] AwaitForIn stream evaluation suspended. Waiting...",
                );
                lastResult = streamResult;
              } else {
                Object? streamValue;
                if (visitor.toBridgedInstance(streamResult).$2) {
                  final bridgedInstance = visitor
                      .toBridgedInstance(streamResult)
                      .$1!;
                  if (bridgedInstance.nativeObject is Stream) {
                    streamValue = bridgedInstance.nativeObject;
                  } else {
                    throw RuntimeD4rtException(
                      'Value used in await for-in loop must be a Stream, but got BridgedInstance containing ${bridgedInstance.nativeObject.runtimeType}',
                    );
                  }
                } else if (streamResult is Stream) {
                  streamValue = streamResult;
                } else {
                  throw RuntimeD4rtException(
                    'Value used in await for-in loop must be a Stream, but got ${streamResult?.runtimeType}',
                  );
                }

                if (streamValue is Stream) {
                  final iterator = StreamIterator<Object?>(streamValue);
                  currentState.recordLoopEntry(forNode);
                  currentState.awaitForNodeStack.add(forNode);
                  currentState.awaitForIteratorStack.add(iterator);
                  currentState.awaitForHasElementStack.add(false);
                  // The loop gets its environment and its place on the loop
                  // stack NOW, before the first element: `break` in the body
                  // needs to find it, and so does the binding below.
                  _beginAwaitForIteration(currentState, forNode);
                  currentState.awaitingStreamMoveNext = true;
                  lastResult = AsyncSuspensionRequest(
                    iterator.moveNext(),
                    currentState,
                  );
                }
              }
            } else {
              final iterator =
                  currentState.awaitForIteratorStack[awaitForLoopIndex];

              // A moveNext() has just completed: its bool says whether the
              // loop continues.
              if (currentState.awaitingStreamMoveNext) {
                currentState.awaitingStreamMoveNext = false;
                final hasElement = currentState.lastAwaitResult == true;
                currentState.awaitForHasElementStack[awaitForLoopIndex] =
                    hasElement;
              }

              if (currentState.awaitForHasElementStack[awaitForLoopIndex]) {
                // ── Case 2: an element is in hand ──────────────────────────
                final currentItem = iterator.current;
                currentState.awaitForHasElementStack[awaitForLoopIndex] = false;
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] AwaitForIn: Processing $currentItem (stack level ${currentState.awaitForNodeStack.length})",
                  );
                }

                // The loop's environment is the one it pushed on entry, at the
                // environment depth recorded then.
                final entryDepths = currentState.loopEntryDepths[forNode];
                if (entryDepths != null &&
                    entryDepths.environments <
                        currentState.loopEnvironmentStack.length) {
                  visitor.environment = currentState
                      .loopEnvironmentStack[entryDepths.environments];
                }

                if (parts is ForEachPartsWithDeclaration) {
                  // G-DOV-12: define-then-assign, because an async resumption
                  // can land in an environment where the variable is not yet
                  // defined.
                  final varName = parts.loopVariable.name.lexeme;
                  final boundItem = checkForEachBinding(
                    visitor.environment,
                    parts.loopVariable,
                    currentItem,
                  );
                  try {
                    visitor.environment.assign(varName, boundItem);
                  } on RuntimeD4rtException {
                    visitor.environment.define(varName, boundItem);
                  }
                } else if (parts is ForEachPartsWithIdentifier) {
                  visitor.environment.assign(
                    parts.identifier.name,
                    currentItem,
                  );
                }

                if (forNode.body is Block) {
                  currentNode = (forNode.body as Block).statements.firstOrNull;
                  // An empty body leaves `currentNode` null, and this
                  // machine's own loop is `while (currentNode != null)` — so it
                  // would end the FUNCTION, not the loop. Fall back to the loop
                  // node, as the do-while entry does.
                  // Re-entering the await-for awaits the next `moveNext`.
                  currentNode ??= forNode;
                } else {
                  currentNode = forNode.body;
                }
                currentState.nextStateIdentifier = currentNode;
                continue; // Let the state machine execute the body.
              } else if (currentState.lastAwaitResult == false &&
                  !currentState.awaitingStreamMoveNext) {
                // ── The stream is done ─────────────────────────────────────
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] AwaitForIn: Stream exhausted at stack level ${currentState.awaitForNodeStack.length}.",
                  );
                }
                final entryDepths = currentState.loopEntryDepths[forNode];
                if (entryDepths != null) {
                  // Truncation cancels the iterator. Harmless on a stream that
                  // already ended, and it is the one place that cannot be
                  // forgotten.
                  currentState.truncateLoopStacks(entryDepths);
                }
                visitor.environment =
                    currentState.loopEnvironmentStack.isNotEmpty
                    ? currentState.loopEnvironmentStack.last
                    : currentState.environment;

                currentNode = _findNextSequentialNode(visitor, forNode);
                currentState.nextStateIdentifier = currentNode;
                continue;
              } else {
                // ── Case 3: ask for the next element ───────────────────────
                Logger.debug(
                  "[StateMachine] AwaitForIn: Requesting next element.",
                );
                currentState.awaitingStreamMoveNext = true;
                lastResult = AsyncSuspensionRequest(
                  iterator.moveNext(),
                  currentState,
                );
              }
            }
          } else {
            // Regular for-in loop handling
            // Check if this loop already has an iterator on the stack
            final loopIndex = currentState.loopNodeStack.indexOf(forNode);
            Iterator<Object?>? iterator;

            if (Logger.isDebug) {
              Logger.debug(
                "[StateMachine] ForIn: Checking for existing loop. loopIndex=$loopIndex, stack size=${currentState.loopNodeStack.length}, forNode hashCode=${forNode.hashCode}",
              );
            }
            if (Logger.isDebug) {
              Logger.debug(
                "[StateMachine] ForIn: forInIteratorMap size=${currentState.forInIteratorMap.length}",
              );
            }
            if (currentState.loopNodeStack.isNotEmpty) {
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] ForIn: Stack nodes hashCodes: ${currentState.loopNodeStack.map((n) => n.hashCode).join(', ')}",
                );
              }
            }

            // Check if iterator exists for this forNode in the map
            if (currentState.forInIteratorMap.containsKey(forNode)) {
              // This loop is already initialized, retrieve its iterator
              iterator = currentState.forInIteratorMap[forNode];
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] ForIn: Resumed existing loop at index $loopIndex",
                );
              }
            }

            // First time OR node in stack but no iterator yet?
            if (iterator == null && loopIndex == -1) {
              // First time seeing this loop - evaluate iterable and create iterator
              Logger.debug(
                " [StateMachine] Handling ForIn: Evaluating iterable (first time).",
              );
              final iterableResult = parts.iterable.accept<Object?>(visitor);

              // Handle if the iterable evaluation is suspended
              if (iterableResult is AsyncSuspensionRequest) {
                Logger.debug(
                  "[StateMachine] ForIn iterable suspended. Waiting...",
                );
                lastResult = iterableResult;
                // The suspension logic below will handle it.
              } else if (iterableResult is Iterable) {
                iterator = iterableResult.iterator;
                currentState.currentForInIterator =
                    iterator; // Save the iterator (keep for compatibility)
                // Add node and iterator to map/stack immediately
                currentState.recordLoopEntry(forNode);
                currentState.loopNodeStack.add(forNode);
                currentState.forInIteratorMap[forNode] = iterator;
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] ForIn: Iterator created and added to stacks at index ${currentState.loopNodeStack.length - 1}",
                  );
                }
              } else {
                throw RuntimeD4rtException(
                  "The value iterate over in a for-in loop must be an Iterable, but got ${iterableResult?.runtimeType}.",
                );
              }
            }

            // If we have an iterator (either created or resumed), we continue the loop
            if (iterator != null && lastResult is! AsyncSuspensionRequest) {
              bool hasNext;
              try {
                hasNext = iterator.moveNext();
              } catch (e, s) {
                Logger.warn(
                  "[StateMachine] Error during iterator.moveNext(): $e\n$s",
                );
                throw RuntimeD4rtException("Error during iteration: $e");
              }

              if (hasNext) {
                // Next item available
                final currentItem = iterator.current;
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] ForIn: Got next item: $currentItem",
                  );
                }

                if (parts is ForEachPartsWithDeclaration) {
                  final loopVariable = parts.loopVariable;
                  // Find the environment for this loop
                  final loopIndex = currentState.loopNodeStack.indexOf(forNode);
                  // Check if environment exists at this index
                  if (loopIndex >= 0 &&
                      loopIndex < currentState.loopEnvironmentStack.length) {
                    // Environment already exists, use it and assign the variable
                    visitor.environment =
                        currentState.loopEnvironmentStack[loopIndex];
                    // Assign (not define) the loop variable for the current iteration
                    currentState.loopEnvironmentStack[loopIndex].assign(
                      loopVariable.name.lexeme,
                      checkForEachBinding(
                        visitor.environment,
                        loopVariable,
                        currentItem,
                      ),
                    );
                  } else {
                    // Environment doesn't exist yet - create it
                    // Note: node and iterator were already added to stacks above
                    // The scope at the loop's position.
                    final parentEnv = _scopeFor(currentState, forNode);
                    final newLoopEnvironment = Environment(
                      enclosing: parentEnv,
                    );
                    currentState.forLoopEnvironment = newLoopEnvironment;
                    currentState.loopEnvironmentStack.add(newLoopEnvironment);
                    visitor.environment = newLoopEnvironment;
                    // Define the loop variable in this environment
                    newLoopEnvironment.define(
                      loopVariable.name.lexeme,
                      checkForEachBinding(
                        newLoopEnvironment,
                        loopVariable,
                        currentItem,
                      ),
                    );
                    if (Logger.isDebug) {
                      Logger.debug(
                        "[StateMachine] ForIn: Created environment at index ${currentState.loopEnvironmentStack.length - 1}",
                      );
                    }
                  }
                } else if (parts is ForEachPartsWithIdentifier) {
                  // No declaration, assign in the current environment
                  currentState.environment.assign(
                    parts.identifier.name,
                    currentItem,
                  );
                  // Ensure we don't use a residual loop environment
                  currentState.forLoopEnvironment = null;
                  visitor.environment = currentState.environment;
                } else {
                  throw StateD4rtException(
                    "Unknown ForEachParts type: \\${parts.runtimeType}",
                  );
                }

                // The next state is the body of the loop
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] ForIn: Next node is body: \\${forNode.body.runtimeType}",
                  );
                }
                if (forNode.body is Block) {
                  currentNode = (forNode.body as Block).statements.firstOrNull;
                  // An empty body leaves `currentNode` null, and this
                  // machine's own loop is `while (currentNode != null)` — so it
                  // would end the FUNCTION, not the loop. Fall back to the loop
                  // node, as the do-while entry does.
                  // Re-entering the for-in advances the iterator.
                  currentNode ??= forNode;
                } else {
                  currentNode = forNode.body;
                }
                currentState.nextStateIdentifier = currentNode;
                continue; // Restart the state machine loop with the beginning of the body
              } else {
                // End of iteration
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] ForIn: Iteration finished. Finding node after loop. (forNode: \\${forNode.runtimeType}, parent: \\${forNode.parent?.runtimeType}, env: \\${visitor.environment.hashCode})",
                  );
                }
                currentState.currentForInIterator = null; // Clean the iterator
                // Clean the loop environment if it existed
                currentState.forLoopEnvironment = null;
                // Remove from stacks and map
                final loopIndex = currentState.loopNodeStack.indexOf(forNode);
                if (loopIndex >= 0) {
                  currentState.loopNodeStack.removeAt(loopIndex);
                  if (loopIndex < currentState.loopEnvironmentStack.length) {
                    currentState.loopEnvironmentStack.removeAt(loopIndex);
                  }
                  currentState.forInIteratorMap.remove(forNode);
                }
                visitor.environment = currentState.environment;
                currentNode = _findNextSequentialNode(visitor, forNode);
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] ForIn: After _findNextSequentialNode, currentNode: \\${currentNode?.runtimeType}, parent: \\${currentNode?.parent?.runtimeType}",
                  );
                }
                currentState.nextStateIdentifier = currentNode;
                continue; // Restart the state machine loop
              }
            }
            // If the iterable evaluation was suspended, lastResult contains
            // AsyncSuspensionRequest and will be handled by the logic below.
          } // End of else block for regular for-in loops
        } else if (currentNode is ForStatement &&
            (currentNode.forLoopParts is ForPartsWithDeclarations ||
                currentNode.forLoopParts is ForPartsWithExpression)) {
          final forNode = currentNode;
          final parts = forNode.forLoopParts;
          bool cameFromBody = false; // Flag to know if we came from the body

          // Check if this ForStatement is already on the stack (returning to existing loop)
          // vs a new nested ForStatement (needs initialization)
          bool isExistingLoop =
              currentState.loopNodeStack.isNotEmpty &&
              currentState.loopNodeStack.contains(forNode);

          bool currentLoopInitialized = false;
          if (isExistingLoop) {
            // This is a return to an existing loop, check its initialization status
            currentLoopInitialized =
                currentState.loopInitializedStack.isNotEmpty
                ? currentState.loopInitializedStack.last
                : currentState.forLoopInitialized;

            if (currentState.loopEnvironmentStack.isNotEmpty &&
                currentLoopInitialized &&
                !currentState.resumedFromInitializer) {
              // We came from the body if the env exists, is initialized, and we didn't resume from the initializer
              cameFromBody = true;
            }
          }
          // Reset the flag after having used it
          currentState.resumedFromInitializer = false;

          if (!currentLoopInitialized) {
            Logger.debug(" [StateMachine] Handling For: Initializing.");
            // Create the loop environment once using the currently active environment as parent
            final newLoopEnvironment = Environment(
              enclosing: visitor.environment,
            );
            currentState.forLoopEnvironment = newLoopEnvironment;
            currentState.recordLoopEntry(forNode);
            // Push the new environment, initialization state, and ForStatement node onto the stacks
            currentState.loopEnvironmentStack.add(newLoopEnvironment);
            currentState.loopInitializedStack.add(
              false,
            ); // Start as uninitialized
            currentState.loopNodeStack.add(
              forNode,
            ); // Track which ForStatement this corresponds to
            visitor.environment = newLoopEnvironment;

            AstNode? initNode;
            if (parts is ForPartsWithDeclarations) {
              initNode = parts.variables;
            } else if (parts is ForPartsWithExpression) {
              initNode = parts.initialization;
            }

            if (initNode != null) {
              lastResult = initNode.accept<Object?>(
                visitor,
              ); // Execute in forLoopEnvironment

              if (lastResult is AsyncSuspensionRequest) {
                // Suspended during initialization
                Logger.debug(
                  "[StateMachine] For loop initialization suspended. Will resume.",
                );
                // Mark as initialized so the suspension logic will resume
                if (currentState.loopInitializedStack.isNotEmpty) {
                  currentState.loopInitializedStack[currentState
                              .loopInitializedStack
                              .length -
                          1] =
                      true;
                } else {
                  currentState.forLoopInitialized = true;
                }
                // Leave lastResult as is, the general suspension logic will handle it
                // Do NOT continue to the condition or updaters now.
                // The 'finally' will restore the env, and the .then() will restart _runStateMachine.
              } else {
                // Synchronous initialization completed
                if (currentState.loopInitializedStack.isNotEmpty) {
                  currentState.loopInitializedStack[currentState
                              .loopInitializedStack
                              .length -
                          1] =
                      true;
                } else {
                  currentState.forLoopInitialized = true;
                }
                cameFromBody = false; // Do NOT go to updaters
                // Continue to the condition IN THIS SAME ITERATION of the loop
              }
            } else {
              // No initialization
              if (currentState.loopInitializedStack.isNotEmpty) {
                currentState.loopInitializedStack[currentState
                            .loopInitializedStack
                            .length -
                        1] =
                    true;
              } else {
                currentState.forLoopInitialized = true;
              }
              cameFromBody = false;
            }
            // Do NOT restore the environment here, we will need it for the condition/updaters
            // visitor.environment = currentState.environment; // Do NOT restore here
          }

          // Runs only if we are not suspended by the initialization
          bool currentLoopInitialized2 =
              currentState.loopInitializedStack.isNotEmpty
              ? currentState.loopInitializedStack.last
              : currentState.forLoopInitialized;
          if (cameFromBody &&
              currentLoopInitialized2 &&
              lastResult is! AsyncSuspensionRequest) {
            Logger.debug(" [StateMachine] Handling For: Running updaters.");
            // Use the current loop environment from the stack
            if (currentState.loopEnvironmentStack.isNotEmpty) {
              visitor.environment = currentState.loopEnvironmentStack.last;
              if (Logger.isDebug) {
                Logger.debug(
                  " [DEBUG] Updater: Using stack environment ${currentState.loopEnvironmentStack.last.hashCode}, stack depth: ${currentState.loopEnvironmentStack.length}",
                );
              }
            } else {
              visitor.environment = currentState.forLoopEnvironment!;
              if (Logger.isDebug) {
                Logger.debug(
                  " [DEBUG] Updater: Using fallback forLoopEnvironment ${currentState.forLoopEnvironment!.hashCode}",
                );
              }
            }

            // Debug: check what variables are available in the current environment
            try {
              final envVars = <String>[];
              Environment? currentEnv = visitor.environment;
              while (currentEnv != null) {
                envVars.add(
                  "Env ${currentEnv.hashCode}: ${currentEnv.values.keys.join(', ')}",
                );
                currentEnv = currentEnv.enclosing;
              }
              if (Logger.isDebug) {
                Logger.debug(
                  " [DEBUG] Environment chain: ${envVars.join(' -> ')}",
                );
              }
            } catch (e) {
              if (Logger.isDebug) {
                Logger.debug(" [DEBUG] Error checking environment chain: $e");
              }
            }
            NodeList<Expression>? updaters;
            if (parts is ForPartsWithDeclarations) {
              updaters = parts.updaters;
            } else if (parts is ForPartsWithExpression) {
              updaters = parts.updaters;
            }

            if (updaters != null) {
              for (final updateExpr in updaters) {
                lastResult = updateExpr.accept<Object?>(
                  visitor,
                ); // Execute in forLoopEnvironment
                if (lastResult is AsyncSuspensionRequest) {
                  // Suspended during the update
                  Logger.debug("[StateMachine] For loop updater suspended.");
                  // Keep the environment for the suspension logic
                  break; // Exit the updaters loop, the suspension will be handled
                }
              }
            }
            // Do NOT restore the environment here, we will need it for the condition
            // visitor.environment = currentState.environment;
            // After the updaters (or if there are no updaters), we go to the condition
            cameFromBody =
                false; // Do NOT consider we came from the body for the condition
          }

          // Condition (if initialized and not suspended during init/updater)\
          // Runs after init (if sync) or after updater (if sync)
          bool currentLoopInitialized3 =
              currentState.loopInitializedStack.isNotEmpty
              ? currentState.loopInitializedStack.last
              : currentState.forLoopInitialized;
          if (currentLoopInitialized3 &&
              lastResult is! AsyncSuspensionRequest) {
            Logger.debug(" [StateMachine] Handling For: Evaluating condition.");
            // Use the current loop environment from the stack
            if (currentState.loopEnvironmentStack.isNotEmpty) {
              visitor.environment = currentState.loopEnvironmentStack.last;
            } else {
              visitor.environment = currentState.forLoopEnvironment!;
            }
            Expression? condition;
            if (parts is ForPartsWithDeclarations) {
              condition = parts.condition;
            } else if (parts is ForPartsWithExpression) {
              condition = parts.condition;
            }

            bool conditionValue = true; // The condition is true if absent
            if (condition != null) {
              lastResult = condition.accept<Object?>(
                visitor,
              ); // Execute in forLoopEnvironment
              if (lastResult is AsyncSuspensionRequest) {
                // Suspended during the condition
                Logger.debug("[StateMachine] For loop condition suspended.");
                // Resumed by re-evaluating the condition.
                currentState.forConditionsSuspended.add(forNode);
                // Keep the environment for the suspension logic
              } else if (lastResult is bool) {
                _endReplayedEvaluation(currentState);
                conditionValue = lastResult;
              } else {
                // Restore the environment before throwing the error
                visitor.environment = currentState.environment;
                throw RuntimeD4rtException(
                  "For loop condition must be a boolean, but got ${lastResult?.runtimeType}",
                );
              }
            }
            // Do NOT restore the environment here if we continue in the body

            // Decision based on the condition (if not suspended)\
            if (lastResult is! AsyncSuspensionRequest) {
              if (conditionValue) {
                // Condition true: the next state is the body
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] For condition TRUE. Next node is body: ${forNode.body.runtimeType}",
                  );
                }
                // The loop environment remains active for the body execution
                if (forNode.body is Block) {
                  currentNode = (forNode.body as Block).statements.firstOrNull;
                } else {
                  currentNode = forNode.body;
                }
                // If the body is empty, we loop directly to the updaters
                if (currentNode == null) {
                  Logger.debug(
                    "[StateMachine] For loop body is empty. Proceeding to updaters/condition.",
                  );
                  // Simulate that we came from the body to trigger the updaters
                  visitor.environment =
                      currentState.environment; // Restore before continuing
                  // This branch had the intent and not the assignment.
                  // `continue` re-tests `while (currentNode != null)` with
                  // `currentNode` still null, so the machine exited here and
                  // the function returned the condition it had just evaluated.
                  // Setting the state identifier alone is half a fix, and at
                  // the call site it reads exactly like a whole one.
                  currentNode = forNode; // Go back to the ForStatement
                  currentState.nextStateIdentifier = forNode;
                  continue;
                } else {
                  currentState.nextStateIdentifier = currentNode;
                  // Do NOT restore the environment, the body will execute in it
                  continue; // Restart the state machine loop with the body
                }
              } else {
                // Condition false: exit the loop
                Logger.debug(
                  "[StateMachine] For condition FALSE. Finding node after loop.",
                );
                // Clean the loop state and pop from all stacks
                if (currentState.loopInitializedStack.isNotEmpty) {
                  currentState.loopInitializedStack.removeLast();
                } else {
                  currentState.forLoopInitialized = false;
                }
                currentState.forLoopEnvironment = null;
                if (currentState.loopEnvironmentStack.isNotEmpty) {
                  currentState.loopEnvironmentStack.removeLast();
                }
                if (currentState.loopNodeStack.isNotEmpty) {
                  currentState.loopNodeStack.removeLast();
                }
                visitor.environment =
                    currentState.environment; // Restore the environment
                currentNode = _findNextSequentialNode(visitor, forNode);
                currentState.nextStateIdentifier = currentNode;
                continue; // Restart the state machine loop with the next node
              }
            }
          }
          // If suspended (lastResult is AsyncSuspensionRequest), the general suspension logic takes over.
          // The visitor environment must be restored in the finally of the main loop.
        } else if (currentNode is LabeledStatement) {
          // Step into the labelled statement so a labelled loop runs here, in
          // the state machine, like an unlabelled one. Accepting it whole
          // would hand the loop to the synchronous visitor, which cannot
          // suspend on an `await` in its body. The label needs no bookkeeping:
          // `_jumpTarget` reads it from the AST.
          currentNode = currentNode.statement;
          currentState.nextStateIdentifier = currentNode;
          continue;
        } else if (currentNode is Block) {
          // Step into a bare block, for the same reason as the labelled
          // statement above and exactly as the if / for / while bodies already
          // do a few branches down. Accepting it whole hands it to
          // `visitBlock`, which opens a CHILD environment and runs the
          // statements synchronously -- so an `await` inside suspends, the
          // machine resumes at a statement *inside* the block, and that child
          // environment is gone. A local declared in the block then reports
          // `Undefined variable`, which is what `{ var log = [];
          // log.add(await f()); }` did.
          //
          // Stepping in gives the block's declarations the block's own
          // environment ([_blockEnvironmentFor]), as every block
          // the machine steps into gets: the machine flattens the statement
          // tree, and the scopes are recovered structurally.
          final blockNode = currentNode;
          currentNode =
              blockNode.statements.firstOrNull ??
              _findNextSequentialNode(visitor, blockNode);
          currentState.nextStateIdentifier = currentNode;
          continue;
        } else if (currentNode is TryStatement) {
          // When entering a TryStatement, register it
          currentState.activeTryStatement = currentNode;
          if (Logger.isDebug) {
            Logger.debug(
              "[StateMachine] Entering TryStatement: ${currentNode.offset}. Proceeding to body.",
            );
          }
          // The next state is the first instruction of the try block
          currentNode = currentNode.body.statements.firstOrNull;
          // If the try block is empty, find the next node after the try
          if (currentNode == null) {
            Logger.debug(
              " [StateMachine] Try block is empty. Finding node after TryStatement.",
            );
            // Is there a finally? If yes, go to it.
            if (currentState.activeTryStatement?.finallyBlock != null) {
              Logger.debug(
                "[StateMachine] Empty try block, jumping to finally.",
              );
              currentState.pendingFinallyBlock =
                  currentState.activeTryStatement!.finallyBlock;
              currentNode =
                  currentState.pendingFinallyBlock!.statements.firstOrNull;
              currentState.pendingFinallyBlock =
                  null; // Le finally est maintenant en cours
            } else {
              // No finally, find the node after the Try
              currentNode = _findNextSequentialNode(
                visitor,
                currentState.activeTryStatement!,
              );
              currentState.activeTryStatement = null; // End of try
            }
          }
          currentState.nextStateIdentifier = currentNode;
          continue; // Continue with the first state of the try (or finally or after)
        } else if (currentNode is IfStatement) {
          final ifNode = currentNode;
          Logger.debug("[StateMachine] Handling IfStatement condition.");
          // Evaluate the condition
          Object? conditionResult = ifNode.expression.accept<Object?>(visitor);
          // An if-case matches its pattern (and guard) against
          // the value; its variables are bound in an environment its then
          // branch runs in ([AsyncExecutionState.caseEnvironments]). It was
          // read as a plain condition: "If condition must evaluate to a
          // boolean, but got int".
          final caseClause = ifNode.caseClause;
          if (caseClause != null &&
              conditionResult is! AsyncSuspensionRequest) {
            final caseEnvironment = Environment(enclosing: visitor.environment);
            conditionResult = visitor.matchCaseClause(
              caseClause,
              conditionResult,
              caseEnvironment,
            );
            if (conditionResult == true) {
              currentState.caseEnvironments[ifNode] = caseEnvironment;
            }
          }

          if (conditionResult is AsyncSuspensionRequest) {
            // The condition is asynchronous, suspend
            Logger.debug(" [StateMachine] If condition suspended. Waiting...");
            lastResult =
                conditionResult; // Update lastResult for the processing below
            // The general suspension logic will handle the await and resume
          } else if (conditionResult is bool) {
            _endReplayedEvaluation(currentState);
            // Synchronous condition
            if (conditionResult) {
              // Condition true: the next state is the 'then' branch
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] If condition TRUE. Next node is thenBranch: ${ifNode.thenStatement.runtimeType}",
                );
              }
              // If then is a block, take the first instruction
              if (ifNode.thenStatement is Block) {
                currentNode =
                    (ifNode.thenStatement as Block).statements.firstOrNull;
              } else {
                currentNode = ifNode.thenStatement;
              }
              // If the 'then' branch is empty, go to the next instruction
              if (currentNode == null) {
                Logger.debug(
                  "[StateMachine] If 'then' branch is empty. Finding node after IfStatement.",
                );
                currentNode = _findNextSequentialNode(visitor, ifNode);
              }
              currentState.nextStateIdentifier = currentNode;
              continue; // Restart the state machine loop with the new node
            } else {
              // Condition false: check the 'else' branch
              if (ifNode.elseStatement != null) {
                if (Logger.isDebug) {
                  Logger.debug(
                    "[StateMachine] If condition FALSE. Next node is elseBranch: ${ifNode.elseStatement?.runtimeType}",
                  );
                }
                // If else is a block, take the first instruction
                if (ifNode.elseStatement is Block) {
                  currentNode =
                      (ifNode.elseStatement as Block).statements.firstOrNull;
                } else {
                  currentNode = ifNode.elseStatement;
                }
                // If the 'else' branch is empty, go to the next instruction
                if (currentNode == null) {
                  Logger.debug(
                    "[StateMachine] If 'else' branch is empty. Finding node after IfStatement.",
                  );
                  currentNode = _findNextSequentialNode(visitor, ifNode);
                }
              } else {
                // No 'else' branch, find the next instruction after the if
                Logger.debug(
                  "[StateMachine] If condition FALSE, no else branch. Finding node after IfStatement.",
                );
                currentNode = _findNextSequentialNode(visitor, ifNode);
              }
              currentState.nextStateIdentifier = currentNode;
              continue; // Restart the state machine loop
            }
          } else {
            // The condition did not return a boolean or a suspension
            throw RuntimeD4rtException(
              "If condition must evaluate to a boolean, but got ${conditionResult?.runtimeType}.",
            );
          }
          // If the condition was suspended, lastResult contains AsyncSuspensionRequest
          // and will be handled by the suspension logic below.
        } else {
          if (currentNode is ReturnStatement) {
            try {
              final checkX = visitor.environment.get('x');
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] BEFORE ACCEPT ReturnStatement: env=${visitor.environment.hashCode}, x=$checkX (${checkX?.runtimeType})",
                );
              }
            } catch (_) {
              /* ignore if x not defined */
            }
          } else if (currentNode is SimpleIdentifier &&
              currentNode.name == 'x') {
            try {
              final checkX = visitor.environment.get('x');
              if (Logger.isDebug) {
                Logger.debug(
                  "[StateMachine] BEFORE ACCEPT SimpleIdentifier('x'): env=${visitor.environment.hashCode}, x=$checkX (${checkX?.runtimeType})",
                );
              }
            } catch (_) {
              /* ignore */
            }
          }
          if (Logger.isDebug) {
            Logger.debug(
              "[StateMachine] About to accept node ${currentNode.runtimeType}. Visitor env: ${visitor.environment.hashCode}, State env: ${currentState.environment.hashCode}",
            );
          }
          try {
            lastResult = currentNode.accept<Object?>(visitor);
          } on ReturnException {
            rethrow; // Re-throw to be caught by the ReturnException catch below
          } on BreakException {
            rethrow; // Propagate to the outer catch
          } on ContinueException {
            rethrow; // Propagate to the outer catch
          } catch (error, stackTrace) {
            if (error is InternalInterpreterD4rtException) {
              // This is a thrown exception (from throw statement). Try to handle it.
              Logger.debug(
                " [StateMachine] Caught InternalInterpreterException from accept(). Attempting to handle with try/catch.",
              );
              // Store the error and try to find a catch block
              currentState.currentError = error;
              currentState.currentStackTrace = stackTrace;
              _handleAsyncError(visitor, currentState, currentNode);
              return; // Stop this iteration, _handleAsyncError will reschedule if caught
            } else {
              // Standard synchronous error during accept(): store and try to handle
              if (Logger.isDebug) {
                Logger.debug(
                  " [StateMachine] Caught standard SYNC error during accept(): $error",
                );
              }
              currentState.currentError = error;
              currentState.currentStackTrace = stackTrace;
              _handleAsyncError(visitor, currentState, currentNode);
              return; // Exit, _handleAsyncError will take care of the rest
            }
          }
        }

        // Analyze the result (can come from accept() or from condition evaluation in while)
        if (lastResult is AsyncSuspensionRequest) {
          // Check if accept() returned a suspension
          final AsyncSuspensionRequest suspension = lastResult;

          if (Logger.isDebug) {
            Logger.debug(
              "[StateMachine] Suspension requested (from ${currentNode.runtimeType}). Waiting for Future...",
            );
          }

          // Attach the callbacks to the Future
          suspension.future
              .then((futureResult) {
                if (Logger.isDebug) {
                  Logger.debug(
                    " [StateMachine] Future completed successfully with: $futureResult",
                  );
                }
                // This callback runs *after* the state machine loop's own
                // `finally` has restored `visitor.currentAsyncState`, so by the time
                // we get here the field is stale — null, for the outermost async
                // function. Everything below acts on behalf of `currentState`, and
                // parts of it read that field back: `_findNextSequentialNode` only
                // clears `activeTryStatement` when it can see a state, and
                // `_determineNextNodeAfterAwait` re-executes AST nodes that may
                // suspend again. With the field null, a finally block whose *last*
                // statement was an `await` never un-marked its enclosing try, so the
                // `return` that followed the try was diverted back into the finally,
                // ran it again, suspended again — for ever. Re-assert the invariant
                // that while we are working for state S the visitor's current async
                // state is S.
                final previousAsyncState = visitor.currentAsyncState;
                visitor.currentAsyncState = currentState;
                try {
                  // Update the state with the result
                  currentState.lastAwaitResult = futureResult;
                  // Also file it against the await site it belongs to, so
                  // re-evaluating the statement replays this value at THIS await
                  // and keeps suspending at the ones not yet reached.
                  final resolvedAwaitNode = suspension.awaitNode;
                  if (resolvedAwaitNode != null) {
                    currentState.resolvedAwaitResults[resolvedAwaitNode] =
                        futureResult;
                  }
                  currentState.lastAwaitError = null;
                  currentState.lastAwaitStackTrace = null;
                  currentState.currentError =
                      null; // Clear any previous error state
                  currentState.currentStackTrace = null;

                  if (currentState.pendingFinallyBlock != null) {
                    Logger.debug(
                      "[StateMachine] Resuming after await, pending finally found. Executing finally block first.",
                    );
                    // The next state is the beginning of the finally block
                    final finallyBlock = currentState.pendingFinallyBlock!;
                    currentState.pendingFinallyBlock = null; // Consumed
                    currentState.nextStateIdentifier =
                        finallyBlock.statements.firstOrNull;
                    if (currentState.nextStateIdentifier == null) {
                      // The finally block is empty, find the node after the try
                      Logger.debug(
                        "[StateMachine] Pending finally block was empty. Finding node after TryStatement.",
                      );
                      if (currentState.activeTryStatement != null) {
                        currentState.nextStateIdentifier =
                            _findNextSequentialNode(
                              visitor,
                              currentState.activeTryStatement!,
                            );
                        currentState.activeTryStatement =
                            null; // End of try handling
                      } else {
                        Logger.warn(
                          "[StateMachine] Cannot find node after empty finally block without active TryStatement.",
                        );
                        currentState.nextStateIdentifier = null; // Safe stop
                      }
                    }
                    _scheduleStateMachineRun(visitor, currentState);
                    return; // Do not determine the next normal node
                  }

                  // Determine the next state based on the AST context
                  AstNode? nextNodeAfterAwait;

                  if (suspension.isYieldSuspension) {
                    // For yield suspensions, simply continue with the next sequential node
                    nextNodeAfterAwait = _findNextSequentialNode(
                      visitor,
                      currentNode!,
                    ); // The YieldStatement that caused the suspension
                    if (Logger.isDebug) {
                      Logger.debug(
                        "[StateMachine] Yield suspension completed. Next node: ${nextNodeAfterAwait?.runtimeType}",
                      );
                    }
                  } else {
                    // For await suspensions, use the complex await logic
                    currentState.resumingStatementHasMoreAwaits = false;
                    nextNodeAfterAwait = _determineNextNodeAfterAwait(
                      visitor,
                      currentState,
                      currentNode!, // The node that caused the suspension
                      resolvedAwaitNode: resolvedAwaitNode,
                    );
                    // The per-site cache is scoped to ONE evaluation of
                    // the suspended statement. Once that evaluation is done the
                    // entries must go, because a loop body re-enters the
                    // identical AST node and would otherwise replay the previous
                    // iteration's value.
                    if (!currentState.resumingStatementHasMoreAwaits) {
                      currentState.clearStatementReplay();
                    }
                  }

                  currentState.nextStateIdentifier = nextNodeAfterAwait;

                  // Reschedule the state machine execution
                  _scheduleStateMachineRun(visitor, currentState);
                } finally {
                  visitor.currentAsyncState = previousAsyncState;
                }
              })
              .catchError((Object error, StackTrace stackTrace) {
                if (Logger.isDebug) {
                  Logger.debug(
                    " [StateMachine] Future completed with ERROR: $error",
                  ); // Do not display stackTrace here, too long
                }
                // Store the error and stack trace in the state
                currentState.lastAwaitError =
                    error; // For info if someone uses it
                currentState.lastAwaitStackTrace = stackTrace;
                currentState.currentError = error; // Active error to handle
                currentState.currentStackTrace = stackTrace;
                currentState.lastAwaitResult = null; // No valid result

                // Try to handle the error (find catch/finally)
                _handleAsyncError(visitor, currentState, currentNode!);
                // _handleAsyncError will either find a catch/finally and reschedule,
                // or complete the completer with the error.
              });

          // IMPORTANT: Exit the _runStateMachine function.
          // Execution will resume in the .then() or _handleAsyncError
          return;
        } else {
          // Clear error state if we executed successfully
          currentState.currentError = null;
          currentState.currentStackTrace = null;

          // A statement that was being re-run to replay its resolved
          // await sites has now completed without suspending, so that
          // evaluation is over and its per-site cache must go. The cache is
          // scoped to ONE evaluation of ONE statement for a reason: a loop
          // body re-enters the identical AST node, and a surviving entry would
          // replay the previous iteration's value. The await callback clears it
          // on the routes that finish inside `_determineNextNodeAfterAwait`
          // (`return` completes there by returning null); a declaration
          // finishes HERE instead, by being executed, so this is the only place
          // that can see it end.
          if (currentState.resumingStatementHasMoreAwaits) {
            currentState.resumingStatementHasMoreAwaits = false;
            currentState.clearStatementReplay();
          }

          // Determine the next sequential normal state
          // Use _findNextSequentialNode which now handles try/catch/finally
          final nextNode = _findNextSequentialNode(visitor, currentNode);
          if (Logger.isDebug) {
            Logger.debug(
              "[StateMachine] Sync execution finished. Next node from _findNext: ${nextNode?.runtimeType}",
            );
          }
          currentNode = nextNode;
          currentState.nextStateIdentifier = currentNode;
        }
      } on ReturnException catch (e) {
        // A return replaces any break / continue still waiting for the
        // finallys it crossed — Dart's rule for an abrupt completion raised
        // inside a finally.
        currentState.pendingJump = null;
        // The function returned a value
        if (Logger.isDebug) {
          Logger.debug(
            " [StateMachine] Caught ReturnException. Completing with: ${e.value}",
          );
        }
        // A `return` whose expression held awaits finishes by throwing
        // from HERE, not through the `else` branch above, so this is the only
        // place that can see that evaluation end. The per-site cache is scoped
        // to one evaluation and must not outlive it — a finally block
        // this return is about to be diverted into keeps the state running.
        if (currentState.resumingStatementHasMoreAwaits) {
          currentState.resumingStatementHasMoreAwaits = false;
          currentState.clearStatementReplay();
        }
        TryStatement? currentTry =
            currentState.activeTryStatement; // Use currentState
        // A return issued BY this try's own finally, rather than held
        // FOR it.
        //
        // The branch below stores the value and jumps to the finally's first
        // statement so the finally runs before the function completes. When the
        // `return` is written INSIDE that same finally, `activeTryStatement` is
        // still this try, so the jump went back to the top of the block that
        // had just issued the return — and did it again, forever. That is why
        // `try { throw StateError('x'); } finally { return 5; }` hung the async
        // path while the synchronous path answered 5.
        //
        // Dart's rule is that the finally's abrupt completion REPLACES whatever
        // the try body was doing, so the pending exception is discarded and the
        // value is the function's result. The finally has already run — we are
        // standing in it — so there is nothing left to run before completing.
        //
        // Structural, like the error half of this rule: whether the return
        // sits inside this try's finally is a property of the AST, not of what
        // else has run, so it needs no new field on `AsyncExecutionState`.
        if (currentTry != null &&
            currentTry.finallyBlock != null &&
            _isInsideFinallyBlockOf(currentNode, currentTry)) {
          currentState.isHandlingErrorForRethrow = false;
          currentState.originalErrorForRethrow = null;
          currentState.currentError = null;
          currentState.currentStackTrace = null;
          currentState.returnAfterFinally = null;

          // The return still has to leave through any ENCLOSING try's finally,
          // exactly as the error half continues its search outside the try
          // whose finally raised. Completing here instead was measurably wrong:
          // `try { try { throw X } finally { return 1; } } finally { return 2; }`
          // answered 1 where Dart answers 2, because the outer finally never
          // ran and so never issued the return that replaces it.
          TryStatement? outer = _findEnclosingTryStatement(currentTry.parent);
          while (outer != null &&
              (outer.finallyBlock == null ||
                  outer.finallyBlock!.statements.isEmpty)) {
            outer = _findEnclosingTryStatement(outer.parent);
          }
          if (outer != null) {
            currentState.returnAfterFinally = e.value;
            currentState.activeTryStatement = outer;
            currentNode = outer.finallyBlock!.statements.firstOrNull;
            currentState.nextStateIdentifier = currentNode;
            continue;
          }

          if (!currentState.completer.isCompleted) {
            currentState.completer.complete(
              currentState.function.widenReturnValue(e.value),
            );
          }
          return;
        }
        if (currentTry != null && currentTry.finallyBlock != null) {
          // Check currentTry != null
          Logger.debug(
            "[StateMachine] Return caught inside try with finally. Executing finally first.",
          );
          currentState.returnAfterFinally = e.value; // Use currentState
          // Reset rethrow state if jumping to finally
          currentState.isHandlingErrorForRethrow = false;
          currentState.originalErrorForRethrow = null;
          currentNode =
              currentTry.finallyBlock!.statements.firstOrNull; // Now sure
          currentState.nextStateIdentifier = currentNode; // Use currentState
          continue; // Execute the finally
        }
        if (!currentState.completer.isCompleted) {
          currentState.completer.complete(
            currentState.function.widenReturnValue(e.value),
          );
        }
        return; // Stop the state machine
      } on BreakException catch (e) {
        // The statement a break leaves is found in the AST, not taken
        // from the top of a stack — see `_jumpTarget`.
        final from = currentNode!;
        final target = _jumpTarget(from, e.label, isContinue: false);
        if (Logger.isDebug) {
          Logger.debug(
            " [StateMachine] Caught BreakException (label: ${e.label}); leaving "
            "${target?.runtimeType}.",
          );
        }
        if (target == null) {
          if (!currentState.completer.isCompleted) {
            currentState.completer.completeError(
              RuntimeD4rtException(
                e.label == null
                    ? "Break statement outside of a loop."
                    : "Break to label '${e.label}', which no enclosing "
                          "statement carries.",
              ),
              StackTrace.current,
            );
          }
          return;
        }
        currentNode = _startJump(
          visitor,
          currentState,
          PendingJump(from: from, target: target, isContinue: false),
        );
        currentState.nextStateIdentifier = currentNode;
        continue;
      } on ContinueException catch (e) {
        final from = currentNode!;
        final target = _jumpTarget(from, e.label, isContinue: true);
        if (Logger.isDebug) {
          Logger.debug(
            " [StateMachine] Caught ContinueException (label: ${e.label}); "
            "restarting ${target?.runtimeType}.",
          );
        }
        if (target == null) {
          if (!currentState.completer.isCompleted) {
            currentState.completer.completeError(
              RuntimeD4rtException(
                e.label == null
                    ? "Continue statement outside of a loop."
                    : "Continue to label '${e.label}', which no enclosing "
                          "loop carries.",
              ),
              StackTrace.current,
            );
          }
          return;
        }
        currentNode = _startJump(
          visitor,
          currentState,
          PendingJump(from: from, target: target, isContinue: true),
        );
        currentState.nextStateIdentifier = currentNode;
        continue;
      } catch (error, stackTrace) {
        // Other error during state execution (SYNC)

        _recordAsyncEscape(visitor, error);
        // A re-run statement that ends in an error (`throw await
        // f()`) has finished its evaluation too; its per-site cache must not
        // replay into the next evaluation of the same node.
        if (currentState.resumingStatementHasMoreAwaits) {
          currentState.resumingStatementHasMoreAwaits = false;
          currentState.clearStatementReplay();
        }

        // Check if the error comes from rethrow
        if (error is InternalInterpreterD4rtException) {
          // This is an exception rethrown by rethrow. Do not handle it here.
          // Propagate it by completing the Future with the original error.
          Logger.debug(
            " [StateMachine] Caught InternalInterpreterException from rethrow. Propagating.",
          );
          // Reset rethrow state before completing with error
          currentState.isHandlingErrorForRethrow = false;
          currentState.originalErrorForRethrow = null;
          if (!currentState.completer.isCompleted) {
            // Propagate the original error and its associated stack trace (if available in the internal exception)
            // or the current stack trace if the internal one does not have one.
            // Note: InternalInterpreterException does not store the stack trace for now.
            // Using the captured stackTrace here is the best choice.
            final errorToComplete = _unwrapExceptionForPropagation(
              error.originalThrownValue,
            );
            currentState.completer.completeError(errorToComplete, stackTrace);
          }
          return; // Stop the state machine execution
        } else {
          // Standard synchronous error: Try to handle via internal try/catch/finally
          if (Logger.isDebug) {
            Logger.debug(
              " [StateMachine] Caught standard SYNC Error during non-accept state execution: $error\\n$stackTrace",
            );
          }
          currentState.currentError = error; // Utiliser currentState
          currentState.currentStackTrace = stackTrace;
          _handleAsyncError(
            visitor,
            currentState,
            currentNode ?? currentState.function._body,
          ); // Use currentState
          return; // Exit, _handleAsyncError will take care of the rest
        }
      } finally {
        // Restore the visitor environment if it was changed
        visitor.environment = originalVisitorEnv;
        visitor.currentAsyncState = previousAsyncState;
        if (Logger.isDebug) {
          Logger.debug(
            " [StateMachine] Restored visitor env (${originalVisitorEnv.hashCode}) and async state in finally block.",
          );
        }
      }
    }

    // An error held across a finally block must survive to the end of
    // the function. It is parked on `errorAfterFinally` so the main loop's
    // per-statement clearing of `currentError` cannot drop it, and
    // `_findNextSequentialNode` re-raises it when the finally block ends — but
    // only by handing it to the NEXT node. When the try is the last thing in
    // the function there is no next node, the loop simply ends, and the three
    // exits below looked at `returnAfterFinally` and `currentError` and never
    // at the hold. The error was discarded and the function completed with
    // `lastResult`, i.e. the finally block's last evaluated value: a program
    // that answers, with the wrong answer.
    //
    // Checked BEFORE the pending return: the two are set by different abrupt
    // completions of the same try, and when the try body threw, Dart propagates
    // that error. (A `return` written INSIDE a finally does override a pending
    // error in real Dart; d4rt hangs on that shape today, which is a separate
    // defect and not one this ordering can decide.)
    if (currentState.errorAfterFinally != null &&
        !currentState.completer.isCompleted) {
      final heldError = currentState.errorAfterFinally;
      final heldStackTrace = currentState.errorAfterFinallyStackTrace;
      currentState.errorAfterFinally = null;
      currentState.errorAfterFinallyStackTrace = null;
      currentState.errorAfterFinallyTry = null;
      currentState.resumeErrorAfterFinally = false;
      currentState.isHandlingErrorForRethrow = false;
      currentState.originalErrorForRethrow = null;
      if (Logger.isDebug) {
        Logger.debug(
          " [StateMachine] Loop finished with an error held across a finally; "
          "propagating it: $heldError",
        );
      }
      currentState.completer.completeError(
        _unwrapExceptionForPropagation(
          heldError ?? Exception("Unknown error after finally"),
        ),
        heldStackTrace,
      );
      return;
    }

    // Handle a return that was suspended by a finally
    if (currentState.returnAfterFinally != null &&
        !currentState.completer.isCompleted) {
      if (Logger.isDebug) {
        Logger.debug(
          " [StateMachine] Completing with stored return value after finally: ${currentState.returnAfterFinally}",
        );
      }
      // Reset rethrow state before completing
      currentState.isHandlingErrorForRethrow = false;
      currentState.originalErrorForRethrow = null;
      currentState.completer.complete(
        currentState.function.widenReturnValue(
          currentState.returnAfterFinally,
        ),
      );
      return;
    }

    // If the loop ends and there was an error (not caught but after a finally executed)
    if (currentState.currentError != null &&
        !currentState.completer.isCompleted) {
      if (Logger.isDebug) {
        Logger.debug(
          " [StateMachine] Loop finished, propagating unhandled error after finally: ${currentState.currentError}",
        );
      }
      // Reset rethrow state before completing with error
      currentState.isHandlingErrorForRethrow = false;
      currentState.originalErrorForRethrow = null;
      currentState.completer.completeError(
        currentState.currentError ?? Exception("Unknown error after finally"),
        currentState.currentStackTrace,
      );
    }
    // If the loop ends normally (no more nodes to execute)
    else if (!currentState.completer.isCompleted) {
      if (Logger.isDebug) {
        Logger.debug(
          " [StateMachine] Loop finished normally. Completing with last result: $lastResult (State has await result: ${currentState.lastAwaitResult})",
        );
      }
      // Reset rethrow state before completing normally
      currentState.isHandlingErrorForRethrow = false;
      currentState.originalErrorForRethrow = null;

      // PR #6: a BLOCK body that runs off its end completes with null - a
      // `return` completed the future already. Only an expression body
      // (`async => e`) completes with the value it computed, which may be
      // the result of its last await.
      Object? finalCompletionValue;
      if (currentState.function._body is! BlockFunctionBody) {
        finalCompletionValue = lastResult;
        if (lastResult == null && currentState.lastAwaitResult != null) {
          finalCompletionValue = currentState.lastAwaitResult;
          if (Logger.isDebug) {
            Logger.debug(
              " [StateMachine] Loop finished after await. Using await result for completion: $finalCompletionValue",
            );
          }
        }
      }
      currentState.completer.complete(
        currentState.function.widenReturnValue(finalCompletionValue),
      );
    }
  }

  // Schedule the state machine execution via microtask
  static void _scheduleStateMachineRun(
    InterpreterVisitor visitor,
    AsyncExecutionState state,
  ) {
    // Check if the completer is already completed to avoid unnecessary executions
    if (state.completer.isCompleted) {
      Logger.debug(
        " [_scheduleStateMachineRun] Completer already completed. Skipping schedule.",
      );
      return;
    }
    Future.microtask(() => _runStateMachine(visitor, state)).catchError((
      error,
      stackTrace,
    ) {
      // Catch errors not caught by the internal logic of _runStateMachine
      if (!state.completer.isCompleted) {
        Logger.error(
          "[StateMachine] Uncaught async error in microtask: $error\n$stackTrace",
        );
        state.completer.completeError(error, stackTrace);
      }
    });
  }

  /// An error raised in an async function's resumed segment is traced
  /// like one leaving a synchronous call, against the frame [_runStateMachine]
  /// re-entered for the segment. The value the function's Future fails with is
  /// the unwrapped one, so that carries the trace as well. An error that
  /// already has a trace — one an awaited interpreted call raised — keeps it.
  static void _recordAsyncEscape(InterpreterVisitor visitor, Object? error) {
    if (error == null) return;
    final callStack = visitor.callStack;
    callStack.recordEscape(error);
    callStack.recordEscape(
      error is InternalInterpreterD4rtException
          ? _unwrapExceptionForPropagation(error.originalThrownValue)
          : _unwrapExceptionForPropagation(error),
    );
  }

  static void _handleAsyncError(
    InterpreterVisitor visitor,
    AsyncExecutionState state,
    AstNode nodeWhereErrorOccurred,
  ) {
    _recordAsyncEscape(visitor, state.currentError);
    // An error that escapes the finally a pending break / continue is
    // running replaces the jump, as Dart replaces any abrupt completion. One
    // caught by a try written INSIDE that finally is local to it and leaves
    // the jump waiting.
    if (state.pendingJump != null) {
      final running = _tryOwningFinallyBlockOf(nodeWhereErrorOccurred);
      final handler = _findEnclosingTryStatement(nodeWhereErrorOccurred);
      final local =
          running != null &&
          handler != null &&
          _isWithin(handler, running.finallyBlock!);
      if (!local) state.pendingJump = null;
    }
    Object? error = state.currentError;
    if (error is InternalInterpreterD4rtException) {
      error = error.originalThrownValue;
    }
    final stackTrace = state.currentStackTrace;
    // A native error thrown behind a bridged call arrives wrapped
    // in a RuntimeD4rtException carrying it. The catch clause is chosen for,
    // and binds, the native error and its own trace, as `visitTryStatement`
    // does for a synchronous body, so `on FormatException` and
    // `e is UnsupportedError` match it in an `async` function too. An error no
    // clause takes propagates as it arrived.
    final caught =
        error is RuntimeD4rtException && error.originalException != null
        ? error.originalException
        : error;
    final caughtStackTrace =
        (error is RuntimeD4rtException ? error.originalStackTrace : null) ??
        stackTrace;

    if (Logger.isDebug) {
      Logger.debug(
        "[_handleAsyncError] Handling error: $error from node: ${nodeWhereErrorOccurred.toSource()}",
      );
    }

    // Check if this is a rethrow - if so, skip the current try/catch
    bool isRethrow = state.isCurrentlyRethrowing;
    TryStatement? currentTry = state.activeTryStatement;

    // 1. Find an enclosing TryStatement
    TryStatement? enclosingTry = _findEnclosingTryStatement(
      nodeWhereErrorOccurred,
    );

    // If this is a rethrow and we found the same try statement, look for an outer one
    // The try a `rethrow` must skip is the one whose CATCH CLAUSE
    // lexically contains it, which the AST answers directly. It is not read
    // from `state.activeTryStatement` -- a single mutable field that any try
    // completing in between clears. With that field the test below would
    // fail, the error would be re-offered to the same try, its catch would
    // rethrow again, and the function would HANG. A nested `try` inside a
    // catch block is enough to trigger it.
    //
    // Deliberately NOT fixed by making that field a stack: its only
    // load-bearing read is this one, the answer is structural, and a stack
    // would add push/pop obligations to every suspension and resumption path
    // in a machine that has already produced six defects. Reading the AST
    // removes the dependence instead of maintaining it. `currentTry` stays as
    // a fallback for a rethrow that is not lexically inside a catch clause.
    final rethrowOwner = isRethrow
        ? _tryOwningCatchClauseOf(nodeWhereErrorOccurred)
        : null;
    if (isRethrow &&
        enclosingTry != null &&
        (identical(enclosingTry, rethrowOwner) ||
            (rethrowOwner == null && enclosingTry == currentTry))) {
      Logger.debug(
        " [_handleAsyncError] Rethrow detected - skipping current try/catch and looking for outer one",
      );
      // NOT past a try that still has a finally to run. Dart runs a
      // try's finally before an exception leaves it, including one leaving by
      // `rethrow` from that try's own catch; stepping over the owner skipped
      // it by construction. Kept in the search, the own-catch rule takes
      // over: the error came from one of this try's catch clauses, so none of
      // them may match, and the `matchingCatchClause == null` branch runs the
      // finally and then releases the error outward. Only when the owner is
      // known LEXICALLY — the fallback `currentTry` owner has no catch clause
      // containing the rethrow, so the selection guard could not protect it.
      final ownerFinally = enclosingTry.finallyBlock;
      final keepOwner =
          rethrowOwner != null &&
          ownerFinally != null &&
          ownerFinally.statements.isNotEmpty;
      if (!keepOwner) {
        // Find the next enclosing try outside of the current one
        enclosingTry = _findEnclosingTryStatement(enclosingTry.parent);
      }
      // Reset the flag after handling
      state.isCurrentlyRethrowing = false;
    }

    // An error raised INSIDE a try's own finally block must be offered
    // to the try enclosing that try. Without this the search returned the very
    // try whose finally was running, the machine scheduled that finally again,
    // and it threw again -- the program never completed.
    //
    // The held error is dropped in the same step, and that is the language
    // rule rather than bookkeeping: Dart specifies that an exception raised in
    // a finally REPLACES one propagating from the try body, and the replaced
    // one is lost. Leaving the held error in place would make the ORIGINAL
    // surface at the state machine's terminal exits -- a fix that stops the
    // loop and still answers wrongly.
    final finallyOwner = _tryOwningFinallyBlockOf(nodeWhereErrorOccurred);
    if (enclosingTry != null && identical(enclosingTry, finallyOwner)) {
      if (Logger.isDebug) {
        Logger.debug(
          " [_handleAsyncError] Error raised inside the finally of "
          "${enclosingTry.offset}; continuing the search outside that try.",
        );
      }
      if (identical(state.errorAfterFinallyTry, enclosingTry)) {
        state.errorAfterFinally = null;
        state.errorAfterFinallyStackTrace = null;
        state.errorAfterFinallyTry = null;
        state.resumeErrorAfterFinally = false;
      }
      // A pending return is replaced too, for the same reason.
      state.returnAfterFinally = null;
      enclosingTry = _findEnclosingTryStatement(enclosingTry.parent);
    }

    // Walk outward past every try that cannot do anything with the error.
    // A try with no catch clauses and no (non-empty) finally block is not a
    // handler, and the search has to continue at the try enclosing *it* — the
    // search does not stop there, which would propagate straight to the
    // function's Future and skip an enclosing `catch` in the same function.
    //
    // The first condition is wider still. A try whose catch clauses are all
    // INELIGIBLE — because the error came from one of them — is equally not a
    // handler, and the search has to continue outside it. A try that still has
    // a finally is not skipped here: it can do something with the error, and
    // the `matchingCatchClause == null` branch below runs that finally before
    // the error carries on outward, which is what the synchronous path does.
    while (enclosingTry != null &&
        (enclosingTry.catchClauses.isEmpty ||
            _isInsideCatchClauseOf(nodeWhereErrorOccurred, enclosingTry)) &&
        (enclosingTry.finallyBlock == null ||
            enclosingTry.finallyBlock!.statements.isEmpty)) {
      if (Logger.isDebug) {
        Logger.debug(
          " [_handleAsyncError] TryStatement at ${enclosingTry.offset} has no "
          "catch and no finally; looking further out.",
        );
      }
      enclosingTry = _findEnclosingTryStatement(enclosingTry.parent);
    }

    CatchClause? matchingCatchClause;
    if (enclosingTry != null) {
      if (Logger.isDebug) {
        Logger.debug(
          " [_handleAsyncError] Found enclosing TryStatement: ${enclosingTry.offset}",
        );
      }
      state.activeTryStatement = enclosingTry; // Marquer comme actif

      // 2. Find a matching CatchClause (simplified: take the first one)
      //
      // Except for an undefined name, which no clause may claim. The
      // guard has to be here as well as in `visitTryStatement` — this path is
      // the one an `async` function takes, and it does not type-match at all,
      // so without it a typo inside an `async` body was swallowed even by a
      // clause as specific as `on FormatException`.
      // Ask the SAME question the synchronous path asks. Taking
      // `catchClauses.first` would run `on StateError catch` for an
      // `ArgumentError`, so a clause that must not match would catch anyway --
      // the same script behaving differently depending only on whether the
      // enclosing function is `async`.
      // `selectCatchClause` also owns the undefined-name rule, so that guard
      // lives in one place.
      // No clause of this try may claim an error that came from one of
      // its OWN catch blocks. Without this the machine re-entered the clause
      // that had just thrown, forever.
      if (enclosingTry.catchClauses.isNotEmpty &&
          !_isInsideCatchClauseOf(nodeWhereErrorOccurred, enclosingTry)) {
        matchingCatchClause = visitor.selectCatchClause(enclosingTry, caught);
        Logger.debug(
          matchingCatchClause == null
              ? " [_handleAsyncError] No clause of the TryStatement handles "
                    "this error."
              : " [_handleAsyncError] Selected the catch clause whose type "
                    "matches.",
        );
      } else {
        Logger.debug(
          " [_handleAsyncError] No CatchClauses found in the TryStatement.",
        );
      }
    }

    if (matchingCatchClause != null && enclosingTry != null) {
      // 3. Error caught: Prepare the jump to the Catch block
      state.nextStateIdentifier = matchingCatchClause
          .body
          .statements
          .firstOrNull; // Start of the catch block

      // An *empty* catch body has no first statement, and a null
      // `nextStateIdentifier` stops the state machine — the async function was
      // abandoned where the catch would have started and resolved to whatever
      // happened to be in `lastResult`. Swallowing an error with `catch (e) {}`
      // is a legal, ordinary idiom, so resume where a non-empty catch resumes
      // after its last statement: the finally block if there is a non-empty
      // one, otherwise the node after the whole try. This mirrors the empty-try
      // and empty-finally handling already in `_runStateMachine`.
      if (state.nextStateIdentifier == null) {
        final finallyBlock = enclosingTry.finallyBlock;
        if (finallyBlock != null && finallyBlock.statements.isNotEmpty) {
          Logger.debug(
            " [_handleAsyncError] Empty catch block, jumping to finally.",
          );
          state.nextStateIdentifier = finallyBlock.statements.first;
        } else {
          Logger.debug(
            " [_handleAsyncError] Empty catch block and no finally; "
            "continuing after the TryStatement.",
          );
          state.nextStateIdentifier = _findNextSequentialNode(
            visitor,
            enclosingTry,
          );
          state.activeTryStatement = null;
        }
      }

      // Update the state for rethrow - store the original error
      final internalError = InternalInterpreterD4rtException(
        caught ?? Exception("Unknown error caught"),
      ); // Pass only the error
      state.originalErrorForRethrow = internalError;
      // NOTE: We set isHandlingErrorForRethrow to true here to indicate we're in a catch block
      // and ready to handle potential rethrow statements
      state.isHandlingErrorForRethrow = true;

      // The catch block gets its OWN environment, as
      // `visitTryStatement` has always given the synchronous path.
      //
      // This used to define the exception variable in the FUNCTION's
      // environment — the comment here said "can cause collisions" — so the
      // variable outlived its block and, in the shape that actually bites,
      // silently overwrote a caller's local of the same name. Measured: with
      // `var e = 'outer';` ahead of the try, an async function returned the
      // exception where Dart and d4rt's own sync path return `'outer'`.
      // Nothing threw and nothing logged.
      //
      // THE PARENT IS DERIVED, not taken from `visitor.environment`. That was
      // the first attempt and it was wrong on the await-callback path: this
      // runs from a Future continuation as well as from the state machine, and
      // there `visitor.environment` is whatever the callback left set, so a
      // catch block could not even assign to a local of its own function
      // (`Assigning to undefined variable 'result'`).
      //
      // Derived from the state: the scope at the try's position ([_scopeFor]) -
      // an enclosing catch clause's or block's environment, the innermost
      // loop's, or the function's.
      final catchEnvironment = Environment(
        enclosing: _scopeFor(state, matchingCatchClause.parent),
      );
      state.catchEnvironments[matchingCatchClause] = catchEnvironment;

      final exceptionParameter = matchingCatchClause.exceptionParameter;
      if (exceptionParameter != null) {
        final varName = exceptionParameter.name.lexeme;
        catchEnvironment.define(varName, caught);
        if (Logger.isDebug) {
          Logger.debug(
            " [_handleAsyncError] Defined exception variable '$varName' in the "
            "catch block's own environment.",
          );
        }

        // Handle the stack trace parameter if it exists
        final stackTraceParameter = matchingCatchClause.stackTraceParameter;
        if (stackTraceParameter != null) {
          final stackVarName = stackTraceParameter.name.lexeme;
          catchEnvironment.define(stackVarName, caughtStackTrace);
          if (Logger.isDebug) {
            Logger.debug(
              "[_handleAsyncError] Defined stack trace variable '$stackVarName' "
              "in the catch block's own environment.",
            );
          }
        }
      }

      // Clear the error state because it is handled
      state.currentError = null;
      state.currentStackTrace = null;

      // Reschedule the execution to start the catch block
      Logger.debug(
        " [_handleAsyncError] Scheduling run for CatchClause block.",
      );
      _scheduleStateMachineRun(visitor, state);
    } else {
      // 4. Error not caught or no try:
      //    a) Check if there is a finally to execute anyway
      if (enclosingTry != null && enclosingTry.finallyBlock != null) {
        // Reset rethrow state if jumping to finally
        state.isHandlingErrorForRethrow = false;
        state.originalErrorForRethrow = null;

        Logger.debug(
          " [_handleAsyncError] Error not caught, but finally block exists. Jumping to finally.",
        );
        // The next state is the start of the finally block
        state.nextStateIdentifier =
            enclosingTry.finallyBlock!.statements.firstOrNull;

        // Hold the error on the state instead of leaving it in
        // `currentError`. The main loop clears `currentError` after every
        // statement that completes normally, so an error parked there does not
        // survive even the first statement of the finally block — it was dropped
        // silently, and an enclosing `catch` never ran. The hold is released by
        // `_findNextSequentialNode` when the block ends.
        state.errorAfterFinally = error;
        state.errorAfterFinallyStackTrace = stackTrace;
        state.errorAfterFinallyTry = enclosingTry;
        state.currentError = null;
        state.currentStackTrace = null;
        _scheduleStateMachineRun(visitor, state);
      } else {
        //    b) Propagate the error by completing the main Future
        // Reset rethrow state before propagating
        state.isHandlingErrorForRethrow = false;
        state.originalErrorForRethrow = null;

        Logger.debug(
          " [_handleAsyncError] Error not caught and no finally block. Propagating error.",
        );
        if (!state.completer.isCompleted) {
          // Unwrap BridgedInstance exceptions to get native objects
          final errorToComplete = _unwrapExceptionForPropagation(
            error ?? Exception("Unknown error"),
          );
          state.completer.completeError(errorToComplete, stackTrace);
        }
      }
    }
  }

  /// The statement a `break` (or, with [isContinue], a `continue`) raised
  /// while running [from] jumps to, or null when no enclosing statement of
  /// the current function qualifies.
  ///
  /// Without a label that is the innermost enclosing loop — or `switch`, for a
  /// break. With one it is the statement the label is written on, which for a
  /// continue must be a loop.
  ///
  /// It is not "whatever loop is on top of `loopNodeStack`". Only `for`
  /// loops are pushed there, so that answer could not leave `while` and
  /// `do` at all, would leave the `for` on a break in a `while` nested in
  /// it, and would ignore labels. The AST says which statement a jump
  /// targets; asking it makes the answer independent of what the loops
  /// happened to push.
  static AstNode? _jumpTarget(
    AstNode from,
    String? label, {
    required bool isContinue,
  }) {
    bool isLoop(AstNode node) =>
        node is ForStatement || node is WhileStatement || node is DoStatement;
    for (
      AstNode? node = from.parent;
      node != null && node is! FunctionBody;
      node = node.parent
    ) {
      if (label == null) {
        if (isLoop(node) || (!isContinue && node is SwitchStatement)) {
          return node;
        }
      } else if (node is LabeledStatement &&
          node.labels.any((l) => l.name.lexeme == label)) {
        AstNode statement = node.statement;
        while (statement is LabeledStatement) {
          statement = statement.statement;
        }
        return !isContinue || isLoop(statement) ? statement : null;
      }
    }
    return null;
  }

  /// The next node after a `break` / `continue` [jump] has been raised.
  ///
  /// A jump that leaves a try with a non-empty finally runs that finally
  /// first, as Dart does — innermost first, and only the finallys between the
  /// jump and its target. The jump is parked on [AsyncExecutionState.pendingJump]
  /// and resumed by [_completeOrContinueJump] where each finally ends. It used
  /// to go straight to its target, so
  /// `for (..) { try { break; } finally { log.add('f'); } }` never logged.
  ///
  /// A new jump replaces a pending one only when it LEAVES the finally that is
  /// running; a jump whose target sits inside that finally — a loop written
  /// in it — is local to it and leaves the pending jump alone.
  static AstNode? _startJump(
    InterpreterVisitor visitor,
    AsyncExecutionState state,
    PendingJump jump,
  ) {
    final pending = state.pendingJump;
    if (pending != null) {
      final running = _tryOwningFinallyBlockOf(jump.from);
      final local =
          running != null && _isWithin(jump.target, running.finallyBlock!);
      if (!local) state.pendingJump = null;
    }
    final crossed = _nextFinallyTryBefore(jump.from, jump.target);
    if (crossed == null) return _finishJump(visitor, state, jump);
    state.pendingJump = jump;
    state.activeTryStatement = crossed;
    return crossed.finallyBlock!.statements.first;
  }

  /// Where a finally that a pending jump crossed has ended: run the next
  /// crossed finally, or complete the jump.
  static AstNode? _completeOrContinueJump(
    InterpreterVisitor visitor,
    AsyncExecutionState state,
    TryStatement endedTry,
  ) {
    final jump = state.pendingJump!;
    final next = _nextFinallyTryBefore(endedTry, jump.target);
    if (next != null) {
      state.activeTryStatement = next;
      return next.finallyBlock!.statements.first;
    }
    state.pendingJump = null;
    return _finishJump(visitor, state, jump);
  }

  /// Complete [jump]: leave the loops it crosses and go to the node after its
  /// target (`break`) or back to the target (`continue`).
  static AstNode? _finishJump(
    InterpreterVisitor visitor,
    AsyncExecutionState state,
    PendingJump jump,
  ) {
    _leaveLoopsFor(
      state,
      jump.from,
      jump.target,
      leaveTarget: !jump.isContinue,
    );
    state.activeTryStatement = _findEnclosingTryStatement(jump.target);
    // Loops nested inside a continue's target are left; the target itself
    // goes on to its next iteration: its condition, its updaters, its next
    // element.
    return jump.isContinue
        ? jump.target
        : _findNextSequentialNode(visitor, jump.target);
  }

  /// The innermost `try` with a non-empty finally that [from] leaves on its
  /// way to [target], or null when [target] is reached first.
  ///
  /// [_nextEnclosingFinallyTry] with the walk bounded by the jump's target
  /// rather than the function: a `return` crosses every finally up to the
  /// function boundary, a jump only those inside the statement it leaves. A
  /// try whose finally contains [from] is skipped, as there: that finally is
  /// the one running.
  static TryStatement? _nextFinallyTryBefore(AstNode from, AstNode target) {
    AstNode? child = from;
    for (
      AstNode? current = from.parent;
      current != null && !identical(current, target);
      child = current, current = current.parent
    ) {
      if (current is FunctionBody) return null;
      if (current is! TryStatement) continue;
      final finallyBlock = current.finallyBlock;
      if (finallyBlock == null || finallyBlock.statements.isEmpty) continue;
      if (identical(child, finallyBlock)) continue;
      return current;
    }
    return null;
  }

  /// Whether [node] is [ancestor] or lies inside it.
  static bool _isWithin(AstNode node, AstNode ancestor) {
    for (AstNode? n = node; n != null; n = n.parent) {
      if (identical(n, ancestor)) return true;
    }
    return false;
  }

  /// Unwinds the loop stacks for a jump from [from] to [target]: every loop
  /// between the two is left, and [target] as well when [leaveTarget].
  ///
  /// Only loops that pushed onto the stacks have entry depths, so a `while`
  /// on the way costs nothing; the outermost loop that did is the one the
  /// stacks are restored to, which removes everything nested inside it too.
  static void _leaveLoopsFor(
    AsyncExecutionState state,
    AstNode from,
    AstNode target, {
    required bool leaveTarget,
  }) {
    LoopStackDepths? outermost;
    for (AstNode? node = from; node != null; node = node.parent) {
      final atTarget = identical(node, target);
      if (atTarget && !leaveTarget) break;
      // A `do` being LEFT must forget that its body started, or a later
      // entry would check the condition first. `continue` stops above without
      // reaching here for its target, which is what keeps the condition being
      // evaluated for it.
      if (node is DoStatement) state.doBodiesStarted.remove(node);
      outermost = state.loopEntryDepths[node] ?? outermost;
      if (atTarget) break;
    }
    if (outermost != null) state.truncateLoopStacks(outermost);
  }

  /// The `try` whose FINALLY BLOCK lexically contains [node], or null when
  /// [node] is not inside one.
  ///
  /// A finally block is not protected by its own try, so an error
  /// raised inside one must be offered to the try ENCLOSING that try.
  /// `_findEnclosingTryStatement` returns the owner itself, which has a
  /// finally, so the machine scheduled that finally again -- and it threw
  /// again, for ever.
  ///
  /// Structural for the same reason as [_tryOwningCatchClauseOf]: whether a
  /// node sits inside a given finally block is a fact about the AST that no
  /// amount of prior execution can change, so it needs no flag on the state.
  /// And like that one it stops at the FIRST enclosing finally, so a `try`
  /// written inside a finally block is found by [_findEnclosingTryStatement]
  /// first and handles its own errors normally.
  static TryStatement? _tryOwningFinallyBlockOf(AstNode? node) {
    AstNode? current = node;
    while (current != null) {
      final parent = current.parent;
      if (parent is TryStatement && identical(parent.finallyBlock, current)) {
        return parent;
      }
      if (current is FunctionBody) return null;
      current = parent;
    }
    return null;
  }

  /// The `try` whose CATCH CLAUSE lexically contains [node], or null when
  /// [node] is not inside one.
  ///
  /// This is how a `rethrow` learns which try it is already inside and
  /// must therefore skip. Note what it does NOT do: it stops at the first
  /// enclosing catch clause, so a `try` written *inside* a catch block is found
  /// by [_findEnclosingTryStatement] first and handles its own errors normally.
  /// Skipping to the owner unconditionally would make such a try unable to
  /// catch anything a rethrow passed through it.
  /// Whether [node] sits inside a catch clause belonging to [owner].
  ///
  /// An exception raised in a catch block of `T` is not catchable by
  /// `T` — the handler that would claim it is the one already running.
  /// Without this rule `_findEnclosingTryStatement` returns `T`,
  /// `selectCatchClause` matches the same clause again, the clause throws
  /// again, and the state machine loops. Measured without the rule: the catch
  /// block of a four-line script ran 135,239 times in six seconds. That is why
  /// the symptom is a HANG rather than an unresolved future, and why no
  /// Dart-level timeout contains it — a spinning isolate never runs the Timer.
  ///
  /// Structural for the same reason as [_tryOwningCatchClauseOf] and
  /// [_tryOwningFinallyBlockOf]: whether a throw is lexically inside a given
  /// try's catch block is a property of the AST, not of what else has run.
  /// Unlike [_tryOwningCatchClauseOf] this answers about a SPECIFIC try rather
  /// than the nearest one, because the rule has to hold at every level — a try
  /// nested inside another try's catch block is not catchable by either.
  static bool _isInsideCatchClauseOf(AstNode? node, TryStatement owner) {
    AstNode? current = node;
    while (current != null) {
      if (current is CatchClause && identical(current.parent, owner)) {
        return true;
      }
      if (current is FunctionBody) return false;
      current = current.parent;
    }
    return false;
  }

  /// Whether [node] sits inside the finally block belonging to [owner].
  ///
  /// The companion to [_isInsideCatchClauseOf], and it answers about a
  /// SPECIFIC try for the same reason: the question is not "is this inside some
  /// finally" but "is this inside the finally of the try that is currently
  /// holding a return". A try nested inside a finally legitimately holds its
  /// own returns for its own finally, so the nearest-enclosing form would
  /// confuse the two.
  static bool _isInsideFinallyBlockOf(AstNode? node, TryStatement owner) {
    AstNode? current = node;
    while (current != null) {
      if (identical(current, owner.finallyBlock)) return true;
      if (current is FunctionBody) return false;
      current = current.parent;
    }
    return false;
  }

  /// The environment for the innermost catch clause, or if-case then branch,
  /// [node] sits inside, or null when it is in none that has one.
  ///
  /// The lookup is structural — the AST says which clause a node is in —
  /// which is why the binding needs no stack and no popping. Stops at a
  /// `FunctionBody` so a closure written inside a catch block does not inherit
  /// the clause's scope by accident. The if-case's then branch
  /// ([AsyncExecutionState.caseEnvironments]) binds the pattern's variables
  /// the same way.
  static Environment? _clauseEnvironmentFor(
    AsyncExecutionState state,
    AstNode? node,
  ) {
    if (state.catchEnvironments.isEmpty && state.caseEnvironments.isEmpty) {
      return null;
    }
    AstNode? current = node;
    while (current != null) {
      if (current is CatchClause) {
        final found = state.catchEnvironments[current];
        if (found != null) return found;
      }
      final parent = current.parent;
      if (parent is IfStatement && identical(parent.thenStatement, current)) {
        final found = state.caseEnvironments[parent];
        if (found != null) return found;
      }
      if (current is FunctionBody) return null;
      current = parent;
    }
    return null;
  }

  /// The environment a node runs in: the innermost of the scopes it sits in.
  ///
  /// The candidates are the innermost loop's environment (or the function's),
  /// the environment of the innermost catch clause or if-case then branch
  /// ([_clauseEnvironmentFor]) and that of the innermost block
  /// ([_blockEnvironmentFor]). Scopes nest as the AST does, so the innermost
  /// one reaches the others through its parents, and it is the one chosen: a
  /// loop INSIDE a catch built its environment as a child of the catch's and
  /// wins; a catch INSIDE a loop built its environment as a child of the
  /// loop's and wins. That one rule is what makes every nesting come out right
  /// without ordering bookkeeping.
  static Environment _scopeFor(AsyncExecutionState state, AstNode? node) {
    final loopOrFunction = state.loopEnvironmentStack.isNotEmpty
        ? state.loopEnvironmentStack.last
        : state.environment;
    final candidates = <Environment>[
      loopOrFunction,
      ?_clauseEnvironmentFor(state, node),
      ?_blockEnvironmentFor(state, node),
    ];
    for (final candidate in candidates.reversed) {
      if (candidates.every((other) => _chainReaches(candidate, other))) {
        return candidate;
      }
    }
    // Not reached while scopes nest as the AST does: keep the listed order.
    var chosen = loopOrFunction;
    for (final candidate in candidates.skip(1)) {
      if (!_chainReaches(chosen, candidate)) chosen = candidate;
    }
    return chosen;
  }

  /// The environment of the innermost block [node] sits in, or null when it
  /// sits directly in the function body.
  ///
  /// The state machine runs a block's statements one by one rather than
  /// through `visitBlock`, so without this a block's locals would go into the
  /// enclosing scope - `var x = 1; { var x = 2; } return x;` would answer 2
  /// in an async function, and a closure would capture one variable for every
  /// iteration of a loop body. Each block has an environment of its own,
  /// selected structurally like [AsyncExecutionState.catchEnvironments]: it is
  /// created when the machine ENTERS the block - the node executed before is
  /// not strictly inside it (it is the statement before the block, the block
  /// itself, the `if` or the loop) - and reused while the machine stays
  /// inside it, a resumption after an `await` included. A loop body is
  /// entered again every iteration, so each iteration gets a fresh one, as in
  /// Dart. Its parent is the scope at the block's own position ([_scopeFor]).
  static Environment? _blockEnvironmentFor(
    AsyncExecutionState state,
    AstNode? node,
  ) {
    final block = _innermostScopedBlock(node);
    if (block == null) return null;
    final existing = state.blockEnvironments[block];
    final previous = state.lastScopedNode;
    if (existing != null &&
        previous != null &&
        !identical(previous, block) &&
        _isWithin(previous, block)) {
      return existing;
    }
    final created = Environment(enclosing: _scopeFor(state, block));
    state.blockEnvironments[block] = created;
    return created;
  }

  /// The innermost block enclosing [node] (not [node] itself) that has a
  /// scope of its own: every block but a function body's, whose scope is the
  /// function's environment. Stops at a function body, so a closure's blocks
  /// are its own.
  static Block? _innermostScopedBlock(AstNode? node) {
    for (AstNode? current = node?.parent;
        current != null;
        current = current.parent) {
      if (current is FunctionBody) return null;
      if (current is Block) {
        return current.parent is BlockFunctionBody ? null : current;
      }
    }
    return null;
  }

  /// Whether [target] is [from] or one of its enclosing environments.
  static bool _chainReaches(Environment? from, Environment target) {
    Environment? current = from;
    while (current != null) {
      if (identical(current, target)) return true;
      current = current.enclosing;
    }
    return false;
  }

  /// The `CascadeExpression` whose SECTION list contains [node], or null.
  ///
  /// Structural, like the try/catch walkers below: whether a node is a
  /// cascade section is a property of the AST. Stops at a `FunctionBody` so a
  /// closure written inside a section is not mistaken for one.
  static CascadeExpression? _enclosingCascadeOf(AstNode? node) {
    // The context node is sometimes the STATEMENT rather than the section —
    // measured: an `await` in a cascade's method argument reports the section,
    // an `await` on the right of `..[k] = v` reports the whole
    // `ExpressionStatement`. Looking only upward found the first and missed the
    // second, so that shape silently applied none of its sections.
    if (node is ExpressionStatement) {
      final expression = node.expression;
      if (expression is CascadeExpression) return expression;
    }
    AstNode? current = node;
    while (current != null) {
      final parent = current.parent;
      if (parent is CascadeExpression &&
          parent.cascadeSections.any((s) => identical(s, current))) {
        return parent;
      }
      if (current is FunctionBody) return null;
      current = parent;
    }
    return null;
  }

  static TryStatement? _tryOwningCatchClauseOf(AstNode? node) {
    AstNode? current = node;
    while (current != null) {
      if (current is CatchClause) {
        final parent = current.parent;
        return parent is TryStatement ? parent : null;
      }
      if (current is FunctionBody) return null;
      current = current.parent;
    }
    return null;
  }

  static TryStatement? _findEnclosingTryStatement(AstNode? node) {
    AstNode? current = node;
    while (current != null) {
      if (current is TryStatement) {
        return current;
      }
      // Do not search beyond the current function's limit
      if (current is FunctionBody) {
        return null;
      }
      current = current.parent;
    }
    return null;
  }

  // Determine the next AST node to execute after the resolution of an awaited Future.
  /// The node the state machine can re-execute to finish evaluating [node],
  /// or null when re-entering it would restart a construct.
  ///
  /// A variable declaration, an expression statement and a return each
  /// evaluate their expression once and then complete, so re-entering one
  /// replays the await sites already resolved and finishes the statement.
  ///
  /// The rest of what the machine can safely re-enter:
  ///
  /// * an `=>` body, whose unit of re-execution is its EXPRESSION — the same
  ///   node the expression-body tail of [_determineNextNodeAfterAwait] hands
  ///   back when no invocation is involved;
  /// * an `if`, a `while` or a `do` reached from its CONDITION. Reaching one
  ///   of these before any other statement means the await sits in the
  ///   condition — a body's statements are statements of their own and are
  ///   met first. The machine's branch for each is stateless on re-entry: an
  ///   `if` and a `while` just evaluate the condition, and a `do` whose body
  ///   has started (`doBodiesStarted`) evaluates it rather than restarting
  ///   the body. Each clears the replay cache when the condition completes.
  ///
  /// A `for` is not re-entered: its node initialises the loop on arrival.
  ///
  /// The statements of [_reEnteredWhole] are re-entered as well.
  static AstNode? _resumableNodeFor(AstNode node) {
    AstNode? parent = node;
    while (parent != null &&
        parent is! Statement &&
        parent is! ExpressionFunctionBody) {
      parent = parent.parent;
    }
    if (parent is ExpressionFunctionBody) return parent.expression;
    if (parent is VariableDeclarationStatement ||
        parent is ExpressionStatement ||
        parent is ReturnStatement ||
        parent is IfStatement ||
        parent is WhileStatement ||
        parent is DoStatement ||
        (parent != null && _reEnteredWhole(parent))) {
      return parent;
    }
    return null;
  }

  /// The statements whose await, wherever it sits in them, is
  /// resumed by evaluating the statement again with the resolved await sites
  /// replaying: a `switch` (scrutinee, guards), an `assert`, a
  /// pattern declaration, a pattern assignment or `throw` statement, and an
  /// if-case. Each evaluates up to its first await before anything it guards
  /// runs, so evaluating it again repeats nothing. Without this an await in
  /// one of them had no resumption: the machine stopped and the function
  /// completed with null, or kept the suspension itself as a value.
  static bool _reEnteredWhole(AstNode node) =>
      node is SwitchStatement ||
      node is AssertStatement ||
      node is PatternVariableDeclarationStatement ||
      (node is IfStatement && node.caseClause != null) ||
      (node is ExpressionStatement &&
          (node.expression is PatternAssignment ||
              node.expression is ThrowExpression));

  /// Whether [expression] is an `await` and nothing more, parentheses aside —
  /// the one shape whose value `lastAwaitResult` already is.
  static bool _isTheAwait(Expression expression) =>
      expression is AwaitExpression ||
      (expression is ParenthesizedExpression &&
          _isTheAwait(expression.expression));

  /// Ends a replayed evaluation that finished without suspending, so
  /// its per-site cache cannot leak into the next evaluation of the
  /// same node — a loop condition re-evaluates the identical AST every
  /// iteration.
  static void _endReplayedEvaluation(AsyncExecutionState state) {
    if (state.resumingStatementHasMoreAwaits) {
      state.resumingStatementHasMoreAwaits = false;
      state.clearStatementReplay();
    }
  }

  /// Whether [awaitNode] sits inside the operand of another `await` of the
  /// same statement — the inner await of `await f(await g())`.
  ///
  /// The walk stops at the enclosing statement or function body: an await in
  /// a closure belongs to the closure's own state machine, never to this one.
  static bool _isInsideAwaitOperand(AstNode awaitNode) {
    AstNode? node = awaitNode.parent;
    while (node != null && node is! Statement && node is! FunctionBody) {
      if (node is AwaitExpression) return true;
      node = node.parent;
    }
    return false;
  }

  static AstNode? _determineNextNodeAfterAwait(
    InterpreterVisitor visitor,
    AsyncExecutionState state,
    AstNode nodeThatCausedSuspension, {
    AstNode? resolvedAwaitNode,
  }) {
    Object? futureResult = state.lastAwaitResult;
    // The scope the suspended node runs in, block scopes included.
    final currentExecutionEnvironment = _scopeFor(
      state,
      nodeThatCausedSuspension,
    );
    if (Logger.isDebug) {
      Logger.debug(
        "[_determineNextNodeAfterAwait] Modifying environment: ${currentExecutionEnvironment.hashCode} (state.environment: ${state.environment.hashCode}, loop stack depth: ${state.loopEnvironmentStack.length})",
      );
    }

    if (Logger.isDebug) {
      Logger.debug(
        "[_determineNextNodeAfterAwait] Resuming after await. Node causing suspension: ${nodeThatCausedSuspension.runtimeType}, Result: $futureResult",
      );
    }

    // The await that resolved sits inside the operand of another
    // await, so that outer await has not been evaluated yet. Every shortcut
    // below that reads `lastAwaitResult` as the value of the statement's own
    // await — an expression statement `await f(...)`, a `while` / `do` / `for`
    // condition that IS an await — would take the INNER value for the outer
    // await and never call `f`: `await apply(await confirm(e), e);` ran
    // `confirm` and skipped `apply`. Re-run the statement instead: the inner
    // site replays from `resolvedAwaitResults`, the outer call runs, and its
    // await suspends for real, which is the suspension those shortcuts expect.
    //
    // A suspended `for` condition is re-entered as a resumption whichever of
    // its awaits resolved: the condition is evaluated again with
    // the resolved sites replayed. Taken first, because a condition such as
    // `await lessThan(i, await count())` holds an invocation with an await in
    // its arguments, which the invocation branch below would otherwise claim
    // and leave the loop after it.
    if (nodeThatCausedSuspension is ForStatement &&
        state.forConditionsSuspended.remove(nodeThatCausedSuspension)) {
      state.resumedFromInitializer = true;
      state.resumingStatementHasMoreAwaits = true;
      return nodeThatCausedSuspension;
    }
    if (resolvedAwaitNode != null && _isInsideAwaitOperand(resolvedAwaitNode)) {
      final AstNode? resumableNode = _resumableNodeFor(resolvedAwaitNode);
      if (resumableNode != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] An await inside another await's "
            "operand resolved; re-running ${resumableNode.runtimeType} so the "
            "outer await is evaluated.",
          );
        }
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return resumableNode;
      }
    }

    // The node that caused the suspension is either the AwaitExpression itself,
    // or a parent node (like WhileStatement) if the await was in its condition.

    // Determine the actual context of the await.
    AstNode awaitContextNode;
    Expression? awaitExpression;

    if (nodeThatCausedSuspension is AwaitExpression) {
      awaitExpression = nodeThatCausedSuspension;
      awaitContextNode =
          nodeThatCausedSuspension.parent ??
          nodeThatCausedSuspension; // Use the parent as context
    } else if (nodeThatCausedSuspension is ExpressionStatement &&
        nodeThatCausedSuspension.expression is AwaitExpression) {
      // Case where the await was directly the expression of an ExpressionStatement
      awaitExpression = nodeThatCausedSuspension.expression as AwaitExpression;
      awaitContextNode = nodeThatCausedSuspension;
    } else if (nodeThatCausedSuspension is WhileStatement &&
        nodeThatCausedSuspension.condition is AwaitExpression) {
      // Special case: the await was directly the condition of a WhileStatement
      awaitContextNode =
          nodeThatCausedSuspension; // The WhileStatement is the context
      awaitExpression = nodeThatCausedSuspension.condition as AwaitExpression;
    } else if (nodeThatCausedSuspension is DoStatement &&
        nodeThatCausedSuspension.condition is AwaitExpression) {
      // Special case: the await was directly the condition of a DoStatement
      awaitContextNode =
          nodeThatCausedSuspension; // The DoStatement is the context
      awaitExpression = nodeThatCausedSuspension.condition as AwaitExpression;
    } else if (nodeThatCausedSuspension is MethodInvocation) {
      // Special case: the await was in the arguments of a method invocation
      awaitContextNode = nodeThatCausedSuspension;
      awaitExpression = null; // The await is nested in arguments
      Logger.debug(
        "[_determineNextNodeAfterAwait] Await context is MethodInvocation with arguments containing await.",
      );
    } else if (nodeThatCausedSuspension is FunctionExpressionInvocation) {
      // Special case: the await was in the arguments of a function expression invocation
      awaitContextNode = nodeThatCausedSuspension;
      awaitExpression = null; // The await is nested in arguments
      Logger.debug(
        "[_determineNextNodeAfterAwait] Await context is FunctionExpressionInvocation with arguments containing await.",
      );
    } else if (nodeThatCausedSuspension is InstanceCreationExpression) {
      // Special case: the await was in the arguments of a constructor call
      awaitContextNode = nodeThatCausedSuspension;
      awaitExpression = null; // The await is nested in arguments
      Logger.debug(
        "[_determineNextNodeAfterAwait] Await context is InstanceCreationExpression with arguments containing await.",
      );
    } else {
      // Try to find await context by analyzing the node structure
      AstNode? foundInvocation = _findInvocationWithAwaitInArguments(
        nodeThatCausedSuspension,
      );
      if (foundInvocation != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Found invocation with await in arguments: ${foundInvocation.runtimeType}",
          );
        }
        awaitContextNode = foundInvocation;
        awaitExpression = null; // The await is nested in arguments
      } else {
        // We don't know how to extract the await, use the node directly
        // (may lead to errors if the logic below does not handle this node)
        awaitContextNode = nodeThatCausedSuspension;
        awaitExpression = null; // We don't know where the await was exactly
        Logger.warn(
          "[_determineNextNodeAfterAwait] Could not determine exact await context for node type ${nodeThatCausedSuspension.runtimeType}. Using node as context.",
        );
      }
    }

    // A cascade SECTION cannot be re-executed on its own.
    //
    // The chain above lands on the nearest enclosing invocation, and for
    // `sb..write(await f())` that is the `write(...)` section — whose target is
    // implicit, so accepting it standalone resolves `write` as a bare name and
    // the script author saw `Undefined variable: write`. The node that can be
    // re-executed is the whole `CascadeExpression`.
    //
    // Re-executing it is SAFE rather than merely possible, and that is the
    // other half of this fix: `visitCascadeExpression` memoises the target and
    // records which sections have completed, so the replay evaluates the
    // target once and skips the sections whose side effects already happened.
    // Without that, lifting here would trade a wrong error for a doubled
    // `write`.
    final cascadeOwner = _enclosingCascadeOf(awaitContextNode);
    if (cascadeOwner != null) {
      Logger.debug(
        "[_determineNextNodeAfterAwait] Await context is a cascade section; "
        "re-executing the enclosing CascadeExpression instead.",
      );
      awaitContextNode = cascadeOwner;
    }

    if (Logger.isDebug) {
      Logger.debug(
        "[_determineNextNodeAfterAwait] Determined await context: ${awaitContextNode.runtimeType}",
      );
    }

    // A statement re-entered whole, the resolved awaits replaying.
    if (_reEnteredWhole(awaitContextNode)) {
      if (Logger.isDebug) {
        Logger.debug(
          "[_determineNextNodeAfterAwait] Re-running "
          "${awaitContextNode.runtimeType} so the resolved await sites replay.",
        );
      }
      state.resumingStatementHasMoreAwaits = true;
      if (visitor.environment != currentExecutionEnvironment) {
        visitor.environment = currentExecutionEnvironment;
      }
      return awaitContextNode;
    }

    // Logic based on the type of node that contained the await (awaitContextNode)

    // Case: Method/Function/Constructor invocation with await in arguments
    if (awaitContextNode is MethodInvocation ||
        awaitContextNode is FunctionExpressionInvocation ||
        awaitContextNode is InstanceCreationExpression ||
        // A cascade is re-executed the same way, and must be — lifting
        // the context to it without admitting it here left nothing to
        // re-execute, so the machine completed the function with
        // `lastAwaitResult` and every statement after the cascade was skipped.
        awaitContextNode is CascadeExpression) {
      if (Logger.isDebug) {
        Logger.debug(
          "[_determineNextNodeAfterAwait] Handling ${awaitContextNode.runtimeType} with await in arguments. Re-executing the invocation...",
        );
      }

      // Evaluate NOTHING here when the state machine can re-run the
      // statement instead.
      //
      // Re-executing the invocation below runs every await site the machine has
      // not yet resolved a SECOND time. That evaluation's suspension cannot be
      // registered with the machine — the machine only ever attaches to a
      // suspension raised by executing a node — so it is discarded and the node
      // is executed again anyway. With `next()` incrementing a counter,
      // `return add(await next(), await next())` called it three times and
      // answered 4 instead of 3: the discarded pass consumed the value the
      // second site should have received, so this was never only a call-count
      // bug.
      //
      // Handing the statement back to the machine avoids this, as on the
      // declaration route. The sites already resolved replay from
      // `resolvedAwaitResults`, the first one not yet reached suspends for real,
      // and the pass on which nothing suspends is the one that does the work —
      // one evaluation per pass, which is what keeps the counts right.
      final AstNode? resumableNode = _resumableNodeFor(awaitContextNode);
      if (resumableNode != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Re-running "
            "${resumableNode.runtimeType} so the resolved await sites "
            "replay.",
          );
        }
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return resumableNode;
      }

      // Re-execute the invocation with the resolved await value
      try {
        // Temporarily restore the async state to enable await processing
        final previousAsyncState = visitor.currentAsyncState;
        visitor.currentAsyncState = state;

        // Enable invocation resumption mode so await expressions return the resolved value
        final previousResumptionMode = state.isInvocationResumptionMode;
        state.isInvocationResumptionMode = true;

        // See the ReturnStatement branch below — re-evaluation now
        // genuinely re-reads operands, so it must run in the frame's own scope.
        final previousVisitorEnv = visitor.environment;
        visitor.environment = currentExecutionEnvironment;

        final result = awaitContextNode.accept<Object?>(visitor);

        // Restore the previous modes
        state.isInvocationResumptionMode = previousResumptionMode;
        visitor.currentAsyncState = previousAsyncState;
        visitor.environment = previousVisitorEnv;

        if (result is AsyncSuspensionRequest) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Another await encountered during invocation continuation.",
          );
          // Keep the per-site results — the next pass over this node has
          // to replay them, or the awaits already resolved would suspend again
          // and the statement would never finish.
          state.resumingStatementHasMoreAwaits = true;
          return awaitContextNode; // Stay on the same node to handle the next await
        }

        // The call completed successfully
        if (Logger.isDebug) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Invocation completed successfully with result: $result",
          );
        }

        // CRITICAL FIX: Store the invocation result so it can be used as the final completion value
        // This ensures that when the state machine finishes, it uses the correct result
        // instead of falling back to lastAwaitResult
        state.lastAwaitResult = result;

        // Now we need to handle the result based on the parent context
        AstNode? parentStatement = awaitContextNode;
        while (parentStatement != null && parentStatement is! Statement) {
          parentStatement = parentStatement.parent;
        }

        if (parentStatement is VariableDeclarationStatement) {
          // This is a variable declaration with the invocation as initializer
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Completing variable declaration with invocation result: $result",
            );
          }

          // Find the variable declaration and assign the result
          final varList = parentStatement.variables;
          if (varList.variables.isNotEmpty) {
            final varDecl = varList.variables.first;
            final varName = varDecl.name.lexeme;

            // Set the variable in the current environment
            final currentEnv = currentExecutionEnvironment;
            currentEnv.define(varName, result);
            if (Logger.isDebug) {
              Logger.debug(
                "[_determineNextNodeAfterAwait] Assigned invocation result to variable '$varName' = $result",
              );
            }
          }

          // Find the next statement after the variable declaration
          return _findNextSequentialNode(visitor, parentStatement);
        } else if (parentStatement is ExpressionStatement) {
          // This is a standalone expression statement
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Completed expression statement with invocation result: $result",
            );
          }

          // Find the next statement after the expression statement
          return _findNextSequentialNode(visitor, parentStatement);
        } else {
          // For other cases, continue with finding the next node
          Logger.debug(
            "[_determineNextNodeAfterAwait] Invocation in other context. Finding next node.",
          );
          return _findNextSequentialNode(visitor, awaitContextNode);
        }
      } catch (e, s) {
        Logger.error(
          "[_determineNextNodeAfterAwait] Error during invocation continuation: $e\n$s",
        );
        if (!state.completer.isCompleted) {
          state.completer.completeError(e, s);
        }
        return null; // Stop execution
      }
    }

    // Case 1: Variable declaration (var x = await f();)
    if (awaitContextNode is VariableDeclarationStatement) {
      // This case handles when the await occurs directly in the initializer.
      // It's triggered when `visitVariableDeclarationList` returns the suspension.
      // Assign the result to the variable(s)
      final varList = awaitContextNode.variables;
      // Find the *specific* variable whose initializer was the awaitExpression
      // Note: awaitExpression might be null if context couldn't be refined.
      // We assume the *first* variable in the list if awaitExpression is null or not found directly.
      // This might be fragile if multiple variables have initializers.
      VariableDeclaration? targetVar = varList.variables.firstWhereOrNull(
        (v) =>
            v.initializer == awaitExpression ||
            (v.initializer is ParenthesizedExpression &&
                (v.initializer as ParenthesizedExpression).expression ==
                    awaitExpression),
      );
      targetVar ??= varList.variables.first; // Fallback to first

      // The fast path below binds `futureResult` — the value of ONE
      // await — straight to the variable and moves on. That is right only when
      // the initializer IS that await. When the initializer merely CONTAINS it,
      // everything around it was discarded: `var s = (await a) + (await b);`
      // bound `s = 1` instead of 3, and `var s = '${await a},${await b}';`
      // bound the raw int, so the next line failed with a type error about a
      // value the script never wrote. The other operands WERE evaluated and
      // then thrown away — measured by counting calls, so this was never a
      // missing-evaluation bug, it was a discarded-result one.
      //
      // The RETURN route has its own repair for the same family.
      //
      // THE REPAIR IS TO EVALUATE NOTHING HERE. Hand the statement back to the
      // state machine and let it execute the declaration again: the await sites
      // already resolved replay from `resolvedAwaitResults`, the first one not
      // yet reached suspends for real, and `visitVariableDeclarationList` binds
      // the variable on the pass where nothing suspends. One evaluation per
      // pass, which is what keeps the call counts right.
      //
      // The tempting alternative — re-evaluate the initializer here, the way
      // the return route re-evaluates its expression — was measured and is
      // wrong for a statement with side effects. That evaluation's suspension
      // cannot be registered with the machine (the machine only ever attaches
      // to a suspension raised by executing a node), so it is discarded and the
      // node is re-executed anyway: every not-yet-resolved await runs TWICE per
      // pass. With `next()` incrementing a counter, `(await next()) + (await
      // next())` gave 5 instead of 3. The return route still carries that
      // double evaluation; it is invisible there only because its cases await
      // side-effect-free futures.
      //
      // `(await f).prop` keeps its own fast path below — it is a working
      // special case with its own coverage, and it has a single await site.
      final Expression? initializer = targetVar.initializer;
      final bool initializerIsTheAwait =
          initializer == awaitExpression ||
          (initializer is ParenthesizedExpression &&
              initializer.expression == awaitExpression);
      final bool initializerIsHandledPropertyAccess =
          initializer is PropertyAccess &&
          initializer.target is ParenthesizedExpression;
      if (initializer != null &&
          !initializerIsTheAwait &&
          !initializerIsHandledPropertyAccess) {
        if (Logger.isDebug) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Initializer of "
            "'${targetVar.name.lexeme}' contains more than the await; "
            "re-running the declaration so the resolved sites replay.",
          );
        }
        // Keep the per-site results for that re-run. The machine clears them
        // once the statement completes without suspending.
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return awaitContextNode;
      }

      if (targetVar.initializer is PropertyAccess) {
        final propertyAccess = targetVar.initializer as PropertyAccess;
        if (propertyAccess.target is ParenthesizedExpression) {
          // We want to access the property on the resolved Future value
          final propertyName = propertyAccess.propertyName.name;
          final (bridgedInstance, isBridgedInstance) = visitor
              .toBridgedInstance(futureResult);
          if (isBridgedInstance) {
            final getterAdapter = bridgedInstance!.bridgedClass
                .findInstanceGetterAdapter(propertyName);
            if (getterAdapter != null) {
              final getterResult = getterAdapter(
                visitor,
                bridgedInstance.nativeObject,
              );

              futureResult = getterResult;
            }

            final methodAdapter = bridgedInstance.bridgedClass
                .findInstanceMethodAdapter(propertyName);
            if (methodAdapter != null) {
              // Return a callable bound to the instance
              final boundCallable = BridgedMethodCallable(
                bridgedInstance,
                methodAdapter,
                propertyName,
              );

              futureResult = boundCallable;
            }
          }
        }
      }
      currentExecutionEnvironment.define(targetVar.name.lexeme, futureResult);
      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Defined awaited result for variable '${targetVar.name.lexeme}' = $futureResult in env ${currentExecutionEnvironment.hashCode} (Case 1). Finding next node.",
        );
      }
      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Assigned awaited result to variable '${targetVar.name.lexeme}' (Case 1). Finding next node.",
        );
      }

      if (visitor.environment != currentExecutionEnvironment) {
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] Updating visitor environment from ${visitor.environment.hashCode} to ${currentExecutionEnvironment.hashCode}",
          );
        }
        visitor.environment = currentExecutionEnvironment;
      }

      // Find the next sequential node to execute AFTER the await context node.
      return _findNextSequentialNode(visitor, awaitContextNode);
    }
    // NEW CASE 1.5: Resume after await in the initializer of a declaration IN a block.
    // This happens when `nodeThatCausedSuspension` is the ExpressionStatement or VariableDeclarationStatement itself,
    // but `_determineNextNodeAfterAwait` is called *after* the Future resolves.
    else if (nodeThatCausedSuspension is VariableDeclarationStatement) {
      final varDeclStatement = nodeThatCausedSuspension;
      final varList = varDeclStatement.variables;
      // Like in Case 1, find the variable that awaited.
      VariableDeclaration? targetVar = varList.variables.firstWhereOrNull(
        (v) => v.initializer is AwaitExpression,
        // We need a better way to link the suspension back to the AwaitExpression node
        // For now, assume the FIRST variable with an AwaitExpression initializer in this statement
      );
      targetVar ??=
          varList.variables.first; // Fallback: assume it was the first variable

      // Use define() because the variable was not defined during the initial visit
      currentExecutionEnvironment.define(targetVar.name.lexeme, futureResult);
      // SPECULATIVE FIX: Try assigning immediately after defining
      try {
        currentExecutionEnvironment.assign(targetVar.name.lexeme, futureResult);
      } catch (assignError) {
        Logger.warn(
          "[_determineNextNodeAfterAwait] Speculative assign after define failed: $assignError",
        );
      }
      // ADD DEBUG:
      try {
        final checkValue = currentExecutionEnvironment.get(
          targetVar.name.lexeme,
        );
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] Check after define+assign: '${targetVar.name.lexeme}' in env ${currentExecutionEnvironment.hashCode} is $checkValue (${checkValue?.runtimeType}) <Expected: $futureResult>",
          );
        }
      } catch (e) {
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] Check after define+assign FAILED for '${targetVar.name.lexeme}': $e",
          );
        }
      }
      // END ADD DEBUG
      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Defined/Assigned variable '${targetVar.name.lexeme}' = $futureResult (Case 1.5). Finding next node.",
        );
      }

      // Find the next instruction AFTER this declaration
      return _findNextSequentialNode(visitor, varDeclStatement);
    }
    // Case 2: Expression statement (await f(); or var x = await f(); or x = await f(); etc.)
    else if (awaitContextNode is ExpressionStatement) {
      // Check the type of expression inside the statement
      final expression = awaitContextNode.expression;

      if (expression is AwaitExpression) {
        // Simple case: await f(); The result is ignored.
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resumed from ExpressionStatement (AwaitExpression). Finding next sequential node.",
        );
        return _findNextSequentialNode(visitor, awaitContextNode);
      } else if (expression is VariableDeclarationList) {
        // Case: var awaitedValue = await getValue(i);
        // The suspension actually happened *during* the visitVariableDeclarationList call,
        // but _determineNextNodeAfterAwait sees the ExpressionStatement as the context.
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resumed from ExpressionStatement (VariableDeclarationList). Defining variable.",
        );

        // Cast expression to VariableDeclarationList to access variables
        final varList = expression as VariableDeclarationList;

        // Find the variable that had the await (assuming first with AwaitExpression initializer)
        VariableDeclaration? targetVar = varList.variables.firstWhereOrNull(
          (v) => v.initializer is AwaitExpression,
          // Need a reliable way to know which specific await finished
          // Fallback: assume first variable if none match perfectly
        );
        targetVar ??= varList.variables.first;

        // Assign the result in the correct environment (the loop environment if inside one)
        final currentEnv = currentExecutionEnvironment;
        // Use define() because the variable was not defined during the initial visit
        currentEnv.define(targetVar.name.lexeme, futureResult);
        // SPECULATIVE FIX: Try assigning immediately after defining
        try {
          currentEnv.assign(targetVar.name.lexeme, futureResult);
        } catch (assignError) {
          Logger.warn(
            "[_determineNextNodeAfterAwait] Speculative assign after define failed (VarDeclList): $assignError",
          );
        }
        try {
          final checkValue2 = currentEnv.get(targetVar.name.lexeme);
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Check after define+assign: '${targetVar.name.lexeme}' in env ${currentEnv.hashCode} is $checkValue2 (${checkValue2?.runtimeType}) <Expected: $futureResult>",
            );
          }
        } catch (e) {
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Check after define+assign FAILED for '${targetVar.name.lexeme}': $e",
            );
          }
        }
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] Defined/Assigned variable '${targetVar.name.lexeme}' = $futureResult (Case 2 - VarDecl). Finding next node.",
          );
        }

        // Find the next statement after this ExpressionStatement
        return _findNextSequentialNode(visitor, awaitContextNode);
      } else if (expression is AssignmentExpression) {
        // Case: x += await f(); or x = await f();
        // This is the primary handler now as the context is the ExpressionStatement.
        final assignmentNode = expression; // Already cast

        // The code below assigns `lastAwaitResult` — the value of ONE
        // await — as the whole right-hand side. That is right only when the
        // RHS IS that await. For `s = (await a) + (await b);` it would bind `s`
        // to the first await's value and never reach the second at all (one
        // call, not two), the same defect as on the declaration route. The
        // repair is the declaration route's too: evaluate nothing here, hand
        // the statement back, and let the resolved sites replay.
        // `(await f).prop` keeps its fast path below, as it does in the
        // declaration route.
        final rhs = assignmentNode.rightHandSide;
        final rhsIsTheAwait =
            rhs is AwaitExpression ||
            (rhs is ParenthesizedExpression &&
                rhs.expression is AwaitExpression);
        final rhsIsHandledPropertyAccess =
            rhs is PropertyAccess && rhs.target is ParenthesizedExpression;
        if (!rhsIsTheAwait && !rhsIsHandledPropertyAccess) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Assignment RHS contains more than "
            "the await; re-running the statement so the resolved sites replay.",
          );
          state.resumingStatementHasMoreAwaits = true;
          if (visitor.environment != currentExecutionEnvironment) {
            visitor.environment = currentExecutionEnvironment;
          }
          return awaitContextNode;
        }
        Object? resolvedRhs = state.lastAwaitResult; // La valeur résolue
        final operatorType = assignmentNode.operator.type;
        final lhs = assignmentNode.leftHandSide;
        final currentEnv = currentExecutionEnvironment;

        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] Resuming ExpressionStatement(AssignmentExpression Op: $operatorType). RHS: $resolvedRhs (${resolvedRhs?.runtimeType})",
          );
        }

        // Determine the next node AFTER the ExpressionStatement
        final AstNode? nextNode = _findNextSequentialNode(
          visitor,
          awaitContextNode,
        );
        final propertyAccess = expression.childEntities.lastOrNull;
        if (propertyAccess != null && propertyAccess is PropertyAccess) {
          if (propertyAccess.target is ParenthesizedExpression) {
            // We want to access the property on the resolved Future value
            final propertyName = propertyAccess.propertyName.name;
            final (bridgedInstance, isBridgedInstance) = visitor
                .toBridgedInstance(resolvedRhs);
            if (isBridgedInstance) {
              final getterAdapter = bridgedInstance!.bridgedClass
                  .findInstanceGetterAdapter(propertyName);
              if (getterAdapter != null) {
                final getterResult = getterAdapter(
                  visitor,
                  bridgedInstance.nativeObject,
                );

                resolvedRhs = getterResult;
              }

              final methodAdapter = bridgedInstance.bridgedClass
                  .findInstanceMethodAdapter(propertyName);
              if (methodAdapter != null) {
                // Return a callable bound to the instance
                final boundCallable = BridgedMethodCallable(
                  bridgedInstance,
                  methodAdapter,
                  propertyName,
                );

                resolvedRhs = boundCallable;
              }
            }
          }
        }
        if (operatorType == TokenType.EQ) {
          if (lhs is SimpleIdentifier) {
            final varName = lhs.name;
            try {
              currentEnv.assign(varName, resolvedRhs);
              if (Logger.isDebug) {
                Logger.debug(
                  "[_determineNextNodeAfterAwait] Assigned $varName = $resolvedRhs (Case 2 - Simple Assign)",
                );
              }
            } catch (e) {
              Logger.error("Assigning simple await result: $e");
            }
          } else {
            // This IS the implementation for `o.x = await f()` and
            // `l[i] = await f()`, not a gap. Re-visiting the assignment
            // resolves the await from the cached result, so the RHS is not
            // re-run and the LHS is evaluated once (pinned by
            // `tom_d4rt/test/sce223_announced_gaps_test.dart`).
            Logger.debug(
              "[_determineNextNodeAfterAwait] Resuming assignment to a non-identifier LHS by re-visiting it with the awaited value cached (Case 2).",
            );
            // Attempt: Re-execute the assignment now that RHS is known (may fail)
            // This approach is risky because it re-evaluates the LHS.
            final originalVisitorEnv = visitor.environment;
            try {
              visitor.environment = currentEnv;
              assignmentNode.accept(
                visitor,
              ); // Might re-trigger await if LHS is complex?
            } catch (e) {
              Logger.warn("Re-visiting simple assignment failed: $e");
            } finally {
              visitor.environment = originalVisitorEnv;
            }
          }
        } else {
          final originalVisitorEnv = visitor.environment;
          Object? lhsValue;
          try {
            visitor.environment = currentEnv; // Use correct scope
            // IMPORTANT: Re-evaluating LHS here. Assumes it's safe/idempotent.
            lhsValue = lhs.accept<Object?>(visitor);
            if (Logger.isDebug) {
              Logger.debug(
                " [_determineNextNodeAfterAwait] Re-evaluated LHS for compound assign to: $lhsValue (${lhsValue?.runtimeType})",
              );
            }
          } catch (e, s) {
            Logger.error("Re-evaluating LHS for compound assign: $e\n$s");
            if (!state.completer.isCompleted) {
              state.completer.completeError(e, s);
            }
            return null; // Stop
          } finally {
            visitor.environment = originalVisitorEnv;
          }

          // Calculate the result
          Object? resultValue;
          try {
            // Call computeCompoundValue from the visitor instance
            resultValue = visitor.computeCompoundValue(
              lhsValue,
              resolvedRhs,
              operatorType,
            );
            if (Logger.isDebug) {
              Logger.debug(
                " [_determineNextNodeAfterAwait] Computed compound value: $resultValue",
              );
            }
          } catch (e, s) {
            Logger.error("Computing compound value after await: $e\n$s");
            if (!state.completer.isCompleted) {
              state.completer.completeError(e, s);
            }
            return null; // Stop
          }

          // Assign the computed result back
          if (lhs is SimpleIdentifier) {
            final varName = lhs.name;
            try {
              currentEnv.assign(varName, resultValue);
              if (Logger.isDebug) {
                Logger.debug(
                  "[_determineNextNodeAfterAwait] Assigned $varName = $resultValue (Case 2 - Compound Assign)",
                );
              }
            } catch (e) {
              Logger.error("Assigning compound await result: $e");
            }
          } else {
            Logger.warn(
              "[_determineNextNodeAfterAwait] Resumption for compound assignment to complex LHS not fully implemented. Trying standard assign visit.",
            );
            // Tentative: Ré-exécuter l'assignation avec la valeur calculée (peut échouer)
            // Need to fake the RHS with the computed value somehow? This is hard.
            // For now, let it fail or proceed without assigning complex LHS.
          }
        }
        // Return the next node found earlier
        return nextNode;
      } else {
        // Other expression types within ExpressionStatement after await?
        Logger.warn(
          "[_determineNextNodeAfterAwait] Resumed from ExpressionStatement with unexpected inner expression: ${expression.runtimeType}. Finding next sequential node.",
        );
        return _findNextSequentialNode(visitor, awaitContextNode);
      }
    }
    // Case 3: Return statement with await in expression
    // Handles both direct await (return await f();) and nested await (return 'Value: ${await f()}';)
    else if (awaitContextNode is ReturnStatement) {
      final returnNode = awaitContextNode;

      if (awaitExpression != null && returnNode.expression == awaitExpression) {
        // Direct await: return await f();
        // The result is already in lastAwaitResult, just trigger a return with it
        if (Logger.isDebug) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Resuming ReturnStatement with direct await. Result: $futureResult",
          );
        }
        // The return statement will be re-executed with the resolved value
        // We need to mark the function as complete with this value
        state.lastAwaitResult = futureResult;
        // Return null to signal completion - the state machine will use lastAwaitResult
        return null;
      } else {
        // Nested await: return 'Value: ${await f()}';
        //
        // Hand the return back to the state machine rather than
        // re-evaluating its expression here — see the invocation branch above
        // for why the local re-evaluation ran every not-yet-resolved await
        // twice and answered 4 for `return (await next()) + (await next())`.
        //
        // Re-running the statement also puts the RIGHT party in charge of
        // completing the function. Completing here meant setting
        // `lastAwaitResult` and returning null, which bypasses the machine's
        // `ReturnException` handler and with it the jump into any enclosing
        // finally: `try { return "${await f()}"; } finally { ... }` never ran
        // its finally. `visitReturnStatement` throws for real on the pass where
        // nothing suspends, and that handler routes the return correctly.
        Logger.debug(
          "[_determineNextNodeAfterAwait] Resuming ReturnStatement with nested "
          "await; re-running the statement so the resolved sites replay.",
        );
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return returnNode;
      }
    }
    // Case 4: Function body expression (=> await f();)
    else if (awaitContextNode is ExpressionFunctionBody &&
        awaitExpression != null) {
    }
    // Case 5: Assignment (x = await f(); or x += await f();)
    else if (awaitContextNode is AssignmentExpression) {
      final assignmentNode = awaitContextNode;
      final resolvedRhs = state.lastAwaitResult; // The resolved Future value
      final operatorType = assignmentNode.operator.type;
      final lhs = assignmentNode.leftHandSide;
      // Use the correct environment (the loop environment if applicable)
      final currentEnv = currentExecutionEnvironment;

      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resuming AssignmentExpression (Operator: $operatorType). RHS resolved to: $resolvedRhs (${resolvedRhs?.runtimeType})",
        );
      }

      // Determine the next node BEFORE making the assignment (because _findNext may depend on the parent)
      AstNode? parentStatement = assignmentNode;
      while (parentStatement != null && parentStatement is! Statement) {
        parentStatement = parentStatement.parent;
      }
      final AstNode? nextNode = (parentStatement is Statement)
          ? _findNextSequentialNode(visitor, parentStatement)
          : null; // If we don't find the parent statement, we'll stop

      if (operatorType == TokenType.EQ) {
        if (lhs is SimpleIdentifier) {
          final varName = lhs.name;
          try {
            currentEnv.assign(varName, resolvedRhs);
            if (Logger.isDebug) {
              Logger.debug(
                " [_determineNextNodeAfterAwait] Assigned $varName = $resolvedRhs (Simple Assign)",
              );
            }
          } catch (e) {
            Logger.error("Assigning simple await result: $e");
          }
        } else {
          Logger.warn(
            "[_determineNextNodeAfterAwait] Resumption for simple assignment to complex LHS not fully implemented. Trying standard assign visit.",
          );

          final originalVisitorEnv = visitor.environment;
          try {
            visitor.environment = currentEnv;
            assignmentNode.accept(
              visitor,
            ); // Might re-trigger await if LHS is complex?
          } catch (e) {
            Logger.error("Re-visiting simple assignment failed: $e");
          } finally {
            visitor.environment = originalVisitorEnv;
          }
        }
      } else {
        final originalVisitorEnv = visitor.environment;
        Object? lhsValue;
        try {
          visitor.environment = currentEnv; // Use correct scope for LHS
          lhsValue = lhs.accept<Object?>(visitor);
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Re-evaluated LHS for compound assignment to: $lhsValue (${lhsValue?.runtimeType})",
            );
          }
        } catch (e, s) {
          Logger.error("Re-evaluating LHS for compound assign: $e\n$s");
          // Cannot proceed without LHS value
          if (!state.completer.isCompleted) state.completer.completeError(e, s);
          return null; // Stop
        } finally {
          visitor.environment = originalVisitorEnv;
        }

        // Calculate the result using computeCompoundValue
        Object? resultValue;
        try {
          // computeCompoundValue needs the visitor for potential extension methods
          resultValue = visitor.computeCompoundValue(
            lhsValue,
            resolvedRhs,
            operatorType,
          );
        } catch (e, s) {
          Logger.error("Computing compound value after await: $e\n$s");
          if (!state.completer.isCompleted) state.completer.completeError(e, s);
          return null; // Stop
        }

        // Assign the computed result back to the LHS target
        if (lhs is SimpleIdentifier) {
          final varName = lhs.name;
          try {
            currentEnv.assign(varName, resultValue);
            if (Logger.isDebug) {
              Logger.debug(
                " [_determineNextNodeAfterAwait] Assigned $varName = $resultValue (Compound Assign)",
              );
            }
          } catch (e) {
            Logger.error("Assigning compound await result: $e");
          }
        } else {
          Logger.warn(
            "[_determineNextNodeAfterAwait] Resumption for compound assignment to complex LHS not fully implemented. Trying standard assign visit.",
          );
          // Tentative: Ré-exécuter l'assignation avec la valeur calculée (peut échouer)
          // Need to fake the RHS with the computed value somehow? This is hard.
          // For now, let it fail or proceed without assigning complex LHS.
        }
      }

      // Return the next node determined earlier
      if (nextNode == null && parentStatement is! Statement) {
        Logger.warn(
          "[_determineNextNodeAfterAwait] Could not find parent statement or next node for AssignmentExpression after await. Stopping.",
        );
      }
      return nextNode;
    }
    // Case 6: If condition (if (await f()))
    else if (awaitContextNode is IfStatement && awaitExpression != null) {
      // ... (unchanged logic, but ensure it uses awaitContextNode) ...
    } else if (awaitContextNode is WhileStatement) {
      // The code below reads `lastAwaitResult` as the WHOLE condition,
      // which is right only when the condition IS the await. Anything more —
      // `(await a) + (await b) == 3`, `!await f()` — is re-entered so the
      // machine re-evaluates the condition with the resolved sites replaying.
      if (!_isTheAwait(awaitContextNode.condition)) {
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return awaitContextNode;
      }
      // The await was in the condition
      final conditionResult = state.lastAwaitResult;
      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resuming While condition with awaited result: $conditionResult",
        );
      }

      if (conditionResult is! bool) {
        final error = RuntimeD4rtException(
          "While condition (after await) must evaluate to a boolean, but got ${conditionResult?.runtimeType}.",
        );
        if (!state.completer.isCompleted) {
          state.completer.completeError(error);
        }
        return null;
      }

      if (conditionResult) {
        // Condition true -> Go to body
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] While condition TRUE. Next node is body: ${awaitContextNode.body.runtimeType}",
          );
        }
        if (awaitContextNode.body is Block) {
          return (awaitContextNode.body as Block).statements.firstOrNull;
        } else {
          return awaitContextNode.body;
        }
      } else {
        // Condition false -> Exit loop
        Logger.debug(
          " [_determineNextNodeAfterAwait] While condition FALSE. Finding node after loop.",
        );
        return _findNextSequentialNode(visitor, awaitContextNode);
      }
    } else if (awaitContextNode is DoStatement) {
      // The code below reads `lastAwaitResult` as the WHOLE condition,
      // which is right only when the condition IS the await. Anything more —
      // `(await a) + (await b) == 3`, `!await f()` — is re-entered so the
      // machine re-evaluates the condition with the resolved sites replaying.
      if (!_isTheAwait(awaitContextNode.condition)) {
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return awaitContextNode;
      }
      // The await was in the condition
      final conditionResult = state.lastAwaitResult;
      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resuming DoWhile condition with awaited result: $conditionResult",
        );
      }

      if (conditionResult is! bool) {
        final error = RuntimeD4rtException(
          "DoWhile condition (after await) must evaluate to a boolean, but got ${conditionResult?.runtimeType}.",
        );
        if (!state.completer.isCompleted) {
          state.completer.completeError(error);
        }
        return null;
      }

      if (conditionResult) {
        // Condition true: the next state is the beginning of the loop body
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] DoWhile condition TRUE. Next node is body: ${awaitContextNode.body.runtimeType}",
          );
        }
        if (awaitContextNode.body is Block) {
          return (awaitContextNode.body as Block).statements.firstOrNull;
        } else {
          return awaitContextNode.body;
        }
      } else {
        // Condition false: find the next instruction after the do-while
        Logger.debug(
          " [_determineNextNodeAfterAwait] DoWhile condition FALSE. Finding node after do-while.",
        );
        return _findNextSequentialNode(visitor, awaitContextNode);
      }
    } else if (awaitContextNode is IfStatement) {
      // The code below reads `lastAwaitResult` as the WHOLE condition,
      // which is right only when the condition IS the await. Anything more —
      // `(await a) + (await b) == 3`, `!await f()` — is re-entered so the
      // machine re-evaluates the condition with the resolved sites replaying.
      if (!_isTheAwait(awaitContextNode.expression)) {
        state.resumingStatementHasMoreAwaits = true;
        if (visitor.environment != currentExecutionEnvironment) {
          visitor.environment = currentExecutionEnvironment;
        }
        return awaitContextNode;
      }
      // The await was in the condition
      final ifNode = awaitContextNode;
      final conditionResult = state.lastAwaitResult;
      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resuming If condition with awaited result: $conditionResult",
        );
      }

      if (conditionResult is! bool) {
        final error = RuntimeD4rtException(
          "If condition (after await) must evaluate to a boolean, but got ${conditionResult?.runtimeType}.",
        );
        if (!state.completer.isCompleted) {
          state.completer.completeError(error);
        }
        return null; // Arrêter
      }

      if (conditionResult) {
        // Condition true: the next state is the 'then' branch
        if (Logger.isDebug) {
          Logger.debug(
            " [_determineNextNodeAfterAwait] If condition TRUE. Next node is thenBranch: ${ifNode.thenStatement.runtimeType}",
          );
        }
        if (ifNode.thenStatement is Block) {
          return (ifNode.thenStatement as Block).statements.firstOrNull;
        } else {
          return ifNode.thenStatement;
        }
      } else {
        // Condition false: check the 'else' branch
        if (ifNode.elseStatement != null) {
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] If condition FALSE. Next node is elseBranch: ${ifNode.elseStatement?.runtimeType}",
            );
          }
          if (ifNode.elseStatement is Block) {
            return (ifNode.elseStatement as Block).statements.firstOrNull;
          } else {
            return ifNode.elseStatement;
          }
        } else {
          // No 'else' branch, find the next instruction after the if
          Logger.debug(
            "[_determineNextNodeAfterAwait] If condition FALSE, no else branch. Finding node after IfStatement.",
          );
          return _findNextSequentialNode(visitor, ifNode);
        }
      }
    } else if (awaitContextNode is ForStatement &&
        (awaitContextNode.forLoopParts is ForPartsWithDeclarations ||
            awaitContextNode.forLoopParts is ForPartsWithExpression)) {
      final forNode = awaitContextNode;
      // The CONDITION suspended. Re-enter the loop as a
      // resumption (no updaters run) so the condition is evaluated again with
      // the resolved awaits replaying; it clears the replay cache once it
      // yields a bool.
      if (state.forConditionsSuspended.remove(forNode)) {
        state.resumedFromInitializer = true;
        state.resumingStatementHasMoreAwaits = true;
        return forNode;
      }
      // Use nodeThatCausedSuspension to find where the await occurred
      // AstNode? nodeThatContainedAwait = nodeThatCausedSuspension; // Can be AwaitExpression or ForStatement if await in condition/updater
      final awaitResult = state.lastAwaitResult;

      if (Logger.isDebug) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Resuming For loop. Suspension node: ${nodeThatCausedSuspension.runtimeType}, Context node: ${awaitContextNode.runtimeType}, Result: $awaitResult",
        );
      }

      // Check if we are resuming specifically from initializer suspension
      // We know we suspended during initialization if:
      // 1. The context node is the ForStatement itself.
      // 2. The loop environment exists (currentState.loopEnvironmentStack is not empty).
      // 3. The loop is marked as initialized (currentState.forLoopInitialized == true or stack indicates initialized)
      //    (because the SM marks it initialized *before* waiting on the init suspension).
      // 4. We haven't already processed the initializer resumption (currentState.resumedFromInitializer == false).
      bool isLoopInitialized = state.loopInitializedStack.isNotEmpty
          ? state.loopInitializedStack.last
          : state.forLoopInitialized;
      bool resumingFromInitializer =
          (awaitContextNode ==
              forNode) && // Suspended *while processing* the ForStatement node
          state.loopEnvironmentStack.isNotEmpty &&
          isLoopInitialized && // Was set before waiting
          !state.resumedFromInitializer; // Haven't resumed the init part yet

      if (resumingFromInitializer) {
        Logger.debug(
          " [_determineNextNodeAfterAwait] Detected resumption from For initializer. Assigning result and proceeding to condition.",
        );

        // Assign the result to the loop variable
        if (state.loopEnvironmentStack.isEmpty) {
          throw StateD4rtException(
            "Internal error: For loop environment stack empty after initializer await resumption.",
          );
        }
        final parts = forNode.forLoopParts;
        if (parts is ForPartsWithDeclarations) {
          // Assumes a single variable declaration.
          if (parts.variables.variables.length == 1) {
            final loopVarName = parts.variables.variables.first.name.lexeme;
            // Assign the actual result now. The var was defined as null previously by visitVariableDeclarationList.
            state.loopEnvironmentStack.last.assign(loopVarName, awaitResult);
            if (Logger.isDebug) {
              Logger.debug(
                " [_determineNextNodeAfterAwait] Assigned awaited result $awaitResult to for loop variable '$loopVarName' in env ${currentExecutionEnvironment.hashCode}.",
              );
            }
          } else {
            // Genuinely unsupported, and stated exactly. The awaited
            // initializer suspended the declaration list partway, so the
            // variables after it were never initialized; resuming them is not
            // implemented. Pinned by
            // `tom_d4rt/test/sce223_announced_gaps_test.dart`.
            throw UnimplementedD4rtException(
              "An 'await' in the initializer of a 'for' loop that declares more "
              "than one variable is not supported (for example "
              "`for (var i = await f(), j = 0; ...)`). Declare the awaited "
              "variable before the loop.",
            );
          }
        } else if (parts is ForPartsWithExpression) {
          // If init is an expression like `i = await f()`, AssignmentExpression should handle it.
          // If init is just `await f()`, the result is discarded, just proceed.
          Logger.debug(
            "[_determineNextNodeAfterAwait] Resumed from ForPartsWithExpression initializer (await result ignored or handled by AssignmentExpression).",
          );
        }

        // Mark that we have now processed the initializer resumption
        state.resumedFromInitializer = true;

        // Next state is the ForStatement itself to evaluate the condition
        return forNode;
      } else {
        // Resumption wasn't from initializer, try condition/updater/body logic
        AstNode? nodeThatContainedAwait =
            nodeThatCausedSuspension; // Where did the await physically occur?
        bool inCondition = false;
        bool inUpdater = false;
        final parts = forNode.forLoopParts;

        // Try detecting condition await more reliably
        if ((parts is ForPartsWithDeclarations &&
                parts.condition == nodeThatContainedAwait) ||
            (parts is ForPartsWithExpression &&
                parts.condition == nodeThatContainedAwait)) {
          inCondition = true;
        }
        // Try detecting updater await more reliably
        else if ((parts is ForPartsWithDeclarations) ||
            (parts is ForPartsWithExpression)) {
          final NodeList<Expression> currentUpdaters =
              (parts is ForPartsWithDeclarations)
              ? parts.updaters
              : (parts as ForPartsWithExpression).updaters;
          AstNode? current = nodeThatContainedAwait;
          while (current != null &&
              !(current.parent is NodeList<Expression> &&
                  (current.parent as NodeList<Expression>) ==
                      currentUpdaters)) {
            current = current.parent;
          }
          if (current != null) {
            // Found the await expression within the updaters list
            inUpdater = true;
          }
        }

        if (inCondition) {
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Resumed from For condition. Result: $awaitResult",
            );
          }
          if (awaitResult is! bool) {
            final error = RuntimeD4rtException(
              "For loop condition (after await) must be a boolean, but got ${awaitResult?.runtimeType}",
            );
            if (!state.completer.isCompleted) {
              state.completer.completeError(error);
            }
            return null; // Arrêter
          }
          if (awaitResult) {
            // Condition true -> Go to body
            Logger.debug(
              " [_determineNextNodeAfterAwait] For condition TRUE. Next node is body.",
            );
            if (forNode.body is Block) {
              return (forNode.body as Block).statements.firstOrNull;
            } else {
              return forNode.body;
            }
          } else {
            // Condition false -> Exit loop
            Logger.debug(
              " [_determineNextNodeAfterAwait] For condition FALSE. Finding node after loop.",
            );
            state.forLoopInitialized = false; // Clean up state
            state.forLoopEnvironment = null;
            if (state.loopEnvironmentStack.isNotEmpty) {
              state.loopEnvironmentStack.removeLast();
            }
            if (state.loopNodeStack.isNotEmpty) {
              state.loopNodeStack.removeLast();
            }
            return _findNextSequentialNode(visitor, forNode);
          }
        } else if (inUpdater) {
          Logger.debug(
            "[_determineNextNodeAfterAwait] Resumed from For updater. Proceeding to condition check.",
          );
          // After updater, always go back to ForStatement for condition check
          return forNode;
        } else {
          // If not initializer, condition, or updater, assume it was in the body.
          if (Logger.isDebug) {
            Logger.debug(
              "[_determineNextNodeAfterAwait] Assuming await was in For loop body. Finding next node after suspension point: ${nodeThatCausedSuspension.runtimeType}. Visitor env: ${visitor.environment.hashCode}",
            );
          }
          // Reset the initializer flag just in case
          state.resumedFromInitializer = false;
          // Find the node *after* the statement that contained the await
          AstNode? parentStatement = nodeThatCausedSuspension;
          // Climb up until we find the Statement that is a direct child of the loop's body Block,
          // or the body itself if it's not a Block.
          while (parentStatement != null &&
              parentStatement.parent !=
                  forNode
                      .body && // Stop if parent is the body itself (non-block)
              !(parentStatement.parent is Block &&
                  parentStatement.parent ==
                      forNode.body)) // Stop if parent is the body block
          {
            parentStatement = parentStatement.parent;
          }

          if (parentStatement != null && parentStatement is Statement) {
            // Found the statement within the body that contained the await
            AstNode? nextInBody = _findNextSequentialNode(
              visitor,
              parentStatement,
            );
            if (Logger.isDebug) {
              Logger.debug(
                " [_determineNextNodeAfterAwait] Found parent statement in body: ${parentStatement.runtimeType}. Next sequential node is: ${nextInBody?.runtimeType}",
              );
            }
            // If _findNextSequentialNode returns the ForStatement, it means we finished the body
            return nextInBody;
          } else {
            // Could not find the statement in the body, maybe await was the body itself?
            if (forNode.body == nodeThatCausedSuspension) {
              Logger.debug(
                "[_determineNextNodeAfterAwait] Await was the single statement body of the For loop.",
              );
              // After single statement body, go back to ForStatement for updater/condition
              return forNode;
            } else {
              // Fallback / Error case
              Logger.warn(
                "[_determineNextNodeAfterAwait] Could not determine sequence after await in For loop body. Context: ${awaitContextNode.runtimeType}, Suspension: ${nodeThatCausedSuspension.runtimeType}. Stopping.",
              );
              state.forLoopInitialized = false;
              state.forLoopEnvironment = null;
              if (state.loopEnvironmentStack.isNotEmpty) {
                state.loopEnvironmentStack.removeLast();
              }
              if (state.loopNodeStack.isNotEmpty) {
                state.loopNodeStack.removeLast();
              }
              return null;
            }
          }
        }
      }
    }

    // Handle await for loops specifically
    if (awaitContextNode is ForStatement &&
        awaitContextNode.awaitKeyword != null) {
      Logger.debug(
        "[_determineNextNodeAfterAwait] Handling await for loop suspension.",
      );

      // Every await-for suspension — the stream expression, and each
      // `moveNext()` — resumes at the ForStatement itself, which decides what
      // to do from `awaitingStreamMoveNext` and `lastAwaitResult`. It used to
      // advance an index here, which only made sense while the loop was
      // walking a pre-read list.
      return awaitContextNode;
    }

    // An `await` ANYWHERE inside an expression-bodied async function.
    //
    // `=> "x${await a()}y"` returned 2 rather than "x2y"; `=> (await a()) + 10`
    // returned 2 rather than 12; and `=> [await a(), 9]` put the interpreter's
    // own `AsyncSuspensionRequest` into the list. All three are the same
    // failure: no case above recognises the context, the tail returned null,
    // the machine stopped, and the function completed with `lastAwaitResult` —
    // the awaited value standing in for the whole expression.
    //
    // A BLOCK body never had this, which is what made it look like a string
    // problem: `return "x${await a()}y";` is a ReturnStatement, which the
    // machine re-runs with per-site replay. An expression body has no
    // statement, so nothing re-ran.
    //
    // The same repair applies to the only other unit the machine
    // executes: hand the body expression back and let it be evaluated again.
    // Await sites already resolved replay from `resolvedAwaitResults`, the
    // first one not yet reached suspends for real, and the pass where nothing
    // suspends produces the value. `resumingStatementHasMoreAwaits` keeps that
    // cache alive across the re-run — without it the machine clears the map
    // immediately below and every replay would suspend again instead.
    //
    // This also covers `=> await a()`. Arriving at the `return null` below
    // would be right by accident (the machine stops and the awaited value IS
    // the whole expression); it takes the same route as every other shape
    // and gets there on purpose.
    final enclosingExpressionBody = _enclosingExpressionFunctionBody(
      awaitExpression ?? nodeThatCausedSuspension,
    );
    if (enclosingExpressionBody != null) {
      Logger.debug(
        "[_determineNextNodeAfterAwait] Await inside an expression body; "
        "re-running the body expression so the resolved sites replay.",
      );
      state.resumingStatementHasMoreAwaits = true;
      if (visitor.environment != currentExecutionEnvironment) {
        visitor.environment = currentExecutionEnvironment;
      }
      return enclosingExpressionBody.expression;
    }

    Logger.warn(
      "_determineNextNodeAfterAwait - Unhandled await context: ${awaitContextNode.runtimeType} (suspension from: ${nodeThatCausedSuspension.runtimeType}). Stopping state machine.",
    );
    return null; // Default stop state machine
  }

  /// The next enclosing `try` with a non-empty `finally` that [from] is
  /// unwinding out of, or null when the function boundary is reached first.
  ///
  /// Used while an abrupt completion is pending, to find the finally
  /// blocks that still have to run. Two things it deliberately does NOT match:
  ///
  ///   * a try whose FINALLY (rather than body or catch) contains [from] — that
  ///     finally is the one already running, and re-entering it would loop;
  ///   * a try whose finally block is empty — there is nothing to run, so the
  ///     walk continues past it rather than scheduling a no-op.
  static TryStatement? _nextEnclosingFinallyTry(AstNode from) {
    AstNode? child = from;
    for (
      AstNode? current = from.parent;
      current != null;
      child = current, current = current.parent
    ) {
      if (current is FunctionBody) return null;
      if (current is! TryStatement) continue;
      final finallyBlock = current.finallyBlock;
      if (finallyBlock == null || finallyBlock.statements.isEmpty) continue;
      // Reached from the finally itself: already running, do not re-enter.
      if (identical(child, finallyBlock)) continue;
      return current;
    }
    return null;
  }

  /// The [ExpressionFunctionBody] that [node] sits inside, or null.
  ///
  /// Stops at the FIRST function body reached, so an await in a nested block
  /// body does not find an outer `=>` body and re-run the wrong unit. A block
  /// body answers null on purpose: its statements are already the machine's
  /// unit of re-execution.
  static ExpressionFunctionBody? _enclosingExpressionFunctionBody(
    AstNode node,
  ) {
    for (AstNode? current = node; current != null; current = current.parent) {
      if (current is ExpressionFunctionBody) return current;
      if (current is FunctionBody) return null;
    }
    return null;
  }

  /// Give the `await for` [forNode] its environment and its place on the loop
  /// stack, before its first element arrives.
  ///
  /// The loop goes on `loopNodeStack` here, on the path every resumption
  /// takes, so `break` and `continue` in the body find their loop rather than
  /// failing with "outside of a loop". Both loop-variable forms get an
  /// environment: a declared variable lives in it, and an existing one is
  /// assigned through it to the scope that owns it.
  ///
  /// Called once on entry rather than once the stream had been read,
  /// because there is no longer a moment when the whole stream is in hand —
  /// and `break` must work from the first element, which arrives after this.
  static void _beginAwaitForIteration(
    AsyncExecutionState state,
    ForStatement forNode,
  ) {
    // The scope at the loop's position.
    final loopEnvironment = Environment(enclosing: _scopeFor(state, forNode));
    final parts = forNode.forLoopParts;
    if (parts is ForEachPartsWithDeclaration) {
      loopEnvironment.define(parts.loopVariable.name.lexeme, null);
    }
    state.loopEnvironmentStack.add(loopEnvironment);
    state.loopNodeStack.add(forNode);
  }

  // Implementation of the logic to find the next sequential node
  static AstNode? _findNextSequentialNode(
    InterpreterVisitor visitor,
    AstNode currentNode,
  ) {
    AstNode? parent = currentNode.parent;
    AsyncExecutionState? state =
        visitor.currentAsyncState; // Can be null if not async

    if (Logger.isDebug) {
      Logger.debug(
        "[_findNextSequentialNode] Finding next node after: ${currentNode.runtimeType} (parent: ${parent?.runtimeType})",
      );
    }

    // Handle the end of an instruction in a block
    if (currentNode is Statement && parent is Block) {
      final block = parent;
      final index = block.statements.indexOf(currentNode);
      bool isLastStatement =
          (index != -1 && index == block.statements.length - 1);

      if (!isLastStatement && index != -1) {
        // Simple case: next instruction in the same block
        if (Logger.isDebug) {
          Logger.debug(
            " [_findNextSequentialNode] Next sequential node in block: ${block.statements[index + 1].runtimeType}",
          );
        }
        return block.statements[index + 1];
      } else if (isLastStatement) {
        // It was the last instruction in the block. What next?
        Logger.debug(" [_findNextSequentialNode] Reached end of a Block.");

        AstNode? blockParent = block.parent;

        // Case 1: End of a Try block
        if (blockParent is TryStatement && blockParent.body == block) {
          Logger.debug("[_findNextSequentialNode] End of Try block.");
          // Are there any catch clauses?
          if (blockParent.catchClauses.isNotEmpty) {
            // If there are catch clauses, normal execution skips them.
            // They are only reached by an exception handled by _handleAsyncError.
            // So, after the try, we look for the finally or the next code.
            Logger.debug(
              " [_findNextSequentialNode] Try block finished normally, skipping catches.",
            );
          }
          // Check if there is a finally block
          if (blockParent.finallyBlock != null) {
            Logger.debug(
              " [_findNextSequentialNode] Found finally block after Try. Jumping to finally.",
            );
            // The next node is the beginning of the finally block
            final firstFinallyStmt =
                blockParent.finallyBlock!.statements.firstOrNull;
            if (firstFinallyStmt != null) {
              return firstFinallyStmt;
            } else {
              // Finally block is empty, find what follows the TryStatement
              Logger.debug(
                "[_findNextSequentialNode] Finally block is empty. Finding node after TryStatement.",
              );
              if (state != null) {
                state.activeTryStatement = null; // End of try handling
              }
              return _findNextSequentialNode(visitor, blockParent);
            }
          } else {
            // No catch (normally skipped) and no finally, skip after the TryStatement
            Logger.debug(
              " [_findNextSequentialNode] No finally block after Try. Finding node after TryStatement.",
            );
            if (state != null) {
              state.activeTryStatement = null; // End of try handling
            }
            return _findNextSequentialNode(visitor, blockParent);
          }
        }
        // Case 2: End of a Catch block
        else if (blockParent is CatchClause) {
          Logger.debug("[_findNextSequentialNode] End of Catch block.");
          TryStatement? tryStatement = _findEnclosingTryStatement(blockParent);
          // After a catch, we must ALWAYS execute the finally if it exists
          if (tryStatement != null && tryStatement.finallyBlock != null) {
            Logger.debug(
              " [_findNextSequentialNode] Found finally block after Catch. Jumping to finally.",
            );
            // The next node is the beginning of the finally block
            final firstFinallyStmt =
                tryStatement.finallyBlock!.statements.firstOrNull;
            if (firstFinallyStmt != null) {
              return firstFinallyStmt;
            } else {
              // Finally block is empty, find what follows the TryStatement
              Logger.debug(
                "[_findNextSequentialNode] Finally block is empty (after catch). Finding node after TryStatement.",
              );
              if (state != null) {
                state.activeTryStatement = null; // End of try handling
              }
              return _findNextSequentialNode(visitor, tryStatement);
            }
          } else {
            // No finally, skip after the TryStatement
            Logger.debug(
              " [_findNextSequentialNode] No finally block after Catch. Finding node after TryStatement.",
            );
            if (state != null) {
              state.activeTryStatement = null; // End of try handling
            }
            return _findNextSequentialNode(
              visitor,
              tryStatement ?? blockParent,
            ); // Go back to the Try or Catch
          }
        }
        // Case 3: End of a Finally block
        else if (blockParent is TryStatement &&
            blockParent.finallyBlock == block) {
          Logger.debug("[_findNextSequentialNode] End of Finally block.");
          // After a finally, we look for the next node after the TryStatement
          if (state != null) {
            state.activeTryStatement = null; // End of try handling
            // Release an error that was only passing through this finally
            // block. The main loop re-raises it before executing the node
            // returned below.
            if (state.errorAfterFinallyTry == blockParent) {
              state.resumeErrorAfterFinally = true;
            }

            // A RETURN was deferred into this finally. The function is
            // unwinding, so what follows the try must NOT run — only the
            // finally blocks still between here and the function boundary.
            //
            // This line used to fall straight through to the node after the
            // try, which lost the return entirely:
            //
            //   try { return 'r'; } finally { l.add(1); } return 'end';
            //
            // answered 'end'. It looked like it worked whenever the try was the
            // LAST thing in the function — there was no next node, the machine
            // stopped, and the exit at the bottom of the loop completed with
            // the stored value. That is why the shape in the todo that opened
            // this ("`return` already has this mechanism") reads as working.
            // With anything after the try it did not, and an intervening
            // statement ran too: the nested case answered 'end:A,MID,B' where
            // Dart, and this interpreter's own synchronous visitor, answer 'x'.
            if (state.returnAfterFinally != null) {
              final nextFinally = _nextEnclosingFinallyTry(blockParent);
              if (nextFinally != null) {
                Logger.debug(
                  "[_findNextSequentialNode] Return pending; running the next "
                  "enclosing finally before completing.",
                );
                state.activeTryStatement = nextFinally;
                return nextFinally.finallyBlock!.statements.first;
              }
              Logger.debug(
                "[_findNextSequentialNode] Return pending and no finally left; "
                "stopping so the loop completes with the stored value.",
              );
              return null;
            }

            // A break / continue was deferred into this finally.
            if (state.pendingJump != null) {
              return _completeOrContinueJump(visitor, state, blockParent);
            }
          }
          return _findNextSequentialNode(visitor, blockParent);
        }
        // Case 4: End of a loop block (While, DoWhile, For, ForIn)
        else if (blockParent is WhileStatement && blockParent.body == block) {
          Logger.debug(
            "[_findNextSequentialNode] End of While body Block. Returning WhileStatement node.",
          );
          return blockParent; // Go back to the WhileStatement to re-evaluate the condition
        } else if (blockParent is DoStatement && blockParent.body == block) {
          Logger.debug(
            "[_findNextSequentialNode] End of DoWhile body Block. Returning DoStatement node.",
          );
          return blockParent; // Go back to the DoStatement to re-evaluate the condition
        } else if (blockParent is ForStatement && blockParent.body == block) {
          // Applies to both standard For and For-In
          Logger.debug(
            "[_findNextSequentialNode] End of For/For-In body Block. Returning ForStatement node.",
          );
          return blockParent; // Go back to the ForStatement to evaluate the next iteration/condition
        }
        // Case 5: End of an If/Else block
        else if (blockParent is IfStatement) {
          // Whether it's the end of the 'then' or the 'else', we look after the entire IfStatement
          Logger.debug(
            "[_findNextSequentialNode] End of If/Else Block. Finding node after IfStatement.",
          );
          return _findNextSequentialNode(visitor, blockParent);
        }
        // Generic case: end of an unhandled block
        else {
          if (Logger.isDebug) {
            Logger.debug(
              "[_findNextSequentialNode] End of generic Block (parent: ${blockParent?.runtimeType}). Finding node after parent Block.",
            );
          }
          // Go back to the parent of the block to find the next node
          return _findNextSequentialNode(visitor, block);
        }
      }
      // If index == -1 (should not happen unless internal error), go back
      else {
        Logger.warn(
          "[_findNextSequentialNode] Statement not found in parent block? Finding node after parent block.",
        );
        return _findNextSequentialNode(visitor, parent);
      }
    }

    AstNode? currentSearchNode = currentNode;
    while (currentSearchNode != null) {
      parent = currentSearchNode.parent;

      // Handle the end of the body (single statement) of a While loop
      if (currentSearchNode is Statement &&
          parent is WhileStatement &&
          parent.body == currentSearchNode) {
        Logger.debug(
          " [_findNextSequentialNode] End of While body (single statement). Returning WhileStatement node.",
        );
        return parent;
      }

      // Handle the end of the body (single statement) of a DoWhile loop
      if (currentSearchNode is Statement &&
          parent is DoStatement &&
          parent.body == currentSearchNode) {
        Logger.debug(
          " [_findNextSequentialNode] End of DoWhile body (single statement). Returning DoStatement node.",
        );
        return parent;
      }

      // Handle the end of the body (single statement) of a standard For loop or For-In loop
      if (currentSearchNode is Statement &&
          parent is ForStatement &&
          parent.body == currentSearchNode) {
        Logger.debug(
          " [_findNextSequentialNode] End of standard For/For-In body (single statement). Returning ForStatement node.",
        );
        return parent;
      }

      // Handle the end of the 'then' branch (single statement) of an IfStatement
      if (currentSearchNode is Statement &&
          parent is IfStatement &&
          parent.thenStatement == currentSearchNode) {
        // Whether or not there is an `else`, what follows a taken `then`
        // is the node after the whole IfStatement — the same answer the `else`
        // case below has always given.
        //
        // It does not return null when an `else` is present: the else is the
        // branch NOT taken, and control resumes after the if. Returning null
        // would stop the state machine, so the function would complete with the
        // last value it had evaluated:
        //
        //   var x = 0; var c = true;
        //   if (c) x = 1; else x = 2;
        //   return x + 10;                  // answered 1, not 11
        //
        // Braced branches are not affected, because a `{ … }` then-branch ends
        // at the block-end case above instead. In a loop body a null here would
        // be worse than a wrong value — the loop would never advance and the
        // function would answer null.
        Logger.debug(
          "[_findNextSequentialNode] End of If 'then' (single statement). "
          "Finding node after IfStatement.",
        );
        return _findNextSequentialNode(visitor, parent);
      }

      // Handle the end of the 'else' branch (single statement) of an IfStatement
      if (currentSearchNode is Statement &&
          parent is IfStatement &&
          parent.elseStatement == currentSearchNode) {
        // After the 'else', we always look for the node AFTER the entire IfStatement.
        Logger.debug(
          " [_findNextSequentialNode] End of If 'else' (single statement). Finding node after IfStatement.",
        );
        return _findNextSequentialNode(visitor, parent);
      }

      // If we didn't find a specific control structure parent,
      // check if the parent is a statement that can be sequenced.

      if (parent is Block) {
        // The statement reached by climbing sits in this Block, so the block
        // logic at the top applies to IT: the next statement in the block, or
        // the block's own end. Recursing with the Block instead skipped the
        // rest of the block — `label: for (...)` is the
        // first shape that climbs to a Block from a statement nested in
        // another statement.
        Logger.debug(
          " [_findNextSequentialNode] Ascending into a Block. Re-evaluating block logic for the statement in it.",
        );
        return _findNextSequentialNode(
          visitor,
          currentSearchNode is Statement ? currentSearchNode : parent,
        );
      } else if (parent is Statement) {
        // If the parent is another statement, continue ascending
        // to find the enclosing block or function.
        if (Logger.isDebug) {
          Logger.debug(
            " [_findNextSequentialNode] Ascending from Statement (${currentSearchNode.runtimeType}) to parent (${parent.runtimeType}).",
          );
        }
        currentSearchNode = parent;
      } else if (parent is FunctionBody || parent is CompilationUnit) {
        // Reached the limit of the function or file
        Logger.debug(
          " [_findNextSequentialNode] Reached FunctionBody or CompilationUnit. Returning null.",
        );
        return null;
      } else if (parent == null) {
        // Reached the root of the AST
        Logger.debug(
          " [_findNextSequentialNode] Reached top level (null parent). Returning null.",
        );
        return null;
      } else {
        // Unhandled parent (Expression, etc.) - continue ascending
        if (Logger.isDebug) {
          Logger.debug(
            " [_findNextSequentialNode] Ascending from non-statement parent (${parent.runtimeType}).",
          );
        }
        currentSearchNode = parent;
      }
    }

    Logger.debug(
      "[_findNextSequentialNode] Could not determine next sequential node (fell through). Returning null.",
    );
    return null; // Fallback
  }

  // Replace the old placeholder _startAsyncStateMachine
  /// Runs this function's body, its parameters already bound
  /// into [environment] (an extension method's), as the async function or
  /// sync* / async* generator it is; [notSuspending] for a plain function,
  /// which the caller runs itself. An extension method ran an async body
  /// synchronously: the first `await` handed back a suspension nothing
  /// resumed, so nothing after it ran (Slang's `loadLocale` never stored the
  /// translations it loaded).
  Object? runAsBoundBody(InterpreterVisitor visitor, Environment environment) {
    if (isAsyncGenerator) {
      return _createAsyncGeneratorStream(visitor, environment, false);
    }
    if (isGenerator) {
      return _createSyncGeneratorIterable(visitor, environment, false);
    }
    if (!isAsync) return notSuspending;
    final completer = Completer<Object?>();
    final body = _body;
    final AstNode? first = switch (body) {
      BlockFunctionBody() => body.block.statements.firstOrNull,
      ExpressionFunctionBody() => body.expression,
      _ => null,
    };
    if (first == null) {
      completer.complete(null);
      return completer.future;
    }
    final previousAsyncState = visitor.currentAsyncState;
    final state = AsyncExecutionState(
      environment: environment,
      completer: completer,
      nextStateIdentifier: first,
      function: this,
    );
    visitor.currentAsyncState = state;
    try {
      _startAsyncStateMachine(visitor, state);
    } finally {
      visitor.currentAsyncState = previousAsyncState;
    }
    return completer.future;
  }

  /// What [runAsBoundBody] answers for a function that is neither async nor
  /// a generator.
  static const Object notSuspending = Object();

  void _startAsyncStateMachine(
    InterpreterVisitor visitor,
    AsyncExecutionState initialState,
  ) {
    if (Logger.isDebug) {
      Logger.debug(
        "[_startAsyncStateMachine] Scheduling state machine run for initial state: ${initialState.nextStateIdentifier?.runtimeType}",
      );
    }
    _scheduleStateMachineRun(visitor, initialState);
  }

  @override
  String toString() => '<fn ${_name ?? '<anonymous>'}>';

  // Helper to recursively search for invocations with await in arguments
  static AstNode? _findInvocationWithAwaitInArguments(AstNode node) {
    // Check if this node is an invocation with await in arguments
    if (node is MethodInvocation ||
        node is FunctionExpressionInvocation ||
        node is InstanceCreationExpression) {
      if (_hasAwaitInArguments(node)) {
        return node;
      }
    }

    // Recursively search in child nodes
    for (final child in node.childEntities) {
      if (child is AstNode) {
        final found = _findInvocationWithAwaitInArguments(child);
        if (found != null) {
          return found;
        }
      }
    }

    return null;
  }

  // Helper to check if an invocation has await in its arguments
  static bool _hasAwaitInArguments(AstNode invocation) {
    ArgumentList? argumentList;

    if (invocation is MethodInvocation) {
      argumentList = invocation.argumentList;
    } else if (invocation is FunctionExpressionInvocation) {
      argumentList = invocation.argumentList;
    } else if (invocation is InstanceCreationExpression) {
      argumentList = invocation.argumentList;
    }

    if (argumentList == null) return false;

    // Check each argument for await expressions
    for (final arg in argumentList.arguments) {
      if (_containsAwait(arg)) {
        return true;
      }
    }

    return false;
  }

  // Helper to recursively check if a node contains await
  static bool _containsAwait(AstNode node) {
    if (node is AwaitExpression) {
      return true;
    }

    // Recursively check child nodes
    for (final child in node.childEntities) {
      if (child is AstNode && _containsAwait(child)) {
        return true;
      }
    }

    return false;
  }

  // Helper to evaluate arguments for constructor/super/this invocations
  (List<Object?>, Map<String, Object?>) _evaluateArgumentsForInvocation(
    InterpreterVisitor visitor,
    ArgumentList argumentList,
    String invocationType, // e.g., "super()", "this()"
  ) {
    final List<Object?> positionalArgs = [];
    final Map<String, Object?> namedArgs = {};

    // Dart 3 permits named arguments anywhere in the argument list, so we no
    // longer enforce a "named must come last" ordering for $invocationType.
    for (final arg in argumentList.arguments) {
      // A named argument is unwrapped here rather than dispatched: dispatching
      // it and *then* re-reading `arg.expression` below would evaluate the
      // argument twice, running its side effects twice.
      if (arg is NamedArgument) {
        final name = arg.name.lexeme;
        final value = arg.argumentExpression.accept<Object?>(
          visitor,
        ); // Evaluate the expression part
        if (Logger.isDebug) {
          Logger.debug(
            " [_evalArgs] Evaluated NAMED arg expression '$name' = $value (${value?.runtimeType})",
          );
        }
        if (value is AsyncSuspensionRequest) {
          // Not a gap — a constructor cannot be async, so Dart
          // rejects an `await` in a `super(...)` / `this(...)` initializer.
          // Only an invalid program reaches this.
          throw RuntimeD4rtException(
            "'await' cannot appear in the arguments of a $invocationType "
            "constructor initializer: a constructor cannot be async.",
          );
        }
        if (namedArgs.containsKey(name)) {
          throw RuntimeD4rtException(
            "Named argument '$name' provided multiple times to $invocationType.",
          );
        }
        namedArgs[name] = value;
      } else {
        final argValue = arg.accept<Object?>(visitor);
        if (argValue is AsyncSuspensionRequest) {
          // Not a gap — a constructor cannot be async, so Dart
          // rejects an `await` in a `super(...)` / `this(...)` initializer.
          // Only an invalid program reaches this.
          throw RuntimeD4rtException(
            "'await' cannot appear in the arguments of a $invocationType "
            "constructor initializer: a constructor cannot be async.",
          );
        }
        positionalArgs.add(argValue);
        if (Logger.isDebug) {
          Logger.debug(
            " [_evalArgs] Evaluated POSITIONAL arg = $argValue (${argValue?.runtimeType})",
          );
        }
      }
    }
    return (positionalArgs, namedArgs);
  }

  // Create a Stream for async* generator functions using real async state machine
  Stream<Object?> _createAsyncGeneratorStream(
    InterpreterVisitor visitor,
    Environment executionEnvironment,
    bool redirected,
  ) {
    late StreamController<Object?> controller;
    // The body's link to what its listener asks for.
    final gate = AsyncGeneratorGate();

    controller = StreamController<Object?>(
      onResume: gate.resume,
      onCancel: gate.cancel,
      onListen: () async {
        try {
          final previousVisitorEnv = visitor.environment;
          final previousCurrentFunction = visitor.currentFunction;
          final previousAsyncState = visitor.currentAsyncState;

          try {
            visitor.environment = executionEnvironment;
            visitor.currentFunction = this;

            if (isAbstract) {
              controller.addError(
                RuntimeD4rtException(
                  "Cannot call abstract method '${_name ?? '<abstract>'}'.",
                ),
              );
              return;
            }

            final bodyToExecute = _body;
            if (!redirected && bodyToExecute is BlockFunctionBody) {
              // Use the real async state machine for generators
              await _runAsyncGenerator(
                visitor,
                bodyToExecute,
                controller,
                executionEnvironment,
                gate,
              );
            } else if (bodyToExecute is ExpressionFunctionBody) {
              final result = bodyToExecute.expression.accept<Object?>(visitor);
              if (result is YieldValue) {
                if (result.isYieldStar) {
                  await _handleYieldStar(result.value, controller);
                } else {
                  controller.add(result.value);
                }
              }
            }
          } on ReturnException catch (_) {
            // Generator completed with return
          } finally {
            visitor.environment = previousVisitorEnv;
            visitor.currentFunction = previousCurrentFunction;
            visitor.currentAsyncState = previousAsyncState;
          }
        } catch (e, stackTrace) {
          // A cancelled generator ends quietly — its listener is gone.
          if (e is! GeneratorCancelledSignal) {
            controller.addError(e, stackTrace);
          }
        } finally {
          gate.finished();
          if (!controller.isClosed) controller.close();
        }
      },
    );

    return controller.stream;
  }

  // Run async* generator using the real async state machine
  Future<void> _runAsyncGenerator(
    InterpreterVisitor visitor,
    BlockFunctionBody body,
    StreamController<Object?> controller,
    Environment executionEnvironment,
    AsyncGeneratorGate gate,
  ) async {
    final completer = Completer<Object?>();

    // Determine the first state (AST node)
    AstNode? initialStateIdentifier = body.block.statements.firstOrNull;

    // Create the async state with generator support
    final asyncState = AsyncExecutionState(
      environment: executionEnvironment,
      completer: completer,
      nextStateIdentifier: initialStateIdentifier,
      function: this,
      generatorStreamController: controller, // Enable generator mode
      generatorGate: gate,
    );

    // Set the async state in visitor
    final previousAsyncState = visitor.currentAsyncState;
    visitor.currentAsyncState = asyncState;

    try {
      // Schedule the real state machine to run
      _scheduleStateMachineRun(visitor, asyncState);

      // Wait for the generator to complete
      await completer.future;
    } finally {
      visitor.currentAsyncState = previousAsyncState;
    }
  }

  // Create an Iterable for sync* generator functions
  Iterable<Object?> _createSyncGeneratorIterable(
    InterpreterVisitor visitor,
    Environment executionEnvironment,
    bool redirected,
  ) {
    return _SyncGeneratorIterable(
      this,
      visitor,
      executionEnvironment,
      redirected,
    );
  }

  // Handle yield* expressions
  Future<void> _handleYieldStar(
    Object? value,
    StreamController<Object?> controller,
  ) async {
    if (value is Stream) {
      await for (final item in value) {
        controller.add(item);
      }
    } else if (value is Iterable) {
      for (final item in value) {
        controller.add(item);
      }
    } else {
      throw RuntimeD4rtException(
        "yield* expression must be a Stream or Iterable, got ${value.runtimeType}",
      );
    }
  }
}

/// Exception used to pause sync* generator execution at a yield point
class SyncGeneratorYieldSuspension implements Exception {
  final Object? value;
  final bool isYieldStar;
  SyncGeneratorYieldSuspension(this.value, {this.isYieldStar = false});
}

// Iterable implementation for sync* generators
class _SyncGeneratorIterable extends Iterable<Object?> {
  final InterpretedFunction function;
  final InterpreterVisitor visitor;
  final Environment executionEnvironment;
  final bool redirected;

  _SyncGeneratorIterable(
    this.function,
    this.visitor,
    this.executionEnvironment,
    this.redirected,
  );

  @override
  Iterator<Object?> get iterator => _LazySyncGeneratorIterator(
    function,
    visitor,
    executionEnvironment,
    redirected,
  );
}

// Lazy iterator implementation for sync* generators
// Uses Dart's native sync* to produce values lazily
// This works by setting isLazySyncGeneratorContext which causes yield to throw
// SyncGeneratorYieldSuspension, which we catch and convert to a native yield.
class _LazySyncGeneratorIterator implements Iterator<Object?> {
  final InterpretedFunction function;
  final InterpreterVisitor visitor;
  final Environment executionEnvironment;
  final bool redirected;

  Iterator<Object?>? _nativeIterator;
  Object? _current;

  _LazySyncGeneratorIterator(
    this.function,
    this.visitor,
    this.executionEnvironment,
    this.redirected,
  );

  @override
  Object? get current => _current;

  @override
  bool moveNext() {
    _nativeIterator ??= _createLazyGenerator().iterator;
    if (_nativeIterator!.moveNext()) {
      _current = _nativeIterator!.current;
      return true;
    }
    return false;
  }

  /// Creates a lazy generator using Dart's native sync*
  /// This approach runs the generator body, catching SyncGeneratorYieldSuspension
  /// to produce values lazily. The suspension mechanism allows infinite generators
  /// to work with take().
  Iterable<Object?> _createLazyGenerator() sync* {
    final previousVisitorEnv = visitor.environment;
    final previousCurrentFunction = visitor.currentFunction;
    final previousSyncGeneratorValues = visitor.syncGeneratorValues;
    final previousLazySyncContext = visitor.isLazySyncGeneratorContext;

    try {
      visitor.environment = executionEnvironment;
      visitor.currentFunction = function;
      visitor.syncGeneratorValues = null; // Don't use eager collection
      visitor.isLazySyncGeneratorContext = true; // Enable lazy yield suspension

      if (function.isAbstract) {
        throw RuntimeD4rtException(
          "Cannot call abstract method '${function._name ?? '<abstract>'}'.",
        );
      }

      final bodyToExecute = function._body;
      if (!redirected && bodyToExecute is BlockFunctionBody) {
        // Execute the block - yields will throw SyncGeneratorYieldSuspension
        // which we catch and convert to native yields
        yield* _executeBlockWithYieldSuspension(bodyToExecute.block.statements);
      } else if (bodyToExecute is ExpressionFunctionBody) {
        try {
          bodyToExecute.expression.accept<Object?>(visitor);
        } on SyncGeneratorYieldSuspension catch (e) {
          if (e.isYieldStar) {
            final iterable = e.value;
            if (iterable is Iterable) {
              yield* iterable;
            }
          } else {
            yield e.value;
          }
        }
      }
    } on ReturnException catch (_) {
      // Generator completed with return - just stop
    } finally {
      visitor.environment = previousVisitorEnv;
      visitor.currentFunction = previousCurrentFunction;
      visitor.syncGeneratorValues = previousSyncGeneratorValues;
      visitor.isLazySyncGeneratorContext = previousLazySyncContext;
    }
  }

  /// Execute a block, catching SyncGeneratorYieldSuspension to yield values lazily.
  /// This is the key to making infinite generators work.
  Iterable<Object?> _executeBlockWithYieldSuspension(
    List<Statement> statements, {
    Set<String>? labels,
  }) sync* {
    for (final statement in statements) {
      yield* _executeStatementWithYieldSuspension(statement, labels: labels);
    }
  }

  /// Execute a single statement, handling yield suspension.
  /// For loops/control flow, we need special handling to allow resumption.
  Iterable<Object?> _executeStatementWithYieldSuspension(
    Statement statement, {
    Set<String>? labels,
  }) sync* {
    // For while/for loops, we need to handle them specially
    // because we need to resume execution after yielding
    if (statement is LabeledStatement) {
      final labelSet = statement.labels.map((l) => l.name.lexeme).toSet();
      yield* _executeStatementWithYieldSuspension(
        statement.statement,
        labels: labelSet,
      );
    } else if (statement is WhileStatement) {
      yield* _executeWhileWithYieldSuspension(statement, labels: labels);
    } else if (statement is ForStatement) {
      yield* _executeForWithYieldSuspension(statement, labels: labels);
    } else if (statement is Block) {
      yield* _executeBlockWithYieldSuspension(
        statement.statements,
        labels: labels,
      );
    } else {
      // For other statements, just execute and catch any yield suspension
      try {
        statement.accept<Object?>(visitor);
      } on SyncGeneratorYieldSuspension catch (e) {
        if (e.isYieldStar) {
          final iterable = e.value;
          if (iterable is Iterable) {
            yield* iterable;
          }
        } else {
          yield e.value;
        }
      }
    }
  }

  /// Execute a while loop lazily, yielding at each yield point
  Iterable<Object?> _executeWhileWithYieldSuspension(
    WhileStatement node, {
    Set<String>? labels,
  }) sync* {
    while (true) {
      // Evaluate condition
      final conditionValue = node.condition.accept<Object?>(visitor);
      bool conditionResult;
      final bridgedInstance = visitor.toBridgedInstance(conditionValue);
      if (conditionValue is bool) {
        conditionResult = conditionValue;
      } else if (bridgedInstance.$2 &&
          bridgedInstance.$1?.nativeObject is bool) {
        conditionResult = bridgedInstance.$1!.nativeObject as bool;
      } else {
        throw RuntimeD4rtException(
          "The condition of a 'while' loop must be a boolean, but was ${conditionValue?.runtimeType}.",
        );
      }

      if (!conditionResult) {
        break;
      }

      // Execute body with yield suspension handling
      try {
        if (node.body is Block) {
          yield* _executeBlockWithYieldSuspension(
            (node.body as Block).statements,
            labels: labels,
          );
        } else {
          yield* _executeStatementWithYieldSuspension(
            node.body,
            labels: labels,
          );
        }
      } on BreakException catch (e) {
        if (e.label == null || (labels != null && labels.contains(e.label))) {
          break;
        }
        rethrow;
      } on ContinueException catch (e) {
        if (e.label == null || (labels != null && labels.contains(e.label))) {
          continue;
        }
        rethrow;
      }
    }
  }

  /// Execute a for loop lazily, yielding at each yield point
  Iterable<Object?> _executeForWithYieldSuspension(
    ForStatement node, {
    Set<String>? labels,
  }) sync* {
    final loopParts = node.forLoopParts;

    if (loopParts is ForPartsWithDeclarations) {
      yield* _executeClassicForWithYieldSuspension(
        loopParts.variables,
        loopParts.condition,
        loopParts.updaters,
        node.body,
        labels: labels,
      );
    } else if (loopParts is ForPartsWithExpression) {
      yield* _executeClassicForWithYieldSuspension(
        loopParts.initialization,
        loopParts.condition,
        loopParts.updaters,
        node.body,
        labels: labels,
      );
    } else if (loopParts is ForEachPartsWithDeclaration) {
      yield* _executeForInWithYieldSuspension(
        loopParts.loopVariable,
        loopParts.iterable,
        node.body,
        labels: labels,
      );
    } else if (loopParts is ForEachPartsWithIdentifier) {
      yield* _executeForInWithYieldSuspension(
        loopParts.identifier,
        loopParts.iterable,
        node.body,
        labels: labels,
      );
    } else {
      throw StateD4rtException(
        'Unknown ForLoopParts type: ${loopParts.runtimeType}',
      );
    }
  }

  /// Execute a classic for loop lazily
  Iterable<Object?> _executeClassicForWithYieldSuspension(
    AstNode? initialization,
    Expression? condition,
    List<Expression>? updaters,
    Statement body, {
    Set<String>? labels,
  }) sync* {
    // Execute initialization
    if (initialization != null) {
      initialization.accept<Object?>(visitor);
    }

    while (true) {
      // Evaluate condition
      if (condition != null) {
        final conditionValue = condition.accept<Object?>(visitor);
        bool conditionResult;
        final bridgedInstance = visitor.toBridgedInstance(conditionValue);
        if (conditionValue is bool) {
          conditionResult = conditionValue;
        } else if (bridgedInstance.$2 &&
            bridgedInstance.$1?.nativeObject is bool) {
          conditionResult = bridgedInstance.$1!.nativeObject as bool;
        } else {
          throw RuntimeD4rtException(
            "The condition of a 'for' loop must be a boolean, but was ${conditionValue?.runtimeType}.",
          );
        }

        if (!conditionResult) {
          break;
        }
      }

      // Execute body with yield suspension handling
      try {
        if (body is Block) {
          yield* _executeBlockWithYieldSuspension(
            body.statements,
            labels: labels,
          );
        } else {
          yield* _executeStatementWithYieldSuspension(body, labels: labels);
        }
      } on BreakException catch (e) {
        if (e.label == null || (labels != null && labels.contains(e.label))) {
          break;
        }
        rethrow;
      } on ContinueException catch (e) {
        if (e.label == null || (labels != null && labels.contains(e.label))) {
          // Fall through to updaters
        } else {
          rethrow;
        }
      }

      // Execute updaters
      if (updaters != null) {
        for (final updater in updaters) {
          updater.accept<Object?>(visitor);
        }
      }
    }
  }

  /// Execute a for-in loop lazily
  Iterable<Object?> _executeForInWithYieldSuspension(
    AstNode loopVariable,
    Expression iterableExpr,
    Statement body, {
    Set<String>? labels,
  }) sync* {
    final iterable = iterableExpr.accept<Object?>(visitor);
    if (iterable is! Iterable) {
      throw RuntimeD4rtException(
        "for-in loop requires an Iterable, got ${iterable?.runtimeType}",
      );
    }

    for (final element in iterable) {
      // Define loop variable
      if (loopVariable is DeclaredIdentifier) {
        visitor.environment.define(
          loopVariable.name.lexeme,
          InterpretedFunction.checkForEachBinding(
            visitor.environment,
            loopVariable,
            element,
          ),
        );
      } else if (loopVariable is SimpleIdentifier) {
        visitor.environment.assign(loopVariable.name, element);
      }

      try {
        if (body is Block) {
          yield* _executeBlockWithYieldSuspension(
            body.statements,
            labels: labels,
          );
        } else {
          yield* _executeStatementWithYieldSuspension(body, labels: labels);
        }
      } on BreakException catch (e) {
        if (e.label == null || (labels != null && labels.contains(e.label))) {
          break;
        }
        rethrow;
      } on ContinueException catch (e) {
        if (e.label == null || (labels != null && labels.contains(e.label))) {
          continue;
        }
        rethrow;
      }
    }
  }
}

/// A binding check with everything that does not depend on the value already
/// resolved — the product of [InterpretedFunction.resolveBinding].
///
/// Exists so a loop can resolve its annotation once and check many values
/// against it; see [InterpretedFunction.resolveBinding] for the measurement
/// that motivated the split.
class ResolvedBinding {
  const ResolvedBinding._(
    this._declaredType,
    this._declaredName,
    this._isNullable,
    this._suffix,
    this._appliedDeclared,
  );

  final RuntimeType _declaredType;
  final String _declaredName;
  final bool _isNullable;

  /// The declared type with its written type arguments, when they are
  /// checkable. Null means the annotation is raw, or carries only arguments the
  /// check cannot act on — see [InterpretedFunction._appliedDeclaredType].
  final AppliedRuntimeType? _appliedDeclared;

  /// The `of 'name'` clause, or empty. The SDK spells a failed PARAMETER bind
  /// `type 'X' is not a subtype of type 'Y' of 'p'` but a failed for-in bind
  /// just `type 'X' is not a subtype of type 'Y'`, and matching the SDK per
  /// construct is the point of [D4rtTypeError]: an `on TypeError` clause in a
  /// script ported from Dart should see what Dart would have shown it.
  final String _suffix;

  String get _displayName => _isNullable ? '$_declaredName?' : _declaredName;

  /// [value] as a binding declared [declaredName] holds it: an `int` bound to
  /// a `double` widens, as in Dart; every other value is unchanged. The one
  /// widening rule, shared by [bind] and the bindings that do not run a full
  /// check - fields, field formals, static and top-level variables.
  static Object? widen(String declaredName, Object? value) =>
      declaredName == 'double' && value is int ? value.toDouble() : value;

  /// [value] bound where [type] is written: a closure literal that declares
  /// no return type, bound to a function type returning `double` / `double?`
  /// (`Future<double>` for an async closure), returns an int as a double, as
  /// Dart reads its body in that context (`final double Function() f = () =>
  /// 12;` returns `12.0`). The closure is marked ([InterpretedFunction.
  /// writesDoubleReturn]); every other value is unchanged.
  static Object? contextTypedClosure(TypeAnnotation? type, Object? value) {
    if (value is! InterpretedFunction ||
        value.declaredReturnType != null ||
        value.writesDoubleReturn) {
      return value;
    }
    if (type is! GenericFunctionType) return value;
    if (InterpretedFunction._writesDoubleReturn(
      type.returnType,
      isAsync: value.isAsync,
    )) {
      value.writesDoubleReturn = true;
    }
    return value;
  }

  /// Whether [type] is written `double` or `double?` - a binding whose
  /// values [widen] turns into doubles.
  /// A field's initial value [value] for its declared [type]:
  /// an `int` bound to a `double` widens, and an empty `{}`
  /// bound to a `Set` is a set - [bind]'s rule for locals and
  /// parameters, applied to fields too (so Slang's
  /// `final Set<E> translationsLoading = {};` is a set).
  static Object? fieldValue(TypeAnnotation? type, Object? value) {
    value = contextTypedClosure(type, value);
    if (declaresDouble(type)) return widen('double', value);
    if (declaresSet(type)) return emptyBraceAsSet(value);
    return value;
  }

  static bool declaresDouble(TypeAnnotation? type) =>
      type is NamedType && type.name.lexeme == 'double';

  /// Whether [type] is written `Set` / `Set<E>` / `Set?` - a
  /// binding whose empty `{}` is a set ([emptyBraceAsSet]).
  static bool declaresSet(TypeAnnotation? type) =>
      type is NamedType && type.name.lexeme == 'Set';

  /// `{}` evaluates to an empty Map (the interpreter has no context
  /// type); bound to a declared `Set` it is an empty set, unmodifiable when
  /// the literal was `const {}`. Any other value is unchanged.
  static Object? emptyBraceAsSet(Object? value) {
    if (value is! Map || value.isNotEmpty) return value;
    return value is UnmodifiableMapView ? const <Object?>{} : <Object?>{};
  }

  /// The value to bind — [value] unchanged, or its `double` widening — or
  /// throws [D4rtTypeError] when [value] cannot inhabit the declared type.
  Object? bind(Environment env, Object? value) {
    if (value == null) {
      if (_isNullable) return null;
      throw D4rtTypeError(
        "type 'Null' is not a subtype of type '$_displayName'$_suffix",
      );
    }

    // Above the hierarchy the subtype check can express: every non-null value
    // inhabits `Object`, and `Function` is satisfied by callables whose runtime
    // type the resolver models only coarsely.
    // `dynamic` too - a type parameter bound to the interpreter's
    // `dynamic` (an extension's `E` it could not infer) is declared as it, and
    // every value inhabits it (Slang's `int score(E supported)`).
    if (_declaredName == 'Object' ||
        _declaredName == 'Function' ||
        _declaredName == 'dynamic') {
      return value;
    }

    // Dart widens an `int` bound to a `double`. Without this the binding
    // receives an `int` where its own annotation promises a `double` — the same
    // silent wrong value this check exists to stop, one step further in. It is
    // also why a binding check cannot be the `is` predicate: `1 is double` is
    // false, but `for (final double d in [1, 2.5])` is a program real Dart
    // accepts, because the literal widens.
    if (_declaredName == 'double' && value is int) return widen('double', value);

    // `{}` is a Map unless the CONTEXT type says Set — Dart's own rule,
    // and the interpreter has no context type to consult, so the literal always
    // evaluates to an empty Map and the disambiguation happens here, where the
    // written type finally is.
    //
    // NOT a concession to the declaration check. Without this rule, even
    // with no such check, `Set<int> s = {}; s.add(1);` throws "Bridged class
    // 'Map' has no instance method named 'add'", and `f(Set<int> s)` called
    // with `{}` throws this very message through the parameter check. Only
    // `isEmpty` works, because a Map answers it too. So this makes a correct
    // Dart program run where it would otherwise throw at the second statement.
    //
    // EMPTY ONLY. A non-empty Map bound to a `Set` is a genuine error and still
    // fails, which is what keeps this a disambiguation rather than a coercion
    // that hides mistakes.
    if (_declaredName == 'Set' && value is Map && value.isEmpty) {
      return emptyBraceAsSet(value);
    }

    final RuntimeType? valueType;
    try {
      valueType = env.getRuntimeType(value);
    } catch (_) {
      return value;
    }
    if (valueType == null || valueType is TypeParameter) return value;

    if (valueType.isSubtypeOf(_declaredType, value: value)) {
      return _checkTypeArguments(env, value);
    }

    // The value may be a NATIVE PROXY standing in for an interpreted
    // instance. A script class that extends a bridged class is handed to
    // Flutter as a registered [D4InterpretedProxy] — `_InterpretedThemeExtension`
    // for `class BrandColors extends ThemeExtension<BrandColors>`, and the same
    // for widgets, painters and states. Ask such a value for its runtime type
    // and the answer is the BRIDGE's name (`ThemeExtension`), so binding it back
    // to a parameter declared as the script's own class was rejected with
    // `type 'ThemeExtension' is not a subtype of type 'BrandColors' of 'brand'`
    // — while every member access on the same value worked, because the
    // property and method paths already unwrap the proxy (the D2 sites in
    // `interpreter_visitor.dart`). The check was the only place that did not.
    //
    // THIS RUNS ONLY AFTER THE BASE CHECK HAS FAILED, so it can remove a
    // rejection but never add one: a program that binds today still binds.
    // That is deliberate. The obvious alternative — teaching
    // `Environment.getRuntimeType` to see through every proxy — is the more
    // correct model and a far larger blast radius, since it would change what
    // `is`, `as` and `runtimeType` answer for every proxied widget in a running
    // tree. Cluster 25 was reverted in April for exactly that kind of reach on
    // the dispatch path; this is the version that cannot regress a passing
    // script.
    //
    // The PROXY is what gets bound, not the instance behind it. The value has
    // to stay whatever native code downstream expects; only the verdict on it
    // changes.
    final Object? interpreted = _interpretedBehind(value);
    if (interpreted != null) {
      RuntimeType? interpretedType;
      try {
        interpretedType = env.getRuntimeType(interpreted);
      } catch (_) {
        interpretedType = null;
      }
      if (interpretedType != null &&
          interpretedType.isSubtypeOf(_declaredType, value: interpreted)) {
        // A bare bridged SUPER OBJECT binds as its instance. A proxy
        // is kept because it answers every member the instance does; the
        // native base of a concrete bridged class does not — it has none of
        // the script's fields — so binding it would pass the check and fail
        // at the first `renderObject.onLayout` or `d.telemetry`. Native code
        // loses nothing: handing the instance back out yields this same
        // object again, through `bridgedSuperObject`.
        return D4.ownerOfSuperObject(_nativeOf(value)) ?? value;
      }
    }

    throw D4rtTypeError(
      "type '${valueType.name}' is not a subtype of type '$_displayName'"
      "$_suffix",
    );
  }

  /// The interpreted instance [value] is a native proxy for, or null
  /// when it is not one.
  ///
  /// Both carriers are accepted because both reach a binding: the bare proxy
  /// object, and a [BridgedInstance] wrapping it — which of the two arrives
  /// depends on the path the value took out of native code, and the unwrap
  /// sites in the visitor already handle the pair the same way.
  static Object? _interpretedBehind(Object? value) =>
      D4.interpretedBehind(value);

  /// [value] itself, or the native object a [BridgedInstance] wraps.
  static Object? _nativeOf(Object? value) =>
      value is BridgedInstance ? value.nativeObject : value;

  /// [value], once its own type arguments are known to satisfy the
  /// declared ones — or throws when they do not.
  ///
  /// Runs only after the base check has already passed, so it can add a
  /// rejection but never remove one. Both sides must carry arguments the check
  /// can read: a raw annotation, or a value whose arguments are not derivable
  /// (an empty or heterogeneous collection, every bridged instance), passes
  /// untouched. That permissiveness is the point — a binding check runs on
  /// every argument of every call, and a false positive rejects a correct
  /// program, which is worse than the silent pass it replaces.
  Object? _checkTypeArguments(Environment env, Object? value) {
    final declared = _appliedDeclared;
    if (declared == null) return value;
    final AppliedRuntimeType? actual;
    try {
      actual = env.appliedRuntimeTypeOf(value);
    } catch (_) {
      return value;
    }
    if (actual == null) return value;
    final comparable = _bottomOutNullArguments(actual, declared);
    if (comparable.isSubtypeOf(declared)) return value;
    if (_widenNumericArguments(comparable, declared).isSubtypeOf(declared)) {
      return value;
    }
    // THE SAME IDENTITY LOSS, ONE LEVEL DOWN. The base check in [bind]
    // looks behind a single proxy. This check reads the
    // value's APPLIED arguments, and a collection derives those from elements
    // that each still answer with the bridge's name — so a list of proxies
    // standing for `MyShape` presents as `List<Shape>` and a declared
    // `List<MyShape>` was refused, with every element individually bindable.
    //
    // Down is where the corpus mostly is: a script that builds widgets builds
    // LISTS of them, which is why this surfaced as `List<StatelessWidget>`
    // against `List<_A11yNote>` and reached an ASSERTION rather than the
    // framework warning the scalar shapes produced.
    //
    // Same discipline as [bind]'s retry. It runs only after the argument check
    // has already failed, so it can remove a rejection this method added and
    // never add one. It asks the SAME subtype question with the interpreted
    // instances substituted in rather than waving the collection through, so an
    // element standing for an unrelated class is still refused. And it returns
    // the ORIGINAL collection, because the proxies are what native code
    // downstream expects to receive.
    if (value is Iterable && value.isNotEmpty) {
      final elements = value.toList();
      final behind = <Object?>[
        for (final element in elements) _interpretedBehind(element) ?? element,
      ];
      final substituted = Iterable<int>.generate(
        elements.length,
      ).any((i) => !identical(behind[i], elements[i]));

      if (substituted) {
        final Object substitute = value is Set ? behind.toSet() : behind;
        AppliedRuntimeType? substituteType;
        try {
          substituteType = env.appliedRuntimeTypeOf(substitute);
        } catch (_) {
          substituteType = null;
        }
        if (substituteType != null &&
            _bottomOutNullArguments(
              substituteType,
              declared,
            ).isSubtypeOf(declared)) {
          return value;
        }
      }
    }

    final declaredName = _isNullable ? '${declared.name}?' : declared.name;
    throw D4rtTypeError(
      "type '${actual.name}' is not a subtype of type '$declaredName'$_suffix",
    );
  }

  /// [actual] with each `Null` type argument replaced by its declared
  /// counterpart — or [actual] unchanged when none is `Null`.
  ///
  /// An ALL-NULL collection tells this check nothing, for the same reason an
  /// EMPTY one does not — and [Environment.appliedRuntimeTypeOf] already
  /// reports the empty case as unknown, because its element type is derived
  /// from CONTENTS. `null` inhabits every nullable type, so
  /// `List<String?>.filled(3, null)` and `<Widget?>[null, null]` derive `Null`
  /// and were refused against the very annotation that produced them. That is
  /// a false positive on correct code, which is the one outcome
  /// [_checkTypeArguments] is written to avoid.
  ///
  /// It is a WIDENING rather than a subtype rule, and the distinction is the
  /// whole of it: `Null` is NOT a subtype of `String`, only of `String?`, and
  /// [InterpretedFunction._appliedDeclaredType] resolves an argument node by
  /// name — so a declared `List<String?>` arrives here as `List<String>` with
  /// the nullability already gone, and no subtype rule could recover it. d4rt
  /// cannot read a reified type argument off a native collection either, so it
  /// cannot tell `<String?>[null]` from a `List<String>` holding nulls.
  /// Refusing on that ambiguity costs a working program; accepting it costs a
  /// mistyping this check never claimed to catch.
  static AppliedRuntimeType _bottomOutNullArguments(
    AppliedRuntimeType actual,
    AppliedRuntimeType declared,
  ) {
    if (actual.typeArguments.length != declared.typeArguments.length) {
      return actual;
    }
    var relaxed = false;
    final args = <RuntimeType>[];
    for (var i = 0; i < actual.typeArguments.length; i++) {
      final ours = actual.typeArguments[i];
      if (ours.name == 'Null') {
        args.add(declared.typeArguments[i]);
        relaxed = true;
      } else {
        args.add(ours);
      }
    }
    return relaxed ? AppliedRuntimeType(actual.baseType, args) : actual;
  }

  /// [actual] with each `int` type argument whose declared counterpart is
  /// `double` replaced by it — or [actual] unchanged when none applies.
  ///
  /// Dart widens an int literal to a double from its surrounding context, so
  /// `fromJson({'x': 3, 'y': 4})` against a `Map<String, double>` parameter
  /// really does pass a map of doubles. d4rt's map holds the ints it was
  /// written with, so the argument derived from its CONTENTS is `int` and a
  /// literal comparison rejects a correct program — which is how this was
  /// found, on two class tests that had passed since February.
  ///
  /// This is the allowance [bind] already makes for a `double` binding one
  /// level out, reaching the type arguments. It widens the type
  /// used for the COMPARISON only: the collection is passed through untouched,
  /// still holding its ints.
  static AppliedRuntimeType _widenNumericArguments(
    AppliedRuntimeType actual,
    AppliedRuntimeType declared,
  ) {
    if (actual.typeArguments.length != declared.typeArguments.length) {
      return actual;
    }
    var widened = false;
    final args = <RuntimeType>[];
    for (var i = 0; i < actual.typeArguments.length; i++) {
      final ours = actual.typeArguments[i];
      final theirs = declared.typeArguments[i];
      if (ours.name == 'int' && theirs.name == 'double') {
        args.add(theirs);
        widened = true;
      } else {
        args.add(ours);
      }
    }
    return widened ? AppliedRuntimeType(actual.baseType, args) : actual;
  }
}

// Represents a function implemented natively in the interpreter host (Dart)
typedef NativeFunctionImpl =
    Object? Function(
      InterpreterVisitor visitor,
      List<Object?> arguments,
      Map<String, Object?> namedArguments,
      List<RuntimeType>? typeArguments,
    );

class NativeFunction implements Callable, RuntimeType {
  final NativeFunctionImpl _function;
  @override
  final int arity;
  final String _name;

  /// The function's Dart declaration signature, e.g.
  /// `bool identical(Object? a, Object? b)`: the source of its function type
  /// for `is` and a function-typed parameter (GEN-144). Null when not given;
  /// the value then has no function type beyond `Function`.
  final String? signature;

  NativeFunction(
    this._function, {
    required this.arity,
    String? name,
    this.signature,
  }) : _name = name ?? "<native>";

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    return _function(
      visitor,
      positionalArguments,
      namedArguments,
      typeArguments,
    );
  }

  @override
  String toString() => '<native fn $_name>';

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    final f1 = _function;
    if (other is NativeFunction) {
      final f2 = other._function;
      if (name == 'num') {
        final isSubtype = switch (other._name) {
          'num' => true,
          'int' => true,
          'double' => true,
          _ => false,
        };
        return isSubtype;
      }
      return f1 == f2;
    }

    return false;
  }

  @override
  String get name => _name;
}

// Represents a bridged instance method that has been bound to a specific instance.
class BridgedMethodCallable implements Callable {
  final BridgedInstance _instance; // The native target instance
  final BridgedMethodAdapter _adapter; // The adapter function
  final String _methodName;

  BridgedMethodCallable(this._instance, this._adapter, this._methodName);

  @override
  int get arity {
    // The arity is complex to determine statically for native adapters.
    // For now, return 0, but the adapter itself will do the validation.
    // We could improve this if the adapters provide metadata.
    return 0;
  }

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    try {
      // C6b fix: wrap adapter dispatch in `D4.withActiveVisitor` so that
      // visitor-less D4 helpers invoked inside the adapter (e.g.
      // `D4.coerceList<T>` walking interface proxies for higher-kinded
      // generics like `ThemeExtension<ThemeExtension<dynamic>>`) can resolve
      // InterpretedInstance values via registered interface proxies.
      // Without this wrap, `_activeVisitor` is null and the proxy walk is
      // skipped, causing argument-cast failures on raw bridged instance
      // method calls.
      return D4.withActiveVisitor(
        visitor,
        () => _adapter(
          visitor,
          _instance.nativeObject,
          positionalArguments,
          namedArguments,
          typeArguments,
        ),
      );
    } on RangeError {
      // `RangeError extends ArgumentError` and `IndexError implements
      // RangeError`, so without this arm the clause below swallows every SDK
      // RANGE failure a bridged method raises and reissues it as an
      // uncatchable `RuntimeD4rtException`. A script written the idiomatic way
      // — `try { q.elementAt(0); } on RangeError { ... }` — did not catch, and
      // the recovery path its author wrote never ran.
      //
      // Narrowed rather than deleted: the clause
      // below still earns its keep for a plain `ArgumentError`, which an
      // ADAPTER raises for arity and argument-shape problems that have no SDK
      // counterpart. Nothing in `stdlib` throws a bare RangeError or
      // IndexError (measured 2026-09-21: zero sites) — the interpreter's own
      // range failures use `Ranged4rtException` — so letting this one through
      // cannot leak an interpreter error into a script's `on RangeError`.
      rethrow;
    } on ArgumentError catch (e) {
      // Convert native ArgumentError to RuntimeError
      throw RuntimeD4rtException(
        "Invalid arguments for bridged method '${_instance.bridgedClass.name}.$_methodName': ${e.message}",
      );
    } catch (e, s) {
      // Handle other native errors
      Logger.error(
        "[BridgedMethodCallable] Native exception during call to '${_instance.bridgedClass.name}.$_methodName': $e\n$s",
      );
      throw RuntimeD4rtException(
        "Native error in bridged method '${_instance.bridgedClass.name}.$_methodName': $e",
        originalException: e,
        originalStackTrace: s,
      );
    }
  }

  @override
  String toString() =>
      '<bridged method ${_instance.bridgedClass.name}.$_methodName>';
}

/// Represents a static method from a bridged class that can be passed as a value
class BridgedStaticMethodCallable implements Callable {
  final BridgedClass _bridgedClass;
  final BridgedStaticMethodAdapter _adapter;
  final String _methodName;

  BridgedStaticMethodCallable(
    this._bridgedClass,
    this._adapter,
    this._methodName,
  );

  /// The method's declaration signature from its bridge, the source of the
  /// tear-off's function type (GEN-144); null when the bridge declares none.
  String? get signature => _bridgedClass.staticMethodSignatures[_methodName];

  @override
  int get arity {
    // The arity is complex to determine statically for native adapters.
    // For now, return 0, but the adapter itself will do the validation.
    return 0;
  }

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    try {
      // Call the adapter with the visitor and arguments
      return _adapter(
        visitor,
        positionalArguments,
        namedArguments,
        typeArguments,
      );
    } on RangeError {
      // `RangeError extends ArgumentError` and `IndexError implements
      // RangeError`, so without this arm the clause below swallows every SDK
      // RANGE failure a bridged method raises and reissues it as an
      // uncatchable `RuntimeD4rtException`. A script written the idiomatic way
      // — `try { q.elementAt(0); } on RangeError { ... }` — did not catch, and
      // the recovery path its author wrote never ran.
      //
      // Narrowed rather than deleted: the clause
      // below still earns its keep for a plain `ArgumentError`, which an
      // ADAPTER raises for arity and argument-shape problems that have no SDK
      // counterpart. Nothing in `stdlib` throws a bare RangeError or
      // IndexError (measured 2026-09-21: zero sites) — the interpreter's own
      // range failures use `Ranged4rtException` — so letting this one through
      // cannot leak an interpreter error into a script's `on RangeError`.
      rethrow;
    } on ArgumentError catch (e) {
      // Convert native ArgumentError to RuntimeError
      throw RuntimeD4rtException(
        "Invalid arguments for bridged static method '${_bridgedClass.name}.$_methodName': ${e.message}",
      );
    } catch (e, s) {
      // Handle other native errors
      Logger.error(
        "[BridgedStaticMethodCallable] Native exception during call to '${_bridgedClass.name}.$_methodName': $e\n$s",
      );
      throw RuntimeD4rtException(
        "Native error in bridged static method '${_bridgedClass.name}.$_methodName': $e",
        originalException: e,
        originalStackTrace: s,
      );
    }
  }

  @override
  String toString() =>
      '<bridged static method ${_bridgedClass.name}.$_methodName>';
}

/// Abstract interface for extension member callables.
///
/// Both [InterpretedExtensionMethod] (from parsed source) and
/// [NativeExtensionCallable] (from bridged extensions) implement this
/// interface. Call sites in the interpreter can check
/// `is ExtensionMemberCallable` instead of checking for each concrete type.
abstract class ExtensionMemberCallable implements Callable {
  bool get isGetter;
  bool get isSetter;
  bool get isOperator;
}

/// A bound wrapper for any [ExtensionMemberCallable].
///
/// When `call` is invoked, it prepends the bound target as the first
/// positional argument and delegates to the underlying extension callable.
/// One type binds every extension member, interpreted and native alike.
class BoundExtensionCallable implements Callable {
  final Object? target;
  final ExtensionMemberCallable extensionCallable;

  BoundExtensionCallable(this.target, this.extensionCallable);

  @override
  int get arity => extensionCallable.arity;

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments = const [],
  ]) {
    final actualPositionalArgs = [target, ...positionalArguments];

    if (Logger.isDebug) {
      Logger.debug(
        "[BoundExtensionCallable] Calling extension member bound to ${target?.runtimeType}",
      );
    }

    return extensionCallable.call(
      visitor,
      actualPositionalArgs,
      namedArguments,
      typeArguments,
    );
  }
}

/// GitHub #14: the value of an explicit extension override -
/// `E(x)`, `E<T>(x)`, `prefix.E(x)`. Not a first-class value in Dart: it is
/// only the target of the access that follows, which calls the member of
/// [extension] with [receiver] as `this` - never the receiver's own member
/// nor another extension's (the way to resolve a conflict between two
/// extensions, or to name the extension of a prefixed import).
class ExtensionOverrideValue {
  ExtensionOverrideValue(
    this.extension,
    this.receiver,
    this.receiverExpression,
    this.typeArguments,
  );

  /// The extension named by the override.
  final InterpretedExtension extension;

  /// The value the override applies the extension to (`x` of `E(x)`).
  final Object? receiver;

  /// The expression [receiver] came from; its written type binds the
  /// extension's type parameters when no [typeArguments] are given.
  final Expression receiverExpression;

  /// The explicit type arguments of `E<T>(x)`, else null.
  final List<RuntimeType>? typeArguments;

  /// The extension's name, for messages.
  String get extensionName => extension.name ?? '<unnamed>';

  /// The member [name] the extension declares; an error naming the
  /// extension when it declares none.
  ExtensionMemberCallable member(String name) {
    final member = extension.findMember(name);
    if (member is ExtensionMemberCallable) return member;
    // A setter is kept apart from the getters and methods.
    if (extension.findSetter(name) != null) {
      throw RuntimeD4rtException(
        "The extension '$extensionName' declares no getter or method '$name' "
        '(only a setter; explicit extension override $extensionName(...)).',
      );
    }
    throw RuntimeD4rtException(
      "The extension '$extensionName' does not declare a member '$name' "
      '(explicit extension override $extensionName(...)).',
    );
  }
}

// Represents an extension method during interpretation.
class InterpretedExtensionMethod implements ExtensionMemberCallable {
  final MethodDeclaration declaration; // The AST node for the method
  final Environment closure; // Environment where the extension was declared
  // Store the 'on' type to potentially check 'this' type during call?
  // Set later by [InterpretedExtension.resolveOnType] when the extension is
  // declared before its `on` type exists (GitHub #9).
  late RuntimeType onType;

  /// The extension's own type parameters (`K`, `V` of
  /// `extension E<K, V> on Map<K, V>`), bound on every call.
  final List<String> extensionTypeParameters;

  /// The `on` type as written, which the receiver's type is matched against
  /// to bind [extensionTypeParameters].
  final TypeAnnotation? onTypeAnnotation;

  /// [value] as this method returns it: an `int` from a method declared
  /// `double` / `double?` is a double, as in Dart (GEN-140).
  Object? _widenReturn(Object? value) =>
      ResolvedBinding.declaresDouble(declaration.returnType)
      ? ResolvedBinding.widen('double', value)
      : value;

  InterpretedExtensionMethod(
    this.declaration,
    this.closure,
    RuntimeType? onType, {
    this.extensionTypeParameters = const [],
    this.onTypeAnnotation,
  }) {
    if (onType != null) this.onType = onType;
  }

  // Add getters for method type
  @override
  bool get isGetter => declaration.isGetter;
  @override
  bool get isSetter => declaration.isSetter;
  @override
  bool get isOperator => declaration.isOperator;

  @override
  int get arity =>
      // Arity is based on the *declared* parameters, not including implicit 'this'
      declaration.parameters?.parameters.length ?? 0;

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    // 1. Extract the target instance (first argument)
    if (positionalArguments.isEmpty) {
      throw RuntimeD4rtException(
        "Internal error: Extension method '${declaration.name.lexeme}' called without target instance ('this').",
      );
    }
    final targetInstance = positionalArguments.removeAt(
      0,
    ); // Consomme le premier argument

    // 2. Create the execution environment
    final executionEnvironment = Environment(enclosing: closure);
    // Define 'this' in this environment
    executionEnvironment.define('this', targetInstance);
    // GitHub #18: the extension's own type parameters, from the
    // receiver's written type or its runtime type arguments (else dynamic).
    if (extensionTypeParameters.isNotEmpty) {
      visitor
          .bindExtensionTypeParameters(
            extensionTypeParameters,
            onTypeAnnotation,
            targetInstance,
          )
          .forEach(executionEnvironment.define);
    }
    if (Logger.isDebug) {
      Logger.debug(
        "[InterpretedExtensionMethod.call] Created execution env (${executionEnvironment.hashCode}) for '${declaration.name.lexeme}', defining 'this'=${targetInstance?.runtimeType}",
      );
    }

    // 3. Bind the declared parameters (explicit arguments)
    final params = declaration.parameters?.parameters;
    int positionalArgIndex = 0;
    final providedNamedArgs = namedArguments;
    final processedParamNames = <String>{};

    if (params != null) {
      for (final param in params) {
        String? paramName;
        Expression? defaultValueExpr;
        bool isRequired = false;
        bool isOptionalPositional = false;
        bool isNamed = false;
        bool isRequiredNamed = false;

        // Determine the parameter info (copied from InterpretedFunction)
        final FormalParameter actualParam = param;
        defaultValueExpr = param.defaultClause?.value;
        paramName = actualParam.name?.lexeme;
        isRequired = actualParam.isRequiredPositional;
        isOptionalPositional = actualParam.isOptionalPositional;
        isNamed = actualParam.isNamed;
        isRequiredNamed = actualParam.isRequiredNamed;
        if (paramName == null) {
          throw StateD4rtException("Extension parameter missing name");
        }
        processedParamNames.add(paramName);

        // Find the corresponding argument and value
        Object? valueToDefine;
        bool argumentProvided = false;
        if (isOptionalPositional || isRequired) {
          if (positionalArgIndex < positionalArguments.length) {
            valueToDefine = positionalArguments[positionalArgIndex++];
            argumentProvided = true;
          }
        } else if (isNamed) {
          if (providedNamedArgs.containsKey(paramName)) {
            valueToDefine = providedNamedArgs[paramName];
            argumentProvided = true;
          }
        }

        // Handle default values and required checks
        if (!argumentProvided) {
          if (defaultValueExpr != null) {
            final previousVisitorEnv = visitor.environment;
            try {
              visitor.environment =
                  closure; // Defaults evaluated in declaration scope
              // A default binds like a field initializer - an
              // int to a `double` widens, an empty `{}` to a `Set` is a set.
              valueToDefine = ResolvedBinding.fieldValue(
                actualParam.type,
                defaultValueExpr.accept<Object?>(visitor),
              );
            } finally {
              visitor.environment = previousVisitorEnv;
            }
          } else if (isRequired || isRequiredNamed) {
            throw RuntimeD4rtException(
              "Missing required ${isNamed ? 'named' : ''} argument for '$paramName' in extension method '${declaration.name.lexeme}'.",
            );
          } else {
            valueToDefine = null;
          }
        }
        // Define the variable in the execution environment
        executionEnvironment.define(paramName, valueToDefine);
        if (Logger.isDebug) {
          Logger.debug(
            " [InterpretedExtensionMethod.call] Bound param '$paramName' = $valueToDefine",
          );
        }
      }

      // Final argument checks (copied from InterpretedFunction)
      final int totalPositionalDeclared = params
          .where((p) => p.isPositional)
          .length;
      if (positionalArgIndex < positionalArguments.length) {
        throw RuntimeD4rtException(
          "Too many positional arguments for extension method '${declaration.name.lexeme}'. Expected at most $totalPositionalDeclared, got ${positionalArguments.length}.",
        );
      }
      for (final providedName in providedNamedArgs.keys) {
        if (!processedParamNames.contains(providedName)) {
          throw RuntimeD4rtException(
            "Extension method '${declaration.name.lexeme}' does not have a parameter named '$providedName'.",
          );
        }
      }
    } else if (positionalArguments.isNotEmpty || providedNamedArgs.isNotEmpty) {
      throw RuntimeD4rtException(
        "Extension method '${declaration.name.lexeme}' takes no arguments (besides 'this'), but arguments were provided.",
      );
    }

    // 4. Execute the body in the new environment
    final previousEnvironment = visitor.environment;
    final previousFunction = visitor.currentFunction;
    // Install an InterpretedFunction.method wrapper so that
    // `visitReturnStatement` reads *this* extension method's declared return
    // type (and matching name) instead of falling back to the caller's
    // function. Mirrors the AST-side fix in
    // tom_d4rt_ast/lib/src/runtime/callable.dart.
    final method = InterpretedFunction.method(declaration, closure, onType);
    visitor.currentFunction = method;
    visitor.environment = executionEnvironment; // USE THE NEW ENVIRONMENT
    if (Logger.isDebug) {
      Logger.debug(
        "[InterpretedExtensionMethod.call] Set visitor environment to executionEnvironment (${executionEnvironment.hashCode}) before executing body.",
      );
    }

    try {
      // An async body, or a sync* / async* one, runs as such.
      final suspending = method.runAsBoundBody(visitor, executionEnvironment);
      if (!identical(suspending, InterpretedFunction.notSuspending)) {
        return suspending;
      }
      final body = declaration.body;
      if (body is BlockFunctionBody) {
        // A `return` arrives as a ReturnException (caught below); running off
        // the end returns null, not the last statement's value (PR #6).
        final completion = visitor.executeBlock(
          body.block.statements,
          executionEnvironment,
        );
        return completion is AsyncSuspensionRequest ? completion : null;
      } else if (body is ExpressionFunctionBody) {
        // For an expression body, evaluate and return the value
        final result = body.expression.accept<Object?>(visitor);
        // No need to raise ReturnException here, we return directly
        return _widenReturn(result);
      } else if (body is EmptyFunctionBody) {
        throw RuntimeD4rtException(
          "Cannot execute empty body for extension method '${declaration.name.lexeme}'.",
        );
      } else {
        throw UnimplementedD4rtException(
          'Function body type not handled in extension method: ${body.runtimeType}',
        );
      }
    } on ReturnException catch (e) {
      // Catch in case executeBlock (or other) still raises ReturnException
      if (Logger.isDebug) {
        Logger.debug(
          " [InterpretedExtensionMethod.call] Caught ReturnException, returning value: ${e.value}",
        );
      }
      return _widenReturn(e.value);
    } finally {
      if (Logger.isDebug) {
        Logger.debug(
          " [InterpretedExtensionMethod.call] Restoring visitor environment from (${visitor.environment.hashCode}) to (${previousEnvironment.hashCode}).",
        );
      }
      visitor.environment = previousEnvironment;
      visitor.currentFunction =
          previousFunction; // Restaurer aussi currentFunction
    }
  }
}

/// Represents an extension method bound to a target instance.
///
/// Stores the instance (`target`) and the extension method (`extensionMethod`).
/// When `call` is invoked, it calls the underlying extension method,
/// automatically inserting the target instance as the first positional argument.
class BoundExtensionMethodCallable implements Callable {
  final Object? target; // The 'this' instance to which the method is bound.
  final InterpretedExtensionMethod extensionMethod;

  BoundExtensionMethodCallable(this.target, this.extensionMethod);

  // The arity of the bound method is the arity of the original extension method.
  @override
  int get arity => extensionMethod.arity;

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments = const [],
  ]) {
    // Prepare the arguments for the actual call to the InterpretedExtensionMethod:
    // The first argument is ALWAYS the target instance.
    final actualPositionalArgs = [target, ...positionalArguments];

    if (Logger.isDebug) {
      Logger.debug(
        "[BoundExtensionMethodCallable] Calling extension method '${extensionMethod.declaration.name.lexeme}' bound to ${target?.runtimeType}",
      );
    }

    // Call the original extension method with the adjusted arguments.
    // It will handle ReturnException, etc.
    return extensionMethod.call(
      visitor,
      actualPositionalArgs,
      namedArguments,
      typeArguments,
    );
  }
}

/// A callable for a native (bridged) extension member.
///
/// Wraps a native function adapter and provides metadata about whether it's
/// a getter, setter, or operator — matching the protocol of
/// [InterpretedExtensionMethod] so that [findExtensionMember] call sites
/// can handle both interpreted and native extension members uniformly.
///
/// The adapter function receives the target instance as the first positional
/// argument (the `this` value), following the same convention as
/// [InterpretedExtensionMethod].
class NativeExtensionCallable implements ExtensionMemberCallable {
  final String name;
  final Function adapter;
  @override
  final bool isGetter;
  @override
  final bool isSetter;
  @override
  final bool isOperator;
  final int _arity;

  NativeExtensionCallable({
    required this.name,
    required this.adapter,
    this.isGetter = false,
    this.isSetter = false,
    this.isOperator = false,
    this._arity = 1,
  });

  @override
  int get arity => _arity;

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments = const [],
  ]) {
    return Function.apply(adapter, [
      visitor,
      positionalArguments,
      namedArguments,
      typeArguments,
    ]);
  }
}
