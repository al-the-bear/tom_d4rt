import 'dart:async';
import 'dart:convert';

import 'package:archive/archive.dart';

import 'package:tom_d4rt_ast/ast.dart';
import 'package:tom_d4rt_ast/src/runtime/ast_bundle.dart';
import 'package:tom_d4rt_ast/src/runtime/call_stack.dart';
import 'package:tom_d4rt_ast/src/runtime/ast_module_loader.dart';
import 'package:tom_d4rt_ast/src/runtime/bridge/bridged_enum.dart';
import 'package:tom_d4rt_ast/src/runtime/bridge/bridged_types.dart';
import 'package:tom_d4rt_ast/src/runtime/bridge/registration.dart';
import 'package:tom_d4rt_ast/src/runtime/callable.dart';
import 'package:tom_d4rt_ast/src/runtime/declaration_visitor.dart';
import 'package:tom_d4rt_ast/src/runtime/environment.dart';
import 'package:tom_d4rt_ast/src/runtime/exceptions.dart';
import 'package:tom_d4rt_ast/src/runtime/execution_hooks.dart';
import 'package:tom_d4rt_ast/src/runtime/execution_run.dart';
import 'package:tom_d4rt_ast/src/runtime/generator/d4.dart';
import 'package:tom_d4rt_ast/src/runtime/interpreter_visitor.dart';
import 'package:tom_d4rt_ast/src/runtime/module_context.dart';
import 'package:tom_d4rt_ast/src/runtime/profiler.dart';
import 'package:tom_d4rt_ast/src/runtime/runtime_types.dart';
import 'package:tom_d4rt_ast/src/runtime/security/permissions.dart';
import 'package:tom_d4rt_ast/src/runtime/static_facts_index.dart';
import 'package:tom_d4rt_ast/src/runtime/host_sdk_version_stub.dart'
    if (dart.library.io) 'package:tom_d4rt_ast/src/runtime/host_sdk_version_io.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/stdlib.dart';
import 'package:tom_d4rt_ast/src/runtime/utils/file_access/file_access.dart';
import 'package:tom_d4rt_ast/src/runtime/utils/logger/logger.dart';

/// Wrapper class for library-scoped variables.
class LibraryVariable {
  final String name;
  final Object? value;
  final String? sourceUri;

  const LibraryVariable(this.name, this.value, {this.sourceUri});
}

/// Wrapper class for library-scoped getters.
class LibraryGetter {
  final String name;
  final Object? Function() getter;
  final String? sourceUri;

  const LibraryGetter(this.name, this.getter, {this.sourceUri});
}

/// Wrapper class for library-scoped setters.
class LibrarySetter {
  final String name;
  final void Function(Object? value) setter;
  final String? sourceUri;

  const LibrarySetter(this.name, this.setter, {this.sourceUri});
}

/// Wrapper class for library-scoped functions.
class LibraryFunction {
  final NativeFunction function;
  final String? sourceUri;
  final String? signature;

  const LibraryFunction(this.function, {this.sourceUri, this.signature});
  String get name => function.name;
}

/// Wrapper class for library-scoped bridged classes.
///
/// Step #17 (import-optimization): the wrapped [BridgedClass] is built lazily
/// via a deferred [thunk] and memoized on first access to [bridgedClass].
/// [name] / [nativeType] are stored up front so registration, lookup filtering
/// and warm-parent seeding never force the heavy build. Mirror of
/// `tom_d4rt`'s [LibraryClass].
class LibraryClass {
  /// The class name — always available without building the bridge.
  final String name;

  /// The native Dart type the bridge wraps — available without building.
  final Type nativeType;
  final String? sourceUri;

  final BridgedClass Function() _thunk;
  BridgedClass? _built;

  /// Eager wrapper: [bridgedClass] is already built.
  LibraryClass(BridgedClass bridgedClass, {this.sourceUri})
    : name = bridgedClass.name,
      nativeType = bridgedClass.nativeType,
      _built = bridgedClass,
      _thunk = (() => bridgedClass);

  /// Lazy wrapper: [thunk] builds the bridge on first access to [bridgedClass].
  LibraryClass.lazy(this.name, this.nativeType, this._thunk, {this.sourceUri});

  /// The bridged class, built (and memoized) on first access.
  BridgedClass get bridgedClass => _built ??= _thunk();

  /// A deferred thunk resolving (and memoizing) [bridgedClass] on call.
  BridgedClass Function() get thunk =>
      () => bridgedClass;
}

/// Wrapper class for library-scoped bridged enums.
class LibraryEnum {
  final BridgedEnumDefinition enumDefinition;
  final String? sourceUri;

  const LibraryEnum(this.enumDefinition, {this.sourceUri});
  String get name => enumDefinition.name;
}

/// Wrapper class for library-scoped bridged extensions.
class LibraryExtension {
  final BridgedExtensionDefinition extensionDefinition;
  final String? sourceUri;

  const LibraryExtension(this.extensionDefinition, {this.sourceUri});
  String? get name => extensionDefinition.name;
}

/// Step 7 (import-optimization plan) — process-global registration payload
/// for a single bridge package.
///
/// Holds the same per-URI registries the [D4rtRunner] instance fields hold
/// today, but keyed once per package name in the static
/// [D4rtRunner._packagePool] so the (expensive) bridge registration for a
/// package is paid at most once per process and can be reused across every
/// runner instance and every `execute*` call.
///
/// In step 7 the pool is *populated* (write path) but not yet *consumed*:
/// the runner still reads its per-instance maps for resolution. Step 8
/// switches the read path (a warm parent [Environment]) onto the pool. The
/// shapes here are intentionally identical to the per-instance fields so the
/// read-path switch is a mechanical change rather than a re-modelling.
/// The read-side registries of one [D4rtRunner], merged across its own
/// registrations and the pooled ones of every package it was granted.
///
/// A record rather than seven cached fields: they are built together
/// from one pool walk and invalidated together, so splitting them would be
/// seven chances for one to go stale on its own.
class _MergedRegistries {
  _MergedRegistries({
    required this.bridgedEnumDefinitions,
    required this.bridgedClasses,
    required this.bridgedExtensions,
    required this.libraryFunctions,
    required this.libraryVariables,
    required this.libraryGetters,
    required this.librarySetters,
  });

  final Map<String, Map<String, LibraryEnum>> bridgedEnumDefinitions;
  final Map<String, Map<String, LibraryClass>> bridgedClasses;
  final Map<String, List<LibraryExtension>> bridgedExtensions;
  final Map<String, Map<String, LibraryFunction>> libraryFunctions;
  final Map<String, Map<String, LibraryVariable>> libraryVariables;
  final Map<String, Map<String, LibraryGetter>> libraryGetters;
  final Map<String, Map<String, LibrarySetter>> librarySetters;
}

class _PackageBridgeBundle {
  final Map<String, Map<String, LibraryEnum>> bridgedEnumDefinitions = {};
  final Map<String, Map<String, LibraryClass>> bridgedClasses = {};
  final Map<String, List<LibraryExtension>> bridgedExtensions = {};
  final List<({String aliasName, String targetName, String library})>
  classAliases = [];
  final List<
    ({String name, String library, int? requiredPositional, int? maxPositional})
  >
  functionTypedefs = [];
  final Map<String, Map<String, LibraryFunction>> libraryFunctions = {};
  final Map<String, Map<String, LibraryVariable>> libraryVariables = {};
  final Map<String, Map<String, LibraryGetter>> libraryGetters = {};
  final Map<String, Map<String, LibrarySetter>> librarySetters = {};
  // Step #17 — thunk-backed native-type lookup (see LazyBridgeRegistry).
  final LazyBridgeRegistry<Type> bridgedDefLookupByType = LazyBridgeRegistry();
  final Map<String, List<({String uri, Set<String>? show, Set<String>? hide})>>
  libraryReExports = {};

  /// The single extension callback registered for this package via
  /// [D4rtRunner.registerExtensions]. One callback per package name
  /// (idempotent overwrite). Fired by [D4rtRunner.finalizeBridges].
  void Function()? extensionCallback;

  /// Step 11 — whether [extensionCallback] has already been fired in this
  /// process. The bundle lives in the process-global [_packagePool], so this
  /// flag enforces the once-per-package-per-process firing contract:
  /// [D4rtRunner.finalizeBridges] fires the callback only when this is
  /// `false`, then sets it `true`. A second runner instance whose
  /// [finalizeBridges] encounters the same (already-fired) pooled package
  /// skips it — the callback's static D4 / BridgedClass side effects are
  /// already in place. Reset together with the pool by [debugResetPool].
  bool extensionFired = false;
}

/// Recovers the value the script actually threw from the interpreter's
/// internal wrappers — **public, because an embedder sometimes has to call
/// it.**
///
/// An escaping error is unwrapped before it reaches an embedder on
/// its own: the zone d4rt forks wraps every callback it registers, which covers
/// a `Stream.listen` handler and a `Future.then` continuation, and the three
/// `Timer` adapters unwrap themselves because their bodies are `async` and so
/// never throw out of the registered callback at all. An error abandoned in an
/// unawaited future is unwrapped by the interpreter's own async machinery
/// before it gets that far.
///
/// **One route is not covered**: a handler passed to `Stream.handleError`, which
/// the SDK invokes without registering it with the zone, so there is nothing to
/// wrap. Reaching it would need d4rt to own the *error zone*, which it does only
/// when [onUncaughtError] is set, and which cannot be made unconditional — Dart
/// refuses to deliver an error across an error-zone boundary, so an ordinary
/// script failure would stop reaching the caller of `executeBundle`. An
/// embedder who prefers their own `runZonedGuarded` to the hook should
/// therefore pass what they receive through this function; it is a no-op
/// on the shapes that are already unwrapped:
///
/// ```dart
/// runZonedGuarded(() => runner.executeBundle(...), (error, stack) {
///   log(unwrapScriptError(error));
/// });
/// ```
///
/// Two peels, not one, which is why this is not left to the caller to write:
/// the internal wrapper holds the thrown value, and a *bridged* exception
/// holds its native object one level further in. A host that peeled only the
/// first would get a `BridgedInstance` it cannot `catch` on.
///
/// Values that are neither are returned unchanged, so passing a native error
/// through this is harmless.
Object unwrapScriptError(Object error) {
  var value = error;
  if (value is InternalInterpreterD4rtException) {
    value = value.originalThrownValue ?? value;
  }
  // A bridged exception's native object is the thing a host can catch on;
  // the BridgedInstance shell means nothing outside the interpreter.
  if (value is BridgedInstance) return value.nativeObject;
  return value;
}

/// D4rtRunner - Execute pre-parsed AST trees without analyzer dependency.
///
/// This class provides the core interpreter functionality for executing
/// SAstNode trees. Unlike the full D4rt class in tom_d4rt_exec, D4rtRunner
/// works exclusively with pre-parsed AST and does not require the analyzer.
///
/// ## Use Cases
/// - Execute AST loaded from JSON files
/// - Execute AST from precompiled scripts
/// - Embedded interpreter without heavy analyzer dependency
///
/// ## Example:
/// ```dart
/// // From JSON string
/// final runner = D4rtRunner();
/// final ast = runner.parseJson(jsonString);
/// final result = runner.execute(ast: ast);
///
/// // From JSON file
/// final result = await runner.executeFromJsonFile('script.ast.json');
/// ```
///
/// For source code parsing and execution, use the D4rt class from
/// tom_d4rt_exec which provides full integration with tom_ast_generator.
class D4rtRunner {
  // Step 1 (import-optimization plan) — registries are keyed by source
  // library URI so registering / resolving one URI is an O(matched) direct
  // `registry[uri]` lookup instead of an O(N) full-list scan. The inner map
  // is keyed by element name (top-level declaration names are unique per
  // library). Extensions are the exception: they can be unnamed and several
  // unnamed extensions may share a URI, so they are stored as a per-URI
  // list rather than a name-keyed map.
  final Map<String, Map<String, LibraryEnum>> _bridgedEnumDefinitions = {};
  final Map<String, Map<String, LibraryClass>> _bridgedClasses = {};
  final Map<String, List<LibraryExtension>> _bridgedExtensions = {};

  /// GEN-074: Class aliases (type aliases) for alias name → target class name mapping.
  final List<({String aliasName, String targetName, String library})>
  _classAliases = [];

  /// Function typedefs (e.g., VoidCallback = void Function()) registered
  /// as environment types so they can be resolved in type annotations
  /// and type arguments.
  final List<
    ({String name, String library, int? requiredPositional, int? maxPositional})
  >
  _functionTypedefs = [];

  final Map<String, Map<String, LibraryFunction>> _libraryFunctions = {};
  final Map<String, Map<String, LibraryVariable>> _libraryVariables = {};
  final Map<String, Map<String, LibraryGetter>> _libraryGetters = {};
  final Map<String, Map<String, LibrarySetter>> _librarySetters = {};
  // Step #17 — thunk-backed native-type lookup (see LazyBridgeRegistry).
  final LazyBridgeRegistry<Type> _bridgedDefLookupByType = LazyBridgeRegistry();
  final Set<Permission> _grantedPermissions = {};

