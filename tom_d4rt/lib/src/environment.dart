import 'dart:collection';

import 'package:tom_d4rt/d4rt.dart';
import 'package:tom_d4rt/src/unbridged_reasons.dart';
import 'package:tom_d4rt/src/utils/extensions/string.dart';

/// A wrapper for lazy-evaluated global getters with optional setter support.
///
/// When a [GlobalGetter] is stored in the environment and accessed via
/// [Environment.get], the getter function is invoked and the result is
/// returned. This enables lazy evaluation of global variables that may
/// not be initialized at registration time.
///
/// If a [setter] is provided, the [GlobalGetter] also supports assignment.
/// When assigned to via [Environment.assign], the setter function is called
/// instead of replacing the wrapper in the environment.
///
/// ## Example:
/// ```dart
/// // Read-only global getter
/// environment.define('vscode', GlobalGetter(() => VSCode.instance));
///
/// // Global getter with setter support
/// int _counter = 0;
/// environment.define('counter', GlobalGetter(
///   () => _counter,
///   setter: (value) => _counter = value as int,
/// ));
/// ```
class GlobalGetter {
  /// The getter function that returns the value when called.
  final Object? Function() getter;

  /// Optional setter function for assignment support.
  /// If null, assignment to this global is not supported.
  final void Function(Object? value)? setter;

  /// Creates a new global getter wrapper.
  ///
  /// [getter] The function that returns the current value.
  /// [setter] Optional function to handle assignment. If null, assignment
  ///   will throw an error.
  GlobalGetter(this.getter, {this.setter});

  /// Calls the getter and returns the result.
  Object? call() => getter();

  /// Whether this global getter supports assignment.
  bool get hasSetter => setter != null;
}

/// A `key → BridgedClass` map whose entries may be stored as **deferred
/// thunks** rather than pre-built classes.
///
/// The substrate for the generator's lazy emission. [operator []] resolves
/// a thunk on first
/// access and **memoizes** the built [BridgedClass], so a heavy class body
/// (its seven member maps and all adapter closures) is constructed at most
/// once. [containsKey] / [keys] / [length] only consult the thunk keys, so
/// probing for a name never forces a build.
///
/// Used both name-keyed (`K = String`, lexical lookup) and type-keyed
/// (`K = Type`, native-object resolution). Today every entry is a trivial
/// `() => alreadyBuiltClass` thunk (registration still hands over built
/// classes — behaviour unchanged); once the generator emits genuinely
/// deferred thunks, the heavy body is built only when the name/type is
/// first touched during interpretation.
///
/// Mirror of the same class in `tom_d4rt_ast` `runtime/environment.dart`.
///
/// Public so the `D4rt`-level registries (`_bridgedDefLookupByType` and the
/// pooled `BridgeBundle.bridgedDefLookupByType`) can be thunk-backed too —
/// the generator's lazy emission stores a
/// `Type → thunk` entry at registration time without building the class.
class LazyBridgeRegistry<K> extends MapBase<K, BridgedClass> {
  final Map<K, BridgedClass Function()> _thunks = {};
  final Map<K, BridgedClass> _memo = {};

  /// Registers [key] as a deferred [thunk]. The [BridgedClass] is not built
  /// until [operator []] is first called for [key]; any previously memoized
  /// result is dropped so the new thunk wins.
  void putThunk(K key, BridgedClass Function() thunk) {
    _thunks[key] = thunk;
    _memo.remove(key);
  }

  /// Copies every deferred thunk (and any already-built memo) from [other]
  /// into this registry **without building** the unresolved thunks. Used to
  /// merge a pooled bundle's type lookup into a per-instance one (the lazy
  /// counterpart of `Map.addAll`, which would force a build via `forEach`).
  void addThunksFrom(LazyBridgeRegistry<K> other) {
    _thunks.addAll(other._thunks);
    _memo.addAll(other._memo);
  }

  @override
  BridgedClass? operator [](Object? key) {
    final cached = _memo[key];
    if (cached != null) return cached;
    final thunk = _thunks[key];
    if (thunk == null) return null;
    final built = thunk();
    _memo[key as K] = built;
    return built;
  }

  @override
  void operator []=(K key, BridgedClass value) {
    _thunks[key] = () => value;
    _memo[key] = value;
  }

  @override
  BridgedClass? remove(Object? key) {
    _thunks.remove(key);
    return _memo.remove(key);
  }

  @override
  Iterable<K> get keys => _thunks.keys;

  @override
  void clear() {
    _thunks.clear();
    _memo.clear();
  }
}

/// Represents the execution environment for interpreted code.
///
/// The Environment class manages variable bindings, function definitions,
/// class definitions, and bridged types for a specific scope. Environments
/// form a chain through their enclosing relationship, enabling lexical scoping.
///
/// ## Features:
/// - Variable and function storage
/// - Bridged class and enum registration
/// - Extension method management
/// - Prefixed imports support
/// - Scope chain traversal for name resolution
///
/// ## Example:
/// ```dart
/// final globalEnv = Environment();
/// final functionEnv = Environment(enclosing: globalEnv);
///
/// globalEnv.define('globalVar', 42);
/// functionEnv.define('localVar', 'hello');
///
/// // Will find 'globalVar' by traversing up the scope chain
/// final value = functionEnv.get('globalVar');
/// ```
class Environment {
  final Environment? _enclosing;
  final Map<String, Object?> _values = {};

  // ── S3b additive slot runtime (perf plan_3 §4.6 / §9.3) ───────────────────
  // Per-frame slot array for resolver-eligible block locals (a local read only
  // at depth 0, never an assignment target). Lazily allocated — the
  // overwhelming majority of frames declare no slottable local, so [_slots]
  // stays `null` at zero cost. Additive in S3b: a slotted `define` dual-writes
  // [_slots] AND [_values]; production reads still go through the name `get`;
  // a debug parity assert (`identical(getSlot, get)`) validates the slot model
  // against the live name model. S3c flips eligible reads onto [getSlot] and
  // demotes those locals out of [_values].
  List<Object?>? _slots;

  // name → slot index for the slotted locals of THIS frame. Used only on the
  // WRITE path ([defineSlot] / [assign]) to keep [_slots] in sync when a value
  // is set by a path other than the original `define` (async-init resume, late
  // initialization). The resolved READ path never consults this — it indexes
  // [_slots] by the coordinate's slot directly (note-6, §10.4). Stays `null`
  // on frames with no slotted local.
  Map<String, int>? _slotIndex;

  /// Sentinel for an allocated-but-unwritten slot — distinct from a real
  /// `null` binding, so a stale read is detectable in debug.
  static final Object _unset = Object();

  // Step d (perf plan_3 §4.5): the seven auxiliary collections below are
  // allocated *lazily*. Every Environment frame carries the hot `_values` map,
  // but the overwhelming majority of frames (function bodies, loop blocks,
  // catch clauses, …) register no bridge / enum / extension / prefixed import,
  // so these backing fields stay `null` and cost zero allocation. Each has a
  // pair of accessors:
  //   * the bare-named read view (`_bridgedClasses`, …) returns an empty
  //     `const` collection when the backing field is null — non-allocating and,
  //     being unmodifiable, a tripwire that throws if a write ever slips
  //     through it instead of the `…OrNew` getter;
  //   * the `…OrNew` write view allocates the real collection on first use.
  // Step #3 (import-optimization): the name and type bridge registries are
  // thunk-capable — each entry may be a deferred `() => BridgedClass` built and
  // memoized on first lookup. See [LazyBridgeRegistry].
  LazyBridgeRegistry<String>? _bridgedClassesRaw;
  // Same-name bridge overflow: when two distinct bridges register under the
  // same simple name (e.g. `tom_doc_scanner` and `tom_md2latex` both export a
  // `MarkdownParser`), `_bridgedClasses` keeps only the last-registered one.
  // The bridges it displaced are stashed here so callers that enumerate every
  // candidate (`findAllBridgedClassesByName`, the ambiguity report) can still
  // see them. Null until a genuine name collision occurs — the common
  // one-bridge-per-name case allocates nothing.
  Map<String, List<BridgedClass>>? _shadowedBridgesRaw;
  // Declaring source URI per registered simple name, needed to derive the
  // qualifier a script uses to disambiguate. Written only for registrations
  // that supply a source URI (the generated bridge modules all do).
  Map<String, String>? _bridgeSourceUrisRaw;
  // Simple names declared by two or more DIFFERENT native classes that are in
  // scope unprefixed — Dart's ambiguous-import situation. Maps the name to
  // `qualifier → source URI` for every candidate, which is both the error
  // report and the set of `qualifier.Name` aliases registered in
  // [_prefixedImports]. Null until a genuine ambiguity arises, which is the
  // overwhelmingly common case (one collision in ~1000 bridged names across
  // the whole Tom bridge corpus).
  Map<String, Map<String, String>>? _ambiguousBridgeNamesRaw;
  // Names whose bridge arrived through an `import` merge rather than ambient
  // pre-registration. Dart's rules differ for the two: an import overrides an
  // ambient definition, but two imports that disagree make the name ambiguous.
  // See the conflict branch of [importEnvironment].
  Set<String>? _importedBridgeNamesRaw;
  // The unprefixed imports of the module this environment is the scope of —
  // what an ambiguity found further up the chain is narrowed by. Null except
  // at module scopes; see [recordUnprefixedImport].
  List<_UnprefixedImport>? _unprefixedImportsRaw;
  LazyBridgeRegistry<Type>? _bridgedClassesLookupByTypeRaw;
  // GEN-115 Phase 2 — runtimeType→bridge resolution cache. Populated by
  // [toBridgedInstance] after a non-trivial step-2 / step-3 walk so that
  // repeat lookups of the same private impl type (e.g. _BodyBoxConstraints,
  // _BigIntImpl, FakeTimer) skip the O(N) iteration over every registered
  // bridge. Invalidated on every mutation of [_bridgedClassesLookupByType]
  // via [_invalidateResolutionCache].
  Map<Type, BridgedClass>? _resolvedTypeCacheRaw;
  // T4 (perf, plan_2 §6 / F3): negative resolution cache — the set of
  // runtimeTypes that have NO bridge (the full step-1/2/3 walk found nothing
  // and [toBridgedClass] threw). Without it, every wrap of a common unbridged
  // native — `InterpretedInstance` operands in `==`, scalar values with no
  // registered bridge, … — re-walks the whole env chain, iterates every
  // registered bridge's `isAssignable`, runs the name-fallback `toString`
  // scans in [toBridgedClass], then throws and is caught at the call
  // boundary, on EVERY call. Caching the miss collapses all of that to a
  // single set probe. Cleared together with [_resolvedTypeCache] on any
  // bridge-type mutation, so a later registration can still turn a cached
  // miss into a hit.
  Set<Type>? _unbridgedTypeCacheRaw;
  // GEN-135: runtimeType -> every bridged class whose `isAssignable` accepts
  // an object of that type, most specific first ([assignableBridgedClasses]).
  // Cleared with [_resolvedTypeCache].
  Map<Type, List<BridgedClass>>? _assignableBridgesCacheRaw;
  Map<String, BridgedEnum>? _bridgedEnumsRaw; // Store bridged enums
  // The enum counterpart of [_shadowedBridgesRaw]. Without it
  // `defineBridgedEnum` would warn and overwrite, so a displaced enum would
  // leave no trace but a log line that is off in a normal run, which lets a
  // collision go unnoticed. Keeping the displaced enum is what makes the
  // collision enumerable, and therefore assertable. Null until a genuine
  // collision occurs; the one-enum-per-name case allocates nothing.
  Map<String, List<BridgedEnum>>? _shadowedEnumsRaw;

  /// Enum aliases defined here, alias -> target name.
  Map<String, String>? _enumAliasTargetsRaw;
  List<InterpretedExtension>? _unnamedExtensionsRaw; // Store unnamed extensions
  Map<String, Environment>? _prefixedImportsRaw; // For prefixed imports

  // Read views — empty const when the backing field is null (no allocation).
  Map<String, BridgedClass> get _bridgedClasses =>
      _bridgedClassesRaw ?? const <String, BridgedClass>{};
  Map<Type, BridgedClass> get _bridgedClassesLookupByType =>
      _bridgedClassesLookupByTypeRaw ?? const <Type, BridgedClass>{};
  Map<Type, BridgedClass> get _resolvedTypeCache =>
      _resolvedTypeCacheRaw ?? const <Type, BridgedClass>{};
  Set<Type> get _unbridgedTypeCache => _unbridgedTypeCacheRaw ?? const <Type>{};
  Map<String, BridgedEnum> get _bridgedEnums =>
      _bridgedEnumsRaw ?? const <String, BridgedEnum>{};
  List<InterpretedExtension> get _unnamedExtensions =>
      _unnamedExtensionsRaw ?? const <InterpretedExtension>[];
  Map<String, Environment> get _prefixedImports =>
      _prefixedImportsRaw ?? const <String, Environment>{};

  // Write views — allocate the backing collection on first use.
  LazyBridgeRegistry<String> get _bridgedClassesOrNew =>
      _bridgedClassesRaw ??= LazyBridgeRegistry<String>();
  Map<String, List<BridgedClass>> get _shadowedBridgesOrNew =>
      _shadowedBridgesRaw ??= {};
  Map<String, String> get _bridgeSourceUrisOrNew => _bridgeSourceUrisRaw ??= {};
  Map<String, Map<String, String>> get _ambiguousBridgeNamesOrNew =>
      _ambiguousBridgeNamesRaw ??= {};
  Set<String> get _importedBridgeNames =>
      _importedBridgeNamesRaw ?? const <String>{};
  Set<String> get _importedBridgeNamesOrNew => _importedBridgeNamesRaw ??= {};
  LazyBridgeRegistry<Type> get _bridgedClassesLookupByTypeOrNew =>
      _bridgedClassesLookupByTypeRaw ??= LazyBridgeRegistry<Type>();
  Map<Type, BridgedClass> get _resolvedTypeCacheOrNew =>
      _resolvedTypeCacheRaw ??= {};
  Set<Type> get _unbridgedTypeCacheOrNew => _unbridgedTypeCacheRaw ??= {};
  Map<String, BridgedEnum> get _bridgedEnumsOrNew => _bridgedEnumsRaw ??= {};
  Map<String, List<BridgedEnum>> get _shadowedEnumsOrNew =>
      _shadowedEnumsRaw ??= {};
  List<InterpretedExtension> get _unnamedExtensionsOrNew =>
      _unnamedExtensionsRaw ??= [];
  Map<String, Environment> get _prefixedImportsOrNew =>
      _prefixedImportsRaw ??= {};

  /// OPEN B.9 — when this environment is the top execution scope of a static
  /// member, it holds *snapshots* of the owner class's static fields so that
  /// bare-identifier reads resolve without a class prefix. This marker records
  /// the owning class so that a bare-identifier *write* to one of those
  /// snapshotted fields can be propagated back to the class's authoritative
  /// static slot (`InterpretedClass.setStaticField`). Without it, the write
  /// would only mutate the discarded local snapshot and never survive the call.
  ///
  /// Only set on the static-member execution environment itself. That
  /// environment also receives the member's parameters and top-level locals,
  /// so the marker alone does not make a name a snapshot binding:
  /// [holdsStaticFieldSnapshot] says which names still are.
  InterpretedClass? staticFieldSnapshotOwner;

  /// The names whose binding here is still the static-field snapshot.
  ///
  /// A parameter or local of a static member that shares a static field's
  /// name is defined into the snapshot environment too, replacing the
  /// snapshot binding; the write-back propagation must not treat it as the
  /// static, or `static int f(int n) { n = n + 1; ... }` would write the
  /// class's `n`. [define] removes a name from this set.
  final Set<String> _staticSnapshotNames = {};

  /// Marks this environment as [owner]'s static-field snapshot, holding the
  /// snapshot of [names] (defined just before).
  void markStaticFieldSnapshot(InterpretedClass owner, Iterable<String> names) {
    staticFieldSnapshotOwner = owner;
    _staticSnapshotNames
      ..clear()
      ..addAll(names);
  }

  /// Whether [name]'s binding in this environment is still the static-field
  /// snapshot, not a parameter or local defined over it.
  bool holdsStaticFieldSnapshot(String name) =>
      _staticSnapshotNames.contains(name);

  /// Creates a new environment, optionally with an enclosing (parent) environment.
  ///
  /// [enclosing] The parent environment for lexical scoping. If null, this becomes a root environment.
  Environment({this._enclosing}) {
    D4rtDiag.envAllocs++;
  }

  /// Gets the enclosing (parent) environment, if any.
  Environment? get enclosing => _enclosing;

  /// The name a SETTER is bound under: Dart's own setter name, `v=`.
  ///
  /// A getter and a setter of one name are two declarations, and binding both
  /// under the plain name made the second replace the first. The setter lives
  /// under `v=`, which no identifier can spell, so a bare read of `v` finds the
  /// getter and a bare write asks for `v=`.
  static String setterKey(String name) => '$name=';

  /// The plain name a binding answers to for `show` / `hide`: a setter's `v=`
  /// is `v`, so `show v` imports the getter and the setter together.
  static String _combinatorName(String bindingName) =>
      bindingName.length > 1 && bindingName.endsWith('=')
      ? bindingName.substring(0, bindingName.length - 1)
      : bindingName;

  /// Gets the map of variable bindings in this environment.
  Map<String, Object?> get values => _values;

  /// Gets the names of all bridged classes registered in this environment.
  List<String> get bridgedClassNames => _bridgedClasses.keys.toList();

  /// Gets the names of all bridged enums registered in this environment.
  List<String> get bridgedEnumNames => _bridgedEnums.keys.toList();

