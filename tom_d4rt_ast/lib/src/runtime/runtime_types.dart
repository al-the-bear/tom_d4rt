import 'dart:collection';

import 'package:tom_d4rt_ast/runtime.dart';
import 'bridge/bridged_types.dart' as bridge;
import 'frozen_name_map.dart';

/// Compacts [table] into its read-only form when it is a [FrozenNameMap].
/// Member/declaration tables are populated once during declaration wiring and
/// never mutated afterwards (perf T6, plan_2 §6), so freezing them at the end
/// of the wiring loop swaps the `LinkedHashMap` for a sorted parallel layout.
void _freezeTable(Map<String, Object?> table) {
  if (table is FrozenNameMap) table.freeze();
}

/// Represents a class definition at runtime.
class InterpretedClass implements Callable, RuntimeType {
  @override
  final String name;
  InterpretedClass? superclass;
  final Environment classDefinitionEnvironment;
  final List<SFieldDeclaration> fieldDeclarations;

  // Separate maps for different member types
  final Map<String, InterpretedFunction> methods;
  final Map<String, InterpretedFunction> getters;
  final Map<String, InterpretedFunction> setters;
  final Map<String, InterpretedFunction> staticMethods;
  final Map<String, InterpretedFunction> staticGetters;
  final Map<String, InterpretedFunction> staticSetters;
  final Map<String, Object?> staticFields;
  final Map<String, InterpretedFunction> constructors;
  // Map for operator methods (e.g., '+', '==', '[]', etc.)
  final Map<String, InterpretedFunction> operators;
  final bool isAbstract;
  List<InterpretedClass> interfaces;
  final bool isMixin;
  List<RuntimeType> onClauseTypes;
  List<InterpretedClass> mixins;

  /// ghissues32: the instance fields declared `double` / `double?` in this
  /// class, its superclasses and its mixins - the fields an `int` widens in.
  /// Computed on first use (instances are created after every class of the
  /// library is declared, so the hierarchy is complete by then) and kept.
  Set<String> get doubleFieldNames => _doubleFieldNames ??= {
    ...?superclass?.doubleFieldNames,
    for (final mixin in mixins) ...mixin.doubleFieldNames,
    for (final declaration in fieldDeclarations)
      if (!declaration.isStatic &&
          ResolvedBinding.declaresDouble(declaration.fields?.type))
        for (final variable in declaration.fields?.variables ?? const [])
          variable.name?.name ?? '',
  };
  Set<String>? _doubleFieldNames;

  /// nsmset1: [getInstanceFieldNames], computed once - every instance field
  /// this class, its superclasses and their mixins declare.
  Set<String> get instanceFieldNames =>
      _instanceFieldNames ??= getInstanceFieldNames();
  Set<String>? _instanceFieldNames;

  /// nsmset1: whether a bridged superclass or bridged mixin of this class or
  /// one of its superclasses has a setter [name]. With no native object to
  /// run it on, such a write is kept on the instance (as a read of the
  /// bridged getter answers the RC-9 fallback); it is not an undeclared name.
  bool bridgedSetterDeclared(String name, InterpreterVisitor? visitor) {
    for (InterpretedClass? c = this; c != null; c = c.superclass) {
      for (final bridged in [?c.bridgedSuperclass, ...c.bridgedMixins]) {
        if (bridged.findReachableSetterAdapter(name, visitor) != null) {
          return true;
        }
      }
    }
    return false;
  }

  // Support for bridged mixins
  List<BridgedClass> bridgedMixins;

  // Support for bridged interfaces (e.g., implements Comparable, Exception)
  List<BridgedClass> bridgedInterfaces;

  // Add fields for type parameter information (like InterpretedFunction)
  final List<String> typeParameterNames; // e.g., ['T', 'U', 'V']
  final Map<String, RuntimeType?>
  typeParameterBounds; // e.g., {'T': num, 'U': Object}

  // Fields for class modifiers
  final bool isFinal;
  final bool isInterface;
  final bool isBase;
  final bool isSealed;

  // Add field for bridged superclass
  BridgedClass? bridgedSuperclass;

  /// Names of the type arguments supplied to [bridgedSuperclass] in the
  /// script's `extends` clause (e.g. `['RRect']` for
  /// `class W extends CustomClipper<RRect>`).
  ///
  /// Stored because reified bridged-super generics matter at proxy-binding
  /// time — a `CustomClipper<Path>` proxy returned from a script that
  /// declared `extends CustomClipper<RRect>` will satisfy the static check
  /// at the bridge boundary but fail Flutter's downstream cast (e.g.
  /// `_RenderCustomClip<RRect>._clip = clipper.getClip(size)`). The proxy
  /// factory uses these names to pick the right typed proxy variant.
  ///
  /// `null` when no extends clause exists or the bridged super has no type
  /// arguments. Empty list when the type arguments couldn't be resolved.
  List<String>? bridgedSuperTypeArgNames;

  // T2 (perf, plan_2 §6): memoized POSITIVE results of the instance-member
  // hierarchy walk (`findInstanceMethod`/`Getter`/`Setter`/`findOperator`).
  // Only successful resolutions are cached: a hit can only happen once the
  // member exists in the class hierarchy, and members are never removed after
  // declaration completes, so cached hits never go stale and need no
  // invalidation. Misses are deliberately NOT cached, so a lookup during the
  // class-wiring window (before superclass/mixins are linked) cannot poison
  // the cache with a stale null. Collapses the repeated mixin+superclass walk
  // that dominated `visitMethodInvocation` self-time.
  final Map<String, InterpretedFunction> _methodResolutionCache = {};
  final Map<String, InterpretedFunction> _getterResolutionCache = {};
  final Map<String, InterpretedFunction> _setterResolutionCache = {};
  final Map<String, InterpretedFunction> _operatorResolutionCache = {};

  // Helper methods to extract type parameter information from AST (similar to InterpretedFunction)
  static List<String> extractTypeParameterNames(
    STypeParameterList? typeParameters,
  ) {
    if (typeParameters == null) return [];
    return typeParameters.typeParameters
        .map((param) => param.name?.name ?? '')
        .toList();
  }