  /// GEN-107: Bridge re-exports modelled in the runtime.
  ///
  /// Maps a source library URI to the list of libraries it re-exports
  /// (with optional `show` / `hide` filters). The module loader consults
  /// this map after registering a library's own bridges and merges each
  /// re-exported library's symbols into the source library's per-module
  /// environment, mirroring how Dart's `export 'other/library.dart'
  /// [show/hide …]` directives publish another library's symbols under
  /// the source library's URI.
  ///
  /// Without this, scripts that legitimately reach a stdlib type via a
  /// transitive re-export chain in real Dart (e.g.
  /// `flutter/services.dart → dart:typed_data → ByteData`) fail at
  /// interpret time with "Undefined variable: …" once per-module bridge
  /// isolation is in place — the workaround being the historical
  /// `_isolatedStdlibs = {'math'}` band-aid that lets every other stdlib
  /// leak into `globalEnvironment`.
  final Map<String, List<({String uri, Set<String>? show, Set<String>? hide})>>
  _libraryReExports = {};

  // ===========================================================================
  // Step 7 (import-optimization plan) — process-global package pool.
  //
  // The pool pays each bridge package's registration cost at most once per
  // process and keys it by the package name passed to [providePackage], so a
  // second runner instance for the same package reuses the pooled definitions
  // instead of rebuilding them. Security is enforced per instance via the
  // [_allowedPackages] whitelist: an instance only ever sees the packages it
  // explicitly provided (plus the synthetic [_defaultPackage] used by
  // unmigrated callers).
  //
  // In step 7 the pool is written but not yet read — resolution still uses
  // the per-instance maps above. Step 8 moves the read path (a warm parent
  // [Environment]) onto the pool, and step 11 fires extension callbacks once
  // per process at pool-population time.
  // ===========================================================================

  /// Synthetic package name for [register*] calls made without an active
  /// [providePackage] context (legacy / unmigrated callers). Every instance
  /// is implicitly allowed this package so today's "everything is exposed"
  /// behaviour is preserved for consumers that have not adopted the
  /// `providePackage`-guarded registration idiom.
  static const String _defaultPackage = '<default>';

  /// Process-global pool of per-package registration payloads, keyed by the
  /// package name passed to [providePackage] (or [_defaultPackage] for
  /// unmigrated callers). Built once per package per process.
  static final Map<String, _PackageBridgeBundle> _packagePool = {};

  /// Per-instance security whitelist: the set of packages this instance has
  /// been granted via [providePackage]. Consumed by the warm-parent build in
  /// step 8; tracked here from step 7 so [providePackage] owns the grant.
  final Set<String> _allowedPackages = {};

  /// The package whose bridges are currently being registered, set by
  /// [providePackage] when it returns `false`. [register*] calls accumulate
  /// into [_packagePool] under this package until the next [providePackage]
  /// call (or `null`, in which case they fall back to [_defaultPackage]).
  String? _currentProvidingPackage;

  /// Step 8 — process-global cache of warm parent [Environment]s for
  /// **migrated** instances, keyed by the sorted allowed-set signature
  /// (`(_allowedPackages.toList()..sort()).join('|')`). Two instances that
  /// were granted the same set of packages share one warm parent: stdlib +
  /// the pooled bridge bundles for those packages, built once per signature
  /// per process. The bridge thunks stored by [Environment.defineBridge]
  /// capture only pre-built values (never `this`), so cross-instance sharing
  /// is safe. Cleared together with [_packagePool] by [debugResetPool].
  static final Map<String, Environment> _warmParentCache = {};

  /// PERF step #2 — process-global cache of fully-built bridged-module
  /// environments, keyed by the sorted allowed-set signature and then by module
  /// URI. For a given allowed-set, the ~982-class flutter bridge surface is
  /// registered into per-module envs exactly once per process instead of being
  /// rebuilt on every execution (the dominant `pass2Setup` cost). The module
  /// envs enclose the shared warm parent (same signature), so they are safe to
  /// reuse across executions. Only used by migrated (non-empty allowed-set)
  /// instances. Cleared together with [_packagePool] by [debugResetPool].
  static final Map<String, Map<String, Environment>> _bridgedModuleEnvCache =
      {};

  /// PERF step #2 — count of bridged-module envs actually built (cache misses).
  /// Lets the reuse unit test assert that a second execution with the same
  /// allowed-set rebuilds nothing while a different allowed-set rebuilds.
  static int _debugBridgedModuleEnvBuilds = 0;

  /// Diagnostics / test introspection — number of bridged-module envs built so
  /// far (PERF step #2). Increments only on a cache miss.
  static int get debugBridgedModuleEnvBuildCount =>
      _debugBridgedModuleEnvBuilds;

  /// Step 8 — per-instance warm parent for **legacy** instances (those with
  /// an empty [_allowedPackages]). Built from this instance's per-instance
  /// registration maps and cached *here*, not in [_warmParentCache]: legacy
  /// registrations all land under [_defaultPackage], so a process-global
  /// cache keyed on the (empty) signature would leak one instance's bridges
  /// into another and collide on same-named classes across tests. A
  /// per-instance field keeps each legacy runner's warm parent private while
  /// still building it at most once for that runner.
  Environment? _instanceWarmParent;

  /// Per-instance analogue of [_bridgedModuleEnvCache] for **legacy** runners
  /// (empty [_allowedPackages]) and for the cross-run reuse that
  /// [reuseAcrossRuns] enables by default. A process-global cache cannot be
  /// used for legacy runners — their bridges collapse onto [_defaultPackage],
  /// so the empty signature would substitute one runner's module envs into
  /// another. This per-instance map keeps the bound bridged-module
  /// environments private to the runner while still letting repeated
  /// `executeBundle*` calls reuse them. Invalidated by [_bundleFor] whenever a
  /// new registration arrives, so a register-after-execute sequence rebinds.
  /// `null` when [reuseAcrossRuns] is `false` (every run rebuilds).
  Map<String, Environment>? _instanceBridgedModuleEnvCache;

  /// Per-instance, insertion-ordered set of package names for which this
  /// instance registered an extension callback via [registerExtensions].
  /// [finalizeBridges] fires the pooled callbacks for these packages in
  /// registration order, skipping any whose pooled bundle has already fired
  /// in this process (step 11 once-per-package-per-process firing, guarded by
  /// [_PackageBridgeBundle.extensionFired]).
  final Set<String> _extensionPackages = {};

  InterpreterVisitor? _visitor;
  Environment? _globalEnvironment;
  bool _hasExecutedOnce = false;

  /// Step #3 (retention) — the [AstModuleLoader] built for the most recent
  /// `executeBundle`. Held so [debugLoadedModuleCount] can observe the parsed
  /// modules this run retains and [dispose] can release them. It is the same
  /// generation already reachable via [_visitor], so the field adds no
  /// retention beyond the visitor's; both are cleared together by [dispose].
  /// Replaced on every `executeBundle`, so it never accumulates prior runs.
  AstModuleLoader? _lastModuleLoader;

  /// `interpreter_unfixable.md` §U28 / TODO #14 — snapshot of [_globalEnvironment].`values` keys
  /// captured at the end of [_initEnvironment], i.e. AFTER stdlib +
  /// bridge registration but BEFORE the DeclarationVisitor visits the
  /// script's top-level declarations.
  ///
  /// Used by [resetScriptDeclarations] to distinguish entries created
  /// by the script from entries created by the runner's own bridge /
  /// stdlib registration. The former are evicted on reset; the latter
  /// are preserved.
  ///
  /// Refreshed on every [_initEnvironment] call (the bridge / stdlib
  /// surface is identical per call, but capturing every time keeps the
  /// snapshot trivially consistent with the current environment).
  Set<String>? _baselineValueKeys;

  /// Step 6: whether [finalizeBridges] has run on this runner.
  bool _bridgesFinalized = false;

  /// Creates a D4rtRunner instance for executing pre-parsed AST.
  ///
  /// [reuseAcrossRuns] controls the cross-run performance caches (the warm
  /// parent and the per-bridged-module environments). When `true` (the
  /// default) those caches are kept alive across repeated `executeBundle*`
  /// calls so the expensive bridge-binding surface is built once and reused —
  /// the fast path, safe for almost all callers since generated bridges hold no
  /// per-run state and cannot leak between runs.
  ///
  /// Set it to `false` only when you need full isolation between successive
  /// runs on the **same** runner: the warm parent and bridged module
  /// environments are then rebuilt fresh on every run. Migrated runners (those
  /// using [providePackage]) still never share state *across instances*
  /// regardless of this flag — it governs reuse *within* a runner and, for
  /// migrated runners, participation in the process-global caches.
  D4rtRunner({this.reuseAcrossRuns = true});

  /// Whether the cross-run bridge caches are reused between `executeBundle*`
  /// calls. See the constructor. `false` forces a fresh warm parent and fresh
  /// bridged module environments on every run for full inter-run isolation.
  final bool reuseAcrossRuns;

  /// Receives the interpreter's warnings about a script, one line each: an
  /// import of a deprecated library URI that loads the library that replaced
  /// it (Flutter 3.50's Material and Cupertino URIs). Printed by default; a
  /// host collects them by setting its own handler.
  void Function(String message) onWarning = print;

  /// Gets the current interpreter visitor instance.
  InterpreterVisitor? get visitor => _visitor;

  // =========================================================================
  // Static facts of a resolved bundle (GitHub #18)
  // =========================================================================

  /// The version of each package whose bridges this runner registers, by
  /// package name (e.g. `{'flutter': '3.47.9'}`), for the stamp check of a
  /// bundle's static facts: a stamped package listed here must have the
  /// version the bundle was resolved against, else the run ignores the facts.
  /// A package not listed is not compared. See `doc/resolved_bundles.md`.
  final Map<String, String> bridgedPackageVersions = {};

  /// The host's Dart SDK version for the stamp check (`Platform.version` on
  /// the VM, null on the web): its `major.minor` must equal the stamp's. Null
  /// is not compared.
  String? hostSdkVersion = hostDartSdkVersion();

  /// Receives the run's diagnostics: a stamp mismatch of a bundle's static
  /// facts, reported once per bundle and runner.
  void Function(String message)? onDiagnostic;

  /// Whether the last [executeBundle] used its bundle's static facts.
  bool get lastRunUsedStaticFacts => _lastRunUsedStaticFacts;
  bool _lastRunUsedStaticFacts = false;

  /// The stamp mismatch that made the last [executeBundle] ignore its
  /// bundle's static facts, or null.
  String? get lastStaticFactsMismatch => _lastStaticFactsMismatch;
  String? _lastStaticFactsMismatch;

  final Expando<bool> _factsMismatchReported = Expando('factsMismatch');

  /// Uses [bundle]'s static facts for this run when their stamp agrees with
  /// the host, else ignores them and reports the mismatch once.
  void _applyStaticFacts(AstBundle bundle) {
    _lastRunUsedStaticFacts = false;
    _lastStaticFactsMismatch = null;
    final facts = bundle.facts;
    if (facts == null) return;
    final mismatch = staticFactsStampMismatch(
      facts.stamp,
      bridgedPackageVersions: bridgedPackageVersions,
      hostSdkVersion: hostSdkVersion,
    );
    if (mismatch == null) {
      StaticFactsIndex.install(bundle);
      _lastRunUsedStaticFacts = true;
      return;
    }
    StaticFactsIndex.uninstall(bundle);
    _lastStaticFactsMismatch = mismatch;
    if (_factsMismatchReported[bundle] == true) return;
    _factsMismatchReported[bundle] = true;
    final message =
        'Static facts of bundle ${bundle.entryPointUri} ignored, the run '
        'approximates as without them: $mismatch.';
    Logger.warn(message);
    onDiagnostic?.call(message);
  }

  /// Whether [finalizeBridges] has been called on this runner. Step 6.
  bool get bridgesFinalized => _bridgesFinalized;

  // =========================================================================
  // Bridge Data Access (for AstModuleLoader)
  // =========================================================================

  // Each of these reads THROUGH the process-global pool — see [_merged] for
  // why, and for the failure that made it necessary. They are READ views: the
  // returned map may be a fresh merge, so writing to one is not a
  // registration. Every `register*` method writes the instance field and the
  // pooled bundle directly.

  /// Registered bridged enum definitions: URI → (name → enum).
  Map<String, Map<String, LibraryEnum>> get bridgedEnumDefinitions =>
      _merged.bridgedEnumDefinitions;

  /// Registered bridged class definitions: URI → (name → class).
  Map<String, Map<String, LibraryClass>> get bridgedClasses =>
      _merged.bridgedClasses;

  /// Registered bridged extension definitions: URI → list of extensions.
  Map<String, List<LibraryExtension>> get bridgedExtensions =>
      _merged.bridgedExtensions;

  /// Registered library functions: URI → (name → function).
  Map<String, Map<String, LibraryFunction>> get libraryFunctions =>
      _merged.libraryFunctions;

  /// Registered library variables: URI → (name → variable).
  Map<String, Map<String, LibraryVariable>> get libraryVariables =>
      _merged.libraryVariables;

  /// Registered library getters: URI → (name → getter).
  Map<String, Map<String, LibraryGetter>> get libraryGetters =>
      _merged.libraryGetters;

  /// Registered library setters: URI → (name → setter).
  Map<String, Map<String, LibrarySetter>> get librarySetters =>
      _merged.librarySetters;