  /// Defines a new variable or function in this environment.
  ///
  /// [name] The name of the variable or function.
  /// [value] The value to bind to the name.
  ///
  /// If a name is already defined or conflicts with a bridged type,
  /// a warning will be logged.
  /// The resolved declared type of a typed local, by name.
  ///
  /// Declaring `int x` and later assigning to it are two moments, and only the
  /// first carries the annotation. The other three binding sites — a parameter,
  /// a typed pattern, a for-each loop variable — check at a single moment and
  /// need remember nothing; this one does, which is the whole reason it was the
  /// last of the four to be closed.
  ///
  /// Null until a typed local is declared in THIS environment, so a frame with
  /// none pays one null probe per assignment.
  Map<String, ResolvedBinding>? _declaredTypes;

  /// The written type annotation of a typed local or parameter,
  /// by name - the AST node itself, resolved only when an extension call on
  /// that name needs its type arguments (an extension's type parameters are
  /// inferred from the receiver's static type, and a written type is the one
  /// static type the interpreter has).
  Map<String, Object>? _declaredAnnotations;

  /// Records [annotation] as the type [name] was written with here.
  void declareAnnotation(String name, Object annotation) {
    (_declaredAnnotations ??= <String, Object>{})[name] = annotation;
  }

  /// The annotation the nearest declaration of [name] was written with, or
  /// null when that declaration has none or [name] is not declared.
  Object? declaredAnnotationOf(String name) {
    for (Environment? env = this; env != null; env = env._enclosing) {
      if (env._values.containsKey(name) ||
          (env._slotIndex?.containsKey(name) ?? false)) {
        return env._declaredAnnotations?[name];
      }
    }
    return null;
  }

  /// Records [binding] as the declared type of [name] in this environment, so
  /// [assign] can hold later writes to it.
  void declareType(String name, ResolvedBinding binding) {
    (_declaredTypes ??= <String, ResolvedBinding>{})[name] = binding;
  }

  void define(String name, Object? value, {String? sourceUri}) {
    // A parameter or local defined over a static-field snapshot binding
    // replaces it (see [holdsStaticFieldSnapshot]).
    _staticSnapshotNames.remove(name);
    if (_values.containsKey(name) ||
        _bridgedClasses.containsKey(name) ||
        _bridgedEnums.containsKey(name)) {
      // A top-level function or variable bridged by TWO packages under
      // one name does not take this branch: logging a warning nobody reads in
      // a normal run and silently binding the bare name to whichever
      // registered last would be an arbitrary pick. The class path rejects
      // that pick; this is the same rule on the functions and variables.
      //
      // Only a cross-package collision qualifies. A script redefining its own
      // variable, or an embedder re-registering without a source URI, keeps the
      // legacy overwrite — an error whose remedy does not exist is worse than
      // the pick it replaces, which is the rule [_markAmbiguousBridgeName]
      // already applies for classes.
      final prior = _values[name];
      if (sourceUri != null && _values.containsKey(name)) {
        if (_markAmbiguousBridgeName(name, prior, value, sourceUri)) return;
      } else {
        Logger.warn(
          "Redefining variable or colliding with bridged type: $name",
        );
      }
    }
    if (sourceUri != null) _bridgeSourceUrisOrNew[name] = sourceUri;
    _values[name] = value;
  }

  /// Writes [value] into this frame's slot array at [slot] and records the
  /// [name]→[slot] mapping, growing/allocating [_slots] lazily.
  ///
  /// S3b is **additive**: the caller still calls [define] to keep the name
  /// binding in [_values]; this records the parallel slot so the debug parity
  /// assert can validate the two views. The [name] is kept so a later [assign]
  /// to the same local keeps the slot in sync (the resolver only slots
  /// read-only locals, but async-init resume and late initialization set the
  /// value through a path other than the original `define`).
  void defineSlot(int slot, String name, Object? value) {
    var slots = _slots;
    if (slots == null) {
      slots = List<Object?>.filled(slot + 1, _unset, growable: true);
      _slots = slots;
    } else if (slot >= slots.length) {
      while (slots.length <= slot) {
        slots.add(_unset);
      }
    }
    slots[slot] = value;
    (_slotIndex ??= {})[name] = slot;
  }

  /// Reads the value at [slot] in THIS frame's slot array. The caller guarantees
  /// (via the static resolver's depth-0 coordinate) that the slot was written by
  /// a preceding [defineSlot] in the same frame. No name hashing — one list
  /// index (note-6, §10.4).
  Object? getSlot(int slot) => _slots![slot];

  /// Removes [name] from this environment's local [_values] map.
  ///
  /// Used by [D4rt.resetScriptDeclarations] (interpreter_unfixable.md
  /// §U28) to evict script-declared entries between `execute` /
  /// `executeBundle` calls while preserving the bridge maps. Returns
  /// whether an entry was removed. Does NOT walk the enclosing scope
  /// chain.
  ///
  /// Note: this only mutates [_values]. [_bridgedClasses], [_bridgedEnums],
  /// and [_bridgedClassesLookupByType] are left intact — bridge
  /// registrations survive a reset by design.
  bool removeLocalValue(String name) {
    if (!_values.containsKey(name)) return false;
    _values.remove(name);
    return true;
  }

  /// Registers a bridged class in this environment.
  ///
  /// [bridgedClass] The bridged class definition to register.
  ///
  /// This makes the native class available for use in interpreted code
  /// under the name specified by the bridged class definition.
  /// Registers a bridged class in this environment.
  ///
  /// [bridgedClass] The bridged class definition to register.
  ///
  /// This makes the native class available for use in interpreted code
  /// under the name specified by the bridged class definition.
  void defineBridge(BridgedClass bridgedClass, {String? sourceUri}) {
    // An already-built class registers as a trivial `() => obj` thunk; the
    // lazy substrate resolves it on first lookup and memoizes (behaviour
    // unchanged for eager callers). See [defineBridgeLazy].
    defineBridgeLazy(
      bridgedClass.name,
      bridgedClass.nativeType,
      () => bridgedClass,
      sourceUri: sourceUri,
    );
  }

  /// Registers a bridged class as a **deferred thunk** keyed by [name], plus a
  /// parallel `Type → thunk` entry under [nativeType] for native-object
  /// resolution. The [BridgedClass] is built (and memoized) only when [name]
  /// or [nativeType] is first resolved — the substrate the generator's lazy
  /// emission plugs into.
  ///
  /// In the common no-collision case the thunk is stored without building. A
  /// genuine same-name collision (another bridge / enum / value already holds
  /// [name]) resolves the new thunk eagerly so the displaced bridge can be
  /// preserved for candidate enumeration and the shadow list shares the same
  /// instance the memo will serve. Collisions are rare, so this does not
  /// regress the common lazy path.
  ///
  /// [sourceUri] is the URI of the library that *declares* the class (not the
  /// barrel it was imported through). It is what makes two same-named bridges
  /// distinguishable: when a second, different [nativeType] registers under an
  /// already-taken [name], the name becomes ambiguous — see
  /// [_markAmbiguousBridgeName].
  void defineBridgeLazy(
    String name,
    Type nativeType,
    BridgedClass Function() thunk, {
    String? sourceUri,
  }) {
    final priorBridge = _bridgedClassesRaw?[name];
    final collides =
        _values.containsKey(name) ||
        priorBridge != null ||
        _bridgedEnums.containsKey(name);
    if (collides) {
      // CHECK: Also collides with bridged enums / values.
      Logger.warn(
        "Redefining bridged class or colliding with existing definition: $name",
      );
      // Preserve a displaced same-name bridge so every candidate stays
      // enumerable (two packages exporting an identically named class).
      final built = thunk();
      _recordShadowedBridge(name, priorBridge, built);
      thunk = () => built;
      // Two DIFFERENT native classes under one simple name is Dart's
      // ambiguous-import case: the bare name stops resolving and the script
      // must qualify. Same nativeType means the same class arriving through a
      // second barrel — a re-export, not an ambiguity.
      if (priorBridge != null && priorBridge.nativeType != nativeType) {
        if (_markAmbiguousBridgeName(name, priorBridge, built, sourceUri)) {
          // This registration is a `dart:*` declaration that the sitting
          // non-platform one shadows. It stays reachable by qualifier and by
          // native type, but must not take the bare name — nor overwrite the
          // recorded source URI, which still describes the winner.
          _bridgedClassesLookupByTypeOrNew.putThunk(nativeType, thunk);
          _invalidateResolutionCache();
          return;
        }
      }
    }
    if (sourceUri != null) _bridgeSourceUrisOrNew[name] = sourceUri;
    _bridgedClassesOrNew.putThunk(name, thunk);
    _bridgedClassesLookupByTypeOrNew.putThunk(nativeType, thunk);
    _invalidateResolutionCache();
    Logger.debugLazy(() => "[Environment] Defined bridge for class: $name");
  }

  /// Records that [name] now designates two different classes, and registers a
  /// `qualifier.`[name] alias for each so a script can still say which one it
  /// means.
  ///
  /// The qualifier is the declaring library's package name — the same token a
  /// prefixed `import` would conventionally use — so
  /// `tom_doc_scanner.MarkdownParser` reads like ordinary Dart even though a
  /// replay script has no import directive to hang a prefix on.
  ///
  /// **The name is only rejected when the script has a way to say what it
  /// meant.** Two candidates that yield no qualifier, or the same one — bridges
  /// registered directly by an embedder without a source URI, or two libraries
  /// of one package — leave the legacy last-wins behaviour in place and log a
  /// warning instead. An error whose remedy does not exist would be worse than
  /// the arbitrary pick it replaces; every generated bridge module supplies a
  /// source URI, which is the case this rule exists for.
  ///
  /// Returns true when [replacement] is a platform declaration that [prior]
  /// shadows, meaning the caller must leave the bare [name] bound to [prior]
  /// — see [_isPlatformSourceUri].
  bool _markAmbiguousBridgeName(
    String name,
    Object? prior,
    Object? replacement,
    String? replacementSourceUri,
  ) {
    final priorSourceUri = _bridgeSourceUrisRaw?[name];
    final qualified = <String, ({String sourceUri, Object? bridge})>{};
    _collectAmbiguityCandidate(qualified, prior, priorSourceUri);
    _collectAmbiguityCandidate(qualified, replacement, replacementSourceUri);
    if (qualified.length < 2) {
      Logger.warn(
        "Bridged name '$name' is declared more than once, but the "
        "declarations cannot be told apart by package qualifier; the last "
        "registration wins.",
      );
      return false;
    }
    // Every candidate stays addressable as `qualifier.Name` whether or not the
    // bare name ends up rejected, so bind the aliases before deciding.
    qualified.forEach((qualifier, candidate) {
      _bindQualifierAlias(
        qualifier,
        name,
        candidate.bridge,
        candidate.sourceUri,
      );
    });
    // Dart's platform-library precedence: a declaration from a `dart:*` library
    // is shadowed by one from a non-platform library, silently and without
    // ambiguity. So `dart:ui`'s TextStyle and painting's TextStyle are two
    // different classes, yet naming `TextStyle` under both imports is legal Dart
    // and means painting's. Only peers — platform vs platform, or package vs
    // package — leave the name with no winner.
    final peers = _peersAfterPlatformPrecedence(qualified);
    if (peers.length < 2) {
      Logger.debugLazy(
        () =>
            "[Environment] Bridged name '$name' is declared by a platform and a "
            "non-platform library; the non-platform declaration wins the bare "
            "name (Dart platform precedence).",
      );
      // The bare name must end up on the non-platform declaration. The caller
      // binds `replacement`, so it only needs to step aside when `replacement`
      // is the platform one.
      return _isPlatformSourceUri(replacementSourceUri) &&
          !_isPlatformSourceUri(priorSourceUri);
    }
    final candidates = _ambiguousBridgeNamesOrNew.putIfAbsent(name, () => {});
    peers.forEach((qualifier, candidate) {
      candidates[qualifier] = candidate.sourceUri;
    });
    Logger.warn(
      "Bridged name '$name' is declared by more than one library; "
      "unqualified use is now an error. Qualify it as "
      "${candidates.keys.map((q) => '$q.$name').join(' or ')}.",
    );
    return false;
  }

  /// Records that the module this environment is the scope of imports
  /// [libraryUri] without a prefix, bringing the declarations of [surface] —
  /// the imported module's export environment — into scope unqualified,
  /// filtered by the import's [show] / [hide] combinators.
  ///
  /// This is what an ambiguity is judged against. A
  /// registry that holds every bridge the host registered — the AST runner's
  /// name baseline is one — marks a name ambiguous as soon as two libraries
  /// declare it, whether or not the reading script imports both. Dart decides
  /// ambiguity over the READER's imports, so [lookup] narrows the candidates
  /// to the packages these imports reach before it rejects the name.
  void recordUnprefixedImport(
    String libraryUri,
    Environment surface, {
    Set<String>? show,
    Set<String>? hide,
  }) {
    (_unprefixedImportsRaw ??= []).add(
      _UnprefixedImport(libraryUri, surface, show, hide),
    );
  }

  /// Resolves [name], which [owner] holds as ambiguous over [candidates]
  /// (`qualifier → source URI`), against the unprefixed imports of the module
  /// this lookup started in; throws [AmbiguousBridgedNameException] when they
  /// do not settle it.
  ///
  /// A candidate is in scope when an import that admits [name] reaches its
  /// package — the imported library's own, or that of any declaration the
  /// import made visible (a barrel re-exporting another package's class).
  /// Exactly one in scope is the class the script means. Two or more are
  /// Dart's ambiguous import, reported with just those. None, or no import
  /// record at all (a replay that imports everything, an environment used
  /// directly), leaves the registry's verdict: there is no basis to choose,
  /// and choosing anyway is the arbitrary pick the ambiguity rule exists to
  /// prevent.
  Object? _resolveAmbiguityInImportScope(
    String name,
    Environment owner,
    Map<String, String> candidates,
  ) {
    Environment? scope = this;
    while (scope != null && scope._unprefixedImportsRaw == null) {
      scope = scope._enclosing;
    }
    final imports = scope?._unprefixedImportsRaw;
    if (imports == null) throw AmbiguousBridgedNameException(name, candidates);

    final inScope = <String, String>{};
    candidates.forEach((qualifier, sourceUri) {
      if (imports.any((i) => i.admits(name) && i.reaches(qualifier))) {
        inScope[qualifier] = sourceUri;
      }
    });
    if (inScope.length == 1) {
      // Read the alias environment by KIND. This used to look only in
      // `_bridgedClasses`, so an ambiguous ENUM or VALUE narrowed correctly to
      // one candidate and then failed to retrieve it — the null fell through to
      // the throw below and the name stayed ambiguous however the script
      // imported. The narrowing was never the missing piece; the lookup was.
      final alias = owner._prefixedImports[inScope.keys.single];
      if (alias != null) {
        final bridge =
            alias._bridgedClasses[name] ??
            alias._bridgedEnums[name] ??
            (alias._values.containsKey(name) ? alias._values[name] : null);
        if (bridge != null) return bridge;
      }
    }
    throw AmbiguousBridgedNameException(
      name,
      inScope.length > 1 ? inScope : candidates,
    );
  }

  /// Drops the platform (`dart:*`) candidates when at least one non-platform
  /// candidate is present, leaving the set that genuinely competes for the bare
  /// name. A set that is all-platform or all-non-platform is returned unchanged.
  static Map<String, ({String sourceUri, Object? bridge})>
  _peersAfterPlatformPrecedence(
    Map<String, ({String sourceUri, Object? bridge})> qualified,
  ) {
    final nonPlatform = <String, ({String sourceUri, Object? bridge})>{};
    qualified.forEach((qualifier, candidate) {
      if (!_isPlatformSourceUri(candidate.sourceUri)) {
        nonPlatform[qualifier] = candidate;
      }
    });
    return nonPlatform.isEmpty ? qualified : nonPlatform;
  }

  /// Whether [sourceUri] names a platform library, i.e. a `dart:*` import.
  /// Platform declarations lose a same-name contest to non-platform ones.
  static bool _isPlatformSourceUri(String? sourceUri) =>
      sourceUri != null && sourceUri.startsWith('dart:');

  /// Marks [name] as imported and carries its declaring source URI across from
  /// the exporting environment, so a later import of a different class under
  /// the same name can be recognised as an ambiguity and reported with both
  /// qualifiers.
  void _noteImportedBridge(String name, Map<String, String>? sourceUris) {
    _importedBridgeNamesOrNew.add(name);
    final sourceUri = sourceUris?[name];
    if (sourceUri != null) _bridgeSourceUrisOrNew[name] = sourceUri;
  }

  /// Records one candidate under the qualifier derived from its source URI.
  /// Skips candidates with no derivable qualifier, and keeps the first claimant
  /// when two candidates map to the same qualifier — a qualifier that resolves
  /// to two classes disambiguates nothing.
  void _collectAmbiguityCandidate(
    Map<String, ({String sourceUri, Object? bridge})> qualified,
    Object? bridge,
    String? sourceUri,
  ) {
    if (sourceUri == null) return;
    final qualifier = _qualifierForSourceUri(sourceUri);
    if (qualifier == null) return;
    qualified.putIfAbsent(
      qualifier,
      () => (sourceUri: sourceUri, bridge: bridge),
    );
  }