  /// SCE130: [lenient] records an unresolvable bound as `null` rather than
  /// rethrowing. Pass 1 passes it, and [resolveDeferredTypeParameterBounds]
  /// repairs the miss in pass 2 once imports and type aliases exist.
  static Map<String, RuntimeType?> extractTypeParameterBounds(
    STypeParameterList? typeParameters,
    Environment? resolveEnvironment, {
    bool lenient = false,
  }) {
    final bounds = <String, RuntimeType?>{};
    if (typeParameters == null) return bounds;

    for (final typeParam in typeParameters.typeParameters) {
      final paramName = typeParam.name?.name ?? '';
      RuntimeType? bound;

      if (typeParam.bound != null && resolveEnvironment != null) {
        try {
          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedClass._extractTypeParameterBounds] Resolving bound for type parameter '$paramName'",
            );
          }

          bound = resolveTypeAnnotationDynamic(
            typeParam.bound!,
            resolveEnvironment,
          );

          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedClass._extractTypeParameterBounds] Successfully resolved bound for '$paramName' to: ${bound.name}",
            );
          }
        } catch (e) {
          if (Logger.isDebug) {
            Logger.debug(
              "[InterpretedClass._extractTypeParameterBounds] Failed to resolve bound for '$paramName': $e",
            );
          }
          // SCE130: see the doc above — pass 1 defers, pass 2 repairs.
          if (!lenient) rethrow;
          bound = null;
        }
      }

      bounds[paramName] = bound;
    }

    return bounds;
  }

  /// SCE130: resolve any bound pass 1 had to leave unresolved.
  ///
  /// A class's type-parameter bounds are resolved once, when pass 1 creates
  /// the placeholder, and nothing ever re-extracts them — so
  /// `typedef N = num; class Box<T extends N>` had to resolve `N` before any
  /// alias existed, and threw. A function does not need this because pass 2
  /// REBUILDS it from its declaration; a class is populated in place, so the
  /// repair has to be explicit and this is it.
  ///
  /// Called from pass 2's `visitClassDeclaration`, after imports and the type
  /// alias fixpoint. A bound that still does not resolve throws HERE, which is
  /// what keeps a genuinely undefined bound reportable.
  void resolveDeferredTypeParameterBounds(
    STypeParameterList? typeParameters,
    Environment enclosing,
  ) {
    if (typeParameters == null) return;
    Environment? scope;
    for (final typeParam in typeParameters.typeParameters) {
      final boundNode = typeParam.bound;
      if (boundNode == null) continue;
      final paramName = typeParam.name?.name ?? '';
      if (typeParameterBounds[paramName] != null) continue;
      // The class's own parameters must be visible to a bound that names one
      // (`class P<A, B extends A>`), exactly as in pass 1.
      if (scope == null) {
        scope = Environment(enclosing: enclosing);
        for (final p in typeParameters.typeParameters) {
          final n = p.name?.name ?? '';
          scope.define(n, TypeParameter(n));
        }
      }
      typeParameterBounds[paramName] = resolveTypeAnnotationDynamic(
        boundNode,
        scope,
      );
    }
  }

  // Helper method for dynamic type resolution
  static RuntimeType resolveTypeAnnotationDynamic(
    SAstNode typeNode,
    Environment env,
  ) {
    if (typeNode is SNamedType) {
      final typeName = typeNode.name?.name ?? '';

      if (Logger.isDebug) {
        Logger.debug(
          "[InterpretedClass._resolveTypeAnnotationDynamic] Resolving SNamedType: $typeName",
        );
      }

      final resolved = env.get(typeName);
      if (resolved is RuntimeType) {
        if (Logger.isDebug) {
          Logger.debug(
            "[InterpretedClass._resolveTypeAnnotationDynamic] Resolved from environment to RuntimeType: ${resolved.name}",
          );
        }
        return resolved;
      } else {
        throw RuntimeD4rtException(
          "Symbol '$typeName' resolved to non-type value: $resolved",
        );
      }
    } else {
      throw RuntimeD4rtException(
        "Unsupported type annotation for constraint: ${typeNode.runtimeType}",
      );
    }
  }

  /// The visitor that declared this class, kept so a script's own `toString()`
  /// override can still be dispatched after the interpreter has unwound.
  ///
  /// SCD72. `InterpretedInstance.toString()` is a plain `Object` override with
  /// nowhere to receive a visitor, and dispatching to interpreted code needs
  /// one — which is why the diagnostic form was all a host ever saw. Measured:
  /// inside a `D4rt.onUncaughtError` hook, `D4.activeVisitor` is NULL, because
  /// the interpreter has already unwound by the time the embedder is called. So
  /// the ambient visitor cannot carry this and something has to be stored.
  ///
  /// ONE REFERENCE PER CLASS, NOT PER INSTANCE, which is the whole reason this
  /// field is here rather than on `InterpretedInstance`: classes are few and
  /// instances are many, the class is what owns the method being dispatched,
  /// and a per-instance reference would add an allocation to every script
  /// object for a string almost none of them are ever asked for.
  ///
  /// Assigned once, from `InterpreterVisitor.visitClassDeclaration` /
  /// `visitMixinDeclaration`. Measured usable after `execute` returns: a
  /// visitor captured during execution still dispatches an instance method
  /// afterwards, because it holds the global environment the D4rt instance
  /// keeps alive.
  InterpreterVisitor? declaringVisitor;

  // Corrected constructor signature and initialization
  InterpretedClass(
    this.name,
    this.superclass,
    this.classDefinitionEnvironment,
    this.fieldDeclarations,
    // Ensure all maps are passed and assigned
    this.methods,
    this.getters,
    this.setters,
    this.staticMethods,
    this.staticGetters,
    this.staticSetters,
    this.staticFields,
    this.constructors,
    this.operators, {
    this.isAbstract = false,
    List<InterpretedClass>? interfaces,
    this.isMixin = false,
    List<RuntimeType>? onClauseTypes,
    List<InterpretedClass>? mixins,
    List<BridgedClass>? bridgedMixins,
    List<BridgedClass>? bridgedInterfaces,
    // Initialize class modifiers (default to false)
    this.isFinal = false,
    this.isInterface = false,
    this.isBase = false,
    this.isSealed = false,
    // Initialize bridged superclass
    this.bridgedSuperclass, // Can be null
    // Add type parameter information
    this.typeParameterNames = const [],
    this.typeParameterBounds = const {},
  }) : interfaces = interfaces ?? [],
       onClauseTypes = onClauseTypes ?? [],
       mixins = mixins ?? [],
       bridgedMixins = bridgedMixins ?? [],
       bridgedInterfaces = bridgedInterfaces ?? [];

  @override
  String toString() {
    return '<class $name>';
  }

  /// Freezes the per-class function tables once declaration wiring is done
  /// (perf T6). Call this at the end of the Pass-2 member loop, after every
  /// method/getter/setter/operator/static/constructor has been registered.
  /// `staticFields` is intentionally excluded — static-field initialization is
  /// deferred (Bug-43 forward references) and mutates that map after this call.
  void freezeMemberTables() {
    _freezeTable(methods);
    _freezeTable(getters);
    _freezeTable(setters);
    _freezeTable(operators);
    _freezeTable(staticMethods);
    _freezeTable(staticGetters);
    _freezeTable(staticSetters);
    _freezeTable(constructors);
  }

  /// ghissues46: whether this class has a `noSuchMethod` other than
  /// Object's - declared here, by a mixin or a superclass, or by a bridged
  /// superclass or bridged mixin. Dart then gives the class a forwarder for
  /// every member its interfaces and abstract superclasses leave
  /// unimplemented, so it is a complete implementation of them.
  bool get hasNonTrivialNoSuchMethod =>
      findInstanceMethod('noSuchMethod') != null ||
      bridgedNoSuchMethodSource() != null;

  /// ghissues92: whether [name] is a setter of this class's interface that
  /// Dart implements by a noSuchMethod forwarder. The class has a
  /// noSuchMethod other than Object's, no field of its own chain is named
  /// [name], and the class, a superclass, a mixin or an implemented interface
  /// (transitively) declares the setter - abstract or not, or as a field that
  /// can be assigned - or a bridged interface has it. A concrete setter of the
  /// class's chain is found before this is asked.
  bool hasSetterForwarder(String name, InterpreterVisitor? visitor) {
    if (!hasNonTrivialNoSuchMethod ||
        getInstanceFieldNames().contains(name) ||
        !bindsInterfaceMember(name)) {
      return false;
    }
    final visited = <InterpretedClass>{};
    final queue = <InterpretedClass>[this];
    while (queue.isNotEmpty) {
      final current = queue.removeLast();
      if (!visited.add(current)) continue;
      if (current.setters.containsKey(name) ||
          current._declaresAssignableField(name)) {
        return true;
      }
      for (final bridged in current.bridgedInterfaces) {
        if (bridged.findReachableSetterAdapter(name, visitor) != null) {
          return true;
        }
      }
      queue
        ..addAll(current.mixins)
        ..addAll(current.interfaces);
      if (current.superclass case final superclass?) queue.add(superclass);
    }
    return false;
  }

  /// ghissues92: whether this class declares an instance field [name] that
  /// has a setter: neither final nor const, or `late final` without an
  /// initializer.
  bool _declaresAssignableField(String name) {
    for (final declaration in fieldDeclarations) {
      final fields = declaration.fields;
      if (declaration.isStatic || fields == null) continue;
      for (final variable in fields.variables) {
        if (variable.name?.name != name) continue;
        return (!fields.isFinal && !fields.isConst) ||
            (fields.isLate && variable.initializer == null);
      }
    }
    return false;
  }

  /// ghissues46: the bridged class (a superclass or a mixin on the chain)
  /// whose `noSuchMethod` an instance of this class answers a missing member
  /// with when no interpreted class on the chain declares one.
  BridgedClass? bridgedNoSuchMethodSource() {
    for (InterpretedClass? c = this; c != null; c = c.superclass) {
      for (final mixin in c.bridgedMixins.reversed) {
        if (mixin.methods.containsKey('noSuchMethod')) return mixin;
      }
      final bridgedSuper = c.bridgedSuperclass;
      if (bridgedSuper != null &&
          bridgedSuper.methods.containsKey('noSuchMethod')) {
        return bridgedSuper;
      }
    }
    return null;
  }

  // Finders for different member types
  InterpretedFunction? findInstanceMethod(String name) => _findInstanceMember(
    name,
    _methodResolutionCache,
    methods,
    (c) => c.findInstanceMethod(name),
    (b) => b.findInstanceMethodAdapter(name) != null,
  );

  InterpretedFunction? findInstanceGetter(String name) => _findInstanceMember(
    name,
    _getterResolutionCache,
    getters,
    (c) => c.findInstanceGetter(name),
    (b) => b.findInstanceGetterAdapter(name) != null,
  );

  InterpretedFunction? findInstanceSetter(String name) => _findInstanceMember(
    name,
    _setterResolutionCache,
    setters,
    (c) => c.findInstanceSetter(name),
    (b) => b.findInstanceSetterAdapter(name) != null,
  );

  /// The member [name] an instance of this class runs: the class's own
  /// declaration, then the applied mixins (last first), then the superclass
  /// chain. ghissues92: an abstract declaration never hides a concrete one
  /// found further along (`mixin M on Base { set width(int v); }` keeps
  /// Base's setter); an abstract member is answered only when nothing
  /// implements it, and then binds as a noSuchMethod forwarder when the
  /// class has one. Null when a bridged superclass implements it - the
  /// property paths call its adapter - or nothing declares it.
  InterpretedFunction? _findInstanceMember(
    String name,
    Map<String, InterpretedFunction> cache,
    Map<String, InterpretedFunction> declared,
    InterpretedFunction? Function(InterpretedClass) inherited,
    bool Function(BridgedClass) bridgedImplements,
  ) {
    final cached = cache[name];
    if (cached != null) return cached;

    var abstractMember = declared[name];
    if (abstractMember != null && !abstractMember.isAbstract) {
      return cache[name] = abstractMember;
    }
    for (var i = mixins.length - 1; i >= 0; i--) {
      final mixinMember = inherited(mixins[i]);
      if (mixinMember == null) continue;
      if (!mixinMember.isAbstract) return cache[name] = mixinMember;
      abstractMember ??= mixinMember;
    }
    if (superclass case final superclass?) {
      final superMember = inherited(superclass);
      if (superMember != null && !superMember.isAbstract) {
        return cache[name] = superMember;
      }
      abstractMember ??= superMember;
    } else if (bridgedSuperclass case final bridged?
        when bridgedImplements(bridged)) {
      return null;
    }
    if (abstractMember == null) return null;
    return cache[name] = abstractMember;
  }

  InterpretedFunction? findStaticMethod(String name) => staticMethods[name];
  InterpretedFunction? findStaticGetter(String name) => staticGetters[name];
  InterpretedFunction? findStaticSetter(String name) => staticSetters[name];

  // Find operator methods (supports inheritance)
  InterpretedFunction? findOperator(String operatorSymbol) {
    final cached = _operatorResolutionCache[operatorSymbol];
    if (cached != null) return cached;

    final local = operators[operatorSymbol];
    if (local != null) return _operatorResolutionCache[operatorSymbol] = local;

    // Check applied mixins in reverse order
    for (int i = mixins.length - 1; i >= 0; i--) {
      final mixinOperator = mixins[i].findOperator(operatorSymbol);
      if (mixinOperator != null) {
        return _operatorResolutionCache[operatorSymbol] = mixinOperator;
      }
    }

    if (superclass != null) {
      final superOperator = superclass!.findOperator(operatorSymbol);
      if (superOperator != null) {
        return _operatorResolutionCache[operatorSymbol] = superOperator;
      }
      return null;
    }

    return null;
  }

  InterpretedFunction? findConstructor(String name) {
    // Constructors are defined directly on the class, not inherited
    // from standard superclasses. Check bridged superclass ONLY if no constructor
    // is found locally.
    if (constructors.containsKey(name)) {
      return constructors[name];
    }

    return null;
  }

  // Get/Set static field values (no change needed here)
  Object? getStaticField(String name) {
    if (staticFields.containsKey(name)) {
      final fieldValue = staticFields[name];
      if (fieldValue is LateVariable) {
        // Return the value of the late variable (will initialize if needed)
        return fieldValue.value;
      }
      return fieldValue;
    }
    throw RuntimeD4rtException.resolutionFailure(
      "Undefined static field '$name' on class '$this.name'.",
    );
  }

  void setStaticField(String name, Object? value) {
    if (staticFields.containsKey(name)) {
      final fieldValue = staticFields[name];
      if (fieldValue is LateVariable) {
        // Assign to the late variable
        fieldValue.assign(value);
        return;
      }
    }
    // Check if field exists? Dart allows adding fields implicitly usually,
    // but for static maybe we should be stricter? For now, allow setting.
    staticFields[name] = value;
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

    if (bound.name == 'String') {
      // Check if the type is String
      if (typeArg is BridgedClass) {
        return typeArg.nativeType == String;
      }
      return typeArg.name == 'String';
    }

    if (bound.name == 'Comparable') {
      // Check if the type implements Comparable
      // Bug-97 FIX: num also implements Comparable<num>
      if (typeArg is BridgedClass) {
        try {
          // Basic check for common comparable types
          return typeArg.nativeType == String ||
              typeArg.nativeType == int ||
              typeArg.nativeType == double ||
              typeArg.nativeType == num ||
              typeArg.nativeType == DateTime;
        } catch (e) {
          return false;
        }
      }
      // G-DOV-9 FIX: Also check InterpretedClass interfaces for Comparable
      if (typeArg is InterpretedClass) {
        // Check directly implemented interfaces (InterpretedClass)
        for (final iface in typeArg.interfaces) {
          if (iface.name == 'Comparable') return true;
        }
        // Check bridged interfaces (e.g., Comparable from Dart core)
        for (final iface in typeArg.bridgedInterfaces) {
          if (iface.name == 'Comparable') return true;
        }
        // Also check the superclass chain for Comparable interface
        InterpretedClass? current = typeArg.superclass;
        while (current != null) {
          for (final iface in current.interfaces) {
            if (iface.name == 'Comparable') return true;
          }
          for (final iface in current.bridgedInterfaces) {
            if (iface.name == 'Comparable') return true;
          }
          current = current.superclass;
        }
      }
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
          "[InterpretedClass._checkTypeSatisfiesBound] Error checking subtype relationship: $e",
        );
      }
      // If we can't determine the relationship, default to false for strict validation
      return false;
    }
  }

  List<RuntimeType> _getValidatedTypeArguments(
    List<RuntimeType>? providedTypeArguments,
  ) {
    List<RuntimeType> effective;
    if (providedTypeArguments == null || providedTypeArguments.isEmpty) {
      // SCF27: no type argument was WRITTEN (`Box(3)`), and a class type
      // argument is not inferred here, so each parameter is `dynamic` — the
      // interpreter's "unknown", not a claim that the argument is `Object`.
      // Measuring an unknown against a bound refused every construction of a
      // bounded class that did not spell its argument out, so the bound check
      // below is for WRITTEN arguments only: `Box<String>('a')` and
      // `Box<dynamic>(3)` are still checked and still refused. A bounded
      // generic FUNCTION already behaves this way — an unwritten argument
      // there is not checked either.
      return List.generate(
        typeParameterNames.length,
        (_) => _markUnwritten(BridgedClass(nativeType: Object, name: 'dynamic')),
      );
    } else if (providedTypeArguments.length != typeParameterNames.length) {
      throw RuntimeD4rtException(
        "Class '$name' requires ${typeParameterNames.length} type argument(s), but ${providedTypeArguments.length} were provided.",
      );
    } else {
      effective = providedTypeArguments;
    }

    // Validate bounds
    for (int i = 0; i < effective.length; i++) {
      final typeArg = effective[i];
      final paramName = typeParameterNames[i];
      final bound = typeParameterBounds[paramName];
      if (bound != null) {
        bool satisfiesBound = _checkTypeSatisfiesBound(typeArg, bound);
        if (!satisfiesBound) {
          throw RuntimeD4rtException(
            "Type argument '${typeArg.name}' for type parameter '$paramName' does not satisfy bound '${bound.name}' in class '$name'",
          );
        }
      }
    }
    return effective;
  }

  // Helper to create instance and run field initializers
  InterpretedInstance createAndInitializeInstance(
    InterpreterVisitor visitor,
    List<RuntimeType>? typeArguments,
  ) {
    // Prevent direct instantiation of abstract classes
    if (isAbstract) {
      throw RuntimeD4rtException("Cannot instantiate abstract class '$name'.");
    }

    // Get validated effective type arguments
    final effectiveTypeArgs = _getValidatedTypeArguments(typeArguments);

    // 1. Create the instance with a link to the class
    final instance = InterpretedInstance(
      this,
      typeArguments: effectiveTypeArgs,
    ); // Pass only the class

    // Use the environment where the class was defined as the outer scope
    // for evaluating initializers. We need to traverse the hierarchy.
    final originalVisitorEnv = visitor.environment;

    // Traverse the class hierarchy from top (Object/superclass) down to this class
    List<InterpretedClass> hierarchy = [];
    InterpretedClass? current = this;
    while (current != null) {
      hierarchy.insert(0, current); // Insert at beginning to get top-down order
      current = current.superclass;
    }

    // Initialize fields for each class in the hierarchy
    for (final klassInHierarchy in hierarchy) {
      // Create a temporary environment for this specific class's initializers,
      // enclosing the environment where *that* class was defined.
      final fieldInitEnv = Environment(
        enclosing: klassInHierarchy.classDefinitionEnvironment,
      );
      fieldInitEnv.define('this', instance); // Define 'this' for initializers

      try {
        visitor.environment =
            fieldInitEnv; // Set visitor env for this class's initializers

        // Initialize fields declared IN THIS CLASS
        for (final fieldDecl in klassInHierarchy.fieldDeclarations) {
          if (!fieldDecl.isStatic) {
            for (final variable in fieldDecl.fields?.variables ?? []) {
              final fieldName = variable.name?.name ?? '';
              final isLate = fieldDecl.fields?.isLate ?? false;
              final isFinal = fieldDecl.fields?.isFinal ?? false;

              // ghissues32: an `int` bound to a `double` field widens.
              final declaredDouble = ResolvedBinding.declaresDouble(
                fieldDecl.fields?.type,
              );

              if (isLate) {
                // Handle late instance field
                if (variable.initializer != null) {
                  // Late instance field with lazy initializer
                  final lateVar = LateVariable(fieldName, () {
                    // Create a closure that will evaluate the initializer when accessed
                    final savedEnv = visitor.environment;
                    try {
                      visitor.environment = fieldInitEnv;
                      return variable.initializer!.accept<Object?>(visitor);
                    } finally {
                      visitor.environment = savedEnv;
                    }
                  }, isFinal: isFinal, declaredDouble: declaredDouble);
                  instance._fields[fieldName] = lateVar;
                  if (Logger.isDebug) {
                    Logger.debug(
                      "[Instance Init] Defined late instance field '$fieldName' with lazy initializer.",
                    );
                  }
                } else {
                  // Late instance field without initializer
                  final lateVar = LateVariable(
                    fieldName,
                    null,
                    isFinal: isFinal,
                    declaredDouble: declaredDouble,
                  );
                  instance._fields[fieldName] = lateVar;
                  if (Logger.isDebug) {
                    Logger.debug(
                      "[Instance Init] Defined late instance field '$fieldName' without initializer.",
                    );
                  }
                }
              } else {
                // Regular field handling
                if (variable.initializer != null) {
                  final value = variable.initializer!.accept<Object?>(visitor);
                  // Directly set the field on the instance map
                  instance._fields[fieldName] = ResolvedBinding.fieldValue(
                    fieldDecl.fields?.type,
                    value,
                  );
                } else {
                  // Ensure field exists even without initializer (Dart default is null)
                  instance._fields.putIfAbsent(fieldName, () => null);
                }
              }
            }
          }
        }

        // Initialize fields from MIXINS applied to this class
        // Iterate in application order (0 to n-1) so later mixins overwrite earlier ones
        for (final mixin in klassInHierarchy.mixins) {
          // Each mixin's field initializers run in the mixin's definition environment
          // with 'this' bound to the instance being created.
          final mixinFieldInitEnv = Environment(
            enclosing: mixin.classDefinitionEnvironment,
          );
          mixinFieldInitEnv.define('this', instance);

          // Temporarily set visitor environment for this mixin's initializers
          final originalEnvBeforeMixin = visitor.environment;
          try {
            visitor.environment = mixinFieldInitEnv;
            for (final fieldDecl in mixin.fieldDeclarations) {
              if (!fieldDecl.isStatic) {
                for (final variable in fieldDecl.fields?.variables ?? []) {
                  final fieldName = variable.name?.name ?? '';
                  if (variable.initializer != null) {
                    final value = variable.initializer!.accept<Object?>(
                      visitor,
                    );
                    // Set (or overwrite) the field on the instance;
                    // ghissues32: an `int` bound to a `double` field widens.
                    instance._fields[fieldName] = ResolvedBinding.fieldValue(
                      fieldDecl.fields?.type,
                      value,
                    );
                    if (Logger.isDebug) {
                      Logger.debug(
                        "[Instance Init] Initialized mixin field '${klassInHierarchy.name}.$fieldName' from mixin '${mixin.name}' with value: $value",
                      );
                    }
                  } else {
                    // Ensure field exists even if not initialized (Dart default is null)
                    // Only set null if field wasn't already set by class or previous mixin
                    instance._fields.putIfAbsent(fieldName, () {
                      if (Logger.isDebug) {
                        Logger.debug(
                          "[Instance Init] Initialized mixin field '${klassInHierarchy.name}.$fieldName' from mixin '${mixin.name}' to null (default)",
                        );
                      }
                      return null;
                    });
                  }
                }
              }
            }
          } finally {
            // Restore visitor environment after this mixin's initializers
            visitor.environment = originalEnvBeforeMixin;
          }
        }
      } finally {
        // Restore visitor environment after this class's initializers
        visitor.environment = originalVisitorEnv;
      }
    }

    // Instance fields from class hierarchy AND mixins should now be initialized.
    if (Logger.isDebug) {
      Logger.debug(
        "[Instance Init] Finished instance initialization for '$name'. Fields: ${instance._fields}",
      );
    }

    return instance;
  }

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    // OPEN B.1 — if the unnamed constructor is a factory, dispatch to it
    // directly. A factory must not pre-create an instance of (possibly
    // abstract) this class; it creates and returns its own instance, which is
    // how redirecting factories (`factory X() = Y`) reach the subclass.
    final unnamedConstructor = findConstructor('');
    if (unnamedConstructor != null && unnamedConstructor.isFactory) {
      return unnamedConstructor.call(
        visitor,
        positionalArguments,
        namedArguments,
        typeArguments,
      );
    }

    // 1. Create and initialize instance using the new helper
    final instance = createAndInitializeInstance(visitor, typeArguments);

    // 2. Find the UNNAMED constructor
    var constructor = unnamedConstructor; // Look for the default constructor

    // RC-4: If no unnamed constructor found but the class has exactly one
    // constructor (named), use it as fallback. This handles cases like
    // private classes with only a named const constructor (e.g.,
    // _ThemePreset({required this.id, ...})) that are called dynamically.
    if (constructor == null && constructors.length == 1) {
      constructor = constructors.values.first;
      if (Logger.isDebug) {
        Logger.debug(
          "[Instance Init] No unnamed constructor for '$name', falling back to sole constructor '${constructors.keys.first}'",
        );
      }
    }

    // 3. Call constructor if found, binding 'this' (which is the instance)
    if (constructor != null) {
      try {
        // The constructor function already has the class closure.
        // Binding it adds 'this' to a new environment enclosing the class closure.
        // Parameter evaluation and body execution will happen in environments
        // enclosing this bound environment.
        final boundConstructor = constructor.bind(instance);
        // Pass initializers to call?
        boundConstructor.call(
          visitor,
          positionalArguments,
          namedArguments,
          typeArguments,
        );
      } on RuntimeD4rtException catch (e) {
        // SCD34: carry the preserved trace across the re-wrap. This clause is
        // what the bridged-super-constructor path actually returns to the
        // script, so dropping the trace here undoes the forwarding done at
        // the site that raised it. The *value* is deliberately not carried:
        // that would change which type a script's `on` clause matches.
        throw RuntimeD4rtException(
          "Error during constructor execution for class '$name': ${e.message}",
          originalStackTrace: e.originalStackTrace,
          originalException: e.originalException,
        );
      }
    } else {
      // No explicit constructor found. Check arity for default constructor.
      if (positionalArguments.isNotEmpty || (namedArguments.isNotEmpty)) {
        throw RuntimeD4rtException(
          "Class '$name' does not have an unnamed constructor that accepts arguments.",
        );
      }
      // If no constructor and no args passed, it's okay (implicit default constructor).
      // However, we STILL need to call the superclass's default constructor if one exists.
      if (superclass != null) {
        final defaultSuperConstructor = superclass!.findConstructor('');
        if (defaultSuperConstructor != null) {
          if (Logger.isDebug) {
            Logger.debug(
              "[Instance Init] Calling implicit super() for class '$name' with no explicit constructor",
            );
          }
          // Call the default super constructor, bound to the instance
          defaultSuperConstructor.bind(instance).call(visitor, [], {});
        }
        // If superclass has no explicit constructor either, that's fine -
        // the superclass's createAndInitializeInstance will handle field initialization.
        // No error needed here.
      }

      // RC-5 Path B: Also check for bridged superclass when no explicit constructor.
      // When an interpreted class extends a bridged class (e.g., CounterNotifier
      // extends ChangeNotifier) and has no explicit constructor, the bridged
      // superclass's default constructor must still be called to initialize
      // the native super object (bridgedSuperObject).
      if (bridgedSuperclass != null && instance.bridgedSuperObject == null) {
        final defaultBridgedCtor = bridgedSuperclass!.findConstructorAdapter(
          '',
        );
        if (defaultBridgedCtor != null) {
          if (Logger.isDebug) {
            Logger.debug(
              "[Instance Init] Calling implicit bridged super() for class '$name' (bridged super: ${bridgedSuperclass!.name})",
            );
          }
          try {
            final nativeSuperObject = defaultBridgedCtor(visitor, [], {});
            instance.bridgedSuperObject = nativeSuperObject;
          } catch (e) {
            Logger.error(
              "[Instance Init] Error during implicit bridged super() for '$name': $e",
            );
          }
        }
      }
    }

    // Field initializers from constructor list (e.g., : this.x = y) need separate handling.
    // This should happen *after* field initializers above but *before* constructor body.
    // This logic needs to be added to InterpretedFunction.call for constructors.

    // 4. Return the initialized instance
    return instance;
  }

  @override
  int get arity {
    // Arity of the default (unnamed) constructor
    final constructor = findConstructor('');
    return constructor?.arity ??
        0; // Default constructor has arity 0 if not defined
  }

  /// Returns a map of all abstract members (methods, getters, setters)
  /// inherited from superclasses.
  /// The key is the member name, the value is the abstract InterpretedFunction.
  Map<String, InterpretedFunction> getAbstractInheritedMembers() {
    final abstractMembers = <String, InterpretedFunction>{};
    InterpretedClass? current = superclass;
    while (current != null) {
      // Add abstract members from the current superclass, potentially overwriting
      // less specific ones from further up the chain (though Dart disallows this scenario statically).
      current.methods.forEach((name, func) {
        if (func.isAbstract) {
          abstractMembers.putIfAbsent(name, () => func);
        }
      });
      current.getters.forEach((name, func) {
        if (func.isAbstract) {
          abstractMembers.putIfAbsent(name, () => func);
        }
      });
      current.setters.forEach((name, func) {
        if (func.isAbstract) {
          abstractMembers.putIfAbsent(name, () => func);
        }
      });
      current = current.superclass;
    }
    return abstractMembers;
  }

  /// Returns a map of all concrete instance members (methods, getters, setters)
  /// defined directly in this class AND in applied mixins.
  /// The key is the member name, the value is the concrete InterpretedFunction.
  /// Also includes instance fields (which implicitly provide getters).
  Map<String, InterpretedFunction> getConcreteMembers() {
    final concreteMembers = <String, InterpretedFunction>{};

    // Include concrete members from applied mixins (in order of application)
    for (final mixin in mixins) {
      mixin.methods.forEach((name, func) {
        if (!func.isAbstract) {
          concreteMembers[name] = func;
        }
      });
      mixin.getters.forEach((name, func) {
        if (!func.isAbstract) {
          concreteMembers[name] = func;
        }
      });
      mixin.setters.forEach((name, func) {
        if (!func.isAbstract) {
          concreteMembers[name] = func;
        }
      });
    }

    // Include concrete members from this class (override mixin members if same name)
    methods.forEach((name, func) {
      if (!func.isAbstract) {
        concreteMembers[name] = func;
      }
    });
    getters.forEach((name, func) {
      if (!func.isAbstract) {
        concreteMembers[name] = func;
      }
    });
    setters.forEach((name, func) {
      if (!func.isAbstract) {
        concreteMembers[name] = func;
      }
    });
    return concreteMembers;
  }

  /// Returns a set of all instance field names in this class and its superclass chain.
  /// Fields implicitly provide getters (and setters for non-final fields).
  /// G-DOV2-6 FIX: Walk the superclass chain to find fields from parent classes.
  Set<String> getInstanceFieldNames() {
    final fieldNames = <String>{};
    InterpretedClass? current = this;
    while (current != null) {
      // Include fields from the current class
      for (final fieldDecl in current.fieldDeclarations) {
        if (!fieldDecl.isStatic) {
          for (final variable in fieldDecl.fields?.variables ?? []) {
            fieldNames.add(variable.name?.name ?? '');
          }
        }
      }
      // Also include fields from mixins at this level
      for (final mixin in current.mixins) {
        for (final fieldDecl in mixin.fieldDeclarations) {
          if (!fieldDecl.isStatic) {
            for (final variable in fieldDecl.fields?.variables ?? []) {
              fieldNames.add(variable.name?.name ?? '');
            }
          }
        }
      }
      // Move up the superclass chain
      current = current.superclass;
    }
    return fieldNames;
  }

  /// Returns a map representing all members required by the interfaces implemented
  /// by this class and its superclasses, including those from super-interfaces.
  /// Key: member name, Value: String indicating type ('method', 'getter', 'setter')
  /// ghissues71: whether the interface member [name] binds this class. A
  /// library's `_` members are private to it, so they are part of the
  /// interface only for a class of the same library: string_scanner's
  /// `SpanScanner implements LineScanner` need not implement LineScanner's
  /// `_adjustLineAndColumn`. A public name always binds. The library is the
  /// environment a class was declared in, which its library's parts share.
  bool bindsInterfaceMember(String name) {
    if (!name.startsWith('_')) return true;
    final visited = <InterpretedClass>{};
    final queue = <InterpretedClass>[...interfaces];
    for (
      var current = superclass;
      current != null;
      current = current.superclass
    ) {
      queue.add(current);
    }
    while (queue.isNotEmpty) {
      final current = queue.removeAt(0);
      if (!visited.add(current)) continue;
      if (identical(
            current.classDefinitionEnvironment,
            classDefinitionEnvironment,
          ) &&
          (current.methods.containsKey(name) ||
              current.getters.containsKey(name) ||
              current.setters.containsKey(name))) {
        return true;
      }
      queue.addAll(current.interfaces);
    }
    return false;
  }

  Map<String, String> getAllInterfaceMembers() {
    final requiredMembers = <String, String>{};
    final Set<InterpretedClass> visited = {}; // To avoid cycles/redundancy
    final List<InterpretedClass> queue = [];

    // Start with directly implemented interfaces
    queue.addAll(interfaces);
    // Also consider interfaces/abstract members from superclasses
    var currentSuper = superclass;
    while (currentSuper != null) {
      queue.add(
        currentSuper,
      ); // Add superclass to check its interfaces/abstract members
      currentSuper = currentSuper.superclass;
    }

    while (queue.isNotEmpty) {
      final currentClass = queue.removeAt(0);

      if (!visited.add(currentClass)) {
        continue; // Already processed this class/interface
      }

      // Add members defined directly in this interface/class
      // We only care about the *signature* required, not the implementation.
      // Note: Static members are NOT part of the interface contract.
      currentClass.methods.forEach((name, func) {
        // Abstract methods from superclasses also count as required signatures
        requiredMembers.putIfAbsent(
          name,
          () => func.isAbstract ? 'method' : 'method',
        );
      });
      currentClass.getters.forEach((name, func) {
        requiredMembers.putIfAbsent(
          name,
          () => func.isAbstract ? 'getter' : 'getter',
        );
      });
      currentClass.setters.forEach((name, func) {
        requiredMembers.putIfAbsent(
          name,
          () => func.isAbstract ? 'setter' : 'setter',
        );
      });

      // Add interfaces implemented by this class to the queue
      queue.addAll(currentClass.interfaces);
      // Also add its superclass to the queue (if not already visited)
      if (currentClass.superclass != null &&
          !visited.contains(currentClass.superclass)) {
        // No, superclass was added initially. We traverse the interface graph here.
        // We need to get members from the superclass chain separately potentially.
        // Let's reconsider. The check needs *all* members required by interfaces
        // AND *all* abstract members from superclasses.
      }
    }

    // Re-think: The above mixes inherited abstract members and interface members.
    // Let's separate concerns.
    // 1. Get all members required ONLY by interfaces.
    // 2. Get all abstract members inherited via `extends` (already done).
    // 3. The class needs to satisfy BOTH.

    final requiredInterfaceMembers = <String, String>{};
    final Set<InterpretedClass> visitedInterfaces = {};
    final List<InterpretedClass> interfaceQueue = [];
    interfaceQueue.addAll(interfaces);

    // Add interfaces from superclasses as well
    currentSuper = superclass;
    while (currentSuper != null) {
      interfaceQueue.addAll(currentSuper.interfaces);
      currentSuper = currentSuper.superclass;
    }

    while (interfaceQueue.isNotEmpty) {
      final currentInterface = interfaceQueue.removeAt(0);
      if (!visitedInterfaces.add(currentInterface)) {
        continue;
      }

      // Add members from the current interface
      currentInterface.methods.forEach((name, func) {
        requiredInterfaceMembers.putIfAbsent(name, () => 'method');
      });
      currentInterface.getters.forEach((name, func) {
        requiredInterfaceMembers.putIfAbsent(name, () => 'getter');
      });
      currentInterface.setters.forEach((name, func) {
        requiredInterfaceMembers.putIfAbsent(name, () => 'setter');
      });

      // Add its super-interfaces to the queue
      interfaceQueue.addAll(currentInterface.interfaces);
      // IMPORTANT: Also add the interface's OWN superclass to the queue,
      // as the implementing class must satisfy members from the entire hierarchy.
      if (currentInterface.superclass != null) {
        interfaceQueue.add(currentInterface.superclass!); // Non-null asserted
      }
    }

    return requiredInterfaceMembers;
  }

  /// The members every class has from `Object`.
  static const Set<String> objectMemberNames = {
    'toString',
    'hashCode',
    '==',
    'noSuchMethod',
    'runtimeType',
  };

  /// ghissues77: whether this class has [name] without declaring it - from
  /// `Object` (an interface that declares `toString` concretely, package
  /// collection's `DelegatingSet`, asks nothing of an implementing class),
  /// or from a bridged superclass or mixin ([bridgedProvides]).
  bool providesMember(String name, InterpreterVisitor? visitor) =>
      objectMemberNames.contains(name) || bridgedProvides(name, visitor);

  /// ghissues77: whether a bridged superclass or bridged mixin on this
  /// class's chain provides the member [name] (with the bridge's registered
  /// supertypes): package collection's
  /// `EmptyUnmodifiableSet extends IterableBase<E> ... implements UnmodifiableSetView<E>`
  /// gets `map` and the rest of the interface from `IterableBase`.
  bool bridgedProvides(String name, InterpreterVisitor? visitor) {
    for (InterpretedClass? c = this; c != null; c = c.superclass) {
      for (final bridged in [?c.bridgedSuperclass, ...c.bridgedMixins]) {
        if (bridged.findReachableMethodAdapter(name, visitor) != null ||
            bridged.findReachableGetterAdapter(name, visitor) != null ||
            bridged.findReachableSetterAdapter(name, visitor) != null) {
          return true;
        }
      }
    }
    return false;
  }

  /// Returns a map of all concrete instance members (methods, getters, setters)
  /// available on this class, including those inherited via the `extends` chain.
  /// Key: member name, Value: the concrete InterpretedFunction.
  Map<String, InterpretedFunction> getAllConcreteMembers() {
    final concreteMembers = <String, InterpretedFunction>{};
    InterpretedClass? current = this;
    while (current != null) {
      // G-DOV-6/7 FIX: Also include concrete members from mixins at each level
      for (final mixin in current.mixins) {
        mixin.methods.forEach((name, func) {
          if (!func.isAbstract) {
            concreteMembers.putIfAbsent(name, () => func);
          }
        });
        mixin.getters.forEach((name, func) {
          if (!func.isAbstract) {
            concreteMembers.putIfAbsent(name, () => func);
          }
        });
        mixin.setters.forEach((name, func) {
          if (!func.isAbstract) {
            concreteMembers.putIfAbsent(name, () => func);
          }
        });
      }
      // Add concrete members from the current class, avoiding overwrites from subclasses
      current.methods.forEach((name, func) {
        if (!func.isAbstract) {
          concreteMembers.putIfAbsent(name, () => func);
        }
      });
      current.getters.forEach((name, func) {
        if (!func.isAbstract) {
          concreteMembers.putIfAbsent(name, () => func);
        }
      });
      current.setters.forEach((name, func) {
        if (!func.isAbstract) {
          concreteMembers.putIfAbsent(name, () => func);
        }
      });
      current = current.superclass;
    }
    return concreteMembers;
  }

  /// Whether this class is a subtype of [other]: [other] itself, or a type
  /// reached through `extends`, `with` or `implements`, at any depth.
  ///
  /// GitHub #7: one walk over the whole interpreted supertype graph —
  /// [superclass], [mixins] and [interfaces] — each class visited once, so a
  /// cyclic graph (Dart rejects one; this interpreter does not) ends. Against a
  /// bridged [other], every bridged supertype a visited class names
  /// ([bridgedSuperclass], [bridgedMixins], [bridgedInterfaces]) is asked
  /// [BridgedClass.isSubtypeOf], which knows native identity and the
  /// registered hierarchy. The walk used to stop at the superclass chain and
  /// its mixins, so `class C implements I` with `abstract class I implements
  /// Shape` was not a `Shape`; and it accepted a bridged supertype whose NAME
  /// matched, so a class implementing one library's `Token` passed for an
  /// unrelated `Token` bridged over another native type. Names are never
  /// compared.
  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (other is! InterpretedClass && other is! BridgedClass) return false;
    final visited = HashSet<InterpretedClass>.identity();
    final pending = <InterpretedClass>[this];
    while (pending.isNotEmpty) {
      final klass = pending.removeLast();
      if (!visited.add(klass)) continue;
      if (identical(klass, other)) return true;
      if (other is BridgedClass) {
        for (final bridged in [
          ?klass.bridgedSuperclass,
          ...klass.bridgedMixins,
          ...klass.bridgedInterfaces,
        ]) {
          if (identical(bridged, other) || bridged.isSubtypeOf(other)) {
            return true;
          }
        }
      }
      pending
        ..addAll(klass.interfaces)
        ..addAll(klass.mixins);
      if (klass.superclass case final superclass?) pending.add(superclass);
    }
    return false;
  }
}