  /// The set of library URIs that have at least one registered bridge
  /// (class, enum, extension, function, variable, getter, or setter).
  ///
  /// This is the public-barrel set the host-side `AstBundler` needs in order
  /// to *skip* bridged imports when compiling a script's source into an
  /// [AstBundle] (those libraries are handled natively at runtime, not
  /// bundled). The runner already records the library URI as the map key on
  /// every registration, so this getter simply aggregates those keys — no
  /// extra bookkeeping is required. Lives here (zero-dependency core) so the
  /// host parser can be any analyzer front-end without coupling the runtime
  /// to it.
  Set<String> get bridgedLibraryUris {
    final m = _merged;
    return <String>{
      ...m.bridgedClasses.keys,
      ...m.bridgedEnumDefinitions.keys,
      ...m.bridgedExtensions.keys,
      ...m.libraryFunctions.keys,
      ...m.libraryVariables.keys,
      ...m.libraryGetters.keys,
      ...m.librarySetters.keys,
    };
  }

  // =========================================================================
  // Bridge Registration
  // =========================================================================

  /// Step 7 — Grants [packageName] to this instance and reports whether its
  /// bridge definitions are already in the process-global pool.
  ///
  /// Returns `true`  → already pooled; the caller should **skip** registration
  ///                   and the pooled definitions are reused for this instance.
  /// Returns `false` → not pooled; the caller **must** register the package's
  ///                   bridges now. Those `register*` calls accumulate into the
  ///                   pool under [packageName] (because this call sets
  ///                   [_currentProvidingPackage]), so the next instance in the
  ///                   process gets `true`.
  ///
  /// Either way [packageName] is added to this instance's [_allowedPackages]
  /// whitelist — only allowed packages are exposed in the interpreter
  /// environment (consumed by the warm-parent build in step 8).
  ///
  /// Idempotent on [packageName]: calling it again for an already-provided
  /// package returns `true` (it is now pooled) and leaves the grant in place.
  ///
  /// Canonical call site:
  /// ```dart
  /// if (runner.providePackage('tom_d4rt_flutter') == false) {
  ///   FlutterMaterialBridges.register(runner); // first instance pays the cost
  ///   runner.registerExtensions('tom_d4rt_flutter', registerOverrides);
  /// }
  /// // here the package is registered AND allowed in this instance
  /// ```
  bool providePackage(String packageName) {
    _allowedPackages.add(packageName);
    final alreadyPooled = _packagePool.containsKey(packageName);
    if (alreadyPooled) {
      // Pooled already — the caller skips registration, so no package context
      // is opened. Clear any stale context from a prior provide call.
      _currentProvidingPackage = null;
      Logger.debugLazy(
        () =>
            '[D4rtRunner.providePackage] "$packageName" already pooled — '
            'reusing pooled definitions.',
      );
      return true;
    }
    // First time this package is seen in the process: open the registration
    // context so the caller's register* calls land in the pool under this
    // package, and create the (empty) bundle now so an extension-only package
    // still has a home.
    _currentProvidingPackage = packageName;
    _bundleFor(packageName);
    Logger.debugLazy(
      () =>
          '[D4rtRunner.providePackage] "$packageName" not pooled — caller '
          'must register; subsequent register* route into the pool.',
    );
    return false;
  }

  /// Returns the pooled bundle for the currently-providing package, creating
  /// it on first use. Falls back to [_defaultPackage] for `register*` calls
  /// made without an active [providePackage] context (legacy callers).
  ///
  /// This is the single choke point for *every* `register*` call, so it is also
  /// where the per-instance cross-run caches are invalidated: a new
  /// registration may change what the warm parent or a bridged module env
  /// should bind, so any previously-built per-instance caches are stale and
  /// must be rebuilt on the next run. (No-op for the process-global migrated
  /// caches, which are keyed by the immutable pool signature; clearing
  /// per-instance fields here also fixes a latent [_instanceWarmParent]
  /// register-after-execute staleness bug.)
  _PackageBridgeBundle _bundleFor([String? package]) {
    _instanceWarmParent = null;
    _instanceBridgedModuleEnvCache = null;
    // Every `register*` goes through here, so this is also where the
    // pool's revision moves. The merged read-side views below cache on it.
    _poolRevision++;
    return _packagePool.putIfAbsent(
      package ?? _currentProvidingPackage ?? _defaultPackage,
      _PackageBridgeBundle.new,
    );
  }

  /// Bumped on every write into the process-global pool, so the merged
  /// read-side registries can tell a stale cache from a current one.
  ///
  /// An int rather than a content hash: the choke point is [_bundleFor], which
  /// runs once per `register*` call, so an increment there is exact and free.
  static int _poolRevision = 0;

  /// The merged read-side registries, rebuilt when the pool or this instance's
  /// grants have moved.
  ///
  /// Bridge registration is POOLED per process, so the second
  /// `providePackage` for a package returns true and its caller skips the
  /// `register*` block — and with it the dual-write into the instance maps.
  /// The interpreter resolves everything because it reads the pool; getters
  /// reading only the instance maps would report EMPTY registries for a
  /// second interpreter in one process while it works perfectly.
  ///
  /// SUCH A FAILURE SURFACES LAYERS AWAY FROM ITS CAUSE: `AstBundler(
  /// bridgedLibraries: runner.bridgedLibraryUris)` would stop skipping bridged
  /// imports and the compile would die with `Package import
  /// "package:flutter/material.dart" is not bridged and not in the same
  /// package` — a message about a missing bridge, for a bridge that is
  /// present, with nothing in the getters' names or doc comments hinting at a
  /// dependence on construction order.
  ///
  /// So the getters read THROUGH the pool, which gives what their names
  /// promise: what THIS interpreter has bridged, whoever constructed first.
  /// Only [_allowedPackages] are merged — an instance sees the packages it was
  /// granted and no others, which is the same whitelist the warm parent uses.
  ///
  /// NOT MIRRORED INTO `tom_d4rt`, and that is measured rather than skipped.
  /// The mirror rule would normally carry this machinery across, and the
  /// bundle shapes ARE mirrored — but `D4rt` exposes no read-side registry
  /// getter at all: its `_bridgedEnumDefinitions` and friends are private, and
  /// its one consumer already reads the merged view
  /// (`merged?.bridgedEnumDefinitions ?? _bridgedEnumDefinitions`, where the
  /// `ModuleLoader` is built). There is nothing there that can report empty,
  /// so there is nothing to mirror; a copy of this machinery would be dead
  /// code held to the diff rule for ever.
  _MergedRegistries get _merged {
    final cached = _mergedRegistries;
    if (cached != null &&
        _mergedRevision == _poolRevision &&
        _mergedAllowedCount == _allowedPackages.length) {
      return cached;
    }
    final bundles = [
      for (final package in _allowedPackages) ?_packagePool[package],
    ];
    final built = _MergedRegistries(
      bridgedEnumDefinitions: _mergeByName(_bridgedEnumDefinitions, [
        for (final b in bundles) b.bridgedEnumDefinitions,
      ]),
      bridgedClasses: _mergeByName(_bridgedClasses, [
        for (final b in bundles) b.bridgedClasses,
      ]),
      bridgedExtensions: _mergeByList(_bridgedExtensions, [
        for (final b in bundles) b.bridgedExtensions,
      ]),
      libraryFunctions: _mergeByName(_libraryFunctions, [
        for (final b in bundles) b.libraryFunctions,
      ]),
      libraryVariables: _mergeByName(_libraryVariables, [
        for (final b in bundles) b.libraryVariables,
      ]),
      libraryGetters: _mergeByName(_libraryGetters, [
        for (final b in bundles) b.libraryGetters,
      ]),
      librarySetters: _mergeByName(_librarySetters, [
        for (final b in bundles) b.librarySetters,
      ]),
    );
    _mergedRegistries = built;
    _mergedRevision = _poolRevision;
    _mergedAllowedCount = _allowedPackages.length;
    return built;
  }

  _MergedRegistries? _mergedRegistries;
  int _mergedRevision = -1;
  int _mergedAllowedCount = -1;

  /// Pooled entries first, this instance's own last, so a registration made
  /// directly on THIS runner wins a name collision with a pooled one.
  static Map<String, Map<String, T>> _mergeByName<T>(
    Map<String, Map<String, T>> instance,
    List<Map<String, Map<String, T>>> pooled,
  ) {
    if (pooled.isEmpty) return instance;
    final out = <String, Map<String, T>>{};
    for (final source in [...pooled, instance]) {
      source.forEach((uri, byName) {
        (out[uri] ??= <String, T>{}).addAll(byName);
      });
    }
    return out;
  }

  /// As [_mergeByName], for the one registry whose values are lists.
  ///
  /// Concatenated rather than replaced, and DE-DUPLICATED by identity: the
  /// instance list and the pooled list are the same objects when the first
  /// instance registered them, so a naive concatenation would double every
  /// extension for the runner that did the registering.
  static Map<String, List<T>> _mergeByList<T>(
    Map<String, List<T>> instance,
    List<Map<String, List<T>>> pooled,
  ) {
    if (pooled.isEmpty) return instance;
    final out = <String, List<T>>{};
    for (final source in [...pooled, instance]) {
      source.forEach((uri, values) {
        final target = out[uri] ??= <T>[];
        for (final value in values) {
          if (!target.any((existing) => identical(existing, value))) {
            target.add(value);
          }
        }
      });
    }
    return out;
  }

  /// Diagnostics / test introspection — the set of package names currently in
  /// the process-global pool (including the synthetic [_defaultPackage] once a
  /// legacy `register*` call has run). Read-only; does not expose the bundles.
  static Set<String> get debugPooledPackages => _packagePool.keys.toSet();

  /// Diagnostics / test introspection — the number of bridged classes pooled
  /// under [packageName] across all source URIs (0 if not pooled). Lets tests
  /// assert that a freshly-provided package's definitions landed in the pool
  /// without exposing the internal bundle type.
  static int debugPooledClassCount(String packageName) {
    final bundle = _packagePool[packageName];
    if (bundle == null) return 0;
    var count = 0;
    for (final byName in bundle.bridgedClasses.values) {
      count += byName.length;
    }
    return count;
  }

  /// Diagnostics / test introspection — clears the process-global pool and
  /// the step-8 warm-parent cache (the migrated-instance parents are keyed on
  /// pool contents, so they must be evicted together to stay consistent).
  /// Used only by tests that need a pristine pool (both are otherwise immortal
  /// for the life of the process). Not part of the normal runtime contract.
  static void debugResetPool() {
    _poolRevision++;
    _packagePool.clear();
    _warmParentCache.clear();
    _bridgedModuleEnvCache.clear();
    _debugBridgedModuleEnvBuilds = 0;
  }

  /// Diagnostics / test introspection — how many warm parents are currently
  /// cached for migrated instances (step 8). Lets tests assert that two
  /// consecutive executes for the same allowed-set build the parent once.
  static int get debugWarmParentCacheSize => _warmParentCache.length;

  /// Step #3 (retention) — number of bundle modules whose [SCompilationUnit]
  /// this runner currently retains (via the most recent [_lastModuleLoader]).
  /// `0` before the first execute or after [dispose]. Because every
  /// `executeBundle` builds a fresh loader, this reflects only the *current*
  /// run, never an accumulation of prior runs' ASTs.
  int get debugLoadedModuleCount => _lastModuleLoader?.loadedModuleCount ?? 0;

  /// The packages this instance has been granted via [providePackage]
  /// (its security whitelist). Read-only snapshot.
  Set<String> get allowedPackages => Set.unmodifiable(_allowedPackages);

  /// Registers a bridged enum definition.
  void registerBridgedEnum(
    BridgedEnumDefinition definition,
    String library, {
    String? sourceUri,
  }) {
    final libEnum = LibraryEnum(definition, sourceUri: sourceUri);
    (_bridgedEnumDefinitions[library] ??= {})[libEnum.name] = libEnum;
    // Step 7: dual-write into the process-global pool for the current package
    // (or '<default>' for unmigrated callers). The pool is not read until
    // step 8; the per-instance map above remains the resolution source today.
    final bundle = _bundleFor();
    (bundle.bridgedEnumDefinitions[library] ??= {})[libEnum.name] = libEnum;
  }

  /// Registers a bridged class definition.
  ///
  /// Eager wrapper around [registerBridgedClassLazy] — the [definition] is
  /// already materialized, so its thunk just returns it.
  void registerBridgedClass(
    BridgedClass definition,
    String library, {
    String? sourceUri,
  }) {
    registerBridgedClassLazy(
      definition.name,
      definition.nativeType,
      () => definition,
      library,
      sourceUri: sourceUri,
    );
  }

  /// Step #17 — registers a bridged class via a deferred factory [thunk].
  ///
  /// The [BridgedClass] is built (member maps + adapter closures) only when
  /// the class is first resolved by name or native type, so a script that
  /// touches N of M registered classes materializes ≈N objects rather than M.
  /// The single memoized build point is [LibraryClass.bridgedClass].
  void registerBridgedClassLazy(
    String name,
    Type nativeType,
    BridgedClass Function() thunk,
    String library, {
    String? sourceUri,
  }) {
    final libClass = LibraryClass.lazy(
      name,
      nativeType,
      thunk,
      sourceUri: sourceUri,
    );
    (_bridgedClasses[library] ??= {})[name] = libClass;
    _bridgedDefLookupByType.putThunk(nativeType, thunk);
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    final bundle = _bundleFor();
    (bundle.bridgedClasses[library] ??= {})[name] = libClass;
    bundle.bridgedDefLookupByType.putThunk(nativeType, thunk);
  }