  /// Makes `qualifier.`[name] resolve to [bridge], reusing the existing alias
  /// environment for [qualifier] when one is already bound (several ambiguous
  /// names can share a package).
  void _bindQualifierAlias(
    String qualifier,
    String name,
    Object? bridge,
    String sourceUri,
  ) {
    final env = _prefixedImportsOrNew[qualifier] ??= Environment();
    // The alias environment holds whatever KIND the ambiguous name
    // designates. It used to hold classes only, which is why an ambiguous enum
    // had no `qualifier.Name` to escape with — the name was simply overwritten
    // and the displaced declaration became unreachable.
    if (bridge is BridgedClass) {
      if (env.findBridgedClassByName(name) == null) {
        env.defineBridge(bridge, sourceUri: sourceUri);
      }
      return;
    }
    if (bridge is BridgedEnum) {
      if (!env._bridgedEnums.containsKey(name)) {
        env.defineBridgedEnum(bridge, sourceUri: sourceUri);
      }
      return;
    }
    if (!env._values.containsKey(name)) {
      env.define(name, bridge, sourceUri: sourceUri);
    }
  }

  /// Derives the qualifier a script writes from a declaring library URI:
  /// `package:tom_md2latex/src/markdown_parser.dart` → `tom_md2latex`,
  /// `dart:convert` → `convert`. Returns null when the URI yields nothing that
  /// is a legal identifier (a bare file path, say), in which case the class is
  /// simply not reachable by qualification.
  static String? _qualifierForSourceUri(String sourceUri) {
    String? candidate;
    if (sourceUri.startsWith('package:')) {
      final rest = sourceUri.substring('package:'.length);
      final slash = rest.indexOf('/');
      candidate = slash < 0 ? rest : rest.substring(0, slash);
    } else if (sourceUri.startsWith('dart:')) {
      candidate = sourceUri.substring('dart:'.length);
    }
    if (candidate == null || candidate.isEmpty) return null;
    return RegExp(r'^[A-Za-z_$][A-Za-z0-9_$]*$').hasMatch(candidate)
        ? candidate
        : null;
  }

  /// Clears the [_resolvedTypeCache]. Called from every site that mutates
  /// [_bridgedClassesLookupByType], because a newly-registered bridge can
  /// change the most-specific resolution for previously-cached runtimeTypes.
  void _invalidateResolutionCache() {
    _resolvedTypeCacheRaw?.clear();
    _unbridgedTypeCacheRaw?.clear();
    _assignableBridgesCacheRaw?.clear();
  }

  /// Looks up a bridged class by name, walking the enclosing scope chain.
  /// Returns null if no bridge with [name] is registered in this environment
  /// or any of its parents. Used by the property-access supertype-walk
  /// fallback in `interpreter_visitor.dart` to resolve getters/methods that
  /// are declared on a supertype bridge when the leaf bridge has no matching
  /// adapter (e.g. `_AnimatedEvaluation` wraps as `AnimationWithParentMixin`,
  /// whose bridge lacks `value`; the walk falls back to the `Animation`
  /// bridge where `value` is declared).
  BridgedClass? findBridgedClassByName(String name) {
    Environment? current = this;
    while (current != null) {
      final found = current._bridgedClasses[name];
      if (found != null) return found;
      current = current._enclosing;
    }
    return null;
  }

  /// Stashes a same-name bridge that a new registration is about to displace,
  /// so static/constructor resolution can fall back to it (two packages
  /// exporting an identically named class). No-op when [prior] is null or is
  /// the same instance as [replacement]. Also drops [replacement] from the
  /// shadow list, since it is becoming the primary.
  void _recordShadowedBridge(
    String name,
    BridgedClass? prior,
    BridgedClass replacement,
  ) {
    if (prior == null || identical(prior, replacement)) return;
    final shadowed = _shadowedBridgesOrNew.putIfAbsent(name, () => []);
    if (!shadowed.any((b) => identical(b, prior))) shadowed.add(prior);
    shadowed.removeWhere((b) => identical(b, replacement));
  }

  /// Returns every bridged class registered under [name] across the scope
  /// chain — the primary (last-wins) bridge of each scope first, followed by
  /// any same-name bridges it displaced.
  ///
  /// Used by static/constructor resolution to disambiguate identically named
  /// bridges from different packages (e.g. two libraries each exporting a
  /// `MarkdownParser`): when the primary bridge lacks the requested member, the
  /// caller can fall back to a sibling that declares it. Returns an empty list
  /// when no bridge with [name] is registered.
  List<BridgedClass> findAllBridgedClassesByName(String name) {
    final result = <BridgedClass>[];
    Environment? current = this;
    while (current != null) {
      final primary = current._bridgedClassesRaw?[name];
      if (primary != null && !result.any((b) => identical(b, primary))) {
        result.add(primary);
      }
      final shadowed = current._shadowedBridgesRaw?[name];
      if (shadowed != null) {
        for (final b in shadowed) {
          if (!result.any((x) => identical(x, b))) result.add(b);
        }
      }
      current = current._enclosing;
    }
    return result;
  }

  /// Pre-registers a bridge's native-type mapping for runtime type resolution.
  ///
  /// Unlike [defineBridge], this does NOT add [bridgedClass.name] to the
  /// lexical scope (`_bridgedClasses`). It only populates
  /// `_bridgedClassesLookupByType` so that [toBridgedInstance] can wrap
  /// native objects returned by bridge methods (e.g. `GestureSettings`
  /// returned by `GestureSettings.copyWith()`) regardless of whether the
  /// script's imports have been processed yet.
  ///
  /// Call this on `globalEnvironment` at interpreter-init time (after
  /// `ModuleLoader` is created but before any script runs) so that all
  /// registered bridges are available for native-object wrapping. The
  /// module-level [defineBridge] calls at import time will overwrite the
  /// type entry if necessary, but the type entry is always present.
  ///
  /// Mirrors the type-population step of [D4rtRunner._registerBridgedDefinitions].
  void registerBridgeType(BridgedClass bridgedClass) {
    registerBridgeTypeLazy(bridgedClass.nativeType, () => bridgedClass);
  }

  /// Lazy variant of [registerBridgeType]: registers a deferred [thunk] under
  /// [nativeType] in the type-only lookup without building the [BridgedClass]
  /// until the type is first resolved by [toBridgedInstance].
  ///
  /// Used by the warm-parent builders so importing a bridge package registers
  /// the type baseline without forcing every one of the package's classes to
  /// build up front.
  void registerBridgeTypeLazy(Type nativeType, BridgedClass Function() thunk) {
    _bridgedClassesLookupByTypeOrNew.putThunk(nativeType, thunk);
    _invalidateResolutionCache();
  }

  /// Propagates every bridge registered in this environment's type lookup
  /// to [target] for native-object resolution.
  ///
  /// Use case: stdlib modules (dart:math, dart:io, …) live in isolated
  /// per-stdlib environments to avoid lexical name collisions, but their
  /// native types (e.g. `_Random`) must still be discoverable from
  /// `globalEnvironment.toBridgedInstance` when a script passes a native
  /// instance through an interpreted function. Calling
  /// `stdlibEnv.propagateBridgeTypesTo(globalEnvironment)` after
  /// registration mirrors the type→bridge mapping without leaking the
  /// lexical name `Random` into globalEnvironment.
  ///
  /// Mirror of `tom_d4rt_ast` `Environment.propagateBridgeTypesTo`.
  /// The bridges of the stdlib libraries the script did NOT import, asked for
  /// a native value's type when every other pass misses.
  ///
  /// Imports govern which NAMES a script can write, not which members a value
  /// it already holds exposes: `stdout.encoding` is a `Utf8Codec` whatever the
  /// script imported. [propagateBridgeTypesTo] copies a module's type→bridge
  /// mappings here only when the module is imported, so without this a value
  /// whose bridge lives in an unimported library had no members at all. Set on
  /// the global environment by the module loader; the nearest one in the chain
  /// answers. Names are untouched — `Utf8Codec` stays unresolvable as a name.
  ///
  /// [structural] asks for the suffix rule instead of a precise match; the
  /// caller asks it only after the imported scope's own suffix rule missed.
  BridgedClass? Function(Type nativeType, {bool structural})?
  latentBridgeLookup;

  BridgedClass? _latentBridgeFor(Type nativeType, {bool structural = false}) {
    for (Environment? env = this; env != null; env = env._enclosing) {
      final lookup = env.latentBridgeLookup;
      if (lookup != null) return lookup(nativeType, structural: structural);
    }
    return null;
  }

  /// The type→bridge mappings this environment itself registered.
  Map<Type, BridgedClass> get registeredBridgeTypes =>
      Map.unmodifiable(_bridgedClassesLookupByType);

  /// The structural suffix rule over this environment's chain, for a
  /// registry that is not a script scope (the latent stdlib registry).
  BridgedClass? structuralSuffixBridge(Type nativeType) =>
      _structuralSuffixBridge(nativeType);

  void propagateBridgeTypesTo(Environment target) {
    if (identical(target, this)) return;
    var added = false;
    for (final entry in _bridgedClassesLookupByType.entries) {
      target._bridgedClassesLookupByTypeOrNew.putIfAbsent(entry.key, () {
        added = true;
        return entry.value;
      });
    }
    if (added) target._invalidateResolutionCache();
  }