/// Re-entry guard shared by every `toString()` that dispatches to interpreted
/// code.
///
/// A script's `toString` can reach the same value again — most simply by
/// interpolating a native container that holds it. Identity-keyed rather than
/// `==`-keyed because a script may override `==` too, and asking a possibly
/// broken `==` while rendering a possibly broken `toString` is how one defect
/// becomes two.
///
/// ONE SET FOR ALL THREE TYPES, not one per class. A cycle can run through
/// them — an enum value whose `toString` interpolates an instance whose
/// `toString` interpolates the enum value — and three separate guards would
/// each see a first visit and none would break it.
final Set<Object> _renderingToString = Set<Object>.identity();

/// Calls an interpreted `toString` and returns what it produced, unwrapping
/// the `ReturnException` a block-bodied one throws.
///
/// The STRICT half: nothing is caught, so a throwing `toString` propagates and
/// `toString() => '$this'` overflows the stack. That is Dart's behaviour and it
/// is what [InterpreterVisitor.stringify] needs, because stringify renders
/// interpolation INSIDE a script. [renderInterpretedToString] wraps this for
/// the host-facing path, which needs the opposite.
Object? callInterpretedToString(
  InterpretedFunction method,
  RuntimeValue target,
  InterpreterVisitor visitor,
) {
  try {
    return method
        .bind(target)
        .call(visitor, const <Object?>[], const <String, Object?>{});
  } on ReturnException catch (e) {
    return e.value;
  }
}

/// Dispatches to a script's `toString()` when there is one, and falls back to
/// [fallback] otherwise.
///
/// SCD72 wrote this for `InterpretedInstance` and SCE116 shared it with
/// `InterpretedEnumValue` and `InterpretedExtensionTypeInstance`, which had the
/// same defect in the same file. Every line is here for a measured reason and
/// the reasons apply unchanged to all three; a third and fourth copy would have
/// been three and four places for the next correction to land in.
///
/// THIS FUNCTION DOES NOT THROW FOR ANYTHING RECOVERABLE, and that is a
/// deliberate divergence from [callInterpretedToString], which is what
/// `stringify` uses and must keep Dart's semantics. This is the one HOST code
/// reaches, including an `onUncaughtError` hook whose first act is to log the
/// error. A second exception raised while reporting the first is worse than an
/// imperfect string, which is the same reasoning behind the SDK's own
/// `Error.safeToString`.
///
/// `StackOverflowError` AND `OutOfMemoryError` ARE RETHROWN, and the reason is
/// measured rather than principled. SCD72's first draft caught everything, and
/// a pair of mutually-interpolating objects (`A.toString() => 'A:$b'`,
/// `B.toString() => 'B:$a'`) stopped raising `StackOverflowError` and started
/// HANGING: the overflow unwound into this catch, the fallback was returned,
/// the caller resumed on a stack that was still full, and it overflowed again —
/// forever. Swallowing an unrecoverable VM error turns a fast crash into a
/// livelock, which is the one outcome worse than the exception. Those two
/// propagate; everything a script can actually do is caught.
///
/// [fallback] is a callback rather than a string because computing it can
/// itself be work — an extension type's is its representation's own
/// `toString()` — and the override path must not pay for it.
String renderInterpretedToString({
  required RuntimeValue target,
  required InterpretedFunction? method,
  required InterpreterVisitor? visitor,
  required String Function() fallback,
}) {
  if (method == null) return fallback();
  // No visitor means no way to run interpreted code. It is stored on the
  // declaring TYPE rather than taken from the ambient `D4.activeVisitor`,
  // which SCD72 measured to be null inside an `onUncaughtError` hook.
  if (visitor == null) return fallback();
  if (!_renderingToString.add(target)) return fallback();
  try {
    final result = callInterpretedToString(method, target, visitor);
    if (result is String) return result;
    if (result == null) return fallback();
    return result.toString();
  } on StackOverflowError {
    rethrow;
  } on OutOfMemoryError {
    rethrow;
  } catch (_) {
    // Everything else: a script `toString` that throws, a bridge failure deep
    // inside it, a cycle this guard did not see. All of it degrades to the
    // fallback rather than escaping into whatever the host was doing.
    return fallback();
  } finally {
    _renderingToString.remove(target);
  }
}