  /// GEN-074: Registers a class alias (type alias).
  ///
  /// Type aliases like `typedef MaterialStateProperty<T> = WidgetStateProperty<T>`
  /// are registered so that D4rt scripts can use the alias name.
  ///
  /// [aliasName] The alias name (e.g., 'MaterialStateProperty').
  /// [targetName] The target class name (e.g., 'WidgetStateProperty').
  /// [library] The library path where this alias is exported from.
  void registerClassAlias(String aliasName, String targetName, String library) {
    final alias = (
      aliasName: aliasName,
      targetName: targetName,
      library: library,
    );
    _classAliases.add(alias);
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    _bundleFor().classAliases.add(alias);
  }

  /// Registered class aliases keyed by library URI.
  List<({String aliasName, String targetName, String library})>
  get classAliases => _classAliases;

  /// Registers a function typedef so it can be resolved as a type.
  ///
  /// Function typedefs like `typedef VoidCallback = void Function()` are not
  /// classes, but D4rt scripts may reference them as type arguments
  /// (e.g., `ObserverList<VoidCallback>()`). This registers the name
  /// as a `BridgedClass` with `nativeType: Function` so type resolution
  /// succeeds.
  ///
  /// [name] The typedef name (e.g., 'VoidCallback').
  /// [library] The library path where this typedef is exported from.
  /// [requiredPositional] / [maxPositional] carry the typedef's
  /// POSITIONAL arity so `FunctionRuntimeType.isSubtypeOf` can refuse a
  /// callable that provably cannot be invoked. Both are optional: a bridge
  /// generated before the generator carried signatures through omits them, and
  /// the interpreter then keeps its arity-blind acceptance.
  void registerFunctionTypedef(
    String name,
    String library, {
    int? requiredPositional,
    int? maxPositional,
  }) {
    final typedef = (
      name: name,
      library: library,
      requiredPositional: requiredPositional,
      maxPositional: maxPositional,
    );
    _functionTypedefs.add(typedef);
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    _bundleFor().functionTypedefs.add(typedef);
  }

  /// Registered function typedefs.
  List<
    ({String name, String library, int? requiredPositional, int? maxPositional})
  >
  get functionTypedefs => _functionTypedefs;

  /// GEN-107: Registered library re-exports keyed by source library URI.
  ///
  /// Each entry maps a source library URI to the list of libraries it
  /// re-exports. The module loader merges each re-exported library's
  /// symbols into the source library's per-module environment.
  Map<String, List<({String uri, Set<String>? show, Set<String>? hide})>>
  get libraryReExports => _libraryReExports;

  /// GEN-107: Registers a re-export from one library to another.
  ///
  /// This mirrors Dart's `export 'other/library.dart' [show/hide …]`
  /// directive: when [sourceUri] is loaded, the module loader will also
  /// merge the symbols from [targetUri] into the source library's
  /// per-module environment, applying [show] and [hide] filters.
  ///
  /// Generated bridge code calls this once per `export` directive in the
  /// underlying Dart library so re-exports of stdlib types
  /// (e.g. `flutter/services.dart` re-exports `dart:typed_data`) become
  /// reachable through the source library without leaking into the
  /// global environment.
  ///
  /// [sourceUri] The library doing the re-exporting (e.g.
  /// `package:flutter/services.dart`).
  /// [targetUri] The library being re-exported (e.g. `dart:typed_data`).
  /// [show] Optional set of names to include from [targetUri].
  /// [hide] Optional set of names to exclude from [targetUri].
  void registerLibraryReExport(
    String sourceUri,
    String targetUri, {
    Set<String>? show,
    Set<String>? hide,
  }) {
    final reExport = (uri: targetUri, show: show, hide: hide);
    _libraryReExports.putIfAbsent(sourceUri, () => []).add(reExport);
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    _bundleFor().libraryReExports
        .putIfAbsent(sourceUri, () => [])
        .add(reExport);
  }

  /// Registers a bridged extension.
  void registerBridgedExtension(
    BridgedExtensionDefinition definition,
    String library, {
    String? sourceUri,
  }) {
    final libExt = LibraryExtension(definition, sourceUri: sourceUri);
    (_bridgedExtensions[library] ??= []).add(libExt);
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    (_bundleFor().bridgedExtensions[library] ??= []).add(libExt);
  }

  /// Registers a top-level native function.
  void registerTopLevelFunction(
    String? name,
    NativeFunctionImpl function,
    String library, {
    String? sourceUri,
    String? signature,
  }) {
    final nativeFunc = NativeFunction(function, name: name, arity: 0);
    final libFunc = LibraryFunction(
      nativeFunc,
      sourceUri: sourceUri,
      signature: signature,
    );
    (_libraryFunctions[library] ??= {})[libFunc.name] = libFunc;
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    (_bundleFor().libraryFunctions[library] ??= {})[libFunc.name] = libFunc;
  }

  /// Lower-case alias for [registerTopLevelFunction].
  ///
  /// The D4rt bridge generator emits `interpreter.registertopLevelFunction(...)`
  /// (note the lower-case `t`). The analyzer-based `D4rt` front-ends in
  /// `tom_d4rt` and `tom_d4rt_exec` carry the same alias so generated bridge
  /// files compile against them. This alias lets the generated Flutter bridges
  /// target `D4rtRunner` directly (via `package:tom_d4rt_ast/d4rt.dart`),
  /// keeping `tom_d4rt_ast` free of any dependency on `tom_d4rt_exec`.
  void registertopLevelFunction(
    String? name,
    NativeFunctionImpl function,
    String library, {
    String? sourceUri,
    String? signature,
  }) => registerTopLevelFunction(
    name,
    function,
    library,
    sourceUri: sourceUri,
    signature: signature,
  );

  /// Registers a global variable.
  void registerGlobalVariable(
    String name,
    Object? value,
    String library, {
    String? sourceUri,
  }) {
    final libVar = LibraryVariable(name, value, sourceUri: sourceUri);
    (_libraryVariables[library] ??= {})[name] = libVar;
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    (_bundleFor().libraryVariables[library] ??= {})[name] = libVar;
  }

  /// Registers a global getter.
  void registerGlobalGetter(
    String name,
    Object? Function() getter,
    String library, {
    String? sourceUri,
  }) {
    final libGetter = LibraryGetter(name, getter, sourceUri: sourceUri);
    (_libraryGetters[library] ??= {})[name] = libGetter;
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    (_bundleFor().libraryGetters[library] ??= {})[name] = libGetter;
  }

  /// Registers a global setter.
  void registerGlobalSetter(
    String name,
    void Function(Object?) setter,
    String library, {
    String? sourceUri,
  }) {
    final libSetter = LibrarySetter(name, setter, sourceUri: sourceUri);
    (_librarySetters[library] ??= {})[name] = libSetter;
    // Step 7: dual-write into the process-global pool (see registerBridgedEnum).
    (_bundleFor().librarySetters[library] ??= {})[name] = libSetter;
  }

  // =========================================================================
  // Permissions
  // =========================================================================

  /// Called when an error escapes an interpreted callback that the platform
  /// invoked *outside* the script's own future chain.
  ///
  /// A `Stream.listen` callback, a `handleError` handler and a `Timer` body are
  /// all invoked by the platform, not by the script. When one of them throws,
  /// native Dart sends the error to the current [Zone] and lets the enclosing
  /// `main()` return normally — and d4rt matches that. The problem it leaves
  /// behind is that `Zone`, `runZoned` and `runZonedGuarded` are deliberately
  /// unbridged (see `unbridged_reasons.dart`), so an interpreted script has no
  /// way at all to observe its own callback failing. This hook is the
  /// embedder's way in.
  ///
  /// The error handed to the hook is the value the script actually threw. The
  /// interpreter's internal `InternalInterpreterD4rtException` wrapper is
  /// removed first, so this path agrees with the synchronous one, where
  /// [execute] already rethrows the original value.
  ///
  /// **Setting a hook contains the error**: it is reported here and *not*
  /// forwarded to the enclosing zone, which is what makes it usable as a
  /// sandbox boundary by a host that runs untrusted script.
  ///
  /// Errors the caller can already observe are not routed here — anything that
  /// propagates through [execute]'s return value or thrown exception stays on
  /// that path.
  ///
  /// **Set this before calling [execute]**, and understand that setting it
  /// makes d4rt own the *error zone* for the execution. That is what allows the
  /// errors to be caught at all, but it also means a `Future` created by the
  /// embedder *before* [execute] and passed into the script reports its errors
  /// to the embedder's zone rather than to the script — the ordinary
  /// consequence of an error-zone boundary, and the reason this is opt-in.
  /// Leaving it null keeps the routing untouched — escapes reach the enclosing
  /// zone — and **they arrive unwrapped there too**, so an embedder who
  /// prefers their own `runZonedGuarded` pays no legibility for it. One escape route has no seam to unwrap at, `Stream.handleError`'s
  /// handler; pass what you receive through [unwrapScriptError] if you want to
  /// be certain, which is a no-op on anything already unwrapped.
  ///
  /// ## Example:
  /// ```dart
  /// final runner = D4rtRunner();
  /// runner.onUncaughtError = (error, stackTrace) {
  ///   log.warning('script callback failed', error, stackTrace);
  /// };
  /// ```
  void Function(Object error, StackTrace stackTrace)? onUncaughtError;

  /// The per-execution hooks (GitHub #19) of every execution that does not
  /// pass its own `hooks:`; null: executions without hooks, unchanged.
  ///
  /// Each execution with hooks gets a [D4rtExecutionContext]: `onStart` may
  /// refuse it, `onImport` sees its libraries, every entry of interpreted code
  /// from native code passes `onEntry`, `revoke()` refuses new entries while
  /// accepted work finishes, `drained` says when nothing of it is pending.
  /// See `doc/execution_hooks.md`.
  D4rtExecutionHooks? executionHooks;

  /// Enables or disables debug logging.
  void setDebug(bool enabled) => Logger.setDebug(enabled);

  /// Grants a permission.
  void grant(Permission permission) {
    _grantedPermissions.add(permission);
    Logger.debug(
      "[D4rtRunner.grant] Granted permission: ${permission.description}",
    );
  }

  /// Revokes a permission.
  void revoke(Permission permission) {
    _grantedPermissions.remove(permission);
    Logger.debug(
      "[D4rtRunner.revoke] Revoked permission: ${permission.description}",
    );
  }

  /// Checks if a specific permission is granted.
  bool hasPermission(Permission permission) {
    return _grantedPermissions.contains(permission);
  }

  /// Checks if any permission allows the given operation.
  bool checkPermission(dynamic operation) {
    for (final permission in _grantedPermissions) {
      if (permission.allows(operation)) {
        return true;
      }
    }
    return false;
  }

  // =========================================================================
  // Step 6 — Extension hook
  // =========================================================================

  /// Registers a [body] callback that wires additional bridge state
  /// (e.g. `registerRelaxers()`, `registerD4rtRuntimeExtensions()`,
  /// `registerD4rtInterfaceProxyOverrides()`) **after** the main
  /// `registerBridgedClass`/`registerBridgedEnum`/etc. registrations
  /// for [packageName] have happened.
  ///
  /// The body is *not* run immediately — the runner queues it and runs
  /// every queued body in registration order when [finalizeBridges] is
  /// called (or implicitly on the first `execute*`/`executeBundle*` call
  /// that follows). The "must run AFTER bridges" rule is thereby an
  /// enforced mechanism rather than a matter of code ordering inside
  /// `FlutterD4rt._registerBridges`: bridge packages declare their wiring up
  /// front, and the runner controls when it runs.
  ///
  /// **Idempotent on package name:** a second call with the same
  /// [packageName] overwrites the previous body — the contract is one
  /// extension callback per bridge package. The body itself must
  /// internally tolerate being run more than once if the embedder
  /// constructs multiple [D4rtRunner] instances in the same process,
  /// since the D4 / BridgedClass registries it touches are static.
  /// (Step 5 made all the per-key D4 registries idempotent on factory
  /// identity, so this contract is satisfied for the standard
  /// `register*` calls.)
  ///
  /// Step 7/11: the body is stored on the package's pooled bundle
  /// ([_packagePool] entry for [packageName]) rather than an instance map,
  /// and this instance records the package in [_extensionPackages] (in
  /// registration order) so [finalizeBridges] knows which pooled callbacks
  /// to fire and when. Firing is once per package per process — the first
  /// runner to finalize the package fires it, later runners (and later
  /// instances granted the already-pooled package) skip it.
  ///
  /// Throws [StateError] if [finalizeBridges] has already run on this
  /// runner — adding extensions after finalization is a misuse.
  void registerExtensions(String packageName, void Function() body) {
    if (_bridgesFinalized) {
      throw StateError(
        'Cannot registerExtensions("$packageName"): finalizeBridges() has '
        'already been called on this D4rtRunner. Register all extensions '
        'before the first execute*/executeBundle* call (or call '
        'finalizeBridges() explicitly after the last registerExtensions).',
      );
    }
    _bundleFor(packageName).extensionCallback = body;
    _extensionPackages.add(packageName);
  }