  /// GEN-078: Registers a class alias that maps [aliasName] to an existing
  /// bridged class registered under [targetName].
  ///
  /// This allows deprecated type alias names (e.g., `MaterialStateProperty`)
  /// to resolve to their canonical bridged class (e.g., `WidgetStateProperty`).
  ///
  /// Returns whether the target was found. With [warnIfMissing] false a
  /// missing target is not logged: the module loader then retries the alias
  /// once the library's re-exports are merged (its target may come from a
  /// re-exported library, `material.dart`'s `MaterialStateProperty` →
  /// `widgets.dart`'s `WidgetStateProperty`).
  bool defineBridgeAlias(
    String aliasName,
    String targetName, {
    bool warnIfMissing = true,
  }) {
    // Walk the scope chain to find the target bridged class
    BridgedClass? target;
    Environment? current = this;
    while (current != null) {
      target = current._bridgedClasses[targetName];
      if (target != null) break;
      current = current._enclosing;
    }
    if (target == null) {
      // An alias may name an ENUM — `typedef MaterialState =
      // WidgetState;` — and the generator emits it beside the class aliases.
      // Looking among classes only defined nothing, so the alias was undefined
      // in every run.
      BridgedEnum? targetEnum;
      for (Environment? env = this; env != null; env = env._enclosing) {
        targetEnum = env._bridgedEnums[targetName];
        if (targetEnum != null) break;
      }
      if (targetEnum != null) {
        _bridgedEnumsOrNew[aliasName] = targetEnum;
        (_enumAliasTargetsRaw ??= {})[aliasName] = targetName;
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment] Defined bridge alias: $aliasName -> enum $targetName",
          );
        }
        return true;
      }
      if (!warnIfMissing) return false;
      Logger.warn(
        "[Environment] Cannot register alias '$aliasName' -> '$targetName': "
        "target class or enum not found",
      );
      return false;
    }
    _bridgedClassesOrNew[aliasName] = target;
    if (Logger.isDebug) {
      Logger.debug(
        "[Environment] Defined bridge alias: $aliasName -> $targetName",
      );
    }
    return true;
  }

  /// Converts a native object to a bridged instance if a bridge exists.
  ///
  /// [nativeObject] The native object to convert.
  ///
  /// Returns a [BridgedInstance] if a bridge is found for the object's type,
  /// otherwise throws a [D4rtException] (caller should handle).
  ///
  /// Resolution order:
  ///   1. Direct lookup by [Type] (most specific — bridges with explicit
  ///      [BridgedClass.nativeType]).
  ///   2. [BridgedClass.isAssignable] iteration — keeps the LAST match across
  ///      all enclosing environments. Bridges register general→specific, so
  ///      the last match is the most specific (e.g., CupertinoTextThemeData
  ///      wins over Diagnosticable). Required to disambiguate native types
  ///      whose name happens to be a prefix of another bridge's name —
  ///      e.g., `StringCharacters implements Characters`: without this step
  ///      the name-prefix fallback in [toBridgedClass] would wrap it as
  ///      `String`. Bucket #11 fix.
  ///   3. [toBridgedClass] name-based fallbacks (private impl types,
  ///      generic suffix matching, `*Impl` prefix matching). Used only when
  ///      neither direct type lookup nor isAssignable found a bridge.
  BridgedInstance? toBridgedInstance(Object? nativeObject) {
    if (nativeObject == null) {
      return null;
    }
    final runtimeType = nativeObject.runtimeType;

    // 1) Direct type lookup.
    Environment? current = this;
    while (current != null) {
      final direct = current._bridgedClassesLookupByType[runtimeType];
      if (direct != null) {
        return BridgedInstance(direct, nativeObject);
      }
      current = current._enclosing;
    }

    // 1b) Resolution cache. GEN-115 Phase 2: a previous call already paid
    //     the full step-2 / step-3 cost for this runtimeType; reuse it.
    //     Walks the env chain so a hit in any enclosing scope short-circuits.
    current = this;
    while (current != null) {
      final cached = current._resolvedTypeCache[runtimeType];
      if (cached != null) {
        return BridgedInstance(cached, nativeObject);
      }
      // T4 (perf, F3): negative-cache hit — a previous call already proved this
      // runtimeType has no bridge. Re-throw the same miss without re-walking the
      // chain, iterating every bridge, or running the name-fallback toString.
      if (current._unbridgedTypeCache.contains(runtimeType)) {
        throw RuntimeD4rtException(
          'Cannot bridge native object: No registered bridged class found '
          'for native type $runtimeType.',
        );
      }
      current = current._enclosing;
    }

    // 2) isAssignable iteration. Bridges may register in any order, so we
    //    collect ALL matches and then drop those that are supertypes of
    //    another match using [BridgedClass.transitiveSupertypeNames]. The
    //    remaining set is "leaf" matches; we pick the last one (preserves
    //    legacy LAST-wins behaviour when the registry doesn't disambiguate).
    //
    //    D2 fix: A native object whose runtimeType is a private impl of
    //    BoxConstraints (e.g. `_BodyBoxConstraints`) was wrapped as
    //    `Constraints` because the LAST-match-wins iteration picked the
    //    abstract base. With `BoxConstraints: [Constraints, ...]` registered
    //    in the supertype registry, the filter drops `Constraints` and
    //    keeps `BoxConstraints`, so `.maxWidth` resolves correctly.
    final allMatches = <BridgedClass>[];
    current = this;
    while (current != null) {
      for (final entry in current._bridgedClassesLookupByType.entries) {
        final bridge = entry.value;
        if (bridge.isAssignable != null && bridge.isAssignable!(nativeObject)) {
          allMatches.add(bridge);
        }
      }
      current = current._enclosing;
    }
    if (allMatches.isNotEmpty) {
      final filtered = _filterToMostSpecific(allMatches);
      final picked = filtered.isNotEmpty ? filtered.last : allMatches.last;
      _resolvedTypeCacheOrNew[runtimeType] = picked;
      return BridgedInstance(picked, nativeObject);
    }

    // 3) Name-based fallbacks (private impl, generic suffix, *Impl prefix).
    //    [toBridgedClass] will throw if no bridge matches — try the structural
    //    fallback (step 4) before giving up, and negative-cache the miss so
    //    repeats short-circuit (T4, F3).
    // 3) + 4) Name-shaped resolution, through the one entry that states the
    //    interpreter/native boundary ([_toBridgedClassForValue], SCE179). A
    //    miss is negative-cached so repeats short-circuit (T4, F3), and
    //    rethrown: callers use the throw to fall through to the bridged-ENUM
    //    registry.
    final BridgedClass bridgedClass;
    try {
      bridgedClass = _toBridgedClassForValue(nativeObject, structural: true);
    } on RuntimeD4rtException {
      _unbridgedTypeCacheOrNew.add(runtimeType);
      rethrow;
    }
    _resolvedTypeCacheOrNew[runtimeType] = bridgedClass;
    return BridgedInstance(bridgedClass, nativeObject);
  }

  /// GEN-135: every bridged class, in this scope chain, whose `isAssignable`
  /// accepts [nativeObject], the most specific first (by
  /// [BridgedClass.hierarchyDepth]; registration order among equals).
  ///
  /// [toBridgedInstance] wraps an object as ONE of them, its most specific
  /// class. A private native class that extends one bridged class and
  /// implements another (`_RenderInkFeatures extends RenderProxyBox
  /// implements MaterialInkController`) is wrapped as the deeper one, and the
  /// interface's members are reached only through this list. Cached per
  /// runtime type.
  List<BridgedClass> assignableBridgedClasses(Object nativeObject) {
    final runtimeType = nativeObject.runtimeType;
    final cached = _assignableBridgesCacheRaw?[runtimeType];
    if (cached != null) return cached;
    final matches = <BridgedClass>[];
    for (Environment? env = this; env != null; env = env._enclosing) {
      for (final bridge in env._bridgedClassesLookupByType.values) {
        if (bridge.isAssignable != null &&
            !matches.contains(bridge) &&
            bridge.isAssignable!(nativeObject)) {
          matches.add(bridge);
        }
      }
    }
    final indexed = matches.indexed.toList()
      ..sort((a, b) {
        final byDepth = b.$2.hierarchyDepth.compareTo(a.$2.hierarchyDepth);
        return byDepth != 0 ? byDepth : a.$1.compareTo(b.$1);
      });
    final ordered = List<BridgedClass>.unmodifiable([
      for (final (_, bridge) in indexed) bridge,
    ]);
    (_assignableBridgesCacheRaw ??= {})[runtimeType] = ordered;
    return ordered;
  }

  /// Whether [value] is owned by the interpreter rather than being a native
  /// object awaiting a bridge.
  ///
  /// Native enum values belong to the bridged-ENUM registry, which is separate
  /// from the bridged-CLASS registry that [toBridgedInstance] resolves against;
  /// `RuntimeType` / `RuntimeValue` / `Callable` are d4rt's own runtime
  /// representations. For all of these, guessing a bridge from the shape of the
  /// type name is not merely unhelpful — it produces a wrong answer where the
  /// caller expected the miss and had a correct path to fall through to.
  static bool _isInterpreterOwned(Object nativeObject) =>
      nativeObject is Enum ||
      nativeObject is RuntimeType ||
      nativeObject is RuntimeValue ||
      nativeObject is Callable ||
      // `InterpretedRecord` implements NONE of the four above, so the
      // predicate could not see it. Harmless only because no bridge is named
      // `Record` — a name-shaped guess needs a name to match, and Dart 3
      // records make a `Record` bridge entirely plausible. Added because the
      // predicate's contract is "is this the interpreter's own representation",
      // and a record is; leaving it out made the answer depend on the registry.
      //
      // Measured 2026-09-15: eight interpreter-owned type names match a bridge
      // name today (`BridgedEnum`/`InterpretedEnum` -> `Enum`,
      // `InterpretedFunction` -> `Function`, four `*RuntimeType` -> `Type`,
      // `TypeParameter` -> `Type` by PREFIX). All eight are `RuntimeType` or
      // `Callable`, so this predicate covers them.
      //
      // It is consulted at ONE place, [_toBridgedClassForValue], the entry to
      // every name-shaped pass for a caller that holds a value: both
      // [toBridgedInstance] and [getRuntimeType] come through it.
      // `toBridgedClass` itself cannot ask — it is given a `Type` — so its
      // own boundary is the PASS B corroboration requirement:
      // `tom_d4rt/test/scd147_interpreter_owned_boundary_test.dart` pins both.
      nativeObject is InterpretedRecord;

  /// Resolves [nativeType] by the longest bridge name that is a suffix of its
  /// name, walking the whole scope chain. See step 4 of [toBridgedInstance] for
  /// why this is a last resort and why it is not a pass inside
  /// [toBridgedClass].
  BridgedClass? _structuralSuffixBridge(Type nativeType) {
    final structuralName = _structuralBaseName(nativeType.toString());
    Environment? current = this;
    while (current != null) {
      final match = _longestNameSuffixMatch(current, structuralName);
      if (match != null) return match;
      current = current._enclosing;
    }
    return null;
  }

  /// From a list of `isAssignable` matches, return the "most specific"
  /// candidates — typically a single concrete type plus possibly unrelated
  /// mixins. Order is preserved so the caller can apply LAST-wins for
  /// tie-breaking among the leaves.
  ///
  /// **GEN-115 (Phase 1)** — When the generator-emitted
  /// [BridgedClass.hierarchyDepth] is populated for at least one match
  /// (`depth > 0`), specificity is decided by an O(n) `argmax(depth)`
  /// walk. This is exact-semantically equivalent to a Dart `is`-chain
  /// walk picking the most-specific declared type, and replaces the
  /// O(n²) name-based supertype-union walk that depended on the
  /// hand-maintained `_supertypeRegistry`.
  ///
  /// When every match has `depth == 0` (the legacy default for
  /// hand-written or not-yet-regenerated bridges) the resolver falls
  /// back to the older D2 algorithm: build the union of supertype names
  /// across all matches via [BridgedClass.transitiveSupertypeNames] and
  /// drop any match whose name appears in that union (it is an ancestor
  /// of another match).
  List<BridgedClass> _filterToMostSpecific(List<BridgedClass> matches) {
    if (matches.length <= 1) return matches;

    // GEN-115 fast path: depth-driven argmax. Activated when any match
    // carries a generator-emitted depth. We keep every match at the
    // maximum depth (stable order preserved) so LAST-wins among
    // unrelated-but-equally-specific leaves keeps working.
    int maxDepth = 0;
    for (final m in matches) {
      if (m.hierarchyDepth > maxDepth) maxDepth = m.hierarchyDepth;
    }
    if (maxDepth > 0) {
      return matches
          .where((m) => m.hierarchyDepth == maxDepth)
          .toList(growable: false);
    }

    // Legacy D2 path — name-based supertype elimination, kept for bridges
    // that have not yet been regenerated with a populated hierarchyDepth.
    final supertypeUnion = <String>{};
    for (final m in matches) {
      supertypeUnion.addAll(BridgedClass.transitiveSupertypeNames(m.name));
    }
    final leaves = matches
        .where((m) => !supertypeUnion.contains(m.name))
        .toList(growable: false);
    return leaves;
  }

  /// The value-level entry to [toBridgedClass], and the one place the
  /// interpreter/native boundary is stated.
  ///
  /// Every caller that resolves a bridge FOR A VALUE comes through here:
  /// step 3 of [toBridgedInstance] and both lookups in [getRuntimeType].
  /// [toBridgedClass] itself cannot state the boundary. It is given a `Type`,
  /// and Dart has no reflectionless way to ask whether a `Type` is one of the
  /// interpreter's own representations; [_isInterpreterOwned] needs the value.
  ///
  /// An interpreter-owned value still gets a bridge REGISTERED for its exact
  /// runtime type — that is a declaration, not a guess — but never one found
  /// by name. The corroboration requirement in PASS B, which is about
  /// bridge-to-bridge false positives, cannot be relied on to hold this
  /// boundary: with that corroboration ablated, `TypeParameter` resolved to
  /// the `Type` bridge through BOTH [toBridgedInstance] and [getRuntimeType],
  /// because the claim came from PASS B, before any later check could run.
  ///
  /// A miss THROWS, exactly as [toBridgedClass] does: callers use the throw as
  /// a control-flow signal to fall through to the bridged-enum registry.
  ///
  /// [structural] adds the suffix fallback when every other pass misses.
  /// Only [toBridgedInstance] asks for it; [getRuntimeType] keeps the passes
  /// [toBridgedClass] has, unchanged.
  BridgedClass _toBridgedClassForValue(
    Object value, {
    bool structural = false,
  }) {
    final runtimeType = value.runtimeType;
    if (_isInterpreterOwned(value)) {
      for (Environment? env = this; env != null; env = env._enclosing) {
        final exact = env._bridgedClassesLookupByType[runtimeType];
        if (exact != null) return exact;
      }
      throw RuntimeD4rtException(
        'Cannot bridge native object: No registered bridged class found for '
        'native type $runtimeType. It is owned by the interpreter, so no '
        'bridge is guessed for it from its name.',
      );
    }
    if (!structural) return toBridgedClass(runtimeType);
    // A FUNCTION IS NOT A CLASS NAME. A function type prints as
    // `(params) => Ret`, and every name-shaped pass reads its RETURN type:
    // step 3's generic suffix rule gave `() => Map<String, Object>` to `Map`,
    // step 4 below gave `(int) => int` to `int`, and a host callback
    // `(BuildContext) => Widget` went to `Widget`, whose adapters then ran
    // against a closure. A function value belongs to the `Function` bridge.
    // Only an EXACT registration for its type outranks that.
    if (value is Function) {
      for (Environment? env = this; env != null; env = env._enclosing) {
        final exact = env._bridgedClassesLookupByType[runtimeType];
        if (exact != null) return exact;
      }
      final functionBridge = findBridgedClassByName('Function');
      if (functionBridge != null) return functionBridge;
    }
    try {
      return toBridgedClass(runtimeType);
    } on RuntimeD4rtException {
      // 4) Structural suffix fallback. Dart names implementation types
      //    after the interface they implement — `_CompactIterator`,
      //    `_SplayTreeKeyIterator`, `_HashMapKeyIterator`, `RuneIterator`,
      //    `_CompactKeysIterable` — and step 3 already exploits that, but only
      //    for names that are BOTH public AND generic: the suffix rule sits in
      //    the `else if (name.contains('<'))` arm of an
      //    `if (name starts with '_') … else if …` chain, so it is unreachable
      //    for private names (they take the first arm) and for non-generic
      //    public names (they enter neither). Those two shapes are the entire
      //    reason the stdlib bridges carry hand-maintained `nativeNames`
      //    allowlists: the `Iterator` bridge alone enumerates seventeen private
      //    SDK types, and the eighteenth an SDK release introduces surfaces to
      //    the script author as "Undefined property or method 'moveNext' on
      //    _CompactIterator".
      //
      //    WHY IT LIVES HERE AND NOT IN `toBridgedClass`. It was implemented
      //    there first, as a fourth pass past the loose prefix fallback, on the
      //    reasoning that a pass firing only where an exception is already
      //    thrown cannot regress a working case. That reasoning is wrong, and
      //    the suite said so: 43 tests failed, all of them enum dispatch. The
      //    throw is not merely a failure report — callers USE it as a control
      //    flow signal, catching it and falling through to the bridged-ENUM
      //    registry, which is a different registry from bridged classes. A
      //    bridged enum named `SimpleEnum` suffix-matches the `Enum` bridge, so
      //    widening `toBridgedClass` silently claimed it and the fallthrough
      //    never ran. Resolving here instead keeps `toBridgedClass` — which
      //    `getRuntimeType` and others also call — exactly as it was, and
      //    confines the widening to the one path that actually wraps a native
      //    object.
      //
      //    INTERPRETER-OWNED VALUES ARE EXCLUDED for the same reason, and the
      //    exclusion is wider than it first looks. The obvious guard —
      //    "skip native Dart enum values" — was not enough: the object that
      //    actually reached here in the enum tests was d4rt's own
      //    `BridgedEnum`, whose NAME ends with `Enum`, so it was claimed by the
      //    `Enum` bridge. Interpreter runtime objects (`RuntimeType`,
      //    `RuntimeValue`, `Callable`) are not native objects awaiting a
      //    bridge; they are the interpreter's own representation, and a
      //    name-shaped guess about them is never meaningful. Nothing about a
      //    suffix can distinguish them, so the guess must not be attempted.
      //
      //    `nativeNames` stays the fast path and the explicit-ownership
      //    override: an entry there matches in step 3 and never reaches here,
      //    so a bridge can still claim a type whose name points elsewhere —
      //    which is required, because the SDK abbreviates often enough
      //    (`_StreamSinkWrapper` for `StreamSink`, `_ControllerSubscription`
      //    for `StreamSubscription`) that the naming convention alone is not
      //    sufficient.
      //    A LATENT BRIDGE (SCF44) is asked before the suffix guess: it is a
      //    precise match against a library the script did not import, and a
      //    precise answer beats a name-shaped one.
      final latent = _latentBridgeFor(runtimeType);
      if (latent != null) return latent;
      final match =
          _structuralSuffixBridge(runtimeType) ??
          _latentBridgeFor(runtimeType, structural: true);
      if (match == null) rethrow;
      if (Logger.isDebug) {
        Logger.debug(
          "[Environment] Matched native type '$runtimeType' to bridge "
          "'${match.name}' via structural suffix matching",
        );
      }
      return match;
    }
  }

  BridgedClass toBridgedClass(Type nativeType) {
    // Resolution is split into TWO chain walks so that a PRECISE match in a
    // far (enclosing) frame always beats a FUZZY name-prefix match in a near
    // frame. Before this split the loop tried every strategy — including the
    // loose G-DCLI-05 `startsWith` prefix fallback — within a single frame and
    // returned on the first hit, so a nearer frame's fuzzy match short-circuited
    // a more-correct precise match still waiting in an enclosing frame.
    //
    // Concrete failure (lazy-bridge substrate, step #17/#19): a
    // `MappedListIterable<…>` returned by `List.map(...).toList()` has its
    // precise `nativeNames` entry on the stdlib `Iterable` bridge, which (under
    // the warm-parent / per-module split) lives in an *enclosing* frame. A
    // nearer module frame carries the `Map` bridge but not `Iterable`, and
    // `"MappedListIterable".startsWith("Map")` made the fuzzy fallback wrap it
    // as `Map` — so `.toList()` failed. Walking all frames for precise matches
    // first, then all frames for the fuzzy fallback, resolves it to `Iterable`.
    final String nativeTypeNameFull = nativeType.toString();

    // PASS A — precise matching across the whole scope chain: exact Type
    // lookup, `_FooImpl → Foo` canonicalization, generic-base `name`/
    // `nativeNames` match, suffix match, name-exact, and longest-nativeName
    // prefix. Every strategy here is anchored on a declared bridge identity.
    Environment? current = this;
    while (current != null) {
      BridgedClass? bridgedClass =
          current._bridgedClassesLookupByType[nativeType];

      String nativeTypeName = nativeTypeNameFull;

      if (bridgedClass == null && (nativeTypeName.substring(0, 1) == '_')) {
        if (nativeTypeName.endsWith('Impl')) {
          nativeTypeName = nativeTypeName.substringBeforeLast('Impl');
        }
        // Cluster HASHSET FIX: when matching nativeNames by prefix, choose the
        // LONGEST matching nativeName so a more-specific bridge (e.g. Iterator
        // with `_HashSetIterator` in nativeNames) wins over a less-specific
        // bridge (e.g. Set with `_HashSet` in nativeNames, which is a prefix of
        // `_HashSetIterator`). The exact `name == cleanedName` check still wins
        // first for canonical `_FooImpl → Foo` mappings.
        final cleanedName = nativeTypeName.substring(1).substringBefore('<');
        bridgedClass = current._bridgedClassesLookupByType.entries
            .firstWhereOrNull((e) => e.value.name == cleanedName)
            ?.value;
        bridgedClass ??= _longestNativeNamePrefixMatch(current, nativeTypeName);
      } else if (bridgedClass == null && nativeTypeName.contains('<')) {
        // Extract the base type name before '<' for accurate matching.
        // Using contains() was too broad — e.g., 'ListMapView<int>'.contains('View<')
        // would falsely match the Flutter View widget bridge.
        final baseTypeName = nativeTypeName.substring(
          0,
          nativeTypeName.indexOf('<'),
        );
        bridgedClass = current._bridgedClassesLookupByType.entries
            .firstWhereOrNull(
              (e) =>
                  baseTypeName == e.value.name ||
                  (e.value.nativeNames?.contains(baseTypeName) ?? false),
            )
            ?.value;
      }
      bridgedClass ??= current._bridgedClassesLookupByType.entries
          .firstWhereOrNull((e) => e.value.name == nativeTypeName)
          ?.value;
      // Cluster HASHSET FIX: pick the LONGEST nativeName prefix so a
      // specific bridge (e.g. Iterator's `_HashSetIterator`) wins over a
      // less-specific bridge whose nativeName happens to be a shorter
      // prefix (e.g. Set's `_HashSet`).
      bridgedClass ??= _longestNativeNamePrefixMatch(current, nativeTypeName);

      if (bridgedClass != null) {
        return bridgedClass;
      }

      current = current._enclosing;
    }

    // PASS A2 — the SUFFIX fallback, across the whole chain, AFTER every
    // precise strategy has been tried in every frame.
    //
    // This used to run inside the loop above, so a FUZZY suffix
    // match in a NEARER frame beat a PRECISE `nativeNames` match in an
    // enclosing one. Under the lazy-bridge substrate the Flutter bridges sit in
    // the child frame and the stdlib bridges in the warm parent, so
    // `UnmodifiableSetView<String>` — named outright by the stdlib `Set`
    // bridge's `nativeNames` — resolved to Flutter's `View` WIDGET, because
    // `View` is the longest bridge name that is a suffix of
    // `UnmodifiableSetView` and it was reached one frame sooner. A script
    // passing `const <String>{'shiftLeft'}` to a `Set<String>` parameter was
    // then refused with `type 'View<String>' is not a subtype of type
    // 'Set<String>'`.
    //
    // THIS IS THE SAME LESSON AS THE PREFIX CASE, arriving at the strategy it
    // missed. `MappedListIterable → Map` was fixed by splitting resolution into
    // a precise chain walk and a fuzzy one; the suffix match is equally fuzzy —
    // it is anchored on the BRIDGE's name appearing inside the native type's,
    // not on any declared relationship — and it stayed frame-local, so
    // proximity kept beating precision for it alone.
    //
    // It can only move a resolution from a fuzzy answer to a precise one: every
    // candidate this walk can find was already reachable, just later.
    if (nativeTypeNameFull.contains('<')) {
      final suffixBase = nativeTypeNameFull.substring(
        0,
        nativeTypeNameFull.indexOf('<'),
      );
      current = this;
      while (current != null) {
        final match = _longestNameSuffixMatch(current, suffixBase);
        if (match != null) return match;
        current = current._enclosing;
      }
    }

    // PASS B — prefix fallback across the whole scope chain, CORROBORATED.
    //
    // Matching any registered bridge whose name is a >=3-character prefix of
    // the native type name, with nothing else asked, is what produced two of
    // the three false positives this method's header documents:
    // `MappedListIterable` claimed by `Map`, and `TextDirection` claimed by
    // `Text`. Routing one caller around PASS B repairs one case; narrowing the
    // pass stops the next name-shaped coincidence too.
    //
    // A NAME PREFIX IS A COINCIDENCE, NOT A RELATIONSHIP. The prefix is still
    // how a candidate is FOUND — it is cheap and it is what the G-DCLI-05 case
    // (`ProgressBothImpl` → `Progress`) looks like — but the bridge must also
    // DECLARE the connection, one of two ways:
    //
    //   * `nativeNames` names this type, so the bridge says it speaks for it;
    //   * the supertype registry relates the two names, so a hierarchy
    //     somebody registered says they are related.
    //
    // `isAssignable` is the obvious third corroboration and is NOT reachable
    // here: it takes a VALUE and this method is given only a `Type`. Callers
    // that hold the value already consult it (GEN-075 in
    // `BridgedClass.isSubtypeOf`); this is the path that cannot.
    //
    // MEASURED BEFORE NARROWING. A probe on every PASS B match across both
    // trees' full suites fired 12 times: 11 for one test's deliberately
    // prefix-named proxy, and once for `TextDirection` → `Text`, the known
    // false positive. G-DCLI-05's own case never reached PASS B at all — PASS A
    // resolves it today. So the rule this narrows had no measured legitimate
    // user, and the test that did rely on it now declares `nativeNames`, which
    // is the realignment rather than a workaround.
    //
    // AND MEASURED AGAINST THE FLUTTER CORPUS, which is where this
    // rule's heaviest use lives and which the unit suites cannot speak for:
    // the twins resolve the interpreter from pub.dev, so no corpus run
    // had ever exercised the narrowing. Both twins' base corpus, run serially
    // 2026-09-22 through the pre-publish path resolution at tom_d4rt
    // 1.175.0 / tom_d4rt_ast 0.157.0: **926 / 1 / 1 each**, against the
    // 927/1/0 hosted baseline, and the single failure is the same script in
    // both — a `const <String>{}` resolving to Flutter's `View` widget,
    // which is the SUFFIX pass (`_longestNameSuffixMatch`) and not this one.
    //
    // THE EXPECTED FINDING DID NOT MATERIALISE, and that is the result. The
    // todo predicted Flutter bridges would need `nativeNames` entries once the
    // prefix coincidence stopped covering for them. NONE did: no corpus
    // resolution was reaching PASS B uncorroborated. The two false positives
    // this rule is infamous for (`MappedListIterable` → `Map`,
    // `TextDirection` → `Text`) were both found BY the corpus, so the corpus
    // was the right place to ask — it simply answered no.
    //
    // When nothing corroborates, falling through to the throw below is more
    // honest than returning a wrong bridge: every caller already handles it,
    // and a wrong bridge is a silently wrong dispatch.
    //
    // HOW MUCH MORE HONEST, MEASURED. A case of
    // `scd133_registry_enum_resolution_test.dart` in both Flutter
    // twins ablates the enum branch of `getRuntimeType` and asks what THIS
    // path alone would return for every bridged enum in the live Flutter
    // registry. Under the published interpreter 104 of 213 came back as a
    // DIFFERENT bridge on the AST line, and 82 of 151 on the source line.
    // Under the narrowed rule, measured 2026-09-22 via the pre-publish
    // path resolution: zero on both lines — all 213 and all 151 throw. The
    // wrong-answer outcome is not reduced by the narrowing, it is gone. That
    // is the sentence above, priced over a registry rather than argued.
    current = this;
    while (current != null) {
      final bridgedClass = current._bridgedClassesLookupByType.entries
          .firstWhereOrNull((e) {
            final bridgeName = e.value.name;
            // The bridge name must be a substantial prefix of the native type
            // name — and that is only the candidate test, not the verdict.
            if (bridgeName.length < 3 ||
                !nativeTypeNameFull.startsWith(bridgeName) ||
                nativeTypeNameFull.length <= bridgeName.length) {
              return false;
            }
            return _prefixMatchIsCorroborated(e.value, nativeTypeNameFull);
          })
          ?.value;
      if (bridgedClass != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment] Matched native type '$nativeTypeNameFull' to bridge '${bridgedClass.name}' via corroborated prefix matching",
          );
        }
        return bridgedClass;
      }
      current = current._enclosing;
    }

    throw RuntimeD4rtException(
      'Cannot bridge native object: No registered bridged class found for native type $nativeType.',
    );
  }

  /// Whether [bridge] declares a relationship to [nativeTypeNameFull], beyond
  /// its name happening to be a prefix of it.
  ///
  /// Two corroborations, and both are things somebody WROTE DOWN rather
  /// than things a string comparison noticed:
  ///
  ///   * `nativeNames` names the type (or its base, before any type arguments).
  ///     That is the bridge saying "I speak for this native type".
  ///   * the supertype registry relates the two names in either direction —
  ///     `BridgedClass.registerSupertypes` is how a bridge package declares a
  ///     hierarchy, and an edge between them is a declared relationship.
  ///
  /// Deliberately NOT a third rule for "the name looks close enough". That is
  /// what PASS B already was.
  static bool _prefixMatchIsCorroborated(
    BridgedClass bridge,
    String nativeTypeNameFull,
  ) {
    final base = nativeTypeNameFull.split('<').first;
    final declared = bridge.nativeNames;
    if (declared != null &&
        (declared.contains(nativeTypeNameFull) || declared.contains(base))) {
      return true;
    }
    // Either direction: the registry records "X's supertypes include Y", and
    // which of the pair is the subtype depends on which way the bridge package
    // wrote the hierarchy.
    if (BridgedClass.transitiveSupertypeNames(base).contains(bridge.name)) {
      return true;
    }
    if (BridgedClass.transitiveSupertypeNames(bridge.name).contains(base)) {
      return true;
    }
    return false;
  }

  /// Strips a native type name down to the part the structural suffix rule can
  /// match against: generic arguments and a leading private `_` both carry no
  /// dispatch information.
  ///
  /// `_CompactIterator<int, String>` → `CompactIterator`, which then suffix-
  /// matches the `Iterator` bridge.
  static String _structuralBaseName(String nativeTypeName) {
    var name = nativeTypeName;
    final angle = name.indexOf('<');
    if (angle >= 0) {
      name = name.substring(0, angle);
    }
    if (name.startsWith('_')) {
      name = name.substring(1);
    }
    return name;
  }

  /// Finds the bridged class in [env] whose `name` is the LONGEST proper suffix
  /// of [baseTypeName].
  ///
  /// Longest-wins is the specificity rule: `_BodyBoxConstraints` ends with both
  /// `Constraints` and `BoxConstraints`, and `_HashSetIterator` would end with
  /// a hypothetical `Iterator` and `SetIterator`. Picking the longer name picks
  /// the more derived bridge. Names shorter than three characters are ignored
  /// for the same reason PASS B ignores them — a two-letter bridge name is a
  /// coincidence generator, not evidence.
  ///
  /// A bridge whose name equals [baseTypeName] outright is deliberately NOT
  /// matched here: that is an exact-name hit, which the precise passes own.
  BridgedClass? _longestNameSuffixMatch(Environment env, String baseTypeName) {
    BridgedClass? best;
    int bestLen = 0;
    for (final entry in env._bridgedClassesLookupByType.entries) {
      final name = entry.value.name;
      if (name.length < 3 || name.length <= bestLen) continue;
      if (baseTypeName.length <= name.length) continue;
      if (!baseTypeName.endsWith(name)) continue;
      bestLen = name.length;
      best = entry.value;
    }
    return best;
  }

  /// Finds the bridged class whose `nativeNames` contains the LONGEST entry
  /// that is a prefix of [nativeTypeName].
  ///
  /// Cluster HASHSET fix: When multiple bridges declare overlapping native
  /// name prefixes (e.g. Set has `_HashSet`, Iterator has `_HashSetIterator`),
  /// the previous `firstWhereOrNull` would match whichever bridge was
  /// registered first — typically Set, since it registers before Iterator in
  /// `core.dart`. That made `_HashSetIterator` resolve to Set's bridge and
  /// fail with `Bridged class 'Set' has no instance method named 'moveNext'`.
  /// Choosing the longest prefix means an exact `_HashSetIterator` entry on
  /// Iterator wins over Set's shorter `_HashSet` prefix.
  BridgedClass? _longestNativeNamePrefixMatch(
    Environment env,
    String nativeTypeName,
  ) {
    BridgedClass? best;
    int bestLen = 0;
    for (final entry in env._bridgedClassesLookupByType.entries) {
      final names = entry.value.nativeNames;
      if (names == null) continue;
      for (final name in names) {
        if (name.length > bestLen && nativeTypeName.startsWith(name)) {
          bestLen = name.length;
          best = entry.value;
        }
      }
    }
    return best;
  }

  // Method to define bridged enums
  void defineBridgedEnum(BridgedEnum bridgedEnum, {String? sourceUri}) {
    final name = bridgedEnum.name;
    if (_values.containsKey(name) ||
        _bridgedClasses.containsKey(name) ||
        _bridgedEnums.containsKey(name)) {
      // Same rule as classes and values — a cross-package same-name
      // enum is ambiguous, not last-wins. Before this, the displaced enum had
      // no `qualifier.Name` to be reached by either, so it was simply gone.
      final prior = _bridgedEnumsRaw?[name];
      if (sourceUri != null && prior != null) {
        if (_markAmbiguousBridgeName(name, prior, bridgedEnum, sourceUri)) {
          return;
        }
      } else {
        Logger.warn(
          "Redefining bridged enum or colliding with existing definition: $name",
        );
      }
    }
    if (sourceUri != null) _bridgeSourceUrisOrNew[name] = sourceUri;
    // Record before overwriting. The warning above is the only other
    // trace and it is off in a normal run, so without this the displaced enum
    // is simply gone — no candidate list, nothing for a guard to count. The
    // class path does this unconditionally; this is the same
    // bookkeeping on the namespace that lacked it.
    _recordShadowedEnum(name, _bridgedEnumsRaw?[name], bridgedEnum);
    _bridgedEnumsOrNew[name] = bridgedEnum;
    // An alias defined here follows its target's current
    // registration. Bridge files each register their own BridgedEnum of a
    // shared enum (Flutter's WidgetState is in three); an alias bound to the
    // first one kept it after a later registration replaced the name, so
    // `MaterialState` and `WidgetState` were two objects.
    _enumAliasTargetsRaw?.forEach((alias, target) {
      if (target == name) _bridgedEnumsOrNew[alias] = bridgedEnum;
    });
    Logger.debugLazy(() => "[Environment] Defined bridge for enum: $name");
  }

  /// Stashes a same-name enum that a new registration is about to displace, so
  /// every candidate stays enumerable via [findAllBridgedEnumsByName].
  ///
  /// The enum counterpart of [_recordShadowedBridge], with the same no-op
  /// cases: a null prior, or a prior that IS the replacement (a re-export of
  /// one definition through two paths, which is not a collision).
  void _recordShadowedEnum(
    String name,
    BridgedEnum? prior,
    BridgedEnum replacement,
  ) {
    if (prior == null || identical(prior, replacement)) return;
    final shadowed = _shadowedEnumsOrNew.putIfAbsent(name, () => []);
    if (!shadowed.any((e) => identical(e, prior))) shadowed.add(prior);
    shadowed.removeWhere((e) => identical(e, replacement));
  }

  /// Returns every bridged enum registered under [name] across the scope chain
  /// — the primary (last-wins) enum of each scope first, followed by any
  /// same-name enums it displaced.
  ///
  /// Mirrors [findAllBridgedClassesByName]. Returns an empty list when no enum
  /// with [name] is registered, and a single-element list in the ordinary case;
  /// a longer list means two different definitions are competing for the name,
  /// which is what `scc76_bridge_name_collision_test.dart` asserts against.
  List<BridgedEnum> findAllBridgedEnumsByName(String name) {
    final result = <BridgedEnum>[];
    Environment? current = this;
    while (current != null) {
      final primary = current._bridgedEnumsRaw?[name];
      if (primary != null && !result.any((e) => identical(e, primary))) {
        result.add(primary);
      }
      final shadowed = current._shadowedEnumsRaw?[name];
      if (shadowed != null) {
        for (final e in shadowed) {
          if (!result.any((x) => identical(x, e))) result.add(e);
        }
      }
      current = current._enclosing;
    }
    return result;
  }

  /// Checks if the given object is a bridged enum value
  BridgedEnum? findBridgedEnumForValue(Object value) {
    // Fast-path: bridged enums only ever wrap native Enum instances. Bailing
    // out early for non-enums avoids walking the entire enum registry (and,
    // since Cluster-D added a prefix-import recursion, prevents potential
    // cycles through `_prefixedImports` for non-enum values that callers in
    // `runtime_types.dart` may probe with).
    if (value is! Enum) return null;
    return _findBridgedEnumForValueImpl(value, <Environment>{});
  }

  BridgedEnum? _findBridgedEnumForValueImpl(
    Object value,
    Set<Environment> visited,
  ) {
    // Cluster-D follow-up (pointer_data_test stack overflow): prefixed
    // imports can form cycles in the env graph (a prefixed env's
    // `_enclosing` may point back into an env that already contains it
    // via `_prefixedImports`). Track visited envs to break the cycle.
    if (!visited.add(this)) return null;
    for (final bridgedEnum in _bridgedEnums.values) {
      for (final enumValue in bridgedEnum.values.values) {
        if (enumValue.nativeValue == value) {
          return bridgedEnum;
        }
      }
    }
    // Cluster-D (key_event_type_test): prefixed imports (e.g. `import 'dart:ui'
    // as ui`) store their bridged enums in a sibling environment under
    // _prefixedImports rather than on the _enclosing chain. Search those too
    // so enum-value lookup succeeds regardless of how the enum's library was
    // imported.
    for (final prefixedEnv in _prefixedImports.values) {
      final found = prefixedEnv._findBridgedEnumForValueImpl(value, visited);
      if (found != null) return found;
    }
    return _enclosing?._findBridgedEnumForValueImpl(value, visited);
  }

  /// Gets the BridgedEnumValue for a native enum value
  BridgedEnumValue? getBridgedEnumValue(Object value) {
    // Fast-path: bridged enums only ever wrap native Enum instances. Bailing
    // out early for non-enums avoids walking the entire enum registry (and,
    // since Cluster-D added a prefix-import recursion, prevents potential
    // cycles through `_prefixedImports` for non-enum values that callers in
    // `runtime_types.dart` may probe with).
    if (value is! Enum) return null;
    return _getBridgedEnumValueImpl(value, <Environment>{});
  }

  BridgedEnumValue? _getBridgedEnumValueImpl(
    Object value,
    Set<Environment> visited,
  ) {
    // Cluster-D follow-up (pointer_data_test stack overflow): prefixed
    // imports can form cycles in the env graph (a prefixed env's
    // `_enclosing` may point back into an env that already contains it
    // via `_prefixedImports`). Track visited envs to break the cycle.
    if (!visited.add(this)) return null;
    for (final bridgedEnum in _bridgedEnums.values) {
      for (final enumValue in bridgedEnum.values.values) {
        if (enumValue.nativeValue == value) {
          return enumValue;
        }
      }
    }
    // Cluster-D (key_event_type_test): prefixed imports (e.g. `import 'dart:ui'
    // as ui`) store their bridged enums in a sibling environment under
    // _prefixedImports rather than on the _enclosing chain. Search those too
    // so enum-value lookup succeeds regardless of how the enum's library was
    // imported.
    for (final prefixedEnv in _prefixedImports.values) {
      final found = prefixedEnv._getBridgedEnumValueImpl(value, visited);
      if (found != null) return found;
    }
    return _enclosing?._getBridgedEnumValueImpl(value, visited);
  }

  /// Sentinel returned by [lookup] when [name] resolves to no binding in the
  /// whole chain. A fresh identity object so it can never collide with a real
  /// stored value (including `null`). Lets callers on the hot path distinguish
  /// "absent" from "present-but-null" WITHOUT throwing — see [lookup].
  static final Object kNotFound = Object();

  /// Retrieves the value associated with [name], throwing
  /// `RuntimeD4rtException("Undefined variable: ...")` when it is absent.
  ///
  /// Thin wrapper over [lookup]: this is the throwing contract the bulk of the
  /// interpreter relies on. Resolution callers that fall back on a miss (e.g.
  /// implicit-`this` member access in [InterpreterVisitor.visitSimpleIdentifier])
  /// should call [lookup] directly to avoid the cost of constructing, throwing
  /// and catching an exception — with its stack-trace capture — on every miss.
  ///
  /// The message is built by [undefinedVariableMessage], which appends a reason
  /// when [name] is one of the deliberately-unbridged SDK identifiers.
  ///
  /// A variable initialized lazily - a static or top-level one with an
  /// initializer, or a `late` one - reads as its VALUE, initializing it if
  /// needed (GitHub #10), as any read of it in a script does. Code that must
  /// see the [LateVariable] holder itself, to assign through it, uses
  /// [getBinding].
  dynamic get(String name) {
    final value = getBinding(name);
    return value is LateVariable ? value.value : value;
  }

  /// The binding of [name] as stored, throwing like [get] when it is absent:
  /// a [LateVariable] holder is returned as the holder, uninitialized or not.
  dynamic getBinding(String name) {
    final deferred = _deferredPrefix;
    if (deferred != null && !_deferredLoaded && name != 'loadLibrary') {
      throw DeferredLibraryNotLoadedD4rtException(deferred);
    }
    final value = lookup(name);
    if (identical(value, kNotFound)) {
      throw undefinedNameError(name);
    }
    return value;
  }

  /// Whether [name] is defined anywhere in this environment's chain, WITHOUT
  /// evaluating it.
  ///
  /// [lookup] answers the same question but returns the VALUE, and for a
  /// registered global getter that means calling the host's getter. A
  /// pre-execution check that asks about every candidate name must not run
  /// host code, so it asks here. Every scope [lookup] consults is consulted:
  /// prefixed imports, values (a getter counts, uncalled), bridged classes and
  /// bridged enums, and an ambiguous name counts as defined — the ambiguity is
  /// reported where it is used.
  bool isDefined(String name) {
    // `prefix.Name` (PR #8): a relationship clause written with an import
    // prefix is asked about by its qualified name. It is defined when the
    // nearest scope importing [prefix] defines `Name`; an unknown prefix is
    // not defined, never a fallback to the bare name.
    final dot = name.indexOf('.');
    if (dot > 0) {
      final prefix = name.substring(0, dot);
      for (Environment? env = this; env != null; env = env._enclosing) {
        final imported = env._prefixedImports[prefix];
        if (imported != null) {
          return imported.isDefined(name.substring(dot + 1));
        }
      }
      return false;
    }
    for (Environment? env = this; env != null; env = env._enclosing) {
      if (env._prefixedImports.containsKey(name) ||
          env._values.containsKey(name) ||
          env._bridgedClasses.containsKey(name) ||
          env._bridgedEnums.containsKey(name) ||
          (env._ambiguousBridgeNamesRaw?.containsKey(name) ?? false)) {
        return true;
      }
    }
    return false;
  }

  /// Non-throwing variant of [get]: resolves [name] across the lexical chain
  /// (locals, bridged classes/enums, prefixed imports) and returns [kNotFound]
  /// instead of throwing when nothing matches.
  ///
  /// Why this exists: the lexical → implicit-`this` fallback in
  /// [InterpreterVisitor.visitSimpleIdentifier] runs on every bare-identifier
  /// read. For an instance-member reference (a field/getter named without
  /// `this.`) the lexical probe necessarily misses, and the old throwing [get]
  /// turned that routine miss into a thrown+caught `RuntimeD4rtException` with a
  /// captured stack trace — thousands per second under an animation loop,
  /// dominating both CPU and allocation. Returning a sentinel keeps the miss on
  /// the normal return path. (The rare malformed-prefix errors below still
  /// throw — they are genuine errors, not "not found".)
  Object? lookup(String name) {
    // Env.get is the single hottest interpreter path (perf plan round 2, T1).
    // Two structural choices keep it cheap:
    //   1. Walk the enclosing chain ITERATIVELY rather than via `get` recursion,
    //      so each scope level costs one loop turn instead of a virtual call
    //      plus re-entry of the per-level guards below.
    //   2. Probe `_values` ONCE on the local-hit path: read the value first and
    //      only fall back to `containsKey` when the read is null (to tell a key
    //      mapped to null from an absent key). The common non-null hit pays a
    //      single hash instead of `containsKey` + `[]`.
    Environment? env = this;
    while (env != null) {
      if (Logger.isDebug) {
        Logger.debug(
          '[Env.get] Attempting to get "$name" in env: ${env.hashCode}',
        ); // Log attempt + env hash
      }

      // Prefixed-import resolution only applies when this environment actually
      // holds prefixed imports — true only at import scopes (typically the
      // global env), never at the function/block/loop scopes walked on the hot
      // path. The `isNotEmpty` length-check is O(1) and lets us skip a
      // `containsKey` hash plus a `name.contains('.')` scan on every lookup.
      if (env._prefixedImports.isNotEmpty) {
        // Check first if the name directly corresponds to a prefixed import.
        if (env._prefixedImports.containsKey(name)) {
          if (Logger.isDebug) {
            Logger.debug(
              "[Env.get] Name '$name' corresponds to a prefixed import. Returning the prefixed environment.",
            );
          }
          return env._prefixedImports[name]; // Return the Environment itself.
        }

        // Check if it's a prefixed access (ex: math.pi)
        if (name.contains('.')) {
          final parts = name.split('.');
          if (parts.length == 2) {
            final prefix = parts[0];
            final identifier = parts[1];
            if (env._prefixedImports.containsKey(prefix)) {
              if (Logger.isDebug) {
                Logger.debug(
                  "[Env.get] Prefixed access for '$name'. Searching for '$identifier' in the prefixed environment '$prefix'.",
                );
              }
              // Recursive call on the stored environment for the prefix.
              // No need to check _enclosing here, the prefixed environment will do that.
              try {
                return env._prefixedImports[prefix]!.get(identifier);
              } on RuntimeD4rtException catch (e) {
                // If the identifier is not found in the prefixed environment, we want the original error to be propagated.
                // Or, according to the desired semantics, we could raise a new error indicating that 'identifier' was not found IN 'prefix'.
                throw RuntimeD4rtException.resolutionFailure(
                  "Undefined name '$identifier' in imported prefix '$prefix'. Original error: ${e.message}",
                  originalException: e.originalException,
                  originalStackTrace: e.originalStackTrace,
                );
              }
            } else {
              // The prefix itself is not found as a prefixed import.
              // We could fall into the normal search if 'prefix.identifier' is a valid variable name.
              // However, in Dart, an identifier cannot contain a '.' except for access.
              // So, if the prefix is not in _prefixedImports, it's an error.
              if (Logger.isDebug) {
                Logger.debug(
                  "[Env.get] Prefix '$prefix' for '$name' not found in prefixed imports.",
                );
              }
            }
          } else {
            // Handle the case of multiple points, for example a.b.c. For now, we only support prefix.identifier.
            Logger.warn(
              "[Env.get] Name '$name' contains multiple points, not supported for simple prefixed access.",
            );
            // Falling into the normal search could be an option, but let's raise an error for now
            // because it probably indicates an unexpected usage or an invalid variable name.
            throw RuntimeD4rtException(
              "Complex prefixed access not supported: $name. Use the form prefix.identifier.",
            );
          }
        }
      }

      // Normal search. Single probe: read once, only re-check `containsKey`
      // when the read returned null (key-mapped-to-null vs absent).
      final localValue = env._values[name];
      // A value bridged under one name by two packages is ambiguous,
      // and the check has to sit HERE, before the value is returned — this is
      // the first branch of the walk, so a check further down never runs for a
      // name that is in `_values`. The map is null until a real cross-package
      // collision occurs, so this is a null-read on the hot path.
      if (env._ambiguousBridgeNamesRaw?[name] case final ambiguous?
          when localValue != null || env._values.containsKey(name)) {
        return _resolveAmbiguityInImportScope(name, env, ambiguous);
      }
      if (localValue != null || env._values.containsKey(name)) {
        if (Logger.isDebug) {
          Logger.debug(
            '[Env.get] Found \'$name\' locally in env: ${env.hashCode}',
          );
        }
        // Unwrap GlobalGetter for lazy evaluation
        if (localValue is GlobalGetter) {
          return localValue();
        }
        return localValue;
      }

      // Bridged classes/enums are registered only at import/global scopes, so
      // these maps are empty at the function/block/loop scopes traversed on the
      // hot chain walk. The O(1) `isNotEmpty` guard skips a `containsKey` hash
      // at every such intermediate level.
      if (env._bridgedClasses.isNotEmpty &&
          env._bridgedClasses.containsKey(name)) {
        // Ambiguity is reported at the READ, not at registration — exactly as
        // Dart reports an ambiguous import at the reference site. The whole
        // bridge corpus is imported unprefixed into every script, so erroring
        // when the second declaration registers would break every script;
        // erroring here affects only scripts that actually name the ambiguous
        // symbol. The map is null until a genuine collision occurs, so the
        // guard is a null-read on the hot path.
        final ambiguous = env._ambiguousBridgeNamesRaw?[name];
        if (ambiguous != null) {
          return _resolveAmbiguityInImportScope(name, env, ambiguous);
        }
        if (Logger.isDebug) {
          Logger.debug(
            " [Env.get] Found bridged class '$name' locally in env: ${env.hashCode}",
          );
        }
        return env._bridgedClasses[name];
      }

      // An ambiguous ENUM or VALUE is reported here for the same reason
      // the class branch above reports one — at the READ, so only a script that
      // actually names the symbol is affected. The class branch has its own
      // copy of this because it must run before the class is returned; this one
      // covers the two namespaces that had no ambiguity check at all.
      if (env._ambiguousBridgeNamesRaw?[name] case final ambiguous?
          when env._bridgedEnums.containsKey(name) ||
              env._values.containsKey(name)) {
        return _resolveAmbiguityInImportScope(name, env, ambiguous);
      }

      // Check for bridged enums
      if (env._bridgedEnums.isNotEmpty && env._bridgedEnums.containsKey(name)) {
        if (Logger.isDebug) {
          Logger.debug(
            " [Env.get] Found bridged enum '$name' locally in env: ${env.hashCode}",
          );
        }
        return env._bridgedEnums[name];
      }

      // Move up the lexical scope chain (iterative — no recursion).
      final parent = env._enclosing;
      if (Logger.isDebug && parent != null) {
        if (Logger.isDebug) {
          Logger.debug(
            '[Env.get] Looking for \'$name\' in parent env: ${parent.hashCode}',
          );
        }
      }
      env = parent;
    }

    if (Logger.isDebug) {
      Logger.debug(
        '[Env.get] \'$name\' not found in env chain starting from: $hashCode (no parent)',
      ); // Log chain end
    }
    return kNotFound;
  }

  /// Unwraps bridge wrappers for setter assignment.
  ///
  /// GEN-054: BridgedEnumValue wraps native enum values during interpretation.
  /// When assigning to a native setter, we need to unwrap back to the native value.
  Object? _unwrapForSetter(Object? value) {
    if (value is BridgedEnumValue) {
      return value.nativeValue;
    }
    // Add other unwrapping cases here as needed
    return value;
  }

  Object? assign(String name, Object? value) {
    if (Logger.isDebug) {
      Logger.debug(
        "[Env.assign] Attempting to assign '$name' = $value in env: $hashCode",
      );
    }
    if (_values.containsKey(name)) {
      final existing = _values[name];

      // Handle GlobalGetter with setter - call the native setter instead of replacing
      if (existing is GlobalGetter) {
        if (existing.hasSetter) {
          if (Logger.isDebug) {
            Logger.debug(
              " [Env.assign] Calling setter for GlobalGetter '$name'",
            );
          }
          // Unwrap BridgedEnumValue to its native value before calling the setter.
          // GEN-054: This ensures bridged enum values can be assigned to native setters.
          final unwrappedValue = _unwrapForSetter(value);
          existing.setter!(unwrappedValue);
          return value;
        } else {
          // GlobalGetter without setter - not assignable
          throw RuntimeD4rtException(
            "Cannot assign to read-only global getter '$name'. "
            "This global only has a getter, not a setter.",
          );
        }
      }

      if (Logger.isDebug) {
        Logger.debug(
          " [Env.assign] Assigned '$name' locally in env: $hashCode",
        );
      }
      // A write to a typed local is checked against the type written
      // at its DECLARATION. The binding may widen the value — Dart's `int` to
      // `double` — so the checked value is what gets stored and returned, not
      // the one that came in.
      final declared = _declaredTypes?[name];
      if (declared != null) value = declared.bind(this, value);
      _values[name] = value;
      // S3b additive: keep a slotted local's slot in sync when its value is set
      // through `assign` (async-init resume, late init) rather than the original
      // `define`, so the debug parity assert holds. O(1) null-guarded — frames
      // with no slotted local skip the map probe entirely.
      if (_slotIndex != null) {
        final slot = _slotIndex![name];
        if (slot != null) _slots![slot] = value;
      }
      return value;
    }

    if (_bridgedClasses.containsKey(name)) {
      throw RuntimeD4rtException(
        "Cannot assign to the name of a bridged class: $name",
      );
    }

    // Prevent assigning to bridged enum names
    if (_bridgedEnums.containsKey(name)) {
      throw RuntimeD4rtException(
        "Cannot assign to the name of a bridged enum: $name",
      );
    }

    if (_enclosing != null) {
      if (Logger.isDebug) {
        Logger.debug(
          " [Env.assign] '$name' not found locally, assigning in parent env: ${_enclosing.hashCode}",
        );
      }
      return _enclosing.assign(
        name,
        value,
      ); // Delegate to the parent environment
    }

    if (Logger.isDebug) {
      Logger.debug(
        "[Env.assign] Variable '$name' not found for assignment, throwing error.",
      );
    }
    throw RuntimeD4rtException.resolutionFailure(
      "Assigning to undefined variable '$name'.",
    );
  }

  // Check if a variable is defined in *this* specific scope
  bool isDefinedLocally(String name) {
    return _values.containsKey(name);
  }

  /// Whether [name] is bound here to a class, mixin or enum that an import
  /// brought in, rather than one this environment declared. A library's own
  /// declaration shadows an imported one of the same name, as in Dart: pass 1
  /// creates its placeholder over the import.
  bool holdsImportedTypeDeclaration(String name) {
    final value = _values[name];
    return (value is InterpretedClass || value is InterpretedEnum) &&
        !_isOwnTypeDeclaration(value);
  }

  /// Whether [value] is a class, mixin or enum declared in this environment.
  bool _isOwnTypeDeclaration(Object? value) =>
      (value is InterpretedClass &&
          identical(value.classDefinitionEnvironment, this)) ||
      (value is InterpretedEnum &&
          identical(value.declarationEnvironment, this));

  /// Gets the raw value for a variable if defined locally, without GlobalGetter unwrapping.
  ///
  /// This is useful when you need to access the GlobalGetter wrapper itself
  /// rather than the value it returns. Returns null if not defined locally.
  Object? getRawValueIfDefined(String name) {
    if (_values.containsKey(name)) {
      return _values[name];
    }
    return null;
  }

  // Find the environment where a variable is defined
  Environment? findDefiningEnvironment(String name) {
    if (_values.containsKey(name)) {
      return this;
    }
    if (_enclosing != null) {
      return _enclosing.findDefiningEnvironment(name);
    }
    return null; // Not found in this scope or any enclosing scope
  }

  // Method to add unnamed extensions
  void addUnnamedExtension(InterpretedExtension extension) {
    _unnamedExtensionsOrNew.add(extension);
  }

  /// GitHub #18: the named extension the member access being
  /// evaluated goes to by its receiver's static type (a resolved bundle's
  /// static facts, see `InterpreterVisitor.noteExtensionReceiver`), with its
  /// receiver. Read by [findExtensionMember] for that receiver only.
  static (Object?, String)? _preferredExtension;

  /// Records that a lookup on [receiver] prefers the extension
  /// [extensionName]; null clears it.
  static void preferExtension(Object? receiver, String? extensionName) {
    _preferredExtension = extensionName == null
        ? null
        : (receiver, extensionName);
  }

  Callable? _preferredExtensionMember(
    Object? target,
    Callable? Function(InterpretedExtension extension) lookup,
  ) {
    final preferred = _preferredExtension;
    if (preferred == null) return null;
    Object? held(Object? v) => v is BridgedInstance ? v.nativeObject : v;
    if (!identical(held(preferred.$1), held(target))) return null;
    for (final current in _extensionScopes()) {
      for (final value in current._values.values) {
        if (value is InterpretedExtension && value.name == preferred.$2) {
          final member = lookup(value);
          if (member != null) return member;
        }
      }
    }
    return null;
  }

  // Method to find applicable extension members (Placeholder)
  ///
  /// [setter] looks up the setter [name] instead of the getter,
  /// method or operator - an extension may declare both under one name.
  Callable? findExtensionMember(
    Object? target,
    String name, {
    InterpreterVisitor? visitor,
    bool setter = false,
  }) {
    Callable? lookup(InterpretedExtension extension) =>
        _visibleExtensionMember(extension, name, setter: setter);
    // G-DOV-10/11 FIX: Handle null targets by searching extensions on nullable types
    if (target == null) {
      return _findNullableExtensionMember(name, setter: setter);
    }
    // The extension the access's static fact names wins, as Dart
    // picks the extension by the receiver's static type.
    final preferred = _preferredExtensionMember(target, lookup);
    if (preferred != null) return preferred;
    final targetType = getRuntimeType(target); // Helper to get RuntimeType
    if (targetType == null) return null;
    // Every applying extension is a candidate and the most specific
    // one wins, as in Dart (`extension on Object` declared before `extension
    // on int` no longer answers `3.x()`). The member is looked up first: most
    // extensions do not declare [name], and that miss is the cheap test.
    // The extensions of a prefixed import apply too.
    final best = _MostSpecificExtension();
    for (final current in _extensionScopes()) {
      // Unnamed extensions. One whose `on` type is not resolved yet (declared
      // in a library still loading, GitHub #9) applies to nothing.
      for (final ext in current._unnamedExtensions) {
        if (!ext.hasOnType) continue;
        final member = lookup(ext);
        if (member == null) continue;
        if (_matchesExtensionType(targetType, ext.onType, value: target)) {
          best.offer(ext, member);
        }
      }
      // Named extensions (stored as values).
      for (final value in current._values.values) {
        if (value is! InterpretedExtension || !value.hasOnType) continue;
        final member = lookup(value);
        if (member == null) continue;
        if (_matchesExtensionType(targetType, value.onType, value: target)) {
          best.offer(value, member);
        } else if (targetType is NativeFunction &&
            visitor != null &&
            value.onType is NativeFunction &&
            (value.onType as NativeFunction).name == targetType.name) {
          best.offer(value, member);
        }
      }
    }
    if (Logger.isDebug && best.extension != null) {
      Logger.debug(
        "[Environment] Found extension member '$name' in ext "
        "'${best.extension!.name ?? '<unnamed>'}' on ${best.extension!.onType.name}",
      );
    }
    return best.member;
  }

  /// The scopes whose extensions apply here, nearest first: this environment
  /// and each enclosing one, each followed by the environments it binds to an
  /// import prefix.
  ///
  /// GitHub #14: a prefixed import brings the library's
  /// extensions into scope for implicit application as an unprefixed one does
  /// - only naming the extension needs the prefix. The prefix environment is a
  /// filtered copy without an enclosing scope (`prefixSurface`), so its own
  /// extensions are exactly what the import makes visible, `show` / `hide`
  /// applied.
  Iterable<Environment> _extensionScopes() sync* {
    for (Environment? env = this; env != null; env = env._enclosing) {
      yield env;
      yield* env._prefixedImports.values;
    }
  }

  /// The member [name] of [extension] (its setter when [setter]), when code
  /// running in this scope may apply it.
  ///
  /// GitHub #32: a `_` member is private to the extension's
  /// declaring library (its parts included, which share its environment), so
  /// it applies only where that library's environment encloses this scope. A
  /// bridged extension has no declaring environment and no private members.
  Callable? _visibleExtensionMember(
    InterpretedExtension extension,
    String name, {
    required bool setter,
  }) {
    final declaration = extension.declarationEnvironment;
    if (declaration != null &&
        name.startsWith('_') &&
        !_isEnclosedBy(declaration)) {
      return null;
    }
    return setter ? extension.findSetter(name) : extension.findMember(name);
  }

  /// Whether [scope] is this environment or one enclosing it.
  bool _isEnclosedBy(Environment scope) {
    for (Environment? env = this; env != null; env = env._enclosing) {
      if (identical(env, scope)) return true;
    }
    return false;
  }

  /// G-DOV-10/11 FIX: Find extension members for null targets by checking
  /// extensions declared with nullable on-types (e.g., `extension on String?`).
  Callable? _findNullableExtensionMember(String name, {bool setter = false}) {
    Callable? lookup(InterpretedExtension extension) =>
        _visibleExtensionMember(extension, name, setter: setter);
    // The most specific applying extension wins, as for a value.
    // The extensions of a prefixed import apply too.
    final best = _MostSpecificExtension();
    for (final current in _extensionScopes()) {
      for (final ext in current._unnamedExtensions) {
        if (!ext.isOnNullableType || !ext.hasOnType) continue;
        final member = lookup(ext);
        if (member != null) best.offer(ext, member);
      }
      for (final value in current._values.values) {
        if (value is! InterpretedExtension ||
            !value.isOnNullableType ||
            !value.hasOnType) {
          continue;
        }
        final member = lookup(value);
        if (member != null) best.offer(value, member);
      }
    }
    return best.member;
  }

  /// Checks if a target type matches an extension's `on` type.
  ///
  /// This relaxes the matching for raw types (types without type arguments):
  /// - If target type is `List` (no type args) and extension is on `List<T>`, allow match
  /// - The extension itself handles type constraints at runtime
  bool _matchesExtensionType(
    RuntimeType targetType,
    RuntimeType extensionOnType, {
    Object? value,
  }) {
    // An extension on Object (or on `dynamic`, which resolves to
    // the core Object) applies to every non-null value - a script class's
    // supertypes never name the bridged Object, so the subtype check below
    // refused every script instance.
    if (isCoreObjectType(extensionOnType)) return true;

    // First try the normal subtype check. Pass the value through so types
    // that need a runtime hierarchy probe (e.g. BridgedEnum.isSubtypeOf
    // checking the underlying native enum against an interface like
    // WidgetStatesConstraint) can perform it.
    if (targetType.isSubtypeOf(extensionOnType, value: value)) {
      return true;
    }

    // Bug-98: a raw receiver type (a native `List`, whose type arguments are
    // not available at runtime) matches an extension on the same type with
    // type arguments (`List<int>`). Only the same DECLARATION matches: a type
    // of the same name declared elsewhere - a class in another library, a
    // script class named like a bridge, another bridge over a different
    // native type - does not.
    if (_sameDeclaration(targetType, extensionOnType)) {
      if (Logger.isDebug) {
        Logger.debug(
          "[_matchesExtensionType] Allowing raw-type match: ${targetType.name}",
        );
      }
      return true;
    }

    return false;
  }

  /// Whether [type] is the core Object - an extension's on-type
  /// `Object`, `Object?` or `dynamic` - which every value is a subtype of.
  static bool isCoreObjectType(RuntimeType type) {
    while (type is AppliedRuntimeType) {
      type = type.baseType;
    }
    return type is BridgedClass && type.nativeType == Object;
  }

  /// Whether [a] and [b] are the same declaration once type arguments are
  /// removed: the same type object, or two bridges over the same native type.
  static bool _sameDeclaration(RuntimeType a, RuntimeType b) {
    while (a is AppliedRuntimeType) {
      a = a.baseType;
    }
    while (b is AppliedRuntimeType) {
      b = b.baseType;
    }
    if (identical(a, b)) return true;
    return a is BridgedClass &&
        b is BridgedClass &&
        a.nativeType == b.nativeType;
  }

  // Placeholder helper to get RuntimeType - needs actual implementation

  /// The function type of a native function value ([getRuntimeType]):
  /// parsed from a [NativeFunction]'s or a bridged static tear-off's
  /// signature, or from a host closure's `runtimeType`; an untyped function
  /// type when a host closure's text does not parse (a generic function).
  /// Null for every other value, and for a native function without a
  /// signature.
  FunctionRuntimeType? _nativeFunctionRuntimeType(Object? value) {
    RuntimeType named(String name) {
      final found = lookup(name);
      return found is RuntimeType ? found : NamedRuntimeType(name);
    }

    final signature = switch (value) {
      NativeFunction() => value.signature,
      BridgedStaticMethodCallable() => value.signature,
      _ => null,
    };
    if (signature != null) {
      return NativeFunctionTypes.fromSignature(signature, named);
    }
    if (value is Function) {
      return NativeFunctionTypes.fromRuntimeTypeText(
            value.runtimeType.toString(),
            named,
          ) ??
          FunctionRuntimeType.untyped();
    }
    return null;
  }

  RuntimeType? getRuntimeType(Object? value) {
    if (value is InterpretedInstance) {
      return value.klass; // InterpretedClass is a RuntimeType
    }
    if (value is BridgedInstance) {
      return value.bridgedClass; // BridgedClass is a RuntimeType
    }
    // Handle InterpretedEnumValue - return its parent enum as the type
    if (value is InterpretedEnumValue) {
      return value.parentEnum; // InterpretedEnum is a RuntimeType
    }
    // Bucket #4 fix: Handle BridgedEnumValue so extension lookups against the
    // enum's parent BridgedEnum can succeed (e.g. WidgetStateOperators on a
    // WidgetState value).
    if (value is BridgedEnumValue) {
      return value.enumType;
    }
    // The same for a value that reaches us UNWRAPPED — a native `Enum`
    // straight off a bridge return or a call argument. Without this branch it
    // falls through to `toBridgedClass` below, whose PASS B fuzzy fallback
    // claims any bridge whose name is a >=3-char prefix of the native type
    // name. Flutter's registry is dense with such pairs, so `TextDirection`
    // resolved to the `Text` widget bridge, `ThemeMode` to `Theme`,
    // `BorderStyle` to `Border`, `CupertinoButtonSize` to `CupertinoButton`.
    // The declared-parameter check then rejected correct arguments with
    // `type 'Text' is not a subtype of type 'TextDirection'`.
    // Mirror of tom_d4rt_ast/lib/src/runtime/environment.dart.
    if (value is Enum) {
      final bridgedEnum = findBridgedEnumForValue(value);
      if (bridgedEnum != null) return bridgedEnum;
    }
    // Functions expose a structural FunctionRuntimeType so `is`/return
    // checks against `T Function(...)` annotations compare parameter + return
    // types instead of collapsing to bare `Function`.
    if (value is InterpretedFunction) {
      return value.callableRuntimeType;
    }
    // GEN-144: a native function value - a stdlib native function, a tear-off
    // of a bridged static method, a closure a bridged API returns - has its
    // own Dart function type, read from its signature or its `runtimeType`.
    // Without it `is int Function(...)` read false and a function-typed
    // parameter refused the value (a closure taking `Comparable` was typed
    // as `Comparable`).
    final nativeFunctionType = _nativeFunctionRuntimeType(value);
    if (nativeFunctionType != null) return nativeFunctionType;
    // A record's runtime type is a structural RecordRuntimeType derived
    // from its field values, so `is (int, {String label})` and record
    // return-type checks compare shape + field types.
    if (value is InterpretedRecord) {
      final positional = <RuntimeType>[
        for (final field in value.positionalFields)
          getRuntimeType(field) ?? const NamedRuntimeType('dynamic'),
      ];
      final named = <String, RuntimeType>{};
      value.namedFields.forEach((key, fieldValue) {
        named[key] =
            getRuntimeType(fieldValue) ?? const NamedRuntimeType('dynamic');
      });
      return RecordRuntimeType(
        positionalFieldTypes: positional,
        namedFieldTypes: named,
      );
    }
    // Handle Dart primitive/core types by looking them up in the environment
    // Assumes core types (String, int, bool, List, Map, etc.) are registered as BridgedClass
    // `int` is tested before `double` and the chain stops at the first match:
    // compiled to JavaScript every number is a double, so `1 is double` is
    // true there, and testing both would let `double` overwrite `int` — every
    // integer would type as `double` and `[1, 2]` would be refused where a
    // `List<int>` is declared. `1.0 is int`
    // is also true on the web; that is Dart's own web semantics.
    final String? typeName = switch (value) {
      null => 'Null',
      String() => 'String',
      int() => 'int',
      double() => 'double',
      bool() => 'bool',
      List() => 'List',
      Map() => 'Map',
      _ => null,
    };

    if (typeName != null) {
      // Cluster C26 FIX: For List/Map, prefer a more-specific bridged class
      // (e.g. Uint8List, Int32List) registered for the actual runtime type.
      // `value is List` matches typed-data subclasses, which previously
      // collapsed their runtime type to plain `List` and broke return-type
      // checks on functions declared to return `Uint8List` and friends.
      // If `toBridgedClass` resolves to a more specific bridge, return it;
      // otherwise fall through to the generic lookup below.
      if (value != null && (typeName == 'List' || typeName == 'Map')) {
        try {
          final specific = _toBridgedClassForValue(value);
          if (specific.name != typeName) {
            return specific;
          }
        } on RuntimeD4rtException {
          // No specific bridge — fall through to generic typeName lookup.
        }
      }
      try {
        final typeObj = get(typeName); // Look up the type name
        if (typeObj is RuntimeType) {
          return typeObj;
        } else {
          Logger.warn(
            "[getRuntimeType] Found symbol '$typeName' but it's not a RuntimeType (${typeObj?.runtimeType})",
          );
        }
      } on RuntimeD4rtException {
        Logger.warn(
          "[getRuntimeType] RuntimeType for primitive '$typeName' not found in environment.",
        );
      }
    }

    // For other native objects (e.g., DateTime, Duration, etc.), try to find their BridgedClass
    if (value != null) {
      try {
        final bridgedClass = _toBridgedClassForValue(value);
        return bridgedClass;
      } on RuntimeD4rtException {
        // No bridged class found for this type
        if (Logger.isDebug) {
          Logger.debug(
            "[getRuntimeType] No BridgedClass found for native type ${value.runtimeType}",
          );
        }
      }
      // C20a fix: When the runtime type isn't a registered bridge (e.g.
      // private impl types returned by extension operators like
      // `WidgetState.a | WidgetState.b` returning a `_WidgetStateOr`),
      // fall back to `isAssignable` iteration so we can recover the
      // bridged interface (e.g. `WidgetStatesConstraint`) it implements.
      // This lets subsequent operator dispatch (e.g. `& ~WidgetState.x`
      // applied to the OR result) reach the right extension.
      Environment? current = this;
      BridgedClass? bestMatch;
      while (current != null) {
        for (final entry in current._bridgedClassesLookupByType.entries) {
          final bridge = entry.value;
          if (bridge.isAssignable != null && bridge.isAssignable!(value)) {
            bestMatch = bridge;
          }
        }
        current = current._enclosing;
      }
      if (bestMatch != null) {
        if (Logger.isDebug) {
          Logger.debug(
            "[getRuntimeType] Resolved native ${value.runtimeType} via "
            "isAssignable to BridgedClass(${bestMatch.name})",
          );
        }
        return bestMatch;
      }
    }

    return null; // Type couldn't be determined
  }

  /// The applied runtime type of [value] when its type arguments are
  /// determinable, or null when they are not.
  ///
  /// A native collection carries no element type d4rt can read back — `<int>[1]`
  /// and `[1]` are the same object — so the arguments are derived from the
  /// CONTENTS, and only when every element agrees. An interpreted instance
  /// carries its own arguments and is simply asked for them. Everything else,
  /// including every bridged instance, returns null.
  ///
  /// A null result means "not determinable", and every caller must read it as
  /// permission to pass rather than as a mismatch: an empty or heterogeneous
  /// collection is a correct argument to a typed parameter, not a wrong one.
  ///
  /// The generic return check in the visitor and the binding check
  /// ([ResolvedBinding]) — a parameter, a for-each variable — both use it, so
  /// they decide the same question the same way.
  AppliedRuntimeType? appliedRuntimeTypeOf(Object? value) {
    if (value is InterpretedInstance) {
      final vt = value.valueType;
      return vt is AppliedRuntimeType ? vt : null;
    }
    if (value is List) {
      final elem = _homogeneousElementType(value);
      if (elem == null) return null;
      final base = getRuntimeType(value);
      return base == null ? null : AppliedRuntimeType(base, [elem]);
    }
    if (value is Set) {
      final elem = _homogeneousElementType(value);
      if (elem == null) return null;
      final base = getRuntimeType(value);
      return base == null ? null : AppliedRuntimeType(base, [elem]);
    }
    if (value is Map) {
      final keyType = _homogeneousElementType(value.keys);
      final valType = _homogeneousElementType(value.values);
      if (keyType == null || valType == null) return null;
      final base = getRuntimeType(value);
      return base == null ? null : AppliedRuntimeType(base, [keyType, valType]);
    }
    return null;
  }

  /// How many elements [_homogeneousElementType] reads.
  ///
  /// A native collection carries no element type the interpreter can read
  /// back, so a declared `List<T>` is checked against the type its CONTENTS
  /// share. Reading all of them made every binding of a typed collection cost
  /// time linear in its length — measured 2026-09-22 at about 0.096 us per
  /// element per binding, half a millisecond for 5000 elements. Reading a
  /// fixed prefix makes it O(1): measured 2026-09-29, the overhead of
  /// `List<int> v = c;` over `var v = c;` is flat at about 4 us from 100 to
  /// 5000 elements, against 98 us and 474 us for a full walk.
  ///
  /// The bound is 8 because of what the suites depend on, measured by
  /// running both interpreters' full suites with smaller bounds: at 1 exactly
  /// one case fails (a heterogeneous `[1, 'a']` whose disagreement
  /// is at index 1); at 2 and at 4 none does. 8 is that deepest index with a
  /// fourfold margin.
  ///
  /// It changes one answer. Every homogeneous collection, and every one that
  /// disagrees within the prefix, is answered exactly as a full walk would
  /// answer it. A collection that agrees for the whole prefix and disagrees
  /// later is checked against the prefix's type — and refused only when that
  /// type is not the declared argument, i.e. only when an element is provably
  /// not a `T`, which Dart refuses too. A full walk would catch no wrong
  /// element anywhere: one disagreement would make the whole collection pass.
  static const int elementTypeSample = 8;

  /// The shared runtime type of the first [elementTypeSample] elements of
  /// [items], or null when they are none, disagree, or include one whose type
  /// is unknown.
  RuntimeType? _homogeneousElementType(Iterable<Object?> items) {
    RuntimeType? common;
    var read = 0;
    for (final item in items) {
      final t = getRuntimeType(item);
      if (t == null) return null;
      if (common == null) {
        common = t;
      } else if (common.name != t.name) {
        return null;
      }
      // After the element, not before: checking first would still fetch one
      // element past the prefix from the iterator.
      if (++read == elementTypeSample) break;
    }
    return common;
  }

  /// The environment an `import ... as prefix` of this exported environment
  /// binds to the prefix: the names the library exports, filtered by
  /// [showNames] / [hideNames], and nothing behind them, so a prefixed lookup
  /// that misses fails as it does in Dart (pull request #8).
  ///
  /// [scriptGlobal] is the script's global scope. `dart:core` and `dart:async`
  /// export it, because they are registered where the script inherits them
  /// rather than in a library of their own; a prefix on them reaches what that
  /// scope inherits, but not the script's own declarations.
  Environment prefixSurface(
    Environment scriptGlobal, {
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    if (identical(this, scriptGlobal)) {
      return Environment(enclosing: _enclosing ?? this);
    }
    return shallowCopyFiltered(showNames: showNames, hideNames: hideNames);
  }

  /// Creates a shallow copy of this environment, optionally filtering symbols.
  ///
  /// If [showNames] is provided, only symbols (values, bridged classes, enums, prefixed imports)
  /// whose names are in [showNames] will be included in the new environment.
  /// If [hideNames] is provided, all symbols will be included *except* those
  /// whose names are in [hideNames].
  ///
  /// It is an error to provide both [showNames] and [hideNames].
  /// Unnamed extensions are always copied; a named extension in the unnamed
  /// list follows its name.
  ///
  /// The copy has no enclosing scope: it holds the names it was given and
  /// nothing behind them. An exported environment encloses the script's
  /// global scope, so a copy that kept it let a hidden or undeclared name fall
  /// through to a same-named script declaration (pull request #8).
  Environment shallowCopyFiltered({
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    if (showNames != null && hideNames != null) {
      throw ArgumentD4rtException(
        'Cannot provide both showNames and hideNames to shallowCopyFiltered.',
      );
    }

    final newEnv = Environment();

    // Filter _values
    _values.forEach((name, value) {
      bool include = true;
      final shownAs = _combinatorName(name);
      if (showNames != null) {
        include = showNames.contains(shownAs);
      } else if (hideNames != null) {
        include = !hideNames.contains(shownAs);
      }
      if (include) {
        newEnv._values[name] = value;
      }
    });

    // Filter _bridgedClasses and rebuild _bridgedClassesLookupByType
    _bridgedClasses.forEach((name, bridgedClass) {
      bool include = true;
      if (showNames != null) {
        include = showNames.contains(name);
      } else if (hideNames != null) {
        include = !hideNames.contains(name);
      }
      if (include) {
        newEnv._bridgedClassesOrNew[name] = bridgedClass;
        newEnv._bridgedClassesLookupByTypeOrNew[bridgedClass.nativeType] =
            bridgedClass;
        final sourceUri = _bridgeSourceUrisRaw?[name];
        if (sourceUri != null) newEnv._bridgeSourceUrisOrNew[name] = sourceUri;
        // An ambiguous name stays ambiguous in the copy: show/hide filters by
        // simple name, so a filter that keeps the name keeps every candidate
        // behind it. Carry the `<package>.Name` aliases across with it —
        // ambiguity without its escape hatch would make the name unusable.
        final candidates = _ambiguousBridgeNamesRaw?[name];
        if (candidates != null) {
          newEnv._ambiguousBridgeNamesOrNew[name] = Map.of(candidates);
          for (final qualifier in candidates.keys) {
            final alias = _prefixedImports[qualifier];
            if (alias != null) newEnv._prefixedImportsOrNew[qualifier] = alias;
          }
        }
      }
    });

    // Filter _bridgedEnums
    _bridgedEnums.forEach((name, bridgedEnum) {
      bool include = true;
      if (showNames != null) {
        include = showNames.contains(name);
      } else if (hideNames != null) {
        include = !hideNames.contains(name);
      }
      if (include) {
        newEnv._bridgedEnumsOrNew[name] = bridgedEnum;
      }
    });

    // Filter _prefixedImports
    _prefixedImports.forEach((name, environment) {
      bool include = true;
      if (showNames != null) {
        include = showNames.contains(name);
      } else if (hideNames != null) {
        include = !hideNames.contains(name);
      }
      if (include) {
        newEnv._prefixedImportsOrNew[name] =
            environment; // Copy the reference to the prefixed environment
      }
    });

    // Unnamed extensions cannot be filtered by name. A named one in the list
    // (a bridged module registers its named extensions there too, for the
    // lookup walk) follows its name, as its value binding does: `hide Count`
    // hides the binding and the extension alike (GitHub #32).
    for (final extension in _unnamedExtensions) {
      final name = extension.name;
      final include = name == null ||
          (showNames != null
              ? showNames.contains(name)
              : !(hideNames?.contains(name) ?? false));
      if (include) newEnv._unnamedExtensionsOrNew.add(extension);
    }

    if (Logger.isDebug) {
      Logger.debug(
        "[Environment.shallowCopyFiltered] Created filtered environment. Original size: ${_values.length} values. New size: ${newEnv._values.length} values.",
      );
    }
    return newEnv;
  }

  /// Imports definitions from another environment into this one.
  /// Can be filtered using [show] or [hide] combinators.
  /// If no filter is provided, all symbols from [other] are merged.
  /// This method directly modifies the current environment.
  ///
  /// When [errorOnConflict] is true (used by `export` directives merging into
  /// a library's exported environment — see Cluster EXPORT, I-MISC-40/41),
  /// duplicate symbols with non-identical definitions raise a
  /// `RuntimeD4rtException('Name conflict in environment: ...')` instead of
  /// silently overwriting. The default `false` preserves the import-wins
  /// semantics expected of regular `import` directives.
  ///
  /// [unnamedExtensions] false leaves [other]'s unnamed extensions out: a
  /// library's exported environment is built that way, because an unnamed
  /// extension is never exported - neither the library's own nor one it
  /// imports (GitHub #32).
  void importEnvironment(
    Environment other, {
    Set<String>? show,
    Set<String>? hide,
    bool errorOnConflict = false,
    bool unnamedExtensions = true,
  }) {
    if (show != null && hide != null) {
      throw ArgumentD4rtException(
        'Cannot provide both show and hide to importEnvironment.',
      );
    }

    Environment sourceEnvToImportFrom;

    if (show != null || hide != null) {
      sourceEnvToImportFrom = other.shallowCopyFiltered(
        showNames: show,
        hideNames: hide,
      );
      if (Logger.isDebug) {
        Logger.debug(
          "[Environment.importEnvironment] Importing from a filtered version of other env (hashCode: ${other.hashCode}).",
        );
      }
    } else {
      sourceEnvToImportFrom = other;
      if (Logger.isDebug) {
        Logger.debug(
          "[Environment.importEnvironment] Importing directly from other env (hashCode: ${other.hashCode}).",
        );
      }
    }

    // Perform the merge from sourceEnvToImportFrom
    sourceEnvToImportFrom._values.forEach((name, value) {
      if (_values.containsKey(name)) {
        // Allow if it's the same value (e.g., same class/function imported via different paths)
        if (!identical(_values[name], value)) {
          // A class, mixin or enum this environment declares
          // shadows an imported one of the same name; the import does not
          // replace it.
          if (_isOwnTypeDeclaration(_values[name])) return;
          if (errorOnConflict) {
            // Cluster EXPORT (I-MISC-40/41): export-merge cannot silently
            // overwrite — a library that re-publishes two different
            // definitions of the same name is malformed.
            throw RuntimeD4rtException(
              "Name conflict in environment: Symbol '$name' is already defined.",
            );
          }
          // GEN-100 sync: import wins for value conflicts (matches tom_d4rt_ast).
          // Explicit imports take priority over pre-registered ambient definitions.
          if (Logger.isDebug) {
            Logger.debug(
              "[Environment.importEnvironment] GEN-100: Overwriting pre-registered "
              "value '$name' with imported version",
            );
          }
          _values[name] = value;
        }
        // Same value, skip the duplicate
        return;
      }
      if (_bridgedClasses.containsKey(name) ||
          _bridgedEnums.containsKey(name) ||
          _prefixedImports.containsKey(name)) {
        if (errorOnConflict) {
          throw RuntimeD4rtException(
            "Name conflict in environment: Symbol '$name' is already defined.",
          );
        }
        // GEN-100 sync: import value can replace pre-registered type definition.
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment.importEnvironment] GEN-100: Import value '$name' "
            "replaces pre-registered type definition",
          );
        }
      }
      _values[name] = value;
    });

    sourceEnvToImportFrom._bridgedClasses.forEach((name, bridgedClass) {
      if (_bridgedClasses.containsKey(name)) {
        // Allow if it's the same bridged class (identity check)
        if (identical(_bridgedClasses[name], bridgedClass)) {
          return;
        }
        if (errorOnConflict) {
          throw RuntimeD4rtException(
            "Name conflict in environment: Symbol '$name' is already defined.",
          );
        }
        // GEN-100 sync: When a bridged class with the same name but different
        // definition exists (e.g., dart:ui.TextStyle pre-registered vs
        // painting.TextStyle from an explicit import), the IMPORT WINS.
        // This matches Dart's import semantics: explicit imports take priority
        // over pre-registered (ambient) definitions.
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment.importEnvironment] GEN-100: Overwriting pre-registered "
            "bridged class '$name' with imported version",
          );
        }
        // Preserve the displaced same-name bridge so every candidate stays
        // enumerable.
        final displaced = _bridgedClassesRaw?[name];
        _recordShadowedBridge(name, displaced, bridgedClass);
        // ...but "import wins" only settles import-vs-AMBIENT. Two *imports*
        // that each bring a different class under one name are peers, and Dart
        // rejects the bare name rather than picking one. [_importedBridgeNames]
        // is what tells the two situations apart: the displaced binding is
        // listed there only if it too arrived through an import.
        if (displaced != null &&
            displaced.nativeType != bridgedClass.nativeType &&
            _importedBridgeNames.contains(name)) {
          if (_markAmbiguousBridgeName(
            name,
            displaced,
            bridgedClass,
            sourceEnvToImportFrom._bridgeSourceUrisRaw?[name],
          )) {
            // The incoming declaration is a `dart:*` one that the sitting
            // non-platform declaration shadows: importing `dart:ui` after
            // `package:flutter/widgets.dart` must not move `TextStyle`.
            _bridgedClassesLookupByTypeOrNew[bridgedClass.nativeType] =
                bridgedClass;
            _invalidateResolutionCache();
            return;
          }
        }
        _bridgedClassesOrNew[name] = bridgedClass;
        _bridgedClassesLookupByTypeOrNew[bridgedClass.nativeType] =
            bridgedClass;
        _noteImportedBridge(name, sourceEnvToImportFrom._bridgeSourceUrisRaw);
        _invalidateResolutionCache();
        return;
      }
      if (_values.containsKey(name) ||
          _bridgedEnums.containsKey(name) ||
          _prefixedImports.containsKey(name)) {
        if (errorOnConflict) {
          throw RuntimeD4rtException(
            "Name conflict in environment: Symbol '$name' is already defined.",
          );
        }
        // Cluster A fix: a local script-level declaration (interpreted enum,
        // class, function, or top-level variable) shadows an imported bridged
        // class with the same name. Per Dart import semantics local
        // declarations always win over imports for unprefixed names — silently
        // skip the import. Type-based lookups still find the bridge via the
        // global _bridgedClassesLookupByType map.
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment.importEnvironment] Local declaration of '$name' "
            "shadows imported bridged class — skipping import",
          );
        }
        return;
      }
      _bridgedClassesOrNew[name] = bridgedClass;
      _bridgedClassesLookupByTypeOrNew[bridgedClass.nativeType] = bridgedClass;
      _noteImportedBridge(name, sourceEnvToImportFrom._bridgeSourceUrisRaw);
      _invalidateResolutionCache();
    });

    // Carry over any same-name bridges the source itself had shadowed, so a
    // multi-hop import chain keeps every package's bridge reachable for
    // static/constructor fallback.
    sourceEnvToImportFrom._shadowedBridgesRaw?.forEach((name, bridges) {
      for (final bridge in bridges) {
        if (identical(_bridgedClassesRaw?[name], bridge)) continue;
        final shadowed = _shadowedBridgesOrNew.putIfAbsent(name, () => []);
        if (!shadowed.any((b) => identical(b, bridge))) shadowed.add(bridge);
      }
    });

    // Ambiguity travels with the names it describes. A module environment that
    // imports a scope in which `Foo` was ambiguous inherits the ambiguity —
    // otherwise the same bare name would resolve silently one hop away from
    // where it was rejected. The matching `<package>.Foo` aliases come across
    // with `_prefixedImports` below, so the qualified escape stays available.
    // Both maps are null in the overwhelmingly common no-collision case.
    sourceEnvToImportFrom._bridgeSourceUrisRaw?.forEach((name, sourceUri) {
      _bridgeSourceUrisOrNew.putIfAbsent(name, () => sourceUri);
    });
    sourceEnvToImportFrom._ambiguousBridgeNamesRaw?.forEach((name, candidates) {
      _ambiguousBridgeNamesOrNew.putIfAbsent(name, () => {}).addAll(candidates);
    });

    sourceEnvToImportFrom._bridgedEnums.forEach((name, bridgedEnum) {
      if (_bridgedEnums.containsKey(name)) {
        // Allow if it's the same bridged enum (identity check)
        if (identical(_bridgedEnums[name], bridgedEnum)) {
          return;
        }
        if (errorOnConflict) {
          throw RuntimeD4rtException(
            "Name conflict in environment: Symbol '$name' is already defined.",
          );
        }
        // GEN-100 sync: import wins for enum conflicts too.
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment.importEnvironment] GEN-100: Overwriting pre-registered "
            "bridged enum '$name' with imported version",
          );
        }
        // Preserve the displaced enum, as the bridged-class branch
        // above does. "Import wins" decides which one the bare name reaches;
        // it does not make the other one stop existing.
        _recordShadowedEnum(name, _bridgedEnumsRaw?[name], bridgedEnum);
        _bridgedEnumsOrNew[name] = bridgedEnum;
        return;
      }
      if (_values.containsKey(name) ||
          _bridgedClasses.containsKey(name) ||
          _prefixedImports.containsKey(name)) {
        if (errorOnConflict) {
          throw RuntimeD4rtException(
            "Name conflict in environment: Symbol '$name' is already defined.",
          );
        }
        // Cluster A fix: local declaration shadows imported bridged enum.
        // See comment on the bridged-class branch above.
        if (Logger.isDebug) {
          Logger.debug(
            "[Environment.importEnvironment] Local declaration of '$name' "
            "shadows imported bridged enum — skipping import",
          );
        }
        return;
      }
      _bridgedEnumsOrNew[name] = bridgedEnum;
    });

    sourceEnvToImportFrom._prefixedImports.forEach((name, env) {
      if (_prefixedImports.containsKey(name)) {
        // Same identity — nothing to do.
        if (identical(_prefixedImports[name], env)) {
          return;
        }
        // Different env objects bound to the same prefix. This is legal in
        // Dart: multiple files (or even a single file) may declare imports
        // with the same prefix, and the prefix scope is additive over all of
        // them (`import 'dart:math' as m;` and `import 'package:foo' as m;`
        // both expose names via `m.`). In our module loader the per-file
        // module environments each create their own `shallowCopyFiltered`
        // copy of the imported env, so even imports of the *same library*
        // under the same prefix produce non-identical env objects in two
        // different files. Merge the contents instead of throwing.
        _prefixedImports[name]!.importEnvironment(env, errorOnConflict: false);
        return;
      }
      if (_values.containsKey(name) ||
          _bridgedClasses.containsKey(name) ||
          _bridgedEnums.containsKey(name)) {
        throw RuntimeD4rtException(
          "Name conflict in environment: Symbol '$name' (prefixed import) is already defined or collides with another symbol type.",
        );
      }
      _prefixedImportsOrNew[name] = env;
    });

    // Unnamed extensions are additive. C11: Guard against the self-import /
    // shared-reference case where `this` and `sourceEnvToImportFrom` share the
    // same `_unnamedExtensions` list (mirror of the fix in tom_d4rt_ast).
    // When they alias, `addAll(sameList)` iterates the list while mutating it
    // and throws `ConcurrentModificationError`. Skipping the merge is
    // correct: the destination already contains every element of the source.
    if (unnamedExtensions &&
        !identical(
          _unnamedExtensions,
          sourceEnvToImportFrom._unnamedExtensions,
        )) {
      _unnamedExtensionsOrNew.addAll(sourceEnvToImportFrom._unnamedExtensions);
    }

    if (Logger.isDebug) {
      Logger.debug(
        "[Environment.importEnvironment] Merge complete. Current env (hashCode: $hashCode) updated.",
      );
    }
  }

  /// The prefix of a deferred import (`import 'z.dart' deferred
  /// as z;`) when this environment is that prefix's surface; null otherwise.
  String? _deferredPrefix;

  /// Whether the deferred library's `loadLibrary()` has run.
  bool _deferredLoaded = false;

  /// Makes this prefix surface a deferred library's, as Dart does: its
  /// `loadLibrary()` returns a completed `Future<void>` (the library is
  /// already loaded with the program) and marks it loaded; a member read
  /// before that throws [DeferredLibraryNotLoadedD4rtException].
  void markDeferred(String prefix) {
    _deferredPrefix = prefix;
    _values['loadLibrary'] = NativeFunction(
      (visitor, positional, named, typeArgs) {
        _deferredLoaded = true;
        return Future<void>.value();
      },
      arity: 0,
      name: 'loadLibrary',
    );
  }

  // New method to handle prefixed imports
  void definePrefixedImport(String prefix, Environment importEnvironment) {
    if (Logger.isDebug) {
      Logger.debug(
        "[Env.definePrefixedImport] Defining prefixed import '$prefix' with environment $importEnvironment (hash: ${importEnvironment.hashCode})",
      );
    }
    _prefixedImportsOrNew[prefix] = importEnvironment;
  }
}