/// Represents an instance of an InterpretedClass at runtime.
class InterpretedInstance implements RuntimeValue {
  final InterpretedClass klass;
  // Fields are stored here, mapping name to value
  final Map<String, Object?> _fields = {};

  /// The native object created by a bridged superclass constructor.
  ///
  /// SCF31: setting it records the pair, so a native object handed back by
  /// framework code can be recognised as this instance — see
  /// [D4.ownerOfSuperObject]. Recorded here rather than where the object
  /// crosses out, because it can come back through a path that never sent it.
  Object? get bridgedSuperObject => _bridgedSuperObject;
  set bridgedSuperObject(Object? value) {
    _bridgedSuperObject = value;
    if (value != null) D4.registerInterpretedForNative(value, this);
  }

  Object? _bridgedSuperObject;

  /// The stack trace recorded when this instance was first thrown, for an
  /// instance whose bridged super-object is an [Error] (SCF39).
  ///
  /// Dart sets `Error.stackTrace` on the first throw. The native super-object
  /// is never thrown — the interpreter throws this instance — and its
  /// `stackTrace` cannot be assigned, so the record lives here and the
  /// `stackTrace` read answers it when the native one is null.
  StackTrace? thrownStackTrace;

  /// Records [thrownStackTrace] if this is the first throw of an instance
  /// extending [Error]; a later throw keeps the first, as Dart does.
  void recordThrowIfError(StackTrace stackTrace) {
    if (_bridgedSuperObject is Error) thrownStackTrace ??= stackTrace;
  }

  /// Whether [native]'s `toString` is `Object`'s own, unoverridden answer.
  ///
  /// A bridged super-object that does not override `toString` — a plain
  /// `Error` — renders as `Instance of 'Error'`, describing the NATIVE class.
  /// Dart's default names the runtime class, which is the interpreted one, so
  /// that answer must not reach the script (SCF39).
  static bool _isObjectDefaultToString(Object native) =>
      native.toString() == "Instance of '${native.runtimeType}'";

  /// This instance's own default rendering when [native] — its bridged
  /// super-object or proxy — answers `Object`'s default `toString`, and null
  /// when [native] overrides it (`ArgumentError`'s message is a real answer).
  ///
  /// The one place the rule lives: a member read, `super.toString()` and
  /// interpolation all ask it (SCF39).
  String? defaultToStringOver(Object native) =>
      _isObjectDefaultToString(native) ? _diagnosticString : null;

  /// What an instance with no script `toString` renders as. An `Error`
  /// subclass answers its native super-object's `toString` when that is a
  /// real override (`ArgumentError`, `StateError`), as the inherited member
  /// does in Dart; otherwise the interpreter's default. ghissues71: so does a
  /// subclass of a bridged map or iterable (path's `PathMap extends MapView`
  /// prints its entries).
  String get _defaultString {
    final native = collectionShape(null);
    if (native != null &&
        (native is Error || native is Map || native is Iterable)) {
      return defaultToStringOver(native) ?? native.toString();
    }
    return _diagnosticString;
  }

  // Store a native proxy that wraps this instance (e.g., _InterpretedTickerProviderState).
  // Used by extractBridgedArg to return the proxy when the target type matches,
  // instead of creating a new delegation wrapper.
  Object? nativeProxy;

  /// The native object a member inherited from the bridged class
  /// [bridgedTypeName] runs on: the native super-object, else the native
  /// proxy, else a receiver proxy for that class ([D4.markProxyIsReceiver],
  /// ghissues25). Null when there is none.
  Object? nativeReceiverFor(
    String bridgedTypeName,
    InterpreterVisitor? visitor,
  ) =>
      bridgedSuperObject ??
      nativeProxy ??
      _receiverProxyFor(bridgedTypeName, visitor);

  /// ghissues77: the native object that gives this instance its shape - the
  /// native super-object, else the receiver proxy of a `dart:collection`
  /// base or `Iterable` on its class chain (an `IterableBase` subclass is
  /// read, printed and `is`-checked as the iterable its proxy is). Null when
  /// it has neither.
  Object? collectionShape(InterpreterVisitor? visitor) {
    final native = _bridgedSuperObject;
    if (native != null) return native;
    final seen = <InterpretedClass>{};
    Object? walk(InterpretedClass? c) {
      if (c == null || !seen.add(c)) return null;
      for (final bridged in [?c.bridgedSuperclass, ...c.bridgedMixins]) {
        final receiver = _receiverProxyFor(bridged.name, visitor);
        if (receiver is Iterable || receiver is Map) return receiver;
      }
      for (final mixin in c.mixins) {
        final found = walk(mixin);
        if (found != null) return found;
      }
      return walk(c.superclass);
    }

    return walk(klass);
  }

  /// ghissues77: the receiver proxy, created with [visitor], else the
  /// visitor that declared the class, else the active one - a member lookup
  /// made without a visitor (`l..add(1)`) still reaches it.
  Object? _receiverProxyFor(String bridgedTypeName, InterpreterVisitor? visitor) {
    final effective = visitor ?? klass.declaringVisitor ?? D4.activeVisitor;
    return effective == null
        ? null
        : D4.receiverProxyFor(bridgedTypeName, this, effective);
  }

  /// ghissues46: answers [invocation] - a member this instance's class does
  /// not have - with its `noSuchMethod`: an interpreted one, else the one a
  /// bridged superclass or mixin declares, run on the native object. Returns
  /// [noNoSuchMethod] when the class has neither (Object's noSuchMethod: the
  /// caller reports the miss).
  Object? invokeNoSuchMethod(
    InterpreterVisitor visitor,
    Invocation invocation,
  ) {
    final interpreted = klass.findInstanceMethod('noSuchMethod');
    if (interpreted != null) {
      try {
        return interpreted.bind(this).call(visitor, [invocation], {});
      } on ReturnException catch (returnExc) {
        return returnExc.value;
      }
    }
    final bridged = klass.bridgedNoSuchMethodSource();
    if (bridged == null) return noNoSuchMethod;
    final target = nativeReceiverFor(bridged.name, visitor);
    if (target == null) throw noReceiverError(bridged.name, 'noSuchMethod');
    return bridged.methods['noSuchMethod']!(
      visitor,
      target,
      [invocation],
      const {},
      null,
    );
  }

  /// ghissues46: whether [member], found for this instance, is an abstract
  /// declaration Dart replaces with a noSuchMethod forwarder - the class has
  /// a non-trivial noSuchMethod - so a lookup must not run it.
  bool _forwardsToNoSuchMethod(InterpretedFunction member) =>
      member.isAbstract && klass.hasNonTrivialNoSuchMethod;

  /// What [invokeNoSuchMethod] returns when the class has no noSuchMethod of
  /// its own.
  static const Object noNoSuchMethod = _NoNoSuchMethod();

  /// ghissues31: the error for a member this instance's class inherits from
  /// the bridged class [bridgedName] when there is no native object to run
  /// it on - neither a native super-object nor a native or receiver proxy.
  /// It used to answer null silently (RC-9).
  RuntimeD4rtException noReceiverError(String bridgedName, String member) =>
      RuntimeD4rtException(
        "'${klass.name}' inherits '$bridgedName.$member' from the bridged "
        "class '$bridgedName' but has no native object to run it on: "
        "'$bridgedName' has no constructor the interpreter can call, so a "
        'script subclass gets no native super-object, and no receiver proxy '
        "is marked for it (register an interface proxy for '$bridgedName' "
        'and mark it with D4.markProxyIsReceiver).',
      );

  // Bug-45 (narrowed): for State<T> subclass instances, the parent
  // StatefulWidget InterpretedInstance, set by _InterpretedStatefulWidget.
  // createState. Resolved by `widget` lookup below WITHOUT going through
  // bridged State adapters (which would route setState etc. through Flutter
  // and trigger cascading rebuild loops).
  InterpretedInstance? interpretedStatefulWidget;

  // C14: getter-only fallback target for bridged-superclass instance getters
  // when neither `bridgedSuperObject` nor `nativeProxy` is set. Currently
  // populated by `_InterpretedStatefulWidget.createState` for plain State
  // subclasses (the ones that don't get a `nativeProxy` to avoid Bug-45's
  // setState cascading loops). Lets `this.context`, `this.mounted`, etc. on
  // the script's State subclass return the proxy's real `_element`-backed
  // values, while methods like `setState` continue to dispatch through the
  // RC-9 no-op fallback (so no Flutter rebuild is scheduled from script).
  Object? nativeStateProxy;

  // C7: When the user-defined constructor calls `super(...)` and the bridged
  // superclass has no constructor adapter (because it's abstract / has only
  // generative constructors stripped by GEN-051) but an interface proxy is
  // registered, the no-op super-call branch in callable.dart now evaluates
  // the argument list and stashes it here. The proxy factory in
  // `d4rt_runtime_registrations.dart` reads these to forward to the native
  // super-constructor when materialising the proxy. Null means "no super-arg
  // capture happened" (the common case; legacy proxies don't depend on this).
  List<Object?>? superCallPositionalArgs;
  Map<String, Object?>? superCallNamedArgs;

  // Store generic type arguments for this instance (e.g., for List<String>, this would be [StringType])
  final List<RuntimeType>? typeArguments;

  InterpretedInstance(this.klass, {this.typeArguments}) {
    D4rtDiag.instanceAllocs++;
  }

  // Perf S2 (particle-field freeze §"Remaining work" step 2): cache method
  // tear-offs. A bare `obj.method` (a tear-off, not an immediate call) re-mints
  // a fresh bound `InterpretedFunction` on every property access — on a hot
  // per-frame rebuild path that allocates hundreds of redundant closures that
  // get promoted to old-gen and trigger major GC. The bound method is invariant
  // for a given (instance, unbound method) pair: `this` is final and the
  // closure environment is the class-definition environment, both stable. So we
  // memoise it, keyed by the unbound method (which `findInstanceMethod` returns
  // as a stable, per-name-cached object). This also gives correct Dart tear-off
  // identity — `obj.method == obj.method` is now true, matching the language.
  // Only METHOD tear-offs go through here; invoked getters/setters/operators
  // (`getter.bind(this).call(...)`) bypass the cache, since they are executed
  // immediately and their result, not the binding, is what flows on.
  // Mirror of tom_d4rt/lib/src/runtime_types.dart.
  Map<InterpretedFunction, Callable>? _boundMethodCache;

  /// Returns the bound tear-off of [method] for this instance, allocating it
  /// once and reusing it on subsequent accesses. See [_boundMethodCache].
  Callable bindMethodCached(InterpretedFunction method) {
    final cache = _boundMethodCache ??=
        Map<InterpretedFunction, Callable>.identity();
    return cache.putIfAbsent(method, () => method.bind(this));
  }

  /// Get the generic type arguments for this instance
  List<RuntimeType>? getTypeArguments() => typeArguments;

  /// Check if a value is compatible with the expected generic type at the given index
  bool isValueCompatibleWithTypeArgument(Object? value, int typeArgumentIndex) {
    if (typeArguments == null || typeArgumentIndex >= typeArguments!.length) {
      // No type constraints, allow any value
      return true;
    }

    final expectedType = typeArguments![typeArgumentIndex];
    return _isValueCompatibleWithType(value, expectedType);
  }

  /// Check if a value is compatible with a specific type
  bool _isValueCompatibleWithType(Object? value, RuntimeType expectedType) {
    if (value == null) {
      // null is compatible with any nullable type
      // For now, we'll allow null values (later we can add nullable/non-nullable distinction)
      return true;
    }

    // Check for exact type matches first
    if (expectedType is BridgedClass) {
      // For BridgedClass, check if the value's runtime type matches or is a subtype
      return value.runtimeType == expectedType.nativeType ||
          expectedType.nativeType == Object ||
          expectedType.nativeType == dynamic;
    }

    if (expectedType is InterpretedClass) {
      if (value is InterpretedInstance) {
        return _isClassSubtypeOf(value.klass, expectedType);
      }
      return false;
    }

    if (expectedType is bridge.TypeParameter) {
      // Type parameters accept any value for now
      // Later we can implement bounds checking
      return true;
    }

    // Default: allow the value (permissive for now)
    return true;
  }

  /// Check if a class is a subtype of another class (including inheritance)
  bool _isClassSubtypeOf(
    InterpretedClass subClass,
    InterpretedClass superClass,
  ) {
    if (subClass == superClass) {
      return true;
    }

    // Check superclass chain
    InterpretedClass? current = subClass.superclass;
    while (current != null) {
      if (current == superClass) {
        return true;
      }
      current = current.superclass;
    }

    // Check interfaces
    for (final interface in subClass.interfaces) {
      if (_isClassSubtypeOf(interface, superClass)) {
        return true;
      }
    }

    // Check mixins
    for (final mixin in subClass.mixins) {
      if (_isClassSubtypeOf(mixin, superClass)) {
        return true;
      }
    }

    return false;
  }

  /// Validate that a value can be assigned to a field with a specific generic type constraint
  void validateFieldAssignment(
    String fieldName,
    Object? value,
    RuntimeType? expectedType,
  ) {
    if (expectedType == null) {
      return; // No type constraint
    }

    if (!_isValueCompatibleWithType(value, expectedType)) {
      throw RuntimeD4rtException(
        "Type error: Cannot assign value of type '${_getValueTypeName(value)}' to field '$fieldName' expecting type '${expectedType.name}' in class '${klass.name}'",
      );
    }
  }

  /// Get a human-readable type name for a value
  String _getValueTypeName(Object? value) {
    if (value == null) return 'null';
    if (value is InterpretedInstance) return value.klass.name;
    if (value is String) return 'String';
    if (value is int) return 'int';
    if (value is double) return 'double';
    if (value is bool) return 'bool';
    if (value is List) return 'List';
    if (value is Map) return 'Map';
    return value.runtimeType.toString();
  }

  /// Validate field assignment for generic classes (e.g., List&lt;T&gt;, Map&lt;K,V&gt;)
  void _validateFieldAssignmentGeneric(String fieldName, Object? value) {
    if (typeArguments == null || typeArguments!.isEmpty) {
      return; // No generic constraints to validate
    }

    // For common generic collection types, perform validation
    if (klass.name == 'List' && typeArguments!.isNotEmpty) {
      _validateListElementType(fieldName, value, typeArguments![0]);
    } else if (klass.name == 'Map' && typeArguments!.length >= 2) {
      _validateMapTypes(fieldName, value, typeArguments![0], typeArguments![1]);
    } else if (klass.name == 'Set' && typeArguments!.isNotEmpty) {
      _validateSetElementType(fieldName, value, typeArguments![0]);
    }
    // For custom generic classes, we could add more specific validation here
  }

  /// Validate that a value being added to a List&lt;T&gt; matches type T
  void _validateListElementType(
    String fieldName,
    Object? value,
    RuntimeType elementType,
  ) {
    if (fieldName == 'add' || fieldName == 'insert' || fieldName == 'addAll') {
      // These operations should validate the element type
      if (fieldName == 'addAll' && value is List) {
        // Validate all elements in the list
        for (int i = 0; i < value.length; i++) {
          if (!_isValueCompatibleWithType(value[i], elementType)) {
            throw RuntimeD4rtException(
              "Type error: Cannot add element of type '${_getValueTypeName(value[i])}' at index $i to List<${elementType.name}>",
            );
          }
        }
      } else if (fieldName == 'add' || fieldName == 'insert') {
        // Validate single element
        if (!_isValueCompatibleWithType(value, elementType)) {
          throw RuntimeD4rtException(
            "Type error: Cannot add element of type '${_getValueTypeName(value)}' to List<${elementType.name}>",
          );
        }
      }
    }
  }

  /// Validate Map&lt;K,V&gt; key and value types
  void _validateMapTypes(
    String fieldName,
    Object? value,
    RuntimeType keyType,
    RuntimeType valueType,
  ) {
    if (fieldName == 'putIfAbsent' || fieldName == 'addAll') {
      if (value is Map) {
        for (final entry in value.entries) {
          if (!_isValueCompatibleWithType(entry.key, keyType)) {
            throw RuntimeD4rtException(
              "Type error: Cannot add key of type '${_getValueTypeName(entry.key)}' to Map<${keyType.name}, ${valueType.name}>",
            );
          }
          if (!_isValueCompatibleWithType(entry.value, valueType)) {
            throw RuntimeD4rtException(
              "Type error: Cannot add value of type '${_getValueTypeName(entry.value)}' to Map<${keyType.name}, ${valueType.name}>",
            );
          }
        }
      }
    }
  }

  /// Validate Set&lt;T&gt; element type
  void _validateSetElementType(
    String fieldName,
    Object? value,
    RuntimeType elementType,
  ) {
    if (fieldName == 'add' || fieldName == 'addAll') {
      if (fieldName == 'addAll' && value is Iterable) {
        for (final element in value) {
          if (!_isValueCompatibleWithType(element, elementType)) {
            throw RuntimeD4rtException(
              "Type error: Cannot add element of type '${_getValueTypeName(element)}' to Set<${elementType.name}>",
            );
          }
        }
      } else if (fieldName == 'add') {
        if (!_isValueCompatibleWithType(value, elementType)) {
          throw RuntimeD4rtException(
            "Type error: Cannot add element of type '${_getValueTypeName(value)}' to Set<${elementType.name}>",
          );
        }
      }
    }
  }