  /// Runs every extension callback registered via [registerExtensions]
  /// in registration order, then marks the runner as finalized.
  ///
  /// `execute*`/`executeBundle*` invoke this implicitly on first run if
  /// it has not been called already, so embedders don't have to
  /// remember to call it. Calling it explicitly first is supported and
  /// preferred when an embedder needs deterministic timing (e.g. a
  /// constructor of a Flutter helper that touches bridges before the
  /// first script runs).
  ///
  /// **Idempotent per runner:** repeat calls on the same runner return
  /// without re-running any callback — the contract is "run once, then
  /// frozen". After this call returns, [registerExtensions] throws
  /// [StateError].
  ///
  /// **Step 11 — once per package per process.** Extension callbacks live
  /// on the process-global pooled bundles ([_packagePool]). A callback is
  /// fired only the first time *any* runner finalizes the package, guarded
  /// by [_PackageBridgeBundle.extensionFired]. A second runner that was
  /// granted the same (already-pooled) package — e.g. via the canonical
  /// `if (providePackage(name) == false) { register…; registerExtensions… }`
  /// idiom, where the second instance skips both — never re-fires it.
  /// Because the callback's effects (relaxers, interface proxies, generic
  /// constructors) land in *static* D4 / BridgedClass registries shared
  /// across instances, firing once is correct and sufficient.
  void finalizeBridges() {
    if (_bridgesFinalized) return;
    _bridgesFinalized = true;
    // Callbacks live on the pooled bundles; fire this instance's registered
    // packages in registration order, but only those not yet fired anywhere
    // in the process (step 11 once-per-package-per-process guard).
    for (final packageName in _extensionPackages) {
      final bundle = _packagePool[packageName];
      final callback = bundle?.extensionCallback;
      if (callback == null) continue;
      if (bundle!.extensionFired) {
        Logger.debugLazy(
          () =>
              '[D4rtRunner.finalizeBridges] Extensions for "$packageName" '
              'already fired in this process — skipping.',
        );
        continue;
      }
      bundle.extensionFired = true;
      Logger.debug(
        '[D4rtRunner.finalizeBridges] Running extensions for "$packageName"',
      );
      callback();
    }
  }