/// One unprefixed `import` of a module, as the ambiguity check sees it: the
/// imported library, the export surface it brought in, and its combinators.
/// See [Environment.recordUnprefixedImport].
class _UnprefixedImport {
  _UnprefixedImport(this.libraryUri, this.surface, this.show, this.hide);

  final String libraryUri;
  final Environment surface;
  final Set<String>? show;
  final Set<String>? hide;

  // The packages this import reaches, recomputed only when the surface has
  // grown — it can while a cyclic import is still loading.
  Set<String>? _qualifiers;
  int _qualifiersFrom = -1;

  /// Whether the import's combinators let [name] through.
  bool admits(String name) =>
      (show == null || show!.contains(name)) &&
      (hide == null || !hide!.contains(name));

  /// Whether this import reaches the package [qualifier] names.
  bool reaches(String qualifier) {
    final sourceUris = surface._bridgeSourceUrisRaw;
    final size = sourceUris?.length ?? 0;
    var qualifiers = _qualifiers;
    if (qualifiers == null || _qualifiersFrom != size) {
      qualifiers = <String>{};
      for (final uri in [libraryUri, ...?sourceUris?.values]) {
        final q = Environment._qualifierForSourceUri(uri);
        if (q != null) qualifiers.add(q);
      }
      _qualifiers = qualifiers;
      _qualifiersFrom = size;
    }
    return qualifiers.contains(qualifier);
  }
}

/// The most specific of the extensions that apply to a receiver and
/// declare the member looked up, as Dart picks it: one whose on-type is a
/// subtype of the other's wins, an extension on the core Object loses to any
/// other. Of two where neither is more specific (Dart reports an ambiguity)
/// the first offered is kept.
class _MostSpecificExtension {
  InterpretedExtension? extension;
  Callable? member;

  void offer(InterpretedExtension candidate, Callable candidateMember) {
    final current = extension;
    if (current == null || _isMoreSpecific(candidate.onType, current.onType)) {
      extension = candidate;
      member = candidateMember;
    }
  }

  static bool _isMoreSpecific(RuntimeType a, RuntimeType b) {
    final aTop = Environment.isCoreObjectType(a);
    final bTop = Environment.isCoreObjectType(b);
    if (aTop || bTop) return bTop && !aTop;
    return a.isSubtypeOf(b) && !b.isSubtypeOf(a);
  }
}