  /// The interpreter's own description of this instance, used when the script
  /// declares no `toString` and whenever dispatching to one is not safe.
  String get _diagnosticString {
    if (typeArguments != null && typeArguments!.isNotEmpty) {
      final typeArgsStr = typeArguments!.map((t) => t.name).join(', ');
      return '<instance of ${klass.name}<$typeArgsStr>>';
    }
    return '<instance of ${klass.name}>';
  }

  /// What `Object` itself answers for [name] on this instance, or null when
  /// [name] is not one of `Object`'s members that can be asked of an instance
  /// by name.
  ///
  /// The answers every class inherits and a script class need not declare:
  /// `toString` renders as `'$this'` does for a class with no override
  /// ([_diagnosticString], never re-dispatching to a script `toString`, so
  /// `super.toString()` inside an override cannot recurse into it);
  /// `noSuchMethod` raises a catchable `NoSuchMethodError`, which is what
  /// `super.noSuchMethod(invocation)` inside an override means; `hashCode` and
  /// `runtimeType` are the values [get] answers.
  Object? objectMember(String name) {
    switch (name) {
      case 'toString':
        return NativeFunction(
          // ghissues77: with a native shape (a collection base's receiver
          // proxy, a bridged map or iterable super-object) the shape's own
          // string, as interpolation answers.
          (v, positionalArgs, namedArgs, typeArgs) => _defaultString,
          arity: 0,
          name: 'toString',
        );
      case 'noSuchMethod':
        return NativeFunction(
          (v, positionalArgs, namedArgs, typeArgs) {
            final invocation = positionalArgs.isEmpty
                ? null
                : positionalArgs.first;
            final member = invocation is Invocation
                ? _symbolText(invocation.memberName)
                : '?';
            throw D4rtNoSuchMethodError(
              "Instance of '${klass.name}' has no member named '$member'.",
            );
          },
          arity: 1,
          name: 'noSuchMethod',
        );
      case 'hashCode':
        return hashCode;
      case 'runtimeType':
        return runtimeTypeValue;
    }
    return null;
  }

  /// The text of [symbol] — `#foo` gives `foo` — without `dart:mirrors`.
  static String _symbolText(Symbol symbol) {
    final text = symbol.toString();
    final match = RegExp(r'^Symbol\("(.*)"\)$').firstMatch(text);
    return match?.group(1) ?? text;
  }

  /// Dispatches to the script's `toString()` when there is one, and falls back
  /// to [_diagnosticString] otherwise.
  ///
  /// SCD72 wrote the mechanism here; SCE116 moved it to
  /// [renderInterpretedToString] so the enum and extension-type siblings in
  /// this file could use it rather than carry a third and fourth copy. The
  /// reasoning — why it never throws for anything a script can do, and why two
  /// VM errors are the exception — lives on that function.
  @override
  String toString() => renderInterpretedToString(
    target: this,
    method: klass.findInstanceMethod('toString'),
    visitor: klass.declaringVisitor,
    fallback: () => _defaultString,
  );

  /// Non-throwing check: does this instance declare an instance member
  /// (field, getter, or method) named [name]?
  ///
  /// Used by [InterpreterVisitor.visitSimpleIdentifier] so an instance member
  /// can shadow a bridged top-level / library declaration of the same name —
  /// Dart's resolution order is locals → instance members → library. Walks the
  /// mixin/superclass chains (via [InterpretedClass.findInstanceGetter] /
  /// [InterpretedClass.findInstanceMethod]); deliberately ignores statics and
  /// the universal `Object` members so it only reports genuine instance state.
  bool hasInstanceMember(String name) {
    if (_fields.containsKey(name)) return true;
    if (klass.findInstanceGetter(name) != null) return true;
    if (klass.findInstanceMethod(name) != null) return true;
    return false;
  }

  // Get: Field -> Getter -> Method (now includes inheritance)
  @override
  Object? get(String name, {InterpreterVisitor? visitor}) =>
      _get(name, visitor, answerMissWithNoSuchMethod: true);

  /// [get] for an explicit property read `x.name`: a static member is not
  /// reachable through an instance in Dart (ghissues77; Slang's
  /// `static get currentLocale => instance.currentLocale`, whose instance
  /// `currentLocale` is inherited, read the static itself).
  Object? getForAccess(String name, {required InterpreterVisitor visitor}) =>
      _get(
        name,
        visitor,
        answerMissWithNoSuchMethod: true,
        includeStatics: false,
      );

  /// [get] for the callee of a method invocation `x.name(...)`.
  ///
  /// Resolves exactly what [get] resolves, with [visitor] supplied so the
  /// bridged-superclass lookup can walk the bridge's registered supertypes
  /// (SCF19). The one difference is a miss: [get] answers a missing name by
  /// calling `noSuchMethod` with a GETTER `Invocation`, which is right for a
  /// property read and wrong here — a call `x.name(a)` must reach
  /// `noSuchMethod` as `Invocation.method` with its arguments, and the
  /// invocation site builds that itself. So a miss throws, as [get] does
  /// without a visitor.
  Object? getForInvocation(
    String name, {
    required InterpreterVisitor visitor,
  }) => _get(
    name,
    visitor,
    answerMissWithNoSuchMethod: false,
    includeStatics: false,
  );

  /// ghissues77: [includeStatics] false for an explicit `x.name(...)` - a
  /// static member is not reachable through an instance in Dart, so the call
  /// goes to an instance member or an extension (Slang's
  /// `static setLocale(...) => instance.setLocale(...)`, whose instance
  /// `setLocale` is an extension method, called the static itself).
  Object? _get(
    String name,
    InterpreterVisitor? visitor, {
    required bool answerMissWithNoSuchMethod,
    bool includeStatics = true,
  }) {
    if (Logger.isDebug) {
      Logger.debug(
        "[Instance.get] Looking for '$name' on instance $hashCode of '${klass.name}'. Fields: ${_fields.keys}",
      );
    }

    // Cluster J #29: returns true when `klass` itself or any of its
    // ancestors via `superclass` registers a `bridgedSuperclass`. Used by
    // the GEN-128 bridged-mixin skip below to decide whether falling
    // through to the bridged-super walk can resolve the call.
    bool hasBridgedSuperInChain(InterpretedClass? k) {
      InterpretedClass? walk = k;
      while (walk != null) {
        if (walk.bridgedSuperclass != null) return true;
        walk = walk.superclass;
      }
      return false;
    }

    // Handle Object properties that all objects have
    switch (name) {
      case 'runtimeType':
        return runtimeTypeValue;
      case 'hashCode':
        return hashCode;
    }

    // Check fields in the current instance first
    if (_fields.containsKey(name)) {
      final fieldValue = _fields[name];
      if (fieldValue is LateVariable) {
        // Return the value of the late variable (will initialize if needed)
        if (Logger.isDebug) {
          Logger.debug(
            "[Instance.get] Found late field '$name', accessing value...",
          );
        }
        return fieldValue.value;
      }
      if (Logger.isDebug) {
        Logger.debug(
          "[Instance.get] Found field '$name' with value: $fieldValue",
        );
      }
      return fieldValue;
    }

    if (Logger.isDebug) {
      Logger.debug(
        "[Instance.get] Field '$name' not found in instance fields. Checking getters/methods...",
      );
    }

    // Check instance members (getter/method) in the current class and superclasses
    InterpretedClass? currentClass = klass;
    while (currentClass != null) {
      final getter = currentClass.findInstanceGetter(name);
      // ghissues46: an abstract member of a class with a non-trivial
      // noSuchMethod is a forwarder to it, so it is answered as a miss.
      if (getter != null && !_forwardsToNoSuchMethod(getter)) {
        if (visitor != null) {
          return getter.bind(this).call(visitor, [], {});
        } else {
          return getter.bind(this); // Bind to the *original* instance ('this')
        }
      }

      try {
        final staticField = includeStatics
            ? currentClass.getStaticField(name)
            : null;
        if (staticField != null) {
          return staticField;
        }
      } catch (_) {}

      final staticGetter = includeStatics
          ? currentClass.findStaticGetter(name)
          : null;
      if (staticGetter != null) {
        if (visitor != null) {
          return staticGetter.bind(this).call(visitor, [], {});
        } else {
          return staticGetter.bind(
            this,
          ); // Bind to the *original* instance ('this')
        }
      }

      final staticMethod = includeStatics
          ? currentClass.findStaticMethod(name)
          : null;
      if (staticMethod != null) {
        return staticMethod.bind(this);
      }

      final method = currentClass.findInstanceMethod(name);
      if (method != null && !_forwardsToNoSuchMethod(method)) {
        // Perf S2: cached tear-off — bind once, reuse on subsequent accesses.
        return bindMethodCached(method); // Bound to the *original* 'this'
      }

      // Bug-45 (narrowed): widget access on State<T> subclass instances
      // returns the parent StatefulWidget InterpretedInstance directly,
      // bypassing bridged-State adapter dispatch. Only fires on the
      // outermost iteration (when currentClass == klass) so an explicit
      // `super.widget` walk doesn't pick this up unintentionally.
      if (name == 'widget' &&
          currentClass == klass &&
          interpretedStatefulWidget != null) {
        return interpretedStatefulWidget;
      }

      // Check bridged superclass at this level before moving up.
      // RC-6: Use nativeProxy as fallback when bridgedSuperObject is null.
      // This supports abstract class adapters (like _InterpretedState for State).
      if (currentClass.bridgedSuperclass != null) {
        // C14: getters may additionally fall back to `nativeStateProxy` so
        // read-only State members (`context`, `mounted`) on plain interpreted
        // State subclasses (no nativeProxy by Bug-45 design) still resolve
        // through the proxy's real `_element`. Methods deliberately exclude
        // it to preserve Bug-45 — `setState` etc. on plain States must keep
        // routing to the RC-9 no-op fallback below, not back through Flutter.
        final nativeTarget = bridgedSuperObject ?? nativeProxy;
        final getterTarget = nativeTarget ?? nativeStateProxy;
        if (getterTarget != null || nativeTarget != null) {
          final bridgedSuper = currentClass.bridgedSuperclass!;

          // RC-6b: For 'widget' access on State subclasses with nativeProxy,
          // check if the proxy has an 'interpretedWidget' getter that returns
          // the original InterpretedInstance of the widget class.
          if (name == 'widget' &&
              bridgedSuperObject == null &&
              nativeProxy != null) {
            try {
              final dynamic proxy = nativeProxy;
              // Duck-type check for InterpretedStateProxy.interpretedWidget
              final interpretedWidget = proxy.interpretedWidget;
              if (interpretedWidget is InterpretedInstance) {
                if (Logger.isDebug) {
                  Logger.debug(
                    "[Instance.get] Using interpretedWidget from nativeProxy for '$name' access.",
                  );
                }
                return interpretedWidget;
              }
            } catch (_) {
              // nativeProxy doesn't have interpretedWidget, fall through to normal handling
            }
          }

          // SCF39: Dart sets `Error.stackTrace` on the first throw; the
          // native super-object was never thrown, so answer the record.
          if (name == 'stackTrace' && getterTarget is Error) {
            return getterTarget.stackTrace ?? thrownStackTrace;
          }

          // Try getter first — getters may use `nativeStateProxy` as
          // fallback target (C14), methods may not.
          final getterAdapter = bridgedSuper.findReachableGetterAdapter(
            name,
            visitor,
          );
          if (getterAdapter != null && getterTarget != null) {
            if (Logger.isDebug) {
              Logger.debug(
                "[Instance.get] Found getter '$name' in bridged superclass '${bridgedSuper.name}' at level '${currentClass.name}'. Calling adapter.",
              );
            }
            try {
              final result = getterAdapter(visitor, getterTarget);

              // Check if result is a native enum that has been bridged
              if (result != null && visitor != null) {
                final bridgedEnumValue = visitor.environment
                    .getBridgedEnumValue(result);
                if (bridgedEnumValue != null) {
                  return bridgedEnumValue;
                }
              }

              return result;
            } catch (e, s) {
              Logger.error(
                "Native exception during bridged superclass getter '$name': $e\n$s",
              );
              throw RuntimeD4rtException(
                "Native error in bridged superclass getter '$name': $e",
                originalException: e,
                originalStackTrace: s,
              );
            }
          }

          // Methods require the strict `nativeTarget` (no nativeStateProxy
          // fallback) — see Bug-45.
          if (nativeTarget != null) {
            // Try method next
            final methodAdapter = bridgedSuper.findReachableMethodAdapter(
              name,
              visitor,
            );
            // SCF39: a native `toString` that is `Object`'s default names the
            // native class; the interpreted class answers its own default.
            if (name == 'toString' &&
                methodAdapter != null &&
                defaultToStringOver(nativeTarget) != null) {
              return objectMember('toString');
            }
            if (methodAdapter != null) {
              if (Logger.isDebug) {
                Logger.debug(
                  "[Instance.get] Found method '$name' in bridged superclass '${bridgedSuper.name}' at level '${currentClass.name}'. Returning bound callable.",
                );
              }
              return BridgedSuperMethodCallable(
                nativeTarget,
                methodAdapter,
                name,
                bridgedSuper.name,
              );
            }

            // RC-5: Check supplementary method adapters for unbridged methods.
            // Methods like ChangeNotifier.notifyListeners() are @protected and
            // not included in the generated bridge. Supplementary adapters
            // registered via D4.registerSupplementaryMethod() fill this gap.
            final supplementaryAdapter = D4.findSupplementaryMethod(
              bridgedSuper.name,
              name,
            );
            if (supplementaryAdapter != null) {
              if (Logger.isDebug) {
                Logger.debug(
                  "[Instance.get] Found supplementary method '$name' for bridged superclass '${bridgedSuper.name}'.",
                );
              }
              return BridgedSuperMethodCallable(
                nativeTarget,
                supplementaryAdapter,
                name,
                bridgedSuper.name,
              );
            }
          }
        } // end if (getterTarget != null || nativeTarget != null)
      } // end if (bridgedSuperclass != null)

      // Move up to the superclass
      currentClass = currentClass.superclass;
    }

    // Check mixins (both interpreted and bridged) - reverse order for correct precedence
    // (Last applied mixin wins in case of conflicts)

    // Check interpreted mixins (in reverse order)
    for (int i = klass.mixins.length - 1; i >= 0; i--) {
      final mixin = klass.mixins[i];

      final getter = mixin.findInstanceGetter(name);
      if (getter != null) {
        if (visitor != null) {
          return getter.bind(this).call(visitor, [], {});
        } else {
          return getter.bind(this);
        }
      }

      final method = mixin.findInstanceMethod(name);
      if (method != null) {
        // Perf S2: cached tear-off — see [_boundMethodCache].
        return bindMethodCached(method);
      }
    }

    // Check bridged mixins (in reverse order)
    for (int i = klass.bridgedMixins.length - 1; i >= 0; i--) {
      final bridgedMixin = klass.bridgedMixins[i];

      // C10: For bridged mixins backed by native Flutter mixins (e.g.
      // RestorationMixin), the adapter expects a real instance of the
      // mixin type. When a native State proxy mixes the bridged mixin in
      // (see d4rt_runtime_registrations.dart), the proxy is registered on
      // `nativeProxy` and is the correct target. Fall back to
      // `bridgedSuperObject`, then to `this` for purely-interpreted use.
      // ghissues77: a bridged mixin marked with a receiver proxy
      // (`IterableMixin`, `ListMixin`, ...) runs on that proxy, created once
      // and kept as the instance's native object.
      final mixinTarget =
          nativeProxy ??
          bridgedSuperObject ??
          (visitor == null
              ? null
              : D4.receiverProxyFor(bridgedMixin.name, this, visitor)) ??
          this;

      // Try getter first
      final getterAdapter = bridgedMixin.findInstanceGetterAdapter(name);
      if (getterAdapter != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[Instance.get] Found getter '$name' in bridged mixin '${bridgedMixin.name}'. Calling adapter directly.",
          );
        }
        try {
          // For bridged mixins, call the getter directly and return the value
          return getterAdapter(visitor, mixinTarget);
        } on ArgumentD4rtException catch (e) {
          // Cluster B: When a script class is `extends BridgedClass with
          // BridgedMixin`, the native proxy registered on `nativeProxy`
          // (e.g. _InterpretedRenderBox) is built ahead of time by the
          // proxy factory in d4rt_runtime_registrations.dart and only
          // mixes-in a fixed whitelist (ContainerRenderObjectMixin,
          // SlottedContainerRenderObjectMixin, …). Bridged mixins outside
          // that whitelist (e.g. RelayoutWhenSystemFontsChangeMixin,
          // RenderBoxContainerDefaultsMixin via mixin chains) are NOT
          // applied to the proxy. The bridge generator emits inherited
          // member adapters (constraints, parentData, …) on every mixin's
          // bridge with a strict `validateTarget<MixinType>` cast, which
          // fails for our proxy.
          //
          // The mixin's `constraints` adapter is just an inherited delegate
          // for `RenderObject.constraints`; an adapter on the bridged
          // SUPERCLASS (e.g. RenderBox) reads the same field and accepts
          // the proxy. Fall through to the bridged-super chain below to
          // resolve via the superclass's adapter. If no super adapter
          // matches either, we drop to the noSuchMethod / RC-9 fallbacks.
          if (Logger.isDebug) {
            Logger.debug(
              "[Instance.get] Bridged mixin '${bridgedMixin.name}' getter '$name' rejected target "
              "${mixinTarget.runtimeType} (${e.message}). Falling through to bridged-super walk.",
            );
          }
          // Continue to next mixin; if all mixins reject, the post-loop
          // bridged-super fallback below handles the lookup.
          continue;
        } catch (e, s) {
          Logger.error(
            "Native exception during bridged mixin getter '$name': $e\n$s",
          );
          throw RuntimeD4rtException(
            "Native error in bridged mixin getter '$name': $e",
            originalException: e,
            originalStackTrace: s,
          );
        }
      }