  /// OPEN B.11 / U25 — Pre-builds the bridge + stdlib infrastructure so the
  /// first real [execute]/[executeBundle] call does not cold-start mid-test.
  ///
  /// ## Why this exists
  ///
  /// The first script run after a test harness' `setUpAll` historically
  /// flaked under host load because the interpreter infrastructure
  /// (extension finalization, the ~30 stdlib bridges, and the registered
  /// bridged-class/enum definitions) cold-started during that first build.
  /// The shipped reset API ([resetScriptDeclarations]) does not warm
  /// anything — it only evicts script declarations. This method pays that
  /// cold-start cost *up front*, before the first real build, so the first
  /// build behaves like a warm one.
  ///
  /// ## What it warms
  ///
  /// 1. [finalizeBridges] — fires every queued extension callback
  ///    (relaxers, interface proxies, generic constructors) and freezes the
  ///    runner. After this the bridge surface is fully wired.
  /// 2. A throwaway global [Environment] built via [_initEnvironment], which
  ///    exercises the full `Stdlib(...).register()` + bridged-definition
  ///    registration path that every build would otherwise pay on first run.
  ///
  /// The runner has no Dart source parser (that lives in `tom_d4rt_exec`'s
  /// `D4rt`, which warms the analyzer front-end in its own `warmup`), so
  /// this warms only the bridge/stdlib half — which is the portion the
  /// parser-less Flutter runtime (and the test app's `/warmup` endpoint)
  /// shares.
  ///
  /// **Idempotent and script-neutral:** the warmup environment is discarded;
  /// it leaves no script declarations behind. The next real
  /// [execute]/[executeBundle] rebuilds a fresh environment as usual.
  void warmup() {
    final swWarmup = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    finalizeBridges();
    // Step 8: build (and cache) the warm parent so the first real build does
    // not pay the stdlib + bridged-definition cost. _initEnvironment returns a
    // throwaway child chained off that parent; the next execute*/executeBundle*
    // call constructs its own fresh child off the same cached parent.
    final child = _initEnvironment();
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record('warmup', swWarmup!.elapsedMicroseconds);
    }
    final parentEntries = child.enclosing?.values.length ?? 0;
    Logger.debug(
      '[D4rtRunner.warmup] Warmed bridge + stdlib infrastructure '
      '($parentEntries warm-parent baseline entries).',
    );
  }

  // =========================================================================
  // Public user-registration API
  //
  // Thin facade delegates onto the static [D4] sinks, exposed so embedders
  // and bridge packages can register relaxers, interface proxies, and generic
  // constructors for their own (user-project) types without touching the
  // generator. Intended to be called from inside a [registerExtensions] body
  // so the registration runs once at finalize time, in package order, after
  // the standard bridges are wired up. They may also be called directly
  // before the first execute*/executeBundle* call.
  // =========================================================================

  /// Registers a relaxer (generic-type-wrapper) factory for [baseTypeName].
  ///
  /// A relaxer converts an interpreted/bridged value into a native instance
  /// of a parameterized (or plain) bridged type when an argument of that type
  /// is required. [baseTypeName] is the *base* type name without type
  /// arguments (e.g. `'ValueListenable'`, `'MyBox'`). Delegates to
  /// [D4.registerGenericTypeWrapper]; registration is idempotent on factory
  /// identity and chains new-first.
  ///
  /// Intended for use inside a [registerExtensions] body.
  void registerRelaxerFactory(
    String baseTypeName,
    GenericTypeWrapperFactory factory,
  ) => D4.registerGenericTypeWrapper(baseTypeName, factory);

  /// Registers an interface-proxy factory for [bridgedTypeName].
  ///
  /// A proxy wraps an [InterpretedInstance] that implements a bridged
  /// abstract interface so it can be passed where the native interface is
  /// required. Delegates to [D4.registerInterfaceProxy]; registration is
  /// idempotent on factory identity.
  ///
  /// Intended for use inside a [registerExtensions] body.
  void registerInterfaceProxy(
    String bridgedTypeName,
    InterfaceProxyFactory factory,
  ) => D4.registerInterfaceProxy(bridgedTypeName, factory);

  /// Registers a generic-constructor factory for [className].[constructorName].
  ///
  /// Used by the interpreter's construction path to build a native instance
  /// of a generic bridged class from interpreted arguments and type
  /// arguments. Use `''` for the unnamed constructor. Delegates to
  /// [D4.registerGenericConstructor]; registration is idempotent on factory
  /// identity and chains new-first.
  ///
  /// Intended for use inside a [registerExtensions] body.
  void registerGenericConstructor(
    String className,
    String constructorName,
    GenericConstructorFactory factory,
  ) => D4.registerGenericConstructor(className, constructorName, factory);

  // =========================================================================
  // JSON Parsing
  // =========================================================================

  /// Parses an AST from a JSON string.
  ///
  /// The JSON should be in the format produced by tom_ast_generator's
  /// AstConverter.toJson() method.
  SCompilationUnit parseJson(String jsonString) {
    final json = jsonDecode(jsonString);
    if (json is! Map<String, dynamic>) {
      throw ArgumentD4rtException('Invalid AST JSON: expected object');
    }
    return SCompilationUnit.fromJson(json);
  }

  /// Parses an AST from a JSON file.
  ///
  /// Supports both plain .json and gzipped .json.gz files.
  Future<SCompilationUnit> parseJsonFile(String path) async {
    if (!fileExistsSync(path)) {
      throw ArgumentD4rtException('AST file not found: $path');
    }

    List<int> bytes = await readFileAsBytes(path);

    // Decompress if gzipped. `package:archive`'s decoder delegates to the
    // native dart:io codec on native and to a pure-Dart one on web, so this
    // library stays importable from web without changing the bytes read here.
    if (path.endsWith('.gz')) {
      bytes = const GZipDecoder().decodeBytes(bytes);
    }

    final jsonString = utf8.decode(bytes);
    return parseJson(jsonString);
  }

  // =========================================================================
  // Execution
  // =========================================================================

  /// Initializes the execution environment for one execute/executeBundle call.
  ///
  /// Step 8 (import-optimization plan) — warm parent reuse. The stdlib + the
  /// bridged-definition baseline are expensive to build but identical across
  /// runs of the same runner (and across runners granted the same package
  /// set), so they now live on a shared, immutable **warm parent**
  /// [Environment] built at most once (see [_warmParent]). Each call returns a
  /// fresh **child** environment chained off that parent via `enclosing`:
  ///
  ///  * `Stdlib(...).register()` and `_registerBridgedDefinitions(...)` run on
  ///    the parent once, not per call.
  ///  * The child starts empty; the [DeclarationVisitor] writes the script's
  ///    top-level declarations into the child, and import processing refines
  ///    bridges into the child — both isolated to this call.
  ///  * Name / bridge lookups that miss in the child chain up to the parent
  ///    (`Environment.get`, `findBridgedClassByName`, `getBridgedClassForType`,
  ///    and `assign` all traverse `_enclosing`), so the warm baseline is fully
  ///    visible without copying it.
  ///
  /// Because the child is discarded after each call, script state cannot leak
  /// between executes. [_baselineValueKeys] is captured from the (empty) child,
  /// so [resetScriptDeclarations] treats every child-local entry as a
  /// script declaration to evict.
  Environment _initEnvironment() {
    final child = Environment(enclosing: _warmParent());
    _globalEnvironment = child;

    // `interpreter_unfixable.md` §U28 / TODO #14 — capture the post-registration baseline of the child's
    // `_values` keys. With the step-8 split the child is empty of stdlib /
    // bridge entries (those live on the immutable parent), so the baseline is
    // effectively empty and [resetScriptDeclarations] evicts every script-
    // declared entry the DeclarationVisitor / import pass added to the child.
    _baselineValueKeys = child.values.keys.toSet();

    return child;
  }

  /// Step 8 — returns this runner's warm parent [Environment], building it at
  /// most once.
  ///
  /// Two cache regimes, selected by whether the instance has been migrated to
  /// the `providePackage` idiom:
  ///
  ///  * **Migrated** (`_allowedPackages` non-empty): the parent is keyed on the
  ///    sorted allowed-set signature and shared process-wide via
  ///    [_warmParentCache]. It is built from the pooled bridge bundles for the
  ///    granted packages only — the security boundary is the allowed-set.
  ///  * **Legacy** (`_allowedPackages` empty): the parent is built from this
  ///    instance's per-instance registration maps and cached per-instance
  ///    ([_instanceWarmParent]). It is *not* shared, because legacy
  ///    registrations all collapse onto [_defaultPackage]; a process-global
  ///    cache would leak one runner's bridges into another and collide on
  ///    same-named classes across tests.
  Environment _warmParent() {
    // Full inter-run isolation: build a throwaway warm parent every run so no
    // cached state survives between `executeBundle*` calls on this runner.
    if (!reuseAcrossRuns) {
      return _allowedPackages.isEmpty
          ? _buildWarmParentFromInstanceMaps()
          : _buildWarmParentFromPool();
    }
    if (_allowedPackages.isEmpty) {
      return _instanceWarmParent ??= _buildWarmParentFromInstanceMaps();
    }
    final key = (_allowedPackages.toList()..sort()).join('|');
    return _warmParentCache.putIfAbsent(key, _buildWarmParentFromPool);
  }

  /// Builds a warm parent from this instance's per-instance registration maps
  /// (legacy path). Stdlib + the bridge TYPE lookup.
  Environment _buildWarmParentFromInstanceMaps() {
    final parent = Environment();
    final swStdlib = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    Stdlib(parent).register();
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        'warmParent.stdlibRegister',
        swStdlib!.elapsedMicroseconds,
      );
    }
    final swBridged = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    _registerBridgeTypesInto(parent, _bridgedClasses);
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        'warmParent.registerBridgedDefinitions',
        swBridged!.elapsedMicroseconds,
      );
    }
    return parent;
  }

  /// Builds a warm parent from the pooled bridge bundles for this instance's
  /// granted packages (migrated path). Stdlib + the bridge TYPE lookup of the
  /// allowed packages only, in sorted package order for determinism.
  Environment _buildWarmParentFromPool() {
    final parent = Environment();
    final swStdlib = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    Stdlib(parent).register();
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        'warmParent.stdlibRegister',
        swStdlib!.elapsedMicroseconds,
      );
    }
    final swBridged = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    for (final packageName in _allowedPackages.toList()..sort()) {
      final bundle = _packagePool[packageName];
      if (bundle != null) {
        _registerBridgeTypesInto(parent, bundle.bridgedClasses);
      }
    }
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        'warmParent.registerBridgedDefinitionsFromPool',
        swBridged!.elapsedMicroseconds,
      );
    }
    return parent;
  }

  /// `interpreter_unfixable.md` §U28 / TODO #14 — Evict script-declared entries from the current
  /// global environment so a follower `executeBundle` call starts with
  /// the same name-set the first build saw.
  ///
  /// Walks [_globalEnvironment].`values` and removes any key not present
  /// in [_baselineValueKeys] (the snapshot captured at the end of the
  /// last [_initEnvironment]). Bridge registrations (`_bridgedClasses`,
  /// `_bridgedClassesLookupByType`, `_bridgedEnums`) are NOT touched.
  ///
  /// It additionally clears the process-global native-side accumulator via
  /// [D4.resetNativeAccumulators] — the [D4] `_nativeToInterpreted` Expando
  /// and its registration counter. That Expando is the genuine cross-build
  /// accumulator (OPEN B.12 / `interpreter_unfixable.md` §U28): its entries are pinned by framework
  /// objects the embedder keeps alive across `/build` cycles, so unlike the
  /// per-call-fresh `_values` map it does NOT self-clear. Dropping it here is
  /// what makes the reset API more than a no-op for the `interpreter_unfixable.md` §U28 wedge.
  ///
  /// ## Architectural note
  ///
  /// As of the 2026‑05‑28 audit (interpreter_unfixable.md §U28),
  /// [executeBundle] and [execute] already call [_initEnvironment] on
  /// every invocation, which constructs a brand-new [Environment]. The
  /// previous environment is dropped on the floor by the next build,
  /// so script declarations do NOT accumulate across `/build` cycles
  /// in `_values`. The `_values` eviction below is therefore a
  /// forward-compatibility hook (frees GC roots earlier; survives any
  /// future change to the per-call fresh-environment invariant). The
  /// native-accumulator clear, by contrast, addresses real cross-build
  /// state — see OPEN B.12.
  ///
  /// No-op on the `_values` half if no execution has happened yet (no
  /// global environment to walk) or if no baseline was captured; the
  /// native-accumulator clear runs unconditionally.
  void resetScriptDeclarations() {
    // Cross-build native state (OPEN B.12): clear unconditionally — it is
    // process-global and not tied to this runner's environment lifecycle.
    D4.resetNativeAccumulators();

    // The entry's own declarations live in the loader's script
    // scope, all of which is script-declared.
    final scriptEnv = _lastModuleLoader?.scriptEnvironment;
    if (scriptEnv != null) {
      for (final key in scriptEnv.values.keys.toList()) {
        scriptEnv.removeLocalValue(key);
      }
    }
    final env = _globalEnvironment;
    final baseline = _baselineValueKeys;
    if (env == null || baseline == null) return;
    final toRemove = <String>[];
    for (final key in env.values.keys) {
      if (!baseline.contains(key)) {
        toRemove.add(key);
      }
    }
    for (final key in toRemove) {
      env.removeLocalValue(key);
    }
    Logger.debug(
      "[D4rtRunner.resetScriptDeclarations] Removed ${toRemove.length} "
      "script-declared entries; ${env.values.length} bridge/stdlib "
      "entries preserved; native accumulator cleared.",
    );
  }

  /// Step #3 (retention) — releases the interpreter artifacts retained from the
  /// most recent run so a finished run's [SCompilationUnit] graph, interpreted
  /// declarations, and per-run environment become collectable while this runner
  /// is kept alive but idle.
  ///
  /// Mirror of [D4rt.dispose] (analyzer twin). It addresses the baseline's
  /// per-instance AST/`BridgedClass` retention: an embedder that keeps one
  /// runner per script (the pattern behind the ~88 retained AST generations)
  /// can call [dispose] after a run to drop that run's graph instead of pinning
  /// it for the runner's whole lifetime. Reusing a single runner across scripts
  /// is now cheap (step #2 shares the bridge surface process-wide) and is
  /// preferred; [dispose] covers the per-instance case.
  ///
  /// Releases per-run state only: script-declared environment entries and the
  /// cross-build native accumulator (via [resetScriptDeclarations]), the
  /// parsed-module cache (via [AstModuleLoader.releaseLoadedModules]), and the
  /// [InterpreterVisitor]. Preserves the process-global pool, warm-parent cache,
  /// and shared bridged-module env cache. A subsequent `executeBundle` rebuilds
  /// the per-run loader/visitor, so [dispose] is non-destructive.
  void dispose() {
    resetScriptDeclarations();
    _lastModuleLoader?.releaseLoadedModules();
    _lastModuleLoader = null;
    _visitor = null;
  }

  /// Seeds [env] with the bridge TYPE lookup of [classes] — and nothing else.
  ///
  /// The warm parent is not a NAME baseline: binding every bridged class,
  /// enum, function, variable and accessor of every registered library into
  /// one environment every script encloses would let a bare name no import of
  /// the script carries still resolve — to whichever library happens to
  /// declare it, or to an ambiguity between libraries the script never named.
  /// Like `tom_d4rt`'s warm parent it registers types only
  /// (`registerBridgeTypeLazy`), leaving name binding to the import
  /// directives, which is what Dart does.
  ///
  /// The parent still needs the TYPES: `toBridgedInstance` wraps a native value
  /// a bridge returns by its runtime type, before any import is processed.
  ///
  /// Measured on 2026-09-18: the AST base corpus run with the parent reduced
  /// to types loses no script to an undefined name.
  void _registerBridgeTypesInto(
    Environment env,
    Map<String, Map<String, LibraryClass>> classes,
  ) {
    for (final byName in classes.values) {
      for (final libClass in byName.values) {
        // Step #17 — deferred: the bridge body is built only if a native value
        // of this type is actually wrapped at runtime.
        env.registerBridgeTypeLazy(libClass.nativeType, libClass.thunk);
      }
    }
  }

  /// Execute an AST.
  ///
  /// [ast] The parsed SCompilationUnit to execute.
  /// [name] The function to call (default: 'main').
  /// [positionalArgs] Positional arguments to pass to the function.
  /// [namedArgs] Named arguments to pass to the function.
  ///
  /// Returns the result of the function call.
  dynamic execute({
    required SCompilationUnit ast,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) {
    // Initialize fresh environment
    final executionEnvironment = _initEnvironment();
    final run = _createRun(hooks, 'execute:$name');

    // Create module context with permission checking
    final moduleContext = NoOpModuleContext(
      globalEnvironment: executionEnvironment,
      permissionChecker: run?.checkPermission ?? checkPermission,
    );

    // Execute
    return _executeInEnvironment(
      run: run,
      compilationUnit: ast,
      executionEnvironment: executionEnvironment,
      moduleContext: moduleContext,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
    );
  }

  /// Runs [execute] and settles its result: an entry point that returns a
  /// Future (an `async main`) is awaited, so the host always receives the
  /// final native value. A synchronous entry point's value comes back
  /// unchanged. The script's error — thrown synchronously or by the Future —
  /// fails the returned Future, as [execute] would have thrown it.
  ///
  /// The arguments mean what they mean on [execute].
  Future<Object?> executeAsync({
    required SCompilationUnit ast,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) async {
    final Object? result = execute(
      ast: ast,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
      hooks: hooks,
    );
    return result is Future ? await result : result;
  }

  /// [executeAsync] with its result unwrapped to [T] by [D4.unwrapAs], so a
  /// bridged value or an interpreted instance implementing a bridged
  /// interface comes back as a native [T].
  ///
  /// The unwrap uses the visitor of THIS run, captured before the await:
  /// [visitor] belongs to whichever run started last, and another run on
  /// this runner may start while this one's Future is pending.
  Future<T> executeAsAsync<T>({
    required SCompilationUnit ast,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) async {
    final Object? result = execute(
      ast: ast,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
      hooks: hooks,
    );
    final runVisitor = _visitor;
    final resolved = result is Future ? await result : result;
    return D4.unwrapAs<T>(resolved, visitor: runVisitor);
  }

  /// Execute from a JSON string.
  ///
  /// Convenience method that parses JSON and executes.
  dynamic executeFromJson({
    required String jsonString,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) {
    final ast = parseJson(jsonString);
    return execute(
      ast: ast,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
      hooks: hooks,
    );
  }

  /// Execute from a JSON file.
  ///
  /// Convenience method that loads and parses a JSON file and executes.
  /// Supports both plain .json and gzipped .json.gz files.
  Future<dynamic> executeFromJsonFile({
    required String path,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) async {
    final ast = await parseJsonFile(path);
    return execute(
      ast: ast,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
      hooks: hooks,
    );
  }

  /// Execute an [AstBundle] with full import resolution.
  ///
  /// Unlike [execute], this method supports cross-module imports by creating
  /// an [AstModuleLoader] that resolves imports from the bundle's module map.
  ///
  /// The entry point module is determined by:
  /// 1. The [entryPoint] parameter (if provided)
  /// 2. The bundle's [AstBundle.entryPointUri]
  ///
  /// ## Example
  /// ```dart
  /// final runner = D4rtRunner();
  /// // register bridges...
  /// final bundle = AstBundle.fromFile('app.d4rtbundle');
  /// final result = runner.executeBundle(bundle);
  /// ```
  dynamic executeBundle(
    AstBundle bundle, {
    String? entryPoint,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) {
    // Determine entry point URI
    final entryUri = entryPoint ?? bundle.entryPointUri;
    final entryAst = bundle.modules[entryUri];
    if (entryAst == null) {
      throw ArgumentD4rtException(
        'Entry point "$entryUri" not found in bundle. '
        'Available: ${bundle.modules.keys.join(", ")}',
      );
    }

    _applyStaticFacts(bundle);

    // Initialize environment
    final swInit = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    final executionEnvironment = _initEnvironment();
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        'executeBundle._initEnvironment',
        swInit!.elapsedMicroseconds,
      );
    }

    // Create AstModuleLoader for import resolution
    final swLoader = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    // PERF step #2: reuse bridged-module envs across executions, built under
    // the shared warm parent (the execution environment's enclosing). Gated by
    // [reuseAcrossRuns]:
    //  * Migrated (non-empty allowed-set) runners share envs process-wide via
    //    [_bridgedModuleEnvCache], keyed by the allowed-set signature.
    //  * Legacy runners reuse a *per-instance* [_instanceBridgedModuleEnvCache]
    //    — never shared across runners, so their `<default>`-package bridges
    //    cannot substitute into another runner.
    // When [reuseAcrossRuns] is false both stay null → the loader rebuilds the
    // module envs fresh every run for full inter-run isolation.
    Map<String, Environment>? sharedBridgedModuleEnvs;
    Environment? sharedModuleEnclosing;
    if (reuseAcrossRuns) {
      if (_allowedPackages.isNotEmpty) {
        final key = (_allowedPackages.toList()..sort()).join('|');
        sharedBridgedModuleEnvs = _bridgedModuleEnvCache.putIfAbsent(
          key,
          () => {},
        );
      } else {
        sharedBridgedModuleEnvs = _instanceBridgedModuleEnvCache ??= {};
      }
      sharedModuleEnclosing = executionEnvironment.enclosing;
    }
    final moduleLoader = AstModuleLoader(
      modules: bundle.modules,
      sources: bundle.sources,
      globalEnvironment: executionEnvironment,
      runner: this,
      sharedBridgedModuleEnvironments: sharedBridgedModuleEnvs,
      sharedModuleEnclosing: sharedModuleEnclosing,
      onBridgedModuleEnvBuilt: () => _debugBridgedModuleEnvBuilds++,
    );
    moduleLoader.currentLibrary = Uri.parse(entryUri);
    // Step #3 (retention) — track the current run's loader so dispose() can
    // release its parsed-module cache and debugLoadedModuleCount can observe it.
    _lastModuleLoader = moduleLoader;
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        'executeBundle.moduleLoader',
        swLoader!.elapsedMicroseconds,
      );
    }

    Logger.debug(
      '[D4rtRunner.executeBundle] Entry point: $entryUri '
      '(${bundle.modules.length} modules in bundle)',
    );

    // Execute with full module context. The entry runs in the
    // loader's script scope, so the modules it loads do not see its names.
    // GitHub #21: the entry is a library - not a part - with its parts.
    final entryLibrary = moduleLoader.libraryUnit(
      Uri.parse(entryUri),
      entryAst,
    );
    final run = _createRun(hooks, entryUri);
    moduleLoader.executionContext = run;
    return _executeInEnvironment(
      run: run,
      compilationUnit: entryLibrary,
      executionEnvironment: moduleLoader.scriptEnvironment,
      moduleContext: moduleLoader,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
    );
  }

  /// Execute [bundle] and unwrap the result to type [T] via [D4.unwrapAs].
  ///
  /// This is the typed entry point that consolidates the unwrap path —
  /// callers don't need to know about [BridgedInstance], [BridgedEnumValue],
  /// or [InterpretedInstance]; they get a plain [T] back (or a
  /// [D4UnwrapException] if the result can't be coerced).
  ///
  /// For results that may be a [Future] (i.e. from `async` entry points),
  /// use [executeBundleAsAsync] instead.
  ///
  /// Step 2 of `tom_d4rt_flutterm/doc/d4rt_consolidation_plan.md`.
  T executeBundleAs<T>(
    AstBundle bundle, {
    String? entryPoint,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) {
    final raw = executeBundle(
      bundle,
      entryPoint: entryPoint,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
      hooks: hooks,
    );
    return D4.unwrapAs<T>(raw, visitor: _visitor);
  }

  /// Async variant of [executeBundleAs] — awaits the result if it is a
  /// [Future] before unwrapping to [T].
  ///
  /// Use this when the bundle's entry point is `async` (or otherwise
  /// returns a Future). When the bundle is synchronous the awaited
  /// value is the raw return — both paths converge on
  /// [D4.unwrapAs] for the cast.
  Future<T> executeBundleAsAsync<T>(
    AstBundle bundle, {
    String? entryPoint,
    String name = 'main',
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
    D4rtExecutionHooks? hooks,
  }) async {
    final raw = executeBundle(
      bundle,
      entryPoint: entryPoint,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
      hooks: hooks,
    );
    // The unwrap uses THIS run's visitor, captured before the await.
    // [visitor] belongs to whichever run started last, and another run on
    // this runner may start while this one's Future is pending.
    final runVisitor = _visitor;
    final resolved = raw is Future ? await raw : raw;
    return D4.unwrapAs<T>(resolved, visitor: runVisitor);
  }

  /// Evaluate an expression in the current context.
  ///
  /// Requires a previous call to [execute] to establish the context.
  /// This is useful for REPL-style execution.
  dynamic eval(String expression) {
    if (!_hasExecutedOnce || _visitor == null || _globalEnvironment == null) {
      throw RuntimeD4rtException(
        'eval() requires an established execution context. Call execute() first.',
      );
    }

    // The expression needs to be parsed - but we don't have a parser here
    // This would need a parseSourceCallback or work with pre-parsed expressions
    throw UnsupportedError(
      'eval() is not supported in D4rtRunner. '
      'Use D4rt from tom_d4rt_exec for source code evaluation.',
    );
  }

  /// Runs the script in a zone d4rt owns, so that errors escaping an
  /// interpreted callback have somewhere to be caught.
  ///
  /// A callback the *platform* invokes — a `Stream.listen` handler, a
  /// `handleError` handler, a `Timer` body — is outside the script's future
  /// chain, so an error it throws cannot reach [execute]'s caller. It goes to
  /// the current zone instead, which without this fork is the embedder's
  /// zone, and it would arrive there as an interpreter-internal wrapper type.
  ///
  /// The fork is the whole fix, and it is deliberately *one* seam rather than a
  /// guard per adapter: it catches escapes from call sites nobody enumerated,
  /// which matters because such escapes come from streams and timers alike.
  ///
  /// Note that only *uncaught* errors reach [ZoneSpecification.handleUncaughtError].
  /// A synchronous throw out of [Zone.run] propagates to the caller untouched,
  /// so [execute]'s own error path is unaffected.
  ///
  /// **The zone is always forked; the ERROR zone is only taken over when
  /// [onUncaughtError] is set.** The distinction is essential and is easy to
  /// collapse by accident. A zone that specifies `handleUncaughtError`
  /// *is* a new error zone, and Dart deliberately refuses to deliver an error
  /// across an error-zone boundary — `future_impl.dart`, "Don't cross zone
  /// boundaries with errors". Taking over the error zone unconditionally
  /// therefore stops an ordinary script failure from ever reaching the caller
  /// of [execute]: the awaiting caller registered its listener outside the
  /// zone, so the error is diverted to the uncaught handler and the returned
  /// future simply never completes (`test/scb9_error_handler_arity_test.dart`
  /// pins that it does complete). Owning the
  /// error zone is a real change to an embedder's error routing, so it happens
  /// when the embedder asks for it and not otherwise.
  ///
  /// A zone that specifies only the `register*Callback` hooks is **not** an
  /// error zone (`Zone.errorZone` still resolves to the parent's), so those
  /// hooks are installed unconditionally. They are what unwraps the
  /// interpreter's internal types on the no-hook path: an escaping error has to
  /// be *observed* to be unwrapped, and a callback can be observed by wrapping
  /// it at registration instead of by handling the error it throws.
  ///
  /// They run on every callback registered while a script executes, including
  /// callbacks belonging to native code a bridge called — so the transform has
  /// to leave anything that is not an interpreter type byte-identical, which
  /// [unwrapScriptError] does. That it is safe to apply here at all was
  /// measured rather than assumed: a `Future.then` callback that throws is the
  /// one registered-callback escape an interpreted `catch` can still receive,
  /// and its `catch`, `on`-clause matching, member access and `rethrow` were
  /// all checked unchanged.
  Zone _forkScriptZone() =>
      Zone.current.fork(specification: _scriptZoneSpecification());

  /// The specification behind [_forkScriptZone], split out because its two
  /// halves answer to different constraints.
  ZoneSpecification _scriptZoneSpecification([ExecutionRun? run]) {
    // Unconditional: shed the wrapper as the callback throws, which needs no
    // error zone. `errorCallback` below covers the one shape these cannot
    // reach; see [unwrapScriptError], which stays the documented remedy for a
    // value that reaches an embedder by some route neither seam sees.
    R Function() registerCallback<R>(
      Zone self,
      ZoneDelegate parent,
      Zone zone,
      R Function() callback,
    ) => parent.registerCallback(zone, () {
      try {
        return callback();
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(unwrapScriptError(error), stackTrace);
      }
    });

    R Function(T) registerUnaryCallback<R, T>(
      Zone self,
      ZoneDelegate parent,
      Zone zone,
      R Function(T) callback,
    ) => parent.registerUnaryCallback(zone, (T arg) {
      try {
        return callback(arg);
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(unwrapScriptError(error), stackTrace);
      }
    });

    R Function(T1, T2) registerBinaryCallback<R, T1, T2>(
      Zone self,
      ZoneDelegate parent,
      Zone zone,
      R Function(T1, T2) callback,
    ) => parent.registerBinaryCallback(zone, (T1 a, T2 b) {
      try {
        return callback(a, b);
      } catch (error, stackTrace) {
        Error.throwWithStackTrace(unwrapScriptError(error), stackTrace);
      }
    });

    // The one escape route the register hooks cannot reach.
    //
    // A `handleError` handler is invoked by the SDK with NO zone registration
    // at all, so there is no `register*Callback` seam to wrap — measured, and
    // adding `runUnary`/`runBinary` to this specification changed nothing
    // except double-wrapping the `Stream.listen` case. `errorCallback` DOES
    // fire for that shape, and it is not an error-zone hook: specifying it
    // leaves `Zone.errorZone` resolving to the parent's, so the property
    // `test/scd73_no_hook_unwrapping_test.dart` and
    // `test/scb9_error_handler_arity_test.dart` pin — an awaiting caller
    // outside the zone still receives an ordinary script failure — is
    // untouched.
    //
    // BLAST RADIUS WAS MEASURED, NOT REASONED. `errorCallback` is consulted
    // for errors entering futures generally, so the concern was that an
    // interpreted `catch` would start seeing a different value. A thirteen-row
    // matrix of in-script shapes — `catch`, `on`-clause matching on native and
    // script-declared types, `.message` access, `rethrow`, `catchError`,
    // `await for`, and in-callback `try`/`catch` inside timers and stream
    // handlers — is byte-identical with and without it. It is a standing test
    // now rather than a one-off: `sce117_handle_error_unwrapping_test.dart`.
    //
    // It delegates when there is nothing to unwrap, so a non-interpreter error
    // keeps whatever the parent zone decides about it.
    AsyncError? errorCallback(
      Zone self,
      ZoneDelegate parent,
      Zone zone,
      Object error,
      StackTrace? stackTrace,
    ) {
      final unwrapped = unwrapScriptError(error);
      if (identical(unwrapped, error)) {
        return parent.errorCallback(zone, error, stackTrace);
      }
      return AsyncError(unwrapped, stackTrace ?? StackTrace.current);
    }

    // Conditional: this is the error-zone half. A run's own `onError`
    // (GitHub #19) takes its uncaught errors; the runner-wide
    // [onUncaughtError] stays the fallback.
    if (onUncaughtError == null && run?.hooks.onError == null) {
      return ZoneSpecification(
        registerCallback: registerCallback,
        registerUnaryCallback: registerUnaryCallback,
        registerBinaryCallback: registerBinaryCallback,
        errorCallback: errorCallback,
      );
    }
    return ZoneSpecification(
      registerCallback: registerCallback,
      registerUnaryCallback: registerUnaryCallback,
      registerBinaryCallback: registerBinaryCallback,
      errorCallback: errorCallback,
      handleUncaughtError: (self, parent, zone, error, stackTrace) {
        final scriptError = unwrapScriptError(error);
        if (run != null) {
          try {
            if (run.reportError(scriptError, stackTrace)) return;
          } catch (hookError, hookStack) {
            parent.handleUncaughtError(zone, hookError, hookStack);
            return;
          }
        }
        final hook = onUncaughtError;
        if (hook == null) {
          // The field was cleared after the fork. Behave as the no-hook path.
          parent.handleUncaughtError(zone, scriptError, stackTrace);
          return;
        }
        try {
          hook(scriptError, stackTrace);
        } catch (hookError, hookStack) {
          // An embedder's hook is ordinary code and can be wrong. Losing
          // both errors would be the worst available outcome.
          parent.handleUncaughtError(zone, hookError, hookStack);
        }
      },
    );
  }

  /// Execute in the given environment.
  /// The interpreted frames the last error to leave this runner passed
  /// through, innermost first — empty when the last run succeeded, failed
  /// outside any interpreted call, or ran a bundle built without its sources.
  List<D4rtStackFrame> get lastErrorTrace => _lastErrorTrace;
  List<D4rtStackFrame> _lastErrorTrace = const [];

  /// [throwAsHostFacingError], after keeping the trace [e] carries — read from
  /// the interpreter's own carrier, before the boundary unwraps it.
  Never _toHost(Object e, StackTrace s) {
    _lastErrorTrace = D4rtCallStack.traceOf(e);
    throwAsHostFacingError(e, s);
  }

  /// The run of one execution with [hooks] (GitHub #19); null without.
  ExecutionRun? _createRun(D4rtExecutionHooks? hooks, String entryUri) {
    final effective = hooks ?? executionHooks;
    if (effective == null) return null;
    return ExecutionRun(
      hooks: effective,
      entryUri: entryUri,
      runnerCheck: checkPermission,
      runnerGranted: () => _grantedPermissions,
      owner: this,
    );
  }

  dynamic _executeInEnvironment({
    required ExecutionRun? run,
    required SCompilationUnit compilationUnit,
    required Environment executionEnvironment,
    required ModuleContext moduleContext,
    required String name,
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
  }) {
    _lastErrorTrace = const [];
    body() => _executeInEnvironmentInZone(
      run: run,
      compilationUnit: compilationUnit,
      executionEnvironment: executionEnvironment,
      moduleContext: moduleContext,
      name: name,
      positionalArgs: positionalArgs,
      namedArgs: namedArgs,
    );

    // The zone is always forked — its `register*Callback` half sheds the
    // interpreter's internal wrapper and costs no change in error routing. The
    // error-zone half is opt-in; see [_forkScriptZone]. An execution with
    // hooks forks its own Zones first (the embedder's specifications, task
    // tracking, output capture) and the script Zone below them.
    final Zone zone;
    if (run == null) {
      zone = _forkScriptZone();
    } else {
      zone = run.forkExecutionZones().fork(
        specification: _scriptZoneSpecification(run),
      );
      run.scriptZone = zone;
    }
    final result = zone.run(body);
    if (onUncaughtError == null && run?.hooks.onError == null) return result;
    if (result is! Future) return result;

    // The script's own failures still belong to the caller, but the caller
    // awaits from *outside* the error zone and Dart will not carry an error
    // across that boundary. Bridge it by hand: listen from inside the zone,
    // where the delivery is legal, and complete a future that belongs to the
    // caller's zone. Without this the returned future would hang and the
    // failure would be misreported to [onUncaughtError] as an escape.
    final bridged = Completer<Object?>();
    zone.run(
      () => result.then(
        bridged.complete,
        onError: (Object error, StackTrace stackTrace) =>
            bridged.completeError(error, stackTrace),
      ),
    );
    return bridged.future;
  }

  dynamic _executeInEnvironmentInZone({
    required ExecutionRun? run,
    required SCompilationUnit compilationUnit,
    required Environment executionEnvironment,
    required ModuleContext moduleContext,
    required String name,
    List<Object?>? positionalArgs,
    Map<String, Object?>? namedArgs,
  }) {
    // Step 6: implicit finalize on first execution. Any callbacks
    // registered via [registerExtensions] run here in registration
    // order before pass 1, so bridges are fully wired before the
    // declaration visitor sees a single line of script. No-op if the
    // embedder already called [finalizeBridges] explicitly.
    final swFinalize = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    finalizeBridges();
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        '_executeInEnvironment.finalizeBridges',
        swFinalize!.elapsedMicroseconds,
      );
    }
    Logger.debug("[_executeInEnvironment] Starting Pass 1: Declaration");
    final swPass1 = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    final declarationVisitor = DeclarationVisitor(executionEnvironment);
    for (final declaration in compilationUnit.declarations) {
      declaration.accept<void>(declarationVisitor);
    }
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        '_executeInEnvironment.pass1',
        swPass1!.elapsedMicroseconds,
      );
    }
    Logger.debug("[_executeInEnvironment] Finished Pass 1: Declaration");

    final swResolve = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
    _visitor = InterpreterVisitor(
      globalEnvironment: executionEnvironment,
      moduleContext: moduleContext,
    );

    // S1 (perf plan_3 §9.1): populate the static-resolution side-table before
    // Pass 2 so the validation assert in visitSimpleIdentifier can cross-check
    // every resolved coordinate against the live environment depth.
    _visitor!.resolveStaticCoordinates(compilationUnit.declarations);
    if (D4rtProfiler.enabled) {
      D4rtProfiler.record(
        '_executeInEnvironment.visitorBuild',
        swResolve!.elapsedMicroseconds,
      );
    }

    // GitHub #19: the run starts once the bridges, pass 1 and the visitor are
    // ready and before any import or script code runs; `onStart` refusing it
    // throws [D4rtExecutionRejectedException] straight to the host.
    if (run != null) {
      _visitor!.executionContext = run;
      run.start();
    }

    Object? functionResult;
    try {
      // Profiler: time the declaration-registration setup (directives +
      // enum/class/extension/function/variable passes) that prepares the
      // environment, ending right before the actual `main()` interpretation.
      final swPass2 = D4rtProfiler.enabled ? (Stopwatch()..start()) : null;
      Logger.debug("[_executeInEnvironment] Starting Pass 2: Interpretation");

      // Process import directives through the module context
      for (final directive in compilationUnit.directives) {
        if (directive is SImportDirective) {
          if (moduleContext is NoOpModuleContext) {
            Logger.warn(
              "[_executeInEnvironment] Import directive found but "
              "this execution context doesn't support imports. "
              "Use executeBundle() or D4rt from tom_d4rt_exec.",
            );
          } else {
            directive.accept<Object?>(_visitor!);
          }
        }
      }

      Logger.debug("[_executeInEnvironment] Processing declarations");

      /// Bind every type alias whose target resolves now, to a FIXPOINT so
      /// declaration order does not matter: `typedef A = B;` written above
      /// `typedef B = int;` resolves on the second round. Bounded by the
      /// number of aliases, because each round either binds a new name or
      /// stops. Idempotent — an already-bound alias is skipped — which is what
      /// makes it safe to run more than once.
      void registerTypeAliases() {
        final typeAliases = compilationUnit.declarations
            .whereType<STypedefDeclaration>();
        for (var round = 0; round < typeAliases.length; round++) {
          var bound = false;
          for (final alias in typeAliases) {
            if (_visitor!.registerTypeAlias(alias)) bound = true;
          }
          if (!bound) break;
        }
      }

      // Run it HERE as well, before classes. A class's type-parameter
      // bounds, and those of its methods, are resolved when the class is
      // populated below and are never re-extracted, so an alias bound on
      // either — `typedef N = num; class Box<T extends N>` — had to resolve by
      // then or not at all. Imports have been processed and pass 1 has created
      // every class placeholder, so an alias naming a core type, an imported
      // type or a script class binds on this round; one naming an extension
      // type still waits for the later round, which is why both calls exist.
      registerTypeAliases();
      // Process declarations in dependency order (matching AstModuleLoader).
      // The DeclarationVisitor (pass 1) only creates class/mixin placeholders
      // with empty constructor maps. We must populate class members before
      // evaluating top-level variable initializers that may reference them
      // (forward-reference problem: const lists using classes defined later).
      for (final declaration in compilationUnit.declarations) {
        if (declaration is SEnumDeclaration) {
          declaration.accept<Object?>(_visitor!);
        }
      }
      // Bug-43 / forward-class-reference FIX: a `static const` initializer
      // can reference another class defined later in source order (e.g.
      //   class _ComparisonTable {
      //     static const _rows = [_CompareRow(...), ...];
      //   }
      //   class _CompareRow { const _CompareRow({required this.x}); }
      // ). Processing class bodies sequentially, evaluating static field
      // initializers inline, would run _ComparisonTable's static
      // initializers before _CompareRow's constructors are registered, and
      // the call would fail with "does not have an unnamed constructor that
      // accepts arguments".
      //
      // So every class's static-field initializer block is deferred until
      // ALL class/mixin declarations have been visited, and the queue is
      // drained then. Members (constructors/methods/fields) are still registered
      // during the main class-pass, so forward-referenced constructors are
      // available when the deferred initializers finally run.
      _visitor!.deferStaticFieldInits = true;
      try {
        for (final declaration in compilationUnit.declarations) {
          if (declaration is SClassDeclaration ||
              declaration is SMixinDeclaration) {
            declaration.accept<Object?>(_visitor!);
          }
        }
      } finally {
        _visitor!.deferStaticFieldInits = false;
      }
      _visitor!.runDeferredStaticInitializers();

      // Type aliases. After classes, enums and extension types so an
      // alias can name one, and BEFORE functions and top-level variables so
      // their annotations can name an alias. Run to a FIXPOINT so declaration
      // order does not matter — `typedef A = B;` above `typedef B = int;`
      // resolves on the second round. There was no type-alias phase at all
      // before this, which is why the handler was never reached by the walk.
      registerTypeAliases();

      for (final declaration in compilationUnit.declarations) {
        if (declaration is SFunctionDeclaration) {
          declaration.accept<Object?>(_visitor!);
        }
      }
      for (final declaration in compilationUnit.declarations) {
        if (declaration is SExtensionDeclaration) {
          declaration.accept<Object?>(_visitor!);
        }
      }
      // Cluster EXTTYPE: Extension type declarations (Dart 3.3+). Without
      // this pass the wrapper class is never registered and `main()`
      // cannot resolve the constructor.
      for (final declaration in compilationUnit.declarations) {
        if (declaration is SExtensionTypeDeclaration) {
          declaration.accept<Object?>(_visitor!);
        }
      }
      for (final declaration in compilationUnit.declarations) {
        if (declaration is STopLevelVariableDeclaration) {
          declaration.accept<Object?>(_visitor!);
        }
      }
      Logger.debug("[_executeInEnvironment] Finished processing declarations");
      if (D4rtProfiler.enabled) {
        D4rtProfiler.record(
          '_executeInEnvironment.pass2Setup',
          swPass2!.elapsedMicroseconds,
        );
      }

      Logger.debug("[_executeInEnvironment] Looking for $name function");
      final functionCallable = executionEnvironment.get(name);
      if (functionCallable is Callable) {
        List<Object?> interpreterArgs = positionalArgs ?? [];
        final Map<String, Object?> interpreterNamedArgs = namedArgs ?? {};

        // Special handling for 'main' function
        final expectedArity = functionCallable.arity;
        if (name == 'main' &&
            expectedArity > 0 &&
            interpreterArgs.isEmpty &&
            namedArgs?.isEmpty != false) {
          interpreterArgs = [<String>[]];
          Logger.debug(
            "[_executeInEnvironment] 'main' expects arguments but none provided. Passing empty list.",
          );
        }

        // Validate arity
        if (interpreterArgs.length > expectedArity) {
          throw RuntimeD4rtException(
            "'$name' function accepts at most $expectedArity positional argument(s), but ${interpreterArgs.length} were provided.",
          );
        }

        Logger.debug(
          "[_executeInEnvironment] Calling '$name' with positionalArgs: $interpreterArgs, namedArgs: $interpreterNamedArgs",
        );

        final visitor = _visitor!;
        functionResult = run == null
            ? functionCallable.call(
                visitor,
                interpreterArgs,
                interpreterNamedArgs,
              )
            : run.runEntryFunction(
                name,
                () => functionCallable.call(
                  visitor,
                  interpreterArgs,
                  interpreterNamedArgs,
                ),
                _bridgeInterpreterValueToNative,
              );
      } else {
        throw RuntimeD4rtException(
          "No callable '$name' function found in the AST.",
        );
      }
      Logger.debug("[_executeInEnvironment] Finished Pass 2: Interpretation");
    } catch (e, s) {
      // The host gets the type the script raised. This clause used to
      // name `InternalInterpreterD4rtException` alone, which unwrapped an
      // interpreted `throw` but left a *native* callee's error inside the
      // `RuntimeD4rtException('Native error during …')` wrapper the bridged call
      // site builds. So `on FormatException` worked inside a script and not at
      // the call site that ran it. The boundary now states one rule for both.
      run?.endWithError(unwrapScriptError(e), s);
      _toHost(e, s);
    }

    _hasExecutedOnce = true;
    // Step 4 (recursive sync) of `tom_d4rt_flutterm/doc/d4rt_consolidation_plan.md`:
    // mirror the recursive interpreter→native unwrap that
    // `tom_d4rt/lib/src/d4rt_base.dart` already performs at the equivalent
    // entry point. tom_d4rt_ast was forked from tom_d4rt and the recursion
    // (List/Map/InterpretedRecord with native-record creation up to 16
    // positional fields) was missed during the port. Without this, callers
    // of [executeBundle] received raw `BridgedInstance` / `InterpretedRecord`
    // values inside lists/maps/records, and `executeBundleAs<T>` could not
    // unwrap them because [D4.unwrapAs] is intentionally single-level. Doing
    // the recursion here propagates fully native values to both the untyped
    // [executeBundle] and the typed [executeBundleAs] / [executeBundleAsAsync]
    // entry points.
    if (functionResult is Future) {
      // An `async main` reports its failure through this future, never
      // through the try above, so the boundary has to be applied here as well.
      return functionResult.then(
        _bridgeInterpreterValueToNative,
        onError: _toHost,
      );
    }
    return _bridgeInterpreterValueToNative(functionResult);
  }

  /// Recursively convert interpreter-side values into their native Dart
  /// equivalents at the script→host boundary.
  ///
  /// Mirrors `_bridgeInterpreterValueToNative` in
  /// `tom_d4rt/lib/src/d4rt_base.dart` (line ~1938). Same body, same record
  /// arity ladder (0..16 positional). Leaf-level
  /// [BridgedInstance]/[BridgedEnumValue] cases delegate to [D4.unwrapAs] —
  /// matching the leaf-level twins in this package's [InterpreterVisitor]
  /// and in `tom_d4rt`'s `_bridgeInterpreterValueToNative` (Step 4 of the
  /// consolidation plan).
  ///
  /// The recursion is intentionally outside [D4.unwrapAs]: that helper's
  /// contract is single-level (the `unwrapInterpreterValue` docstring
  /// explicitly notes that recursing through Lists/Maps would destroy
  /// reified generics). The top-level script-return unwrap is a separate
  /// concern — flat callers want native records and unwrapped collection
  /// elements.
  Object? _bridgeInterpreterValueToNative(Object? interpreterValue) {
    if (interpreterValue == null ||
        interpreterValue is String ||
        interpreterValue is num ||
        interpreterValue is bool) {
      return interpreterValue;
    }
    if (interpreterValue is BridgedInstance ||
        interpreterValue is BridgedEnumValue) {
      return D4.unwrapAs<Object?>(interpreterValue, visitor: _visitor);
    }
    if (interpreterValue is List) {
      // Rebuild ONLY when an element actually changed. `.map(...)
      // .toList()` retypes unconditionally, so a `Uint8List` whose elements
      // were already native came back as `List<Object?>` and the host's
      // `as Uint8List` failed. That was visible today on any typed-data value
      // reaching the host from a METHOD or GETTER; the constructor route
      // survived only because its `BridgedInstance` wrapper took the branch
      // above and never reached this one. Two host-visible outcomes for one
      // value, decided by how the script happened to produce it.
      var changed = false;
      final out = List<Object?>.filled(interpreterValue.length, null);
      for (var i = 0; i < interpreterValue.length; i++) {
        final element = interpreterValue[i];
        final native = _bridgeInterpreterValueToNative(element);
        if (!identical(native, element)) changed = true;
        out[i] = native;
      }
      return changed ? out : interpreterValue;
    }
    if (interpreterValue is Map) {
      // Same rule as the list branch — a map whose entries are already
      // native comes back as ITSELF, so a specialized map keeps its type.
      var changed = false;
      final out = <Object?, Object?>{};
      interpreterValue.forEach((key, value) {
        final nativeKey = _bridgeInterpreterValueToNative(key);
        final nativeValue = _bridgeInterpreterValueToNative(value);
        if (!identical(nativeKey, key) || !identical(nativeValue, value)) {
          changed = true;
        }
        out[nativeKey] = nativeValue;
      });
      return changed ? out : interpreterValue;
    }
    // Convert InterpretedRecord to native Dart records when possible.
    // For positional-only records up to 16 elements, we can create native
    // records. For records with named fields or more than 16 positional
    // fields, we return InterpretedRecord with unwrapped field values.
    if (interpreterValue is InterpretedRecord) {
      final pos = interpreterValue.positionalFields
          .map(_bridgeInterpreterValueToNative)
          .toList();
      final named = interpreterValue.namedFields;

      if (named.isEmpty) {
        switch (pos.length) {
          case 0:
            return ();
          case 1:
            return (pos[0],);
          case 2:
            return (pos[0], pos[1]);
          case 3:
            return (pos[0], pos[1], pos[2]);
          case 4:
            return (pos[0], pos[1], pos[2], pos[3]);
          case 5:
            return (pos[0], pos[1], pos[2], pos[3], pos[4]);
          case 6:
            return (pos[0], pos[1], pos[2], pos[3], pos[4], pos[5]);
          case 7:
            return (pos[0], pos[1], pos[2], pos[3], pos[4], pos[5], pos[6]);
          case 8:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
            );
          case 9:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
            );
          case 10:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
            );
          case 11:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
              pos[10],
            );
          case 12:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
              pos[10],
              pos[11],
            );
          case 13:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
              pos[10],
              pos[11],
              pos[12],
            );
          case 14:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
              pos[10],
              pos[11],
              pos[12],
              pos[13],
            );
          case 15:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
              pos[10],
              pos[11],
              pos[12],
              pos[13],
              pos[14],
            );
          case 16:
            return (
              pos[0],
              pos[1],
              pos[2],
              pos[3],
              pos[4],
              pos[5],
              pos[6],
              pos[7],
              pos[8],
              pos[9],
              pos[10],
              pos[11],
              pos[12],
              pos[13],
              pos[14],
              pos[15],
            );
          default:
            // More than 16 positional fields — return InterpretedRecord with
            // unwrapped values.
            return InterpretedRecord(pos, {});
        }
      }

      // Has named fields — can't convert to native record, return with
      // unwrapped values.
      return InterpretedRecord(
        pos,
        named.map(
          (key, value) => MapEntry(key, _bridgeInterpreterValueToNative(value)),
        ),
      );
    }
    if (interpreterValue is InterpretedInstance ||
        interpreterValue is InterpretedFunction ||
        interpreterValue is NativeFunction ||
        interpreterValue is Callable) {
      return interpreterValue;
    }

    return interpreterValue;
  }
}