      // Try method next
      final methodAdapter = bridgedMixin.findInstanceMethodAdapter(name);
      if (methodAdapter != null) {
        // GEN-128 (generic mixin-inherited-method fix): when the bridged
        // mixin's adapter would receive the InterpretedInstance itself
        // (because no native proxy / bridged-super object is available)
        // AND no interface proxy can be materialised for this bridged
        // mixin, the adapter cannot validate the target — it would
        // throw `ArgumentD4rtException` at call time. Skip the bridged
        // mixin so the post-loop bridged-super walk + RC-9 fallback
        // handles the lookup instead. Typical case: an interpreted
        // `State<T>` subclass mixing in `AutomaticKeepAliveClientMixin`
        // calls `setState(...)` — `setState` is inherited from `State`,
        // not defined by the mixin, so the call must route through the
        // State's `nativeStateProxy` (RC-9 → BridgedSuperMethodCallable)
        // rather than the mixin adapter. Mirrors tom_d4rt.
        //
        // Cluster J #29: the skip used to fire unconditionally when no
        // proxy was available. For purely script-side bridged mixins
        // (e.g. `class Calculator with TestMixin` where TestMixin is
        // registered as a `BridgedClass` with `canBeUsedAsMixin: true`)
        // there IS no bridged-super walk to fall through to — the mixin
        // adapter is the only resolution. Only skip when there's
        // actually a downstream bridged-super path; otherwise call the
        // adapter and let it succeed (TestMixin-style adapters that
        // don't validate the target) or surface a `Native error`.
        if (identical(mixinTarget, this) &&
            (visitor == null ||
                D4.tryCreateInterfaceProxyByName(
                      bridgedMixin.name,
                      this,
                      visitor,
                    ) ==
                    null) &&
            hasBridgedSuperInChain(klass)) {
          if (Logger.isDebug) {
            Logger.debug(
              "[Instance.get] Skipping bridged mixin '${bridgedMixin.name}' "
              "method '$name' — no native target and no interface proxy "
              "available; falling through to bridged-super walk.",
            );
          }
          continue;
        }
        if (Logger.isDebug) {
          Logger.debug(
            "[Instance.get] Found method '$name' in bridged mixin '${bridgedMixin.name}'. Creating bound callable.",
          );
        }
        // Return a callable that binds the method to the appropriate target
        return BridgedMixinMethodCallable(
          this,
          methodAdapter,
          name,
          bridgedMixin.name,
          target: mixinTarget,
        );
      }
    }

    // SCF24: `Object`'s own `toString` and `noSuchMethod`, which every object
    // inherits. Reached only when nothing above answered — no script member of
    // that name in the class, its mixins or its interpreted supers, and no
    // bridged super that declares one; each of those is looked up first and
    // wins. It precedes the `noSuchMethod` consultation below because in Dart
    // an inherited member is found before `noSuchMethod` is asked.
    if (name == 'toString' || name == 'noSuchMethod') {
      return objectMember(name);
    }

    // Check for noSuchMethod before throwing an error. ghissues46: a
    // bridged superclass's or mixin's noSuchMethod answers too. ghissues92:
    // also for a read made without a visitor (a compound assignment's).
    final noSuchMethodVisitor =
        visitor ?? klass.declaringVisitor ?? D4.activeVisitor;
    if (answerMissWithNoSuchMethod && noSuchMethodVisitor != null) {
      final answer = invokeNoSuchMethod(
        noSuchMethodVisitor,
        Invocation.getter(Symbol(name)),
      );
      if (!identical(answer, noNoSuchMethod)) return answer;
    }

    // RC-9: last-chance fallback for bridged-super members when there is
    // no native target (typical for plain widgets / plain `_InterpretedState`).
    // If a bridged superclass in the chain exposes a method/getter adapter
    // for this name, return a no-target stand-in instead of throwing:
    //   - method  → a NativeFunction that invokes any Callable argument (so
    //               `setState(() { _x = 1; })` still runs the script's
    //               callback and updates script state, even though the
    //               Flutter rebuild won't actually be scheduled) and then
    //               returns null.
    //   - getter  → null (the script may guard on null anyway; this matches
    //               the "no native value available" semantics).
    // This mirrors the cluster-3 `super.<method>()` no-op treatment landed
    // in [5c0c5939] but for direct (unprefixed) access.
    {
      InterpretedClass? walkClass = klass;
      while (walkClass != null) {
        final bridgedSuper = walkClass.bridgedSuperclass;
        if (bridgedSuper != null) {
          final methodAdapter = bridgedSuper.findReachableMethodAdapter(
            name,
            visitor,
          );
          if (methodAdapter != null) {
            // GEN-112 — when an interpreted `State<T>` subclass owns a
            // native `_InterpretedState` proxy (stored on
            // `nativeStateProxy`), dispatch the bridged-super method
            // through that proxy so `setState`, `initState`, etc. fire
            // on the real Flutter element. The original Bug-45
            // narrowing left this slot a no-op to dodge cascading
            // rebuild loops; the scheduler-phase guard in
            // `StateUserBridge.overrideMethodSetState` (defers mid-
            // frame setStates via `addPostFrameCallback`) plus the
            // proxy's own `_lifecycleInProgress` re-entrancy guard
            // already handle that hazard. Mirror of `tom_d4rt`.
            if (nativeStateProxy != null) {
              if (Logger.isDebug) {
                Logger.debug(
                  "[Instance.get] GEN-112: routing '${bridgedSuper.name}.$name' through nativeStateProxy ${nativeStateProxy.runtimeType}.",
                );
              }
              return BridgedSuperMethodCallable(
                nativeStateProxy!,
                methodAdapter,
                name,
                bridgedSuper.name,
              );
            }
            // ghissues25: a receiver proxy stands in as the native object.
            final receiver = nativeReceiverFor(bridgedSuper.name, visitor);
            if (receiver != null) {
              return BridgedSuperMethodCallable(
                receiver,
                methodAdapter,
                name,
                bridgedSuper.name,
              );
            }
            // ghissues31: no native object to run the inherited method on.
            throw noReceiverError(bridgedSuper.name, name);
          }
          final getterAdapter = bridgedSuper.findReachableGetterAdapter(
            name,
            visitor,
          );
          if (getterAdapter != null) {
            // Cluster B: When a bridged-mixin's getter adapter rejected the
            // native proxy via `validateTarget` (because the proxy doesn't
            // mix-in that mixin), the mixin loop above falls through to
            // here with `nativeProxy` still set. The same-named getter on
            // the bridged superclass typically accepts the proxy (its
            // `validateTarget<BridgedSuper>` succeeds because the proxy
            // extends the bridged super by construction), so call it
            // directly. Only return null when there really is no native
            // target available (the original RC-9 semantics for plain
            // interpreted widgets / States).
            final nativeTarget = nativeReceiverFor(bridgedSuper.name, visitor);
            if (nativeTarget != null) {
              try {
                if (Logger.isDebug) {
                  Logger.debug(
                    "[Instance.get] RC-9b: calling bridged-super '${bridgedSuper.name}.$name' getter with nativeTarget ${nativeTarget.runtimeType}.",
                  );
                }
                return getterAdapter(visitor, nativeTarget);
              } on ArgumentD4rtException catch (e) {
                if (Logger.isDebug) {
                  Logger.debug(
                    "[Instance.get] RC-9b: bridged-super '${bridgedSuper.name}.$name' adapter rejected nativeTarget: ${e.message}. Walking up.",
                  );
                }
                // Continue walking up the bridged-super chain.
              } catch (e, s) {
                Logger.error(
                  "Native exception during bridged super getter '$name' (RC-9b): $e\n$s",
                );
                throw RuntimeD4rtException(
                  "Native error in bridged super getter '$name': $e",
                  originalException: e,
                  originalStackTrace: s,
                );
              }
            } else {
              // ghissues31: no native object to run the inherited getter on.
              throw noReceiverError(bridgedSuper.name, name);
            }
          }
        }
        walkClass = walkClass.superclass;
      }
    }

    // If not found anywhere in the hierarchy or bridge
    throw UndefinedMemberD4rtException(
      "Undefined property '$name' on ${klass.name}.",
      memberName: name,
      receiver: this,
    );
  }

  // Find operator method on this instance (supports inheritance and mixins)
  InterpretedFunction? findOperator(String operatorSymbol) {
    // Check instance operators in the current class and superclasses
    InterpretedClass? currentClass = klass;
    while (currentClass != null) {
      final operator = currentClass.findOperator(operatorSymbol);
      if (operator != null) {
        return operator;
      }
      // Move up to the superclass
      currentClass = currentClass.superclass;
    }

    // Check interpreted mixins (in reverse order for correct precedence)
    for (int i = klass.mixins.length - 1; i >= 0; i--) {
      final mixin = klass.mixins[i];
      final operator = mixin.findOperator(operatorSymbol);
      if (operator != null) {
        return operator;
      }
    }

    // No operator found
    return null;
  }

  // Set: Setter -> Field (now includes inheritance for finding setters)
  @override
  void set(String name, Object? value, [InterpreterVisitor? visitor]) =>
      _assign(name, value, visitor, undeclaredCallsNoSuchMethod: true);

  /// Bug-96b / nsmset1: keeps a `super.name` constructor parameter's value on
  /// the instance, read back when no native super-object holds it (a script
  /// subclass of a bridged widget: `super.key`). Assigns as [set] does, but a
  /// name nothing declares is stored rather than sent to noSuchMethod: this is
  /// the interpreter's bookkeeping, not an assignment the script wrote.
  void keepSuperParameter(
    String name,
    Object? value, [
    InterpreterVisitor? visitor,
  ]) => _assign(name, value, visitor, undeclaredCallsNoSuchMethod: false);

  void _assign(
    String name,
    Object? value,
    InterpreterVisitor? visitor, {
    required bool undeclaredCallsNoSuchMethod,
  }) {
    if (Logger.isDebug) {
      Logger.debug(
        "[Instance.set] called for '${klass.name}.$name' with value: $value on instance $hashCode",
      );
    }
    // Look for a setter in the current class and superclasses
    InterpretedClass? currentClass = klass;
    while (currentClass != null) {
      final setter = currentClass.findInstanceSetter(name);
      if (setter != null) {
        // Found a setter, call it on the original instance ('this')
        setter.bind(this).call(visitor!, [value], {});
        return; // Setter called, assignment done
      }

      // Check bridged superclass at this level before moving up.
      // C19: Mirror the read-path pattern (line ~1319) and fall back to
      // `nativeProxy` when `bridgedSuperObject` is null. Interface-proxy
      // factories (e.g. _InterpretedRenderAligningShiftedBox) install
      // themselves on `nativeProxy` because the abstract bridged super
      // has no constructor adapter to populate `bridgedSuperObject`.
      // Without this fallback, `script.size = …` lands in `_fields`
      // instead of routing to the bridged setter, leaving the proxy's
      // real `_size` unset and tripping `hasSize`/`alignChild` asserts.
      if (currentClass.bridgedSuperclass != null) {
        final nativeTarget = bridgedSuperObject ?? nativeProxy;
        if (nativeTarget != null) {
          final bridgedSuper = currentClass.bridgedSuperclass!;
          final setterAdapter = bridgedSuper.findReachableSetterAdapter(
            name,
            visitor,
          );

          if (setterAdapter != null) {
            if (Logger.isDebug) {
              Logger.debug(
                "[Instance.set] Found setter '$name' in bridged superclass '${bridgedSuper.name}' at level '${currentClass.name}'. Calling adapter.",
              );
            }
            try {
              setterAdapter(visitor, nativeTarget, value);
              return; // Setter called, assignment done
            } catch (e, s) {
              Logger.error(
                "Native exception during bridged superclass setter '$name': $e\n$s",
              );
              throw RuntimeD4rtException(
                "Native error in bridged superclass setter '$name': $e",
                originalException: e,
                originalStackTrace: s,
              );
            }
          }
        }
      }

      // Move up to the superclass
      currentClass = currentClass.superclass;
    }

    // ghissues92: a setter the class has only from its interface goes to
    // its noSuchMethod, as Dart's implicit forwarder does - it is not
    // stored as a field.
    if (!_fields.containsKey(name) && klass.hasSetterForwarder(name, visitor)) {
      final effective = visitor ?? klass.declaringVisitor ?? D4.activeVisitor;
      if (effective != null) {
        invokeNoSuchMethod(effective, Invocation.setter(Symbol('$name='), value));
        return;
      }
    }

    // nsmset1: no setter and no field of that name in the class, its
    // superclasses or their mixins - only possible through `dynamic`. Dart
    // calls noSuchMethod with the setter Invocation: a declared or inherited
    // one answers, Object's throws NoSuchMethodError. The name is not stored.
    if (undeclaredCallsNoSuchMethod &&
        !_fields.containsKey(name) &&
        !klass.instanceFieldNames.contains(name) &&
        !klass.bridgedSetterDeclared(name, visitor)) {
      final effective = visitor ?? klass.declaringVisitor ?? D4.activeVisitor;
      if (effective != null) {
        final answer = invokeNoSuchMethod(
          effective,
          Invocation.setter(Symbol('$name='), value),
        );
        if (!identical(answer, noNoSuchMethod)) return;
      }
      throw UndefinedMemberD4rtException(
        "Undefined setter '$name' on ${klass.name}.",
        memberName: name,
        receiver: this,
      );
    }

    // No setter found in the hierarchy or bridge, assign directly to the field
    if (Logger.isDebug) {
      Logger.debug(
        "[Instance.set] No setter found for '$name'. Setting field directly. Instance $hashCode",
      );
    }

    // ghissues32: an `int` assigned to a `double` field widens - field
    // formals and initializer-list entries land here too.
    if (value is int && klass.doubleFieldNames.contains(name)) {
      value = ResolvedBinding.widen('double', value);
    }

    // Check if it's a late variable
    if (_fields.containsKey(name)) {
      final fieldValue = _fields[name];
      if (fieldValue is LateVariable) {
        // Assign to the late variable
        fieldValue.assign(value);
        if (Logger.isDebug) {
          Logger.debug(
            "[Instance.set] Assigned to late field '$name'. Fields now: ${_fields.keys}",
          );
        }
        return;
      }
    }

    // Perform generic type validation if this instance has type arguments
    _validateFieldAssignmentGeneric(name, value);

    _fields[name] = value;
    if (Logger.isDebug) {
      Logger.debug(
        "[Instance.set] Field '$name' set. Fields now: ${_fields.keys}",
      );
    }
  }

  // Added to allow explicit field access, bypassing getters/methods for super
  Object? getField(String name) {
    // Check if the field exists directly on this instance
    if (_fields.containsKey(name)) {
      return _fields[name];
    }
    // We throw an error if the field doesn't exist directly.
    // Accessing super.fieldName where fieldName is only defined in the superclass
    // isn't standard Dart behavior (you'd typically use super.getterName).
    // This method is primarily for the `super.` property access visitor to get the value.
    throw RuntimeD4rtException(
      "Internal Error: Field '$name' not found for super access on instance of ${klass.name}. This might indicate an issue with super property access implementation.",
    );
  }

  /// What the script's `runtimeType` answers. ghissues72: an instance
  /// created with type arguments answers with them, `Box<int>` as Dart prints
  /// it, equal to another instance's of the same class and arguments only
  /// ([InterpretedGenericType]). A non-generic instance, and one whose
  /// arguments are the class's defaults (`Box()`, which the interpreter
  /// fills with `dynamic`, or a parameter's bound), answers with its class,
  /// as before: in Dart the literal `Box` denotes exactly that type, so
  /// `Box().runtimeType == Box` holds. It prints `Box` where Dart prints
  /// `Box<dynamic>`.
  Object get runtimeTypeValue {
    final arguments = typeArguments;
    if (arguments == null || arguments.isEmpty) return klass;
    final names = klass.typeParameterNames;
    var defaults = arguments.length == names.length;
    for (var i = 0; defaults && i < names.length; i++) {
      // Omitted arguments arrive as `dynamic`, bounded or not.
      final name = arguments[i].name;
      defaults =
          name == 'dynamic' ||
          name == klass.typeParameterBounds[names[i]]?.name;
    }
    return defaults ? klass : InterpretedGenericType(klass, arguments);
  }

  // Implémentation de RuntimeValue.valueType (précédemment runtimeType)
  //
  // DFUB6: when the instance carries applied generic type arguments (e.g.
  // `Box<int>`), expose them as an [AppliedRuntimeType] so `is Box<int>` and
  // generic return-type checks compare the arguments element-wise. Raw / non-
  // generic instances (no type arguments) keep returning the bare class.
  @override
  RuntimeType get valueType {
    final args = typeArguments;
    if (args != null && args.isNotEmpty) {
      return AppliedRuntimeType(klass, args);
    }
    return klass;
  }

  /// Recursion guard for the `==` and `hashCode` overrides below. Keyed by
  /// `identityHashCode` so the guard's own Set does not re-enter our override.
  ///
  /// Why we need this: the interpreter's internal logging
  /// (`Logger.debug("...instance $hashCode...")` in `Instance.get/set` and
  /// the bound-method preparation in `callable.dart`) eagerly evaluates
  /// string interpolations, which used to be safe because
  /// `InterpretedInstance.hashCode` was Object identity. Now that we
  /// dispatch to user-defined `hashCode`, reading any field of `this` from
  /// inside the user's `hashCode` body triggers `Instance.get` → log string
  /// interpolation → our `hashCode` again → infinite recursion. Same logic
  /// applies if a user `==` body happens to need `hashCode` mid-flight.
  /// When we detect a re-entry we fall back to identity hashing / native
  /// equality for the inner call so the outer user computation can complete.
  static final Set<int> _hashCodeInProgress = <int>{};
  static final Set<int> _equalsInProgress = <int>{};

  /// Honour user-defined `==` so that interpreted instances compare correctly
  /// inside native Dart collections (e.g. `Set<Cell>`, `Map<Cell, …>`).
  ///
  /// Dispatches through the active interpreter visitor when the script has
  /// declared an `==` operator on this class or any of its interpreted
  /// ancestors. When no override exists, or no visitor is active (e.g. the
  /// instance escaped d4rt's execution context), we fall back to native
  /// identity equality. Mirror of tom_d4rt `InterpretedInstance.==`.
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    final eq = klass.findOperator('==');
    if (eq == null) return false;
    final visitor = D4.activeVisitor;
    if (visitor == null) return false;
    final id = identityHashCode(this);
    if (!_equalsInProgress.add(id)) {
      return false;
    }
    Object? result;
    try {
      result = eq.bind(this).call(visitor, <Object?>[other], const {});
    } on ReturnException catch (e) {
      result = e.value;
    } catch (_) {
      return false;
    } finally {
      _equalsInProgress.remove(id);
    }
    return result == true;
  }

  /// Honour user-defined `hashCode` so that interpreted instances slot into
  /// native Dart hash structures consistently with their `==`. Mirror of
  /// tom_d4rt `InterpretedInstance.hashCode`.
  @override
  int get hashCode {
    final hc = klass.findInstanceGetter('hashCode');
    if (hc == null) return super.hashCode;
    final visitor = D4.activeVisitor;
    if (visitor == null) return super.hashCode;
    final id = identityHashCode(this);
    if (!_hashCodeInProgress.add(id)) {
      return id;
    }
    Object? result;
    try {
      result = hc.bind(this).call(visitor, const <Object?>[], const {});
    } on ReturnException catch (e) {
      result = e.value;
    } catch (_) {
      return super.hashCode;
    } finally {
      _hashCodeInProgress.remove(id);
    }
    return result is int ? result : super.hashCode;
  }
}

// which pairs an InterpretedFunction with an InterpretedInstance ('this').

// Represents 'super' bound to an instance and a starting class for lookup
class BoundSuper {
  final InterpretedInstance instance; // The actual 'this' instance
  final InterpretedClass startLookupClass; // The superclass where lookup begins

  BoundSuper(this.instance, this.startLookupClass);
}

/// Represents 'super' bound to an instance when the direct superclass is bridged.
class BoundBridgedSuper {
  final InterpretedInstance instance; // The actual 'this' instance
  final BridgedClass
  startLookupClass; // The bridged superclass where lookup begins

  BoundBridgedSuper(this.instance, this.startLookupClass);
}

/// Represents 'super' bound to an instance whose class's superclass is
/// `Object`: no interpreted superclass, no bridged superclass and no bridged
/// mixin. Its members are `Object`'s ([InterpretedInstance.objectMember]).
class BoundObjectSuper {
  final InterpretedInstance instance; // The actual 'this' instance

  BoundObjectSuper(this.instance);
}

/// Represents an interpreted record value.
class InterpretedRecord {
  /// Positional field values in order.
  final List<Object?> positionalFields;

  /// Named field values.
  final Map<String, Object?> namedFields;

  InterpretedRecord(this.positionalFields, this.namedFields);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! InterpretedRecord) return false;

    // Basic equality check (deep equality might be needed depending on use case)
    if (positionalFields.length != other.positionalFields.length ||
        namedFields.length != other.namedFields.length) {
      return false;
    }

    // Check positional fields
    for (int i = 0; i < positionalFields.length; i++) {
      if (positionalFields[i] != other.positionalFields[i]) return false;
    }

    // Check named fields (order doesn't matter, check keys and values)
    for (final key in namedFields.keys) {
      if (!other.namedFields.containsKey(key) ||
          namedFields[key] != other.namedFields[key]) {
        return false;
      }
    }

    return true;
  }

  @override
  int get hashCode {
    // Simple hash code calculation
    int result = 17;
    result = 31 * result + Object.hashAll(positionalFields);
    // Combine hash codes of named fields (order independent)
    int namedHash = 0;
    for (var entry in namedFields.entries) {
      namedHash ^= Object.hash(entry.key, entry.value);
    }
    result = 31 * result + namedHash;
    return result;
  }

  @override
  String toString() {
    final posStr = positionalFields.join(', ');
    final namedStr = namedFields.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');
    final parts = [
      if (posStr.isNotEmpty) posStr,
      if (namedStr.isNotEmpty) namedStr,
    ];
    return '(${parts.join(', ')})';
  }
}

/// Represents an enum definition at runtime.
class InterpretedEnum implements RuntimeType {
  @override
  final String name;

  /// The environment where the enum was declared.
  final Environment declarationEnvironment;

  /// List of enum value names (in declaration order).
  final List<String> valueNames;

  /// Map of enum value names to their runtime instances (populated in interpretation pass).
  final Map<String, InterpretedEnumValue> values = {};

  /// The list of fully resolved enum value instances for the `values` getter.
  List<InterpretedEnumValue>? _valuesListCache;

  final Map<String, InterpretedFunction> methods =
      FrozenNameMap<InterpretedFunction>();
  final Map<String, InterpretedFunction> getters =
      FrozenNameMap<InterpretedFunction>();
  final Map<String, InterpretedFunction> setters =
      FrozenNameMap<InterpretedFunction>(); // Though unlikely for enums?
  final Map<String, InterpretedFunction> staticMethods =
      FrozenNameMap<InterpretedFunction>();
  final Map<String, InterpretedFunction> staticGetters =
      FrozenNameMap<InterpretedFunction>();
  final Map<String, InterpretedFunction> staticSetters =
      FrozenNameMap<InterpretedFunction>();
  final Map<String, Object?> staticFields = {};
  final Map<String, InterpretedFunction> constructors =
      FrozenNameMap<InterpretedFunction>();

  final List<SFieldDeclaration> fieldDeclarations = [];

  // Mixin support - similar to InterpretedClass
  List<InterpretedClass> mixins;
  List<BridgedClass> bridgedMixins;

  /// The visitor that declared this enum, so [InterpretedEnumValue.toString]
  /// can reach a script's `toString` override after the interpreter has
  /// unwound. See [InterpretedClass.declaringVisitor] — same wiring, same
  /// reason, assigned once per enum in `visitEnumDeclaration`.
  InterpreterVisitor? declaringVisitor;

  /// The instance method [name], searching this enum then its mixins.
  ///
  /// Same order as [InterpretedEnumValue.get] resolves one — own members first,
  /// then mixins in reverse declaration order so the last applied wins.
  InterpretedFunction? findInstanceMethod(String name) {
    final own = methods[name];
    if (own != null) return own;
    for (final mixin in mixins.reversed) {
      final fromMixin = mixin.methods[name];
      if (fromMixin != null) return fromMixin;
    }
    return null;
  }

  // Constructor used during Interpretation Pass (Populates members)
  InterpretedEnum(
    this.name,
    this.declarationEnvironment,
    this.valueNames, {
    List<InterpretedClass>? mixins,
    List<BridgedClass>? bridgedMixins,
  }) : mixins = mixins ?? [],
       bridgedMixins = bridgedMixins ?? [];

  // Constructor for Declaration Pass (Placeholder)
  InterpretedEnum.placeholder(
    this.name,
    this.declarationEnvironment,
    this.valueNames, {
    List<InterpretedClass>? mixins,
    List<BridgedClass>? bridgedMixins,
  }) : mixins = mixins ?? [],
       bridgedMixins = bridgedMixins ?? [];

  @override
  String toString() => '<enum $name>';

  /// Freezes the enum's function tables once declaration wiring is done
  /// (perf T6). Call at the end of the Pass-2 enum member loop. `staticFields`
  /// is excluded for the same deferred-initialization reason as classes.
  void freezeMemberTables() {
    _freezeTable(methods);
    _freezeTable(getters);
    _freezeTable(setters);
    _freezeTable(staticMethods);
    _freezeTable(staticGetters);
    _freezeTable(staticSetters);
    _freezeTable(constructors);
  }

  /// Returns the list of enum values for the static `values` getter.
  /// Populates the cache on first access during interpretation pass.
  List<InterpretedEnumValue> get valuesList {
    if (_valuesListCache == null) {
      if (values.length != valueNames.length) {
        // This shouldn't happen if interpretation pass is correct, but safeguard.
        throw StateD4rtException(
          "Enum '$name' values mismatch between declaration and interpretation.",
        );
      }
      // Ensure the order matches the declaration order
      _valuesListCache = valueNames.map((name) => values[name]!).toList();
    }
    return _valuesListCache!;
  }

  /// The interpreted and bridged types of the enum's `implements` clause.
  final List<InterpretedClass> interfaces = [];
  final List<BridgedClass> bridgedInterfaces = [];

  /// An enum is a subtype of itself, of `Enum` and `Object`, and of every
  /// mixin it applies and interface it implements, with their supertypes
  /// (ghissues19: it answered only for itself and Object, so `E.a is C` was
  /// false and a `C` parameter refused `E.a`).
  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    if (identical(this, other) ||
        other.name == 'Object' ||
        other.name == 'Enum') {
      return true;
    }
    for (final RuntimeType supertype in [
      ...mixins,
      ...bridgedMixins,
      ...interfaces,
      ...bridgedInterfaces,
    ]) {
      if (identical(supertype, other) || supertype.isSubtypeOf(other)) {
        return true;
      }
    }
    return false;
  }
}

/// Represents a specific value within an enum at runtime.
class InterpretedEnumValue implements RuntimeValue /* Add RuntimeValue */ {
  final InterpretedEnum parentEnum;
  final String name;
  final int index;
  final Map<String, Object?> _fields = {};

  // Constructor now needs the parent Enum definition
  InterpretedEnumValue(this.parentEnum, this.name, this.index);

  /// The enum's own `toString` override when the script declares one, and
  /// `EnumName.valueName` otherwise.
  ///
  /// SCE116. The DEFAULT was already right — which is why this was easy to
  /// miss: `P.a` is what a host wants and what Dart prints, so nothing looked
  /// broken until a script overrode `toString` and the override was ignored.
  @override
  String toString() => renderInterpretedToString(
    target: this,
    method: parentEnum.findInstanceMethod('toString'),
    visitor: parentEnum.declaringVisitor,
    fallback: () => '${parentEnum.name}.$name',
  );

  @override
  int get hashCode => Object.hash(parentEnum, index);

  @override
  bool operator ==(Object other) {
    // Enums compare by identity (same enum type and same index)
    return identical(this, other) ||
        (other is InterpretedEnumValue &&
            parentEnum ==
                other.parentEnum && // Check if they belong to the same enum
            index == other.index);
  }

  // RuntimeValue Implementation (get/set/valueType)
  @override
  RuntimeType get valueType => parentEnum; // The type of an enum value is the enum itself

  // Get: Field -> Instance Getter (executed) -> Instance Method (bound)
  @override
  Object? get(String memberName, [InterpreterVisitor? visitor]) {
    // Handle implicit 'name' property
    if (memberName == 'name') {
      if (Logger.isDebug) {
        Logger.debug(
          " [EnumValue.get] Accessing implicit property 'name'. Returning: $name",
        );
      }
      return name; // Return the stored name of the enum value
    }

    // Handle implicit 'index' property
    if (memberName == 'index') {
      if (Logger.isDebug) {
        Logger.debug(
          " [EnumValue.get] Accessing implicit property 'index'. Returning: $index",
        );
      }
      return index;
    }

    // 1. Check instance fields specific to this enum value
    if (_fields.containsKey(memberName)) {
      final fieldValue = _fields[memberName];
      if (Logger.isDebug) {
        Logger.debug(
          " [EnumValue.get] Found field '$memberName' with value: $fieldValue",
        );
      }
      return fieldValue;
    }

    // 2. Check instance getters defined on the enum
    final getter = parentEnum.getters[memberName];
    if (getter != null) {
      // We need to call the getter, binding `this` to `this` enum value instance
      // This requires the getter function to be callable with the instance
      if (visitor == null) {
        throw RuntimeD4rtException(
          "Internal error: Visitor required to execute enum getter '$memberName'.",
        );
      }
      final boundGetter = getter.bind(this);
      // Call the getter immediately with no arguments
      final getterResult = boundGetter.call(visitor, [], {});
      if (Logger.isDebug) {
        Logger.debug(
          " [EnumValue.get] Executed getter '$memberName'. Result: $getterResult",
        );
      }
      return getterResult;
    }

    // 3. Check instance methods defined on the enum
    final method = parentEnum.methods[memberName];
    if (method != null) {
      // Return the bound method
      final boundMethod = method.bind(this);
      if (Logger.isDebug) {
        Logger.debug(
          " [EnumValue.get] Found method '$memberName'. Returning bound method: $boundMethod",
        );
      }
      return boundMethod;
    }

    // 4. Check mixins (similar to InterpretedInstance)
    // Search in reverse order (last mixin wins)
    for (final mixin in parentEnum.mixins.reversed) {
      // Check mixin getters
      final mixinGetter = mixin.getters[memberName];
      if (mixinGetter != null) {
        if (visitor == null) {
          throw RuntimeD4rtException(
            "Internal error: Visitor required to execute mixin getter '$memberName'.",
          );
        }
        final boundGetter = mixinGetter.bind(this);
        final getterResult = boundGetter.call(visitor, [], {});
        if (Logger.isDebug) {
          Logger.debug(
            " [EnumValue.get] Executed mixin getter '$memberName' from '${mixin.name}'. Result: $getterResult",
          );
        }
        return getterResult;
      }

      // Check mixin methods
      final mixinMethod = mixin.methods[memberName];
      if (mixinMethod != null) {
        final boundMethod = mixinMethod.bind(this);
        if (Logger.isDebug) {
          Logger.debug(
            " [EnumValue.get] Found mixin method '$memberName' from '${mixin.name}'. Returning bound method.",
          );
        }
        return boundMethod;
      }
    }

    // 5. Check bridged mixins
    for (final bridgedMixin in parentEnum.bridgedMixins.reversed) {
      // Try getter first
      final getterAdapter = bridgedMixin.findInstanceGetterAdapter(memberName);
      if (getterAdapter != null) {
        if (visitor == null) {
          throw RuntimeD4rtException(
            "Internal error: Visitor required to execute bridged mixin getter '$memberName'.",
          );
        }
        if (Logger.isDebug) {
          Logger.debug(
            " [EnumValue.get] Executing bridged mixin getter '$memberName' from '${bridgedMixin.name}'.",
          );
        }
        try {
          return getterAdapter(visitor, this);
        } catch (e, s) {
          Logger.error(
            "Native exception during bridged mixin getter '$memberName': $e\n$s",
          );
          throw RuntimeD4rtException(
            "Native error in bridged mixin getter '$memberName': $e",
            originalException: e,
            originalStackTrace: s,
          );
        }
      }

      // Try method next
      final methodAdapter = bridgedMixin.findInstanceMethodAdapter(memberName);
      if (methodAdapter != null) {
        if (Logger.isDebug) {
          Logger.debug(
            " [EnumValue.get] Found bridged mixin method '$memberName' from '${bridgedMixin.name}'.",
          );
        }
        // Return a callable that wraps the bridged method
        return BridgedEnumMixinMethodCallable(
          this,
          methodAdapter,
          memberName,
          bridgedMixin.name,
        );
      }
    }

    // Property not found
    throw UndefinedMemberD4rtException(
      "Undefined property '$memberName' on enum value '$this'.",
      memberName: memberName,
      receiver: this,
    );
  }

  // Set: Instance Setter -> Field
  @override
  void set(String memberName, Object? value, [InterpreterVisitor? visitor]) {
    if (Logger.isDebug) {
      Logger.debug(
        "[EnumValue.set] called for '$this.$memberName' with value: $value",
      );
    }
    // 1. Check instance setters defined on the enum
    final setter = parentEnum.setters[memberName];
    if (setter != null) {
      // Call the setter, binding `this`
      setter.bind(this).call(visitor!, [value], {});
      return;
    }

    // 2. Set instance field specific to this enum value
    // Should only allow setting fields declared in the enum? Dart enums usually have final fields.
    // For now, allow setting for flexibility, like InterpretedInstance.
    _fields[memberName] = value;
  }

  // Public method to set fields during initialization
  void setField(String name, Object? value) {
    _fields[name] = value;
  }
}

// Represents a declared extension during interpretation.
class InterpretedExtension {
  final String? name; // Optional name of the extension

  /// The type the extension applies to; see [hasOnType].
  RuntimeType get onType => _onType!;
  RuntimeType? _onType;

  /// Whether [onType] is resolved. An extension declared in a library that is
  /// still loading, on a type not declared yet (an import cycle, or a barrel
  /// that has not reached the export), is registered at once - importers copy
  /// it with the module's exports - and gets its type from [resolveOnType] once
  /// the outermost load returns (GitHub #9). Until then no lookup applies it.
  bool get hasOnType => _onType != null;

  /// Sets [onType], on the extension and on its instance members.
  void resolveOnType(RuntimeType type) {
    _onType = type;
    for (final member in [...members.values, ...setters.values]) {
      if (member is InterpretedExtensionMethod) member.onType = type;
    }
  }

  final bool
  isOnNullableType; // G-DOV-10/11: Whether the extension is on T? (nullable)
  final Map<String, Callable>
  members; // Instance methods, getters, operators

  /// ghissues56: the instance setters, apart from [members], so a getter and
  /// a setter of one name (`int get w` / `set w(int v)`) are both kept - in
  /// one map the second replaced the first.
  final Map<String, Callable> setters;

  // Static members
  final Map<String, Callable> staticMethods;
  final Map<String, Callable> staticGetters;
  final Map<String, Callable> staticSetters;
  final Map<String, Object?> staticFields;

  /// The environment of the library that declares the extension; null for a
  /// bridged one. A `_` member applies only where it encloses the lookup's
  /// scope (ghissues91, GitHub #32).
  final Environment? declarationEnvironment;

  InterpretedExtension({
    this.name,
    this.declarationEnvironment,
    required RuntimeType? onType,
    this.isOnNullableType = false,
    required this.members,
    Map<String, Callable>? setters,
    Map<String, Callable>? staticMethods,
    Map<String, Callable>? staticGetters,
    Map<String, Callable>? staticSetters,
    Map<String, Object?>? staticFields,
  }) : _onType = onType,
       setters = setters ?? {},
       staticMethods = staticMethods ?? {},
       staticGetters = staticGetters ?? {},
       staticSetters = staticSetters ?? {},
       staticFields = staticFields ?? {};

  // Helper to find an instance member
  Callable? findMember(String name) {
    return members[name];
  }

  /// ghissues56: the instance setter [name] - from [setters], or a setter a
  /// caller put into [members] (the single map of earlier versions).
  Callable? findSetter(String name) {
    final setter = setters[name];
    if (setter != null) return setter;
    final member = members[name];
    return member is ExtensionMemberCallable && member.isSetter ? member : null;
  }

  // Helper to find a static method
  Callable? findStaticMethod(String name) {
    return staticMethods[name];
  }

  // Helper to find a static getter
  Callable? findStaticGetter(String name) {
    return staticGetters[name];
  }

  // Helper to find a static setter
  Callable? findStaticSetter(String name) {
    return staticSetters[name];
  }

  // Helper to get a static field
  Object? getStaticField(String name) {
    if (!staticFields.containsKey(name)) {
      throw RuntimeD4rtException.resolutionFailure(
        "Extension '${this.name ?? '<unnamed>'}' has no static field '$name'.",
      );
    }
    return staticFields[name];
  }

  // Helper to set a static field
  void setStaticField(String name, Object? value) {
    if (!staticFields.containsKey(name)) {
      throw RuntimeD4rtException.resolutionFailure(
        "Extension '${this.name ?? '<unnamed>'}' has no static field '$name'.",
      );
    }
    staticFields[name] = value;
  }
}

/// Represents a method call on a bridged superclass object.
/// Stores the specific native super object and the method adapter.
class BridgedSuperMethodCallable implements Callable {
  final Object
  superObject; // The actual native object from the bridged super constructor
  final BridgedMethodAdapter adapter; // The function adapter for the method
  final String methodName;
  final String bridgedClassName;

  BridgedSuperMethodCallable(
    this.superObject,
    this.adapter,
    this.methodName,
    this.bridgedClassName,
  );

  @override
  int get arity => 0; // Arity validation is done by the adapter

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    try {
      // Call the adapter, passing the stored native super object as the target
      return adapter(
        visitor,
        superObject,
        positionalArguments,
        namedArguments,
        typeArguments,
      );
    } on RangeError {
      // SCE74, third call path. Same defect as the two arms in `callable.dart`:
      // `RangeError extends ArgumentError`, so without this the clause below
      // swallows an SDK range failure raised by a bridged SUPERCLASS method
      // and reissues it as an uncatchable interpreter error. Narrowed, not
      // deleted, for the same reason — a plain `ArgumentError` here is still
      // an adapter's argument-shape complaint with no SDK counterpart.
      //
      // NO TEST REACHES THIS ARM, and that is a fact about a different gap
      // rather than about this fix. Measured 2026-09-21: a `super.` call
      // resolves only members the bridged superclass DECLARES, not ones it
      // inherits from its own bridged supertypes — `super.removeFirst()` on a
      // `ListQueue` subclass works and answers the SDK's `StateError`, while
      // `super.elementAt(0)` answers "Method 'elementAt' not found in bridged
      // superclass 'ListQueue'". Every member that raises a RangeError is an
      // inherited one, so no script can currently drive this path to one.
      //
      // The arm stays anyway: it is the same defect in the third of three
      // call paths, fixing two of three is the incompleteness this repo's
      // mirror rule exists to prevent, and rethrowing instead of rewrapping
      // cannot itself break anything. The resolution gap is filed separately.
      rethrow;
    } on ArgumentError catch (e) {
      throw RuntimeD4rtException(
        "Invalid arguments for bridged superclass method '$bridgedClassName.$methodName': ${e.message}",
      );
    } catch (e, s) {
      Logger.error(
        "Native exception during call to bridged superclass method '$bridgedClassName.$methodName': $e\n$s",
      );
      throw RuntimeD4rtException(
        "Native error in bridged superclass method '$bridgedClassName.$methodName': $e",
        originalException: e,
        originalStackTrace: s,
      );
    }
  }

  @override
  String toString() =>
      '<bridged super method $bridgedClassName.$methodName bound to $superObject>';
}

/// Represents a method call on a bridged mixin applied to an interpreted instance.
class BridgedMixinMethodCallable implements Callable {
  final InterpretedInstance instance;
  final BridgedMethodAdapter adapter;
  final String methodName;
  final String bridgedMixinName;
  // C10: Optional override target. When the bridged mixin is backed by a
  // native State proxy (e.g. RestorationMixin), the proxy is the correct
  // target for the adapter, not the InterpretedInstance.
  final Object? target;

  BridgedMixinMethodCallable(
    this.instance,
    this.adapter,
    this.methodName,
    this.bridgedMixinName, {
    this.target,
  });

  @override
  int get arity => 0; // Arity validation is done by the adapter

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    try {
      // C10: Prefer explicit target (set by dispatch site to nativeProxy
      // / bridgedSuperObject when a native mixin instance is required);
      // fall back to the InterpretedInstance for purely interpreted
      // bridged-mixin shapes.
      //
      // Step 3 (1449 plan): the dispatch site at the bridged-mixin lookup
      // in `Instance.get` sets `target` to `nativeProxy ?? bridgedSuperObject
      // ?? this`, so when the script class is a pure interpreted class with
      // no native shadow (e.g. `class _Node with DiagnosticableTreeMixin`),
      // `target` ends up as the InterpretedInstance itself and the adapter's
      // `D4.validateTarget<T>` cast then fails. Consult the interface-proxy
      // registry keyed by the bridged-mixin name to materialise a native
      // shadow that forwards back into the interpreter (e.g.
      // `_InterpretedDiagnosticableTreeMixin` overriding `toStringShort`,
      // `debugFillProperties`, `debugDescribeChildren`). The lookup runs
      // only when the explicit target is null *or* identical to the
      // InterpretedInstance — preserving the existing nativeProxy /
      // bridgedSuperObject precedence.
      Object effectiveTarget;
      if (target == null || identical(target, instance)) {
        final proxy = D4.tryCreateInterfaceProxyByName(
          bridgedMixinName,
          instance,
          visitor,
        );
        effectiveTarget = proxy ?? target ?? instance;
      } else {
        effectiveTarget = target!;
      }
      // D4 (Cluster D4 fix): wrap adapter dispatch in
      // `D4.withActiveVisitor` so that visitor-less D4 helpers invoked by
      // the adapter (e.g. `D4.getRequiredArg<RestorableProperty<Object?>>`
      // inside `RestorationMixin.registerForRestoration`) can resolve
      // interface proxies via `tryCreateInterfaceProxyWithVisitor<T>`.
      // Without this wrap, `_activeVisitor` is null and an
      // `InterpretedInstance` argument that needs a registered interface
      // proxy fails the `is T` cast.
      return D4.withActiveVisitor(
        visitor,
        () => adapter(
          visitor,
          effectiveTarget,
          positionalArguments,
          namedArguments,
          typeArguments,
        ),
      );
    } catch (e, s) {
      Logger.error(
        "[BridgedMixinMethodCallable] Native exception during call to '$bridgedMixinName.$methodName': $e\n$s",
      );
      throw RuntimeD4rtException(
        "Native error in bridged mixin method '$bridgedMixinName.$methodName': $e",
        originalException: e,
        originalStackTrace: s,
      );
    }
  }

  @override
  String toString() {
    return '<bridged mixin method $bridgedMixinName.$methodName>';
  }
}

/// Callable for bridged mixin methods on enum values
class BridgedEnumMixinMethodCallable implements Callable {
  final InterpretedEnumValue enumValue;
  final BridgedMethodAdapter adapter;
  final String methodName;
  final String bridgedMixinName;

  BridgedEnumMixinMethodCallable(
    this.enumValue,
    this.adapter,
    this.methodName,
    this.bridgedMixinName,
  );

  @override
  int get arity => 0; // Arity validation is done by the adapter

  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArguments, [
    Map<String, Object?> namedArguments = const {},
    List<RuntimeType>? typeArguments,
  ]) {
    try {
      // Pass the enum value as the target for the adapter
      return adapter(
        visitor,
        enumValue,
        positionalArguments,
        namedArguments,
        typeArguments,
      );
    } catch (e, s) {
      Logger.error(
        "[BridgedEnumMixinMethodCallable] Native exception during call to '$bridgedMixinName.$methodName': $e\n$s",
      );
      throw RuntimeD4rtException(
        "Native error in bridged mixin method '$bridgedMixinName.$methodName': $e",
        originalException: e,
        originalStackTrace: s,
      );
    }
  }

  @override
  String toString() {
    return '<bridged enum mixin method $bridgedMixinName.$methodName>';
  }
}

/// Lim-1 FIX: Represents an extension type definition at runtime.
/// Extension types are inline classes that provide a zero-cost abstraction.
class InterpretedExtensionType implements Callable, RuntimeType {
  @override
  final String name;
  final String representationFieldName;
  final RuntimeType? representationType;
  final Environment definitionEnvironment;
  final Map<String, InterpretedFunction> getters;
  final Map<String, InterpretedFunction> methods;
  final Map<String, InterpretedFunction> setters;

  InterpretedExtensionType(
    this.name,
    this.representationFieldName,
    this.representationType,
    this.definitionEnvironment,
    this.getters,
    this.methods,
    this.setters,
  );

  /// The visitor that declared this extension type, so
  /// [InterpretedExtensionTypeInstance.toString] can reach a script's
  /// `toString` override after the interpreter has unwound. Assigned once in
  /// `visitExtensionTypeDeclaration`.
  InterpreterVisitor? declaringVisitor;

  @override
  int get arity => 1; // Extension types take one positional argument (the wrapped value)

  /// Call creates an instance wrapping the representation value
  @override
  Object? call(
    InterpreterVisitor visitor,
    List<Object?> positionalArgs, [
    Map<String, Object?>? namedArgs,
    List<RuntimeType>? typeArguments,
  ]) {
    if (positionalArgs.isEmpty) {
      throw RuntimeD4rtException(
        "Extension type '$name' requires exactly one positional argument",
      );
    }
    final representationValue = positionalArgs[0];
    return InterpretedExtensionTypeInstance(this, representationValue);
  }

  @override
  bool isSubtypeOf(RuntimeType other, {Object? value}) {
    // Extension types are subtypes of their representation type
    if (other == this) return true;
    if (representationType != null) {
      return representationType!.isSubtypeOf(other, value: value);
    }
    return false;
  }

  @override
  String toString() => '<extension type $name>';
}

/// An instance of an extension type
class InterpretedExtensionTypeInstance implements RuntimeValue {
  final InterpretedExtensionType extensionType;
  final Object? representationValue;

  InterpretedExtensionTypeInstance(
    this.extensionType,
    this.representationValue,
  );

  @override
  RuntimeType get valueType => extensionType;

  /// Get a property (field or getter) on this extension type instance
  @override
  Object? get(String propertyName, [InterpreterVisitor? visitor]) {
    // Check if accessing the representation field
    if (propertyName == extensionType.representationFieldName) {
      return representationValue;
    }

    // Check for getters defined on the extension type
    final getter = extensionType.getters[propertyName];
    if (getter != null && visitor != null) {
      // G-DOV3-1 FIX: Bind 'this' to the extension type instance, then call with empty args
      // Getters take no arguments - they access 'this' via the bound environment
      return getter.bind(this).call(visitor, [], {});
    }

    // Check for methods defined on the extension type
    final method = extensionType.methods[propertyName];
    if (method != null) {
      // Return the bound method for later invocation
      return method.bind(this);
    }

    throw RuntimeD4rtException.resolutionFailure(
      "Extension type '${extensionType.name}' has no property '$propertyName'",
    );
  }

  /// SCE116: an extension type IS its representation at run time, so this is
  /// the representation's own `toString`.
  ///
  /// It used to be `<instance of Y>`, a diagnostic string. That is wrong for a
  /// reason unrelated to overrides: `extension type Y(int v) {}` declares no
  /// `toString`, so the call erases to `Object.toString()` on the value Y wraps
  /// — real Dart prints `7`, not a description of the wrapper. The wrapper has
  /// no runtime existence to describe.
  ///
  /// An override, when the script declares one, is dispatched to before this
  /// point; see [toString].
  String get _representationString =>
      representationValue == null ? 'null' : representationValue.toString();

  /// The extension type's own `toString` override when the script declares
  /// one, and [_representationString] otherwise.
  @override
  String toString() => renderInterpretedToString(
    target: this,
    method: extensionType.methods['toString'],
    visitor: extensionType.declaringVisitor,
    fallback: () => _representationString,
  );

  @override
  void set(String name, Object? value, [InterpreterVisitor? visitor]) {
    // DFUB4: dispatch to a declared setter. The setter body runs with `this`
    // bound to this instance and typically mutates the (mutable) representation
    // object — the representation reference itself is final.
    final setter = extensionType.setters[name];
    if (setter != null && visitor != null) {
      setter.bind(this).call(visitor, [value], {});
      return;
    }
    throw RuntimeD4rtException.resolutionFailure(
      "Extension type '${extensionType.name}' has no setter '$name'",
    );
  }
}

/// The type of [InterpretedInstance.noNoSuchMethod].
class _NoNoSuchMethod {
  const _NoNoSuchMethod();
}

/// ghissues72: the `runtimeType` of an interpreted instance created with type
/// arguments - `Box<int>().runtimeType` - which Dart prints as `Box<int>`.
///
/// The class and its arguments: equal to another of the same class with the
/// same arguments, unequal to one with other arguments and to the class
/// itself (`Box<int>().runtimeType == Box` is false in Dart, `Box` meaning
/// `Box<dynamic>`). A native [Type], as `WrittenCollectionType` is for a
/// script's collection, so `is Type`, interpolation, `toString()` and use as
/// a map key behave as for any type.
class InterpretedGenericType implements Type {
  /// The class.
  final InterpretedClass klass;

  /// The type arguments the instance was created with.
  final List<RuntimeType> typeArguments;

  InterpretedGenericType(this.klass, this.typeArguments);

  @override
  String toString() =>
      '${klass.name}<${typeArguments.map((t) => t.name).join(', ')}>';

  @override
  bool operator ==(Object other) =>
      other is InterpretedGenericType &&
      identical(other.klass, klass) &&
      other.toString() == toString();

  @override
  int get hashCode => Object.hash(klass, toString());
}

// ghissues93 (GitHub #18): the `dynamic` a generic class's type parameter
// gets when its construction writes no type argument (SCF27), marked so that
// an extension adapter can tell it from a written `Box<dynamic>`
// (ExtensionTypeSource.fallback).
final Expando<bool> _unwrittenTypeArguments = Expando(
  'd4rt.unwrittenTypeArgument',
);

RuntimeType _markUnwritten(RuntimeType type) {
  _unwrittenTypeArguments[type] = true;
  return type;
}

/// Whether [type] is the `dynamic` the interpreter gave a generic class's
/// type parameter because its construction wrote no type argument (`Box(3)`,
/// where Dart infers one) - not a written `Box<dynamic>()`.
bool isUnwrittenTypeArgument(RuntimeType type) =>
    _unwrittenTypeArguments[type] ?? false;
