import 'package:tom_d4rt_ast/ast.dart';
import 'package:tom_d4rt_ast/src/runtime/bridge/bridged_types.dart';
import 'package:tom_d4rt_ast/src/runtime/call_stack.dart';
import 'package:tom_d4rt_ast/src/runtime/runtime_interfaces.dart'
    show RuntimeType;
import 'package:tom_d4rt_ast/src/runtime/d4rt_runner.dart';
import 'package:tom_d4rt_ast/src/runtime/declaration_visitor.dart';
import 'package:tom_d4rt_ast/src/runtime/exceptions.dart';
import 'package:tom_d4rt_ast/src/runtime/execution_hooks.dart';
import 'package:tom_d4rt_ast/src/runtime/execution_run.dart';
import 'package:tom_d4rt_ast/src/runtime/interpreter_visitor.dart';
import 'package:tom_d4rt_ast/src/runtime/module_context.dart';
import 'package:tom_d4rt_ast/src/runtime/moved_library_uris.dart';
import 'package:tom_d4rt_ast/src/runtime/node_source.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/collection.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/convert.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/isolate.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/math.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/stdlib_io.dart'
    if (dart.library.html) 'package:tom_d4rt_ast/src/runtime/stdlib/stdlib_web.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/typed_data.dart';
import 'package:tom_d4rt_ast/src/runtime/utils/logger/logger.dart';

/// Lookup-only module resolver for pre-parsed AST bundles.
///
/// [AstModuleLoader] implements [ModuleContext] to resolve import directives
/// against a pre-loaded map of modules. It performs **no file I/O and no
/// source code parsing** — all modules must already exist in the bundle.
///
/// ## Module Resolution Order
///
/// When [loadModule] is called with a URI:
///
/// 1. **Cache** — return if already loaded
/// 2. **dart:*** — register the corresponding stdlib and return empty module
/// 3. **Bridged libraries** — register native bridges and return empty module
/// 4. **Bundle modules** — look up in [modules], process AST → environment
/// 5. **Error** — throw if URI not found anywhere
///
/// ## Usage
///
/// Typically created internally by [D4rtRunner.executeBundle] — not
/// constructed directly in user code.
///
/// ```dart
/// final loader = AstModuleLoader(
///   modules: bundle.modules,
///   globalEnvironment: env,
///   runner: runner,
/// );
/// ```
class AstModuleLoader implements ModuleContext {
  /// Pre-parsed modules from the bundle, keyed by URI string.
  final Map<String, SCompilationUnit> modules;

  /// The bundle's source text by module URI, when it was built with it
  /// (`AstBundle.sources`). Read only by diagnostics that quote source;
  /// execution never needs it.
  final Map<String, String>? sources;

  @override
  final Environment globalEnvironment;

  /// The scope the entry module's own declarations live in, enclosing
  /// [globalEnvironment]: the entry sees everything registered there (the
  /// stdlib, bridges, what its imports bring in), while a loaded module, whose
  /// environment encloses [globalEnvironment] too, does not see the entry (a
  /// library that names something it neither declares nor imports must not
  /// find a same-named declaration of the entry).
  late final Environment scriptEnvironment = Environment(
    enclosing: globalEnvironment,
  );

  /// The interpreted call stack of the run this loader serves, located through
  /// the bundle's [sources] — a bundle built without them yields empty traces.
  @override
  late final D4rtCallStack callStack = D4rtCallStack(
    (statement) => statement is SAstNode
        ? locateNode(statement, modules: modules, sources: sources)
        : null,
  );

  @override
  Uri? currentLibrary;

  /// The [D4rtRunner] that owns this loader — used for bridge lookups
  /// and permission checks.
  final D4rtRunner runner;

  /// Cache of already-loaded modules to avoid reprocessing.
  final Map<Uri, LoadedModule> _moduleCache = {};

  /// Modules currently being loaded, keyed like [_moduleCache]. A URI
  /// is present here only between the start of its directive processing and its
  /// completion.
  final Map<Uri, _InFlightModule> _inFlightModules = {};

  /// Tracks which stdlib modules have been registered to avoid duplicates.
  final Set<String> _registeredStdlibs = {};

  /// Tracks which bridged library URIs have been processed.
  final Set<String> _registeredBridgeUris = {};

  /// Step #3 (retention) — number of bundle modules currently loaded and cached
  /// in [_moduleCache] (each holds an [SCompilationUnit] AST). Read-only
  /// introspection so [D4rtRunner] can assert prior runs' ASTs are not
  /// accumulated. Bridged-module envs (no user AST) are not counted.
  int get loadedModuleCount => _moduleCache.length;

  /// Step #3 (retention) — drops the per-loader parsed-module cache so a
  /// finished run's [SCompilationUnit] graph becomes collectable. Only the
  /// per-loader [_moduleCache] is cleared; the process-global shared bridge
  /// caches ([sharedBridgedModuleEnvironments] et al.) are untouched. A
  /// subsequent execute rebuilds the loader and re-populates the cache.
  void releaseLoadedModules() {
    _moduleCache.clear();
    // Nothing may be mid-load at this point; clearing guards against a
    // previously abandoned partial being handed out on the next execute.
    _inFlightModules.clear();
  }

  /// Creates an [AstModuleLoader] for resolving imports from a bundle.
  ///
  /// - [modules] — the module map from [AstBundle.modules]
  /// - [globalEnvironment] — shared environment for all modules
  /// - [runner] — the [D4rtRunner] instance for bridge and permission lookups
  AstModuleLoader({
    required this.modules,
    required this.globalEnvironment,
    required this.runner,
    this.sources,
    this.sharedBridgedModuleEnvironments,
    this.sharedModuleEnclosing,
    this.onBridgedModuleEnvBuilt,
  }) {
    globalEnvironment.latentBridgeLookup ??= latentStdlibBridgeFor;
  }

  /// Optional process-global cache of bridged-module environments keyed by
  /// module URI, shared across every execution that has the same allowed-set
  /// signature (PERF step #2). When supplied, [_tryLoadBridgedModule] reuses an
  /// already-built module env instead of re-registering the ~982-class flutter
  /// bridge surface on every run. `null` for legacy (empty allowed-set)
  /// instances, which keep the per-loader [_bridgedModuleEnvironments] cache.
  final Map<String, Environment>? sharedBridgedModuleEnvironments;

  /// Enclosing environment for entries built into
  /// [sharedBridgedModuleEnvironments]. Must be the shared warm parent (not the
  /// per-execution global environment), so a cached module env is safe to reuse
  /// across executions. `null` falls back to [globalEnvironment].
  final Environment? sharedModuleEnclosing;

  /// Invoked once each time a bridged-module env is actually built (cache miss).
  /// Lets the runner expose a debug build counter for the reuse unit test.
  final void Function()? onBridgedModuleEnvBuilt;

  /// The run this loader loads for when the execution has hooks (GitHub
  /// #19): its `onImport` sees every library once, and its own permission
  /// set narrows the runner's.
  D4rtExecutionContext? executionContext;

  @override
  bool checkPermission(dynamic operation) {
    if (executionContext case final ExecutionRun run) {
      return run.checkPermission(operation);
    }
    return runner.checkPermission(operation);
  }

  /// Refuses a dangerous `dart:` import unless the embedder granted the
  /// matching capability.
  ///
  /// THE MIRROR OF `ModuleLoader._checkModulePermissions`, which this
  /// tree did not have. Both permission classes were DECLARED here and
  /// consulted nowhere, so a bundle could import `dart:isolate`, build
  /// `ReceivePort`s and call `Isolate.spawn` with nothing granted — and
  /// `dart:io` was equally open.
  ///
  /// The place matters more than the gap. This is the tree that ships inside
  /// Flutter apps executing bundles downloaded at runtime, which is exactly the
  /// deployment where an ungated capability counts. A permission class present
  /// in the public API but never consulted is worse than an absent one: an
  /// embedder reading `IsolatePermission` reasonably concludes the capability
  /// is gated.
  ///
  /// Called BEFORE the module cache is consulted, as the reference does, so a
  /// second import of an already-loaded library is gated too. A check behind
  /// the cache would admit everything after the first grant-then-revoke.
  void _checkModulePermissions(Uri uri) {
    final uriString = uri.toString();

    if (uriString == 'dart:io') {
      // EITHER capability admits the import. `dart:io` holds the
      // filesystem AND every network class, and a gate asking only "is ANY
      // filesystem access granted?" would keep a script granted
      // `NetworkPermission` and nothing else from importing the library its
      // grant is for. A `NetworkPermission` check sits on every
      // socket-acquiring call and a `FilesystemPermission` check sits on
      // every file operation, so the import is not where either capability
      // is enforced: a network-only script names `File` and still cannot touch
      // one. Both questions are scope-free — no path, no host, no operation —
      // because the import has none to ask about.
      final hasFilesystem = checkPermission({
        'type': 'filesystem',
        'pathAgnostic': true,
      });
      final hasNetwork = checkPermission({'type': 'network'});
      // Process execution lives in dart:io too, so a script granted
      // only ProcessRunPermission can import the library its grant is for.
      final hasProcess = checkPermission({
        'type': 'process',
        'commandAgnostic': true,
      });
      if (!hasFilesystem && !hasNetwork && !hasProcess) {
        throw RuntimeD4rtException(
          'Access to dart:io requires FilesystemPermission, NetworkPermission or '
          'ProcessRunPermission. Use d4rt.grant(FilesystemPermission.any) to '
          'allow filesystem access, or d4rt.grant(NetworkPermission.any) for '
          'sockets and HTTP.',
        );
      }
    } else if (uriString == 'dart:isolate') {
      if (!checkPermission({'type': 'isolate'})) {
        throw RuntimeD4rtException(
          'Access to dart:isolate requires IsolatePermission. '
          'Use d4rt.grant(IsolatePermission.any) to allow isolate operations.',
        );
      }
    }
    // Add more dangerous modules as needed.
  }

  /// Loads (or returns the cached) module for [uri].
  ///
  /// The real work lives in [_loadModule]; this wrapper only
  /// guarantees that a *failed* load drops its in-flight registration, so an
  /// abandoned partial is never handed out on a later execute.
  ///
  /// GitHub #9 — when the OUTERMOST load returns, what was handed to
  /// [deferUntilModulesLoaded] runs: by then every module of every import
  /// cycle has declared its names and every partial merge has been replayed.
  @override
  LoadedModule loadModule(
    Uri uri, {
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    final requested = uri;
    uri = resolveMovedLibrary(uri);
    if (executionContext case final ExecutionRun run) {
      // The URI the script wrote and, for a moved library, the one loaded:
      // a host that refuses either refuses the import.
      run.checkImport(requested);
      if (uri != requested) run.checkImport(uri);
    }
    final LoadedModule module;
    _loadDepth++;
    try {
      module = _loadModule(uri, showNames: showNames, hideNames: hideNames);
    } catch (_) {
      _inFlightModules.remove(uri);
      if (--_loadDepth == 0) _deferredUntilLoaded.clear();
      rethrow;
    }
    if (--_loadDepth == 0) _runDeferredUntilLoaded();
    return module;
  }

  /// How many [loadModule] calls are on the stack.
  int _loadDepth = 0;

  @override
  bool get isLoadingModules => _loadDepth > 0;

  /// The work handed over by [deferUntilModulesLoaded], in order.
  final List<void Function()> _deferredUntilLoaded = [];

  /// Runs [resolve] once the outermost [loadModule] returns, because it needs
  /// a name that is not declared yet. Dart has no declaration order across
  /// libraries: in an import cycle (intl's `intl_helpers.dart` and
  /// `message_lookup_by_library.dart`), or through a barrel that has not
  /// reached the export declaring it, a class can be visited before its
  /// supertype - or a method before its type-parameter bound - exists
  /// anywhere. Returns false when no module load is in progress: then the name
  /// is genuinely undefined and the caller reports it. [resolve] reports a
  /// name that is still undefined when it runs.
  @override
  bool deferUntilModulesLoaded(void Function() resolve) {
    if (_loadDepth == 0) return false;
    _deferredUntilLoaded.add(resolve);
    return true;
  }

  void _runDeferredUntilLoaded() {
    final pending = List<void Function()>.of(_deferredUntilLoaded);
    _deferredUntilLoaded.clear();
    for (final resolve in pending) {
      resolve();
    }
  }

  LoadedModule _loadModule(
    Uri uri, {
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    // Gate dangerous imports BEFORE the cache, as the reference does.
    _checkModulePermissions(uri);

    // 1. Check cache
    if (_moduleCache.containsKey(uri)) {
      Logger.debug('[AstModuleLoader] Cache hit for module: $uri');
      return _moduleCache[uri]!;
    }

    // A cycle: this module is already being loaded further up the
    // stack. Hand back its partial entry instead of recursing forever.
    // Circular imports and exports are legal Dart and must load, so we support
    // the cycle rather than rejecting it. Any merge taken from an incomplete
    // export set is replayed when the in-progress frame completes (see
    // [_mergeFromModule]).
    final inFlightEntry = _inFlightModules[uri];
    if (inFlightEntry != null) {
      Logger.debug(
        '[AstModuleLoader] Module already in flight (circular '
        'import/export): $uri — returning partial module',
      );
      return inFlightEntry.partial;
    }

    Logger.debug(
      '[AstModuleLoader] Loading module: $uri '
      '(show: $showNames, hide: $hideNames)',
    );

    // 2. Handle dart:* stdlib modules (may return null if has bridged content)
    if (uri.isScheme('dart')) {
      final stdlibModule = _loadStdlibModule(uri);
      if (stdlibModule != null) {
        return stdlibModule;
      }
      // Fall through to bridged library handling
    }

    // 3. Handle bridged library URIs
    final bridgedModule = _tryLoadBridgedModule(uri, showNames, hideNames);
    if (bridgedModule != null) {
      return bridgedModule;
    }

    // 4. Lookup in bundle modules
    final uriString = uri.toString();
    final ast = modules[uriString];
    if (ast != null) {
      // GitHub #21: a part is not a library, and a library's parts are part
      // of it.
      return _loadBundleModule(uri, libraryUnit(uri, ast));
    }

    // 5. Not found
    //
    // A `package:` URI gets the extra hint, because "not in bundle"
    // has two quite different causes and the fix differs: the package library
    // was never compiled into the bundle, or it is meant to be supplied
    // natively by a bridge. The available-modules list stays: in a bundle
    // (unlike a filesystem loader) the complete set of candidates is known, so
    // showing it turns a typo into a one-glance fix.
    //
    // A SourceCodeD4rtException, as tom_d4rt and tom_d4rt_exec
    // raise for the same missing module, so `on SourceCodeD4rtException`
    // catches it on every line.
    if (uri.scheme == 'package') {
      throw SourceCodeD4rtException(
        'Package module "$uriString" not found in bundle. Include that package '
        'library when building the bundle, or register a bridge for it. '
        'Available: ${modules.keys.join(", ")}',
      );
    }
    throw SourceCodeD4rtException(
      'Module "$uriString" not found in bundle. '
      'Available: ${modules.keys.join(", ")}',
    );
  }

  // ===========================================================================
  // Stdlib Loading
  // ===========================================================================

  /// Known stdlib modules and their registration functions.
  ///
  /// Maps `dart:xxx` path names to their registration callbacks.
  /// `null` means the module is handled by [Stdlib.register] at init time
  /// (core, async) and requires no additional registration.
  /// The `dart:` libraries this loader knows about, including the two that
  /// arrive pre-registered.
  ///
  /// Exposed read-only so a guard can drive off the production list rather
  /// than a copy of it. The duplicate-name guard registers every stdlib module
  /// into one environment to check for duplicate bridge names, and a hardcoded
  /// copy of this list in a test would decay silently — the same failure the
  /// guard itself exists to prevent, one level up.
  static Iterable<String> get stdlibModuleNames => _stdlibRegistrars.keys;

  /// Every stdlib library's bridges in one environment, built once per
  /// process. See [Environment.latentBridgeLookup]. One environment is
  /// sound because a guard holds the stdlib modules free of duplicate names.
  static final Environment _latentStdlib = () {
    final all = Environment();
    for (final register in _stdlibRegistrars.values) {
      if (register == null) continue;
      register(all);
    }
    return all;
  }();

  /// Answers by native type, cached, so a type no bridge claims is looked up
  /// once rather than on every speculative wrap. Keyed by
  /// `(type, structural)`.
  static final Map<Type, BridgedClass?> _latentPrecise = {};
  static final Map<Type, BridgedClass?> _latentStructural = {};

  /// The stdlib bridge for [nativeType] from any stdlib library, imported or
  /// not.
  ///
  /// Precise (the default): the exact type, else the bridge whose name or
  /// `nativeNames` equals the type's name (without type arguments, a leading
  /// underscore or an `Impl` suffix). [structural]: the suffix rule, which
  /// the caller asks only after the imported scope's own suffix rule missed —
  /// so an imported library still wins at each tier, and widening to every
  /// library never lets a guess outrank a declared match.
  static BridgedClass? latentStdlibBridgeFor(
    Type nativeType, {
    bool structural = false,
  }) {
    final cache = structural ? _latentStructural : _latentPrecise;
    if (cache.containsKey(nativeType)) return cache[nativeType];
    if (structural) {
      return cache[nativeType] = _latentStdlib.structuralSuffixBridge(
        nativeType,
      );
    }
    final byType = _latentStdlib.registeredBridgeTypes;
    BridgedClass? found = byType[nativeType];
    if (found == null) {
      final full = nativeType.toString();
      final generic = full.indexOf('<');
      final raw = generic < 0 ? full : full.substring(0, generic);
      var clean = raw.startsWith('_') ? raw.substring(1) : raw;
      if (clean.endsWith('Impl')) {
        clean = clean.substring(0, clean.length - 'Impl'.length);
      }
      for (final bridge in byType.values) {
        final names = bridge.nativeNames;
        if (bridge.name == clean ||
            (names != null && (names.contains(raw) || names.contains(clean)))) {
          found = bridge;
          break;
        }
      }
    }
    return cache[nativeType] = found;
  }

  static final Map<String, void Function(Environment)?> _stdlibRegistrars = {
    'core': null, // Registered at environment init
    'async': null, // Registered at environment init
    'math': (env) => MathStdlib.register(env),
    'convert': (env) => ConvertStdlib.register(env),
    'io': (env) => StdlibIo.register(env),
    'collection': (env) => CollectionStdlib.register(env),
    'typed_data': (env) => TypedDataStdlib.register(env),
    'isolate': (env) => IsolateStdlib.register(env),
  };

  /// Per-stdlib isolated environments (GEN-101 design, restored in GEN-107
  /// Phase 3).
  ///
  /// Every stdlib with an explicit registrar gets its own environment
  /// nested under [globalEnvironment]. Stdlib symbols never leak into the
  /// global scope, so scripts that define fields named `min`, `max`,
  /// `Stream`, … never collide with stdlib functions. Transitive reach
  /// (e.g. `ByteData` through `flutter/services.dart`) is handled by the
  /// GEN-107 re-export merge in [_mergeReExports], not by global leakage.
  ///
  /// `dart:core` and `dart:async` keep `null` registrars in
  /// [_stdlibRegistrars] — they are pre-registered into [globalEnvironment]
  /// at runner construction (because they are unconditional ambient names
  /// in Dart) and therefore stay shared.
  final Map<String, Environment> _stdlibEnvironments = {};

  /// Loads a `dart:*` stdlib module by registering its definitions.
  ///
  /// Returns `null` if the library is not a known stdlib and has no bridged
  /// content, allowing the caller to check bundle modules or throw an error.
  LoadedModule? _loadStdlibModule(Uri uri) {
    final libName = uri.path;
    final uriString = uri.toString();

    // Check if it's a known stdlib
    if (_stdlibRegistrars.containsKey(libName)) {
      final registrar = _stdlibRegistrars[libName];

      // GEN-107 Phase 3: every stdlib with an explicit registrar is
      // isolated. The math-only band-aid is gone — re-export merging now
      // carries stdlib symbols into the libraries that re-export them
      // (e.g. dart:typed_data → flutter/services.dart), so scripts no
      // longer rely on a global leak to reach them transitively.
      if (registrar != null) {
        Environment stdlibEnv;
        if (_stdlibEnvironments.containsKey(libName)) {
          stdlibEnv = _stdlibEnvironments[libName]!;
        } else {
          stdlibEnv = Environment(enclosing: globalEnvironment);
          registrar(stdlibEnv);
          // Mirror the per-stdlib bridges' native-type lookup into
          // globalEnvironment so that `toBridgedInstance(rawNative)` can
          // discover them when a script passes a native subtype (e.g.
          // `_Random` from `math.Random()`) through an interpreted
          // function. The lexical name (e.g. `Random`) stays isolated
          // in stdlibEnv — only the type→bridge mapping is propagated.
          stdlibEnv.propagateBridgeTypesTo(globalEnvironment);
          _stdlibEnvironments[libName] = stdlibEnv;
          _registeredStdlibs.add(libName);
          Logger.debug(
            '[AstModuleLoader] Registered isolated stdlib dart:$libName',
          );
        }

        final emptyAst = SCompilationUnit(offset: 0, length: 0);
        final module = LoadedModule(
          ast: emptyAst,
          exportedEnvironment: stdlibEnv,
          uri: uri,
        );
        _moduleCache[uri] = module;
        return module;
      }

      // dart:core / dart:async: registrar is null because they are
      // pre-registered into globalEnvironment at runner construction.
      // They stay shared so unprefixed names like `Object`, `String`,
      // `Future`, `Stream` resolve without an explicit import.
      final emptyAst = SCompilationUnit(offset: 0, length: 0);
      final module = LoadedModule(
        ast: emptyAst,
        exportedEnvironment: globalEnvironment,
        uri: uri,
      );
      _moduleCache[uri] = module;
      return module;
    }

    // Not a known stdlib — check if there are bridges registered for this dart: URI
    if (_hasBridgedContent(uriString)) {
      Logger.debug(
        '[AstModuleLoader] dart:$libName has bridged content, loading as bridged module',
      );
      return null; // Let caller handle via _tryLoadBridgedModule
    }

    // No stdlib and no bridges — this dart: library is not supported
    throw RuntimeD4rtException(
      "Dart library 'dart:$libName' is not supported.",
    );
  }

  // ===========================================================================
  // Bridged Library Loading
  // ===========================================================================

  /// Module-specific environments for bridged libraries.
  /// Each bridged module gets its own environment containing only its symbols,
  /// preventing same-named symbols from different modules from overwriting
  /// each other in globalEnvironment.
  /// GEN-100 FIX: Use per-module environments for bridge isolation.
  final Map<String, Environment> _bridgedModuleEnvironments = {};

  /// Attempts to load a bridged library by registering its definitions.
  ///
  /// Returns `null` if the URI has no bridged content registered in the runner.
  ///
  /// GEN-100 FIX: Creates a module-specific environment for each bridged library
  /// instead of registering all bridges into globalEnvironment. This prevents
  /// same-named classes (e.g., dart:ui.TextStyle vs painting.TextStyle) from
  /// overwriting each other.
  LoadedModule? _tryLoadBridgedModule(
    Uri uri,
    Set<String>? showNames,
    Set<String>? hideNames,
  ) {
    final uriString = uri.toString();

    // Check if any bridges are registered for this URI
    if (!_hasBridgedContent(uriString)) {
      return null;
    }

    // Check cache first
    if (_moduleCache.containsKey(uri)) {
      return _moduleCache[uri];
    }

    // GEN-100 FIX: Create a module-specific environment for this bridged library.
    // The environment encloses globalEnvironment so standard library and other
    // pre-registered symbols are still accessible, but this module's bridges
    // are isolated in its own environment.
    // PERF step #2: when a process-global cache is provided (migrated
    // allowed-set instances), reuse module envs across executions. The env is
    // built under the shared warm parent so it is safe to share. Legacy
    // instances keep the per-loader cache enclosed by globalEnvironment.
    final cache = sharedBridgedModuleEnvironments ?? _bridgedModuleEnvironments;
    final moduleEnclosing = sharedModuleEnclosing ?? globalEnvironment;
    Environment moduleEnv;
    if (cache.containsKey(uriString)) {
      moduleEnv = cache[uriString]!;
    } else {
      // GEN-100 FIX: Build the module env with show=null/hide=null so it
      // contains ALL symbols the module transitively exports.  The per-import
      // show/hide filter is applied later in importEnvironment() at the call
      // site — it must NOT be baked into the cached module env, which is
      // shared across every import of this URI.
      moduleEnv = Environment(enclosing: moduleEnclosing);
      final pending = _beginAliasCollection();
      _registerBridgesForUriInto(uriString, null, null, moduleEnv);
      // GEN-107: Merge re-exported libraries into this module's environment.
      _mergeReExports(
        uriString,
        moduleEnv,
        null,
        null,
        <String, Set<String>?>{},
      );
      _retryPendingAliases(pending);
      cache[uriString] = moduleEnv;
      _registeredBridgeUris.add(uriString);
      onBridgedModuleEnvBuilt?.call();
    }

    // Return module with its own environment as exportedEnvironment
    final emptyAst = SCompilationUnit(offset: 0, length: 0);
    final module = LoadedModule(
      ast: emptyAst,
      exportedEnvironment: moduleEnv,
      uri: uri,
    );
    _moduleCache[uri] = module;
    return module;
  }

  /// Aliases whose target was not in their module environment yet, while a
  /// bridged module's environment is built; null outside a build.
  ///
  /// An alias's target may come from a library the module
  /// re-exports (`material.dart`'s `MaterialStateProperty` names
  /// `widgets.dart`'s `WidgetStateProperty`), and the aliases are registered
  /// before the re-exports are merged. Such an alias is retried after the
  /// merge ([_retryPendingAliases]).
  List<(Environment, String, String)>? _pendingAliases;

  /// Defines an alias, parking it while a module build is in progress and its
  /// target is not there yet.
  void _defineAlias(Environment env, String aliasName, String targetName) {
    final pending = _pendingAliases;
    if (env.defineBridgeAlias(
      aliasName,
      targetName,
      warnIfMissing: pending == null,
    )) {
      return;
    }
    pending?.add((env, aliasName, targetName));
  }

  /// Starts collecting unresolved aliases for one module build; returns the
  /// list that was being collected before (builds do not nest today, but a
  /// nested one keeps the outer list intact).
  List<(Environment, String, String)>? _beginAliasCollection() {
    final outer = _pendingAliases;
    _pendingAliases = [];
    return outer;
  }

  /// Retries the aliases parked during the build (now with the re-exports
  /// merged; a target still missing is logged) and restores [outer].
  void _retryPendingAliases(List<(Environment, String, String)>? outer) {
    final pending = _pendingAliases ?? const [];
    _pendingAliases = outer;
    for (final (env, aliasName, targetName) in pending) {
      env.defineBridgeAlias(aliasName, targetName);
    }
  }

  /// Checks if the runner has any bridged content for the given URI.
  ///
  /// Step 1 (import-optimization plan): the registries are now URI-keyed,
  /// so this is an O(1) `containsKey` per registry instead of scanning the
  /// whole list.
  ///
  /// A library whose bridges are only re-exports, class aliases or function
  /// typedefs counts too: a pure export barrel (`export 'src/a.dart';`) is a
  /// library a script imports like any other. Aliases and
  /// typedefs are lists, scanned only when no keyed registry matched.
  bool _hasBridgedContent(String uriString) {
    return runner.bridgedEnumDefinitions.containsKey(uriString) ||
        runner.bridgedClasses.containsKey(uriString) ||
        runner.bridgedExtensions.containsKey(uriString) ||
        runner.libraryFunctions.containsKey(uriString) ||
        runner.libraryVariables.containsKey(uriString) ||
        runner.libraryGetters.containsKey(uriString) ||
        runner.librarySetters.containsKey(uriString) ||
        (runner.libraryReExports[uriString]?.isNotEmpty ?? false) ||
        runner.classAliases.any((alias) => alias.library == uriString) ||
        runner.functionTypedefs.any((typedef) => typedef.library == uriString);
  }

  /// The deprecated library URIs this run's script imported, each warned
  /// about once.
  final Set<String> _warnedMovedLibraries = {};

  /// The library an import of [uri] loads: [uri] itself, or, for a library
  /// Flutter 3.50 moved into a standalone package ([movedLibraryUris]), the
  /// library that replaced it - when no bridge declares [uri] and a bridge
  /// declares the new URI. The first such import of each URI in a run warns
  /// through [D4rtRunner.onWarning].
  @override
  Uri resolveMovedLibrary(Uri uri) {
    final oldUri = uri.toString();
    final newUri = movedLibraryUris[oldUri];
    if (newUri == null ||
        _hasBridgedContent(oldUri) ||
        !_hasBridgedContent(newUri)) {
      return uri;
    }
    if (_warnedMovedLibraries.add(oldUri)) {
      runner.onWarning(movedLibraryWarning(oldUri, newUri));
    }
    return Uri.parse(newUri);
  }

  /// Registers all bridged definitions for a URI into a target environment.
  ///
  /// GEN-100 FIX: Changed to accept a target environment parameter instead of
  /// always using globalEnvironment. This enables per-module bridge isolation.
  void _registerBridgesForUriInto(
    String uriString,
    Set<String>? showNames,
    Set<String>? hideNames,
    Environment targetEnvironment,
  ) {
    // Register bridged enums (Step 1: direct O(matched) URI lookup).
    for (final libEnum
        in runner.bridgedEnumDefinitions[uriString]?.values ??
            const <LibraryEnum>[]) {
      final name = libEnum.enumDefinition.name;
      if (!_shouldInclude(name, showNames, hideNames)) continue;

      final bridgedEnum = libEnum.enumDefinition.buildBridgedEnum();
      // See the runner's warm-parent registration.
      targetEnvironment.defineBridgedEnum(
        bridgedEnum,
        sourceUri: libEnum.sourceUri ?? uriString,
      );
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered bridged enum: $name from $uriString',
      );
    }

    // Register bridged classes (Step 1: direct O(matched) URI lookup).
    for (final libClass
        in runner.bridgedClasses[uriString]?.values ?? const <LibraryClass>[]) {
      final name = libClass.name;
      if (!_shouldInclude(name, showNames, hideNames)) continue;

      // Step #17 — transfer the deferred thunk so the BridgedClass is only
      // built if the importing module actually resolves the class.
      targetEnvironment.defineBridgeLazy(
        libClass.name,
        libClass.nativeType,
        libClass.thunk,
        sourceUri: libClass.sourceUri ?? uriString,
      );
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered bridged class: $name from $uriString',
      );
    }

    // GEN-078: Register class aliases so deprecated names resolve to the
    // canonical bridged class (e.g., MaterialStateProperty -> WidgetStateProperty).
    for (final alias in runner.classAliases) {
      if (alias.library != uriString) continue;
      if (!_shouldInclude(alias.aliasName, showNames, hideNames)) continue;

      _defineAlias(targetEnvironment, alias.aliasName, alias.targetName);
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered class alias: '
            '${alias.aliasName} -> ${alias.targetName} from $uriString',
      );
    }

    // Register function typedefs as BridgedClass(nativeType: Function)
    // so they can be resolved in type annotations and type arguments.
    for (final typedef in runner.functionTypedefs) {
      if (typedef.library != uriString) continue;
      if (!_shouldInclude(typedef.name, showNames, hideNames)) continue;

      targetEnvironment.defineBridge(
        BridgedClass(
          nativeType: Function,
          name: typedef.name,
          // Carries through when the generator emitted it.
          typedefRequiredPositional: typedef.requiredPositional,
          typedefMaxPositional: typedef.maxPositional,
        ),
        sourceUri: uriString,
      );
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered function typedef: '
            '${typedef.name} from $uriString',
      );
    }

    // Register bridged extensions.
    //
    // Bridged extensions like
    // `extension StringCharacters on String { Characters get characters }`
    // are registered against the runner via registerBridgedExtension and do
    // not register themselves into the script's lookup environment, so
    // without this loop a call like `someString.characters` fails with
    //   "Undefined property or method 'characters' on bridged instance of
    //    'String'."
    //
    // The loop resolves the on-type, builds an InterpretedExtension via
    // BridgedExtensionDefinition.buildInterpretedExtension, and register it
    // in the target environment (named extensions also get a value entry
    // so explicit `MyExt(value).method()` syntax can resolve them).
    for (final libExt
        in runner.bridgedExtensions[uriString] ?? const <LibraryExtension>[]) {
      final extDef = libExt.extensionDefinition;
      final name = extDef.name;
      if (name != null && !_shouldInclude(name, showNames, hideNames)) continue;

      // Resolve onTypeName against the target environment. Most extension
      // on-types are bridged (BridgedClass), but interpreted classes are
      // also valid.
      RuntimeType? onType;
      try {
        final resolved = targetEnvironment.get(extDef.onTypeName);
        if (resolved is RuntimeType) {
          onType = resolved;
        }
      } on RuntimeD4rtException {
        onType = null;
      }
      if (onType == null) {
        Logger.warn(
          '[AstModuleLoader] Bridged extension on unknown type '
          "'${extDef.onTypeName}' from $uriString — skipping. "
          '(Extension getter/method calls on values of this type will fail '
          'at runtime.)',
        );
        continue;
      }

      final interpretedExt = extDef.buildInterpretedExtension(onType);
      // Unnamed and named extensions are both reachable through the
      // implicit-extension-member lookup walk, so always add to the
      // unnamed-extension list. Named extensions additionally get a
      // value binding so `Name(value).member` syntax can resolve them.
      targetEnvironment.addUnnamedExtension(interpretedExt);
      if (name != null) {
        targetEnvironment.define(name, interpretedExt);
      }
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered bridged extension '
            "'${name ?? '<unnamed>'}' on ${extDef.onTypeName} from $uriString",
      );
    }

    // Register library functions (Step 1: direct O(matched) URI lookup).
    for (final libFunc
        in runner.libraryFunctions[uriString]?.values ??
            const <LibraryFunction>[]) {
      final name = libFunc.function.name;
      if (name == '<native>') continue; // Skip unnamed functions
      if (!_shouldInclude(name, showNames, hideNames)) continue;

      targetEnvironment.define(name, libFunc.function);
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered library function: $name from $uriString',
      );
    }

    // Register library variables (Step 1: direct O(matched) URI lookup).
    for (final libVar
        in runner.libraryVariables[uriString]?.values ??
            const <LibraryVariable>[]) {
      if (!_shouldInclude(libVar.name, showNames, hideNames)) continue;

      targetEnvironment.define(libVar.name, libVar.value);
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered library variable: '
            '${libVar.name} from $uriString',
      );
    }

    // Register library getters (paired with optional setters)
    final settersByName = <String, LibrarySetter>{};
    for (final libSetter
        in runner.librarySetters[uriString]?.values ??
            const <LibrarySetter>[]) {
      settersByName[libSetter.name] = libSetter;
    }

    for (final libGetter
        in runner.libraryGetters[uriString]?.values ??
            const <LibraryGetter>[]) {
      if (!_shouldInclude(libGetter.name, showNames, hideNames)) continue;

      final setter = settersByName.remove(libGetter.name);
      targetEnvironment.define(
        libGetter.name,
        GlobalGetter(libGetter.getter, setter: setter?.setter),
      );
      Logger.debugLazy(
        () =>
            '[AstModuleLoader] Registered library getter: '
            '${libGetter.name} from $uriString',
      );
    }

    // Register any remaining standalone setters
    for (final entry in settersByName.entries) {
      if (!_shouldInclude(entry.key, showNames, hideNames)) continue;

      targetEnvironment.define(
        entry.key,
        GlobalGetter(
          () =>
              throw RuntimeD4rtException('Property ${entry.key} is write-only'),
          setter: entry.value.setter,
        ),
      );
    }
  }

  /// Checks if a name passes show/hide filters.
  bool _shouldInclude(
    String name,
    Set<String>? showNames,
    Set<String>? hideNames,
  ) {
    if (hideNames != null && hideNames.contains(name)) return false;
    if (showNames != null && !showNames.contains(name)) return false;
    return true;
  }

  /// GEN-107: Merge re-exported libraries' bridged content into [moduleEnv].
  ///
  /// Looks up [sourceUri] in [D4rtRunner.libraryReExports] and, for each
  /// recorded re-export, registers the target library's bridges into the
  /// source library's per-module environment under the combined `show`/`hide`
  /// filters. Recurses to handle transitive re-exports
  /// (e.g. `flutter/material.dart → flutter/widgets.dart → flutter/foundation.dart
  /// → dart:typed_data`).
  ///
  /// [outerShow] / [outerHide] are the filters originally applied to the
  /// import of [sourceUri]; per-re-export filters are intersected/unioned
  /// with them so a hidden symbol stays hidden through the chain.
  ///
  /// [visited] guards against import cycles (a → b → a). Each URI is only
  /// merged once per top-level merge call.
  void _mergeReExports(
    String sourceUri,
    Environment moduleEnv,
    Set<String>? outerShow,
    Set<String>? outerHide,
    Map<String, Set<String>?> visitedShows,
  ) {
    // GEN-100 FIX: Use a Map<uri → broadestShowSeen> instead of a simple
    // "ever visited" Set.  See module_loader.dart for the full explanation.
    if (visitedShows.containsKey(sourceUri)) {
      final prevShow = visitedShows[sourceUri];
      if (prevShow == null) return; // null = all symbols already covered
      if (outerShow != null && outerShow.difference(prevShow).isEmpty) return;
      if (outerShow == null) {
        visitedShows[sourceUri] = null;
      } else {
        prevShow.addAll(outerShow);
      }
    } else {
      visitedShows[sourceUri] = outerShow != null ? Set.of(outerShow) : null;
    }

    final reExports = runner.libraryReExports[sourceUri];
    if (reExports == null || reExports.isEmpty) return;

    for (final re in reExports) {
      final effectiveShow = _intersectShow(outerShow, re.show);
      final effectiveHide = _unionHide(outerHide, re.hide);

      // For dart: targets, load the stdlib (Phase 3: now always isolated
      // when there's an explicit registrar) and import its symbols into
      // the source library's per-module environment. This is what makes
      // `ByteData` reachable through `flutter/services.dart` even though
      // typed_data no longer leaks into globalEnvironment.
      final targetUri = Uri.parse(re.uri);
      if (targetUri.scheme == 'dart') {
        try {
          final stdlibModule = _loadStdlibModule(targetUri);
          if (stdlibModule != null) {
            moduleEnv.importEnvironment(
              stdlibModule.exportedEnvironment,
              show: effectiveShow,
              hide: effectiveHide,
            );
          }
        } on RuntimeD4rtException {
          // Ignored: re-export of an unknown dart: library is the user's
          // bridge configuration problem, surfaced when they import it.
        }
      }

      // Merge any bridged content registered against the target URI into
      // the source library's per-module environment, applying the
      // combined show/hide filters.
      _registerBridgesForUriInto(
        re.uri,
        effectiveShow,
        effectiveHide,
        moduleEnv,
      );

      // Recurse for transitive re-exports.
      _mergeReExports(
        re.uri,
        moduleEnv,
        effectiveShow,
        effectiveHide,
        visitedShows,
      );
    }
  }

  /// Intersect two optional show-filters.
  ///
  /// `null` means "show everything"; the intersection of `null` and any
  /// set is that set; the intersection of two sets is the usual
  /// set intersection.
  Set<String>? _intersectShow(Set<String>? outer, Set<String>? inner) {
    if (outer == null) return inner;
    if (inner == null) return outer;
    return outer.intersection(inner);
  }

  /// Union two optional hide-filters.
  ///
  /// `null` means "hide nothing"; the union with `null` is the other set;
  /// the union of two sets is the usual set union.
  Set<String>? _unionHide(Set<String>? outer, Set<String>? inner) {
    if (outer == null && inner == null) return null;
    return {...?outer, ...?inner};
  }

  // ===========================================================================
  // Bundle Module Loading
  // ===========================================================================

  /// Loads a module from the bundle by processing its AST.
  ///
  /// This performs the full module loading sequence:
  /// 1. Create module environment (enclosing global)
  /// 2. Process import directives recursively
  /// 3. Run declaration visitor (populate names)
  /// 4. Run interpreter visitor (initialize values)
  /// 5. Build exported environment
  /// 6. Cache and return
  /// The bundle module [unit] at [uri] as a LIBRARY: its parts merged in,
  /// the Dart rules for parts checked.
  ///
  /// GitHub #21. A part (`part of 'owner.dart';`) is not a library: importing,
  /// exporting or running it is refused, as Dart refuses it. A library's
  /// `part 'piece.dart';` makes the part's declarations its own - they share
  /// its imports and its private names - so each part (a module of the bundle,
  /// which `AstBundler` includes by following part directives) is checked to
  /// name this library in its `part of` and to have no directive of its own
  /// (Dart before enhanced parts), and its declarations are appended to the
  /// library's. The part stays a module of the bundle, so a diagnostic still
  /// finds a part's node in the part's own source.
  SCompilationUnit libraryUnit(Uri uri, SCompilationUnit unit) {
    if (unit.directives.any((d) => d is SPartOfDirective)) {
      throw SourceCodeD4rtException(
        "'$uri' is a part of another library (it has a part-of directive), "
        'not a library: only its library can be imported, exported or run.',
      );
    }
    final parts = unit.directives.whereType<SPartDirective>().toList();
    if (parts.isEmpty) return unit;
    final declarations = [...unit.declarations];
    for (final part in parts) {
      final partString = _partUriString(part.uri);
      if (partString == null) continue;
      final partUri = uri.resolve(partString);
      final partUnit = modules[partUri.toString()];
      if (partUnit == null) {
        throw SourceCodeD4rtException(
          "The part '$partUri' of '$uri' is not in the bundle. Build the "
          'bundle with its part directives followed.',
        );
      }
      _checkPartOwner(uri, unit, partUri, partUnit);
      declarations.addAll(partUnit.declarations);
    }
    return SCompilationUnit(
      offset: unit.offset,
      length: unit.length,
      directives: unit.directives,
      declarations: declarations,
    );
  }

  static String? _partUriString(SStringLiteral? literal) =>
      literal is SSimpleStringLiteral ? literal.value : null;

  /// GitHub #21: [partUnit] at [partUri] may be included by the library at
  /// [ownerUri] only if its `part of` names that library (by URI, or by the
  /// name of its `library` directive) and it has no directive of its own.
  static void _checkPartOwner(
    Uri ownerUri,
    SCompilationUnit ownerUnit,
    Uri partUri,
    SCompilationUnit partUnit,
  ) {
    final partOf = partUnit.directives
        .whereType<SPartOfDirective>()
        .firstOrNull;
    if (partOf == null) {
      throw SourceCodeD4rtException(
        "The included part '$partUri' of '$ownerUri' must have a part-of "
        'directive.',
      );
    }
    final own = partUnit.directives.where((d) => d is! SPartOfDirective);
    if (own.isNotEmpty) {
      throw SourceCodeD4rtException(
        "The part '$partUri' has a directive of its own "
        "(${own.first.nodeType}); a part shares the directives of its "
        "library '$ownerUri'.",
      );
    }
    final ofUri = _partUriString(partOf.uri);
    if (ofUri != null) {
      final named = partUri.resolve(ofUri);
      if (named != ownerUri) {
        throw SourceCodeD4rtException(
          "Expected '$partUri' to be part of '$ownerUri', not '$named'.",
        );
      }
      return;
    }
    String? dotted(SDottedName? name) =>
        name?.components.map((c) => c.name).join('.');
    final ofName = dotted(partOf.libraryName);
    final library = ownerUnit.directives
        .whereType<SLibraryDirective>()
        .firstOrNull;
    final ownerName = dotted(library?.name);
    if (ownerName != ofName) {
      throw SourceCodeD4rtException(
        ownerName == null
            ? "Expected '$partUri' to be part of '$ownerUri', which has no "
                  "library name, not of the library '$ofName'."
            : "Expected '$partUri' to be part of the library '$ownerName' "
                  "('$ownerUri'), not of '$ofName'.",
      );
    }
  }

  LoadedModule _loadBundleModule(Uri uri, SCompilationUnit ast) {
    // Save and set current library for relative import resolution
    final previousLibrary = currentLibrary;
    currentLibrary = uri;

    Logger.debug('[AstModuleLoader] Processing bundle module: $uri');

    // Module-local environment enclosing global
    final moduleEnv = Environment(enclosing: globalEnvironment);
    // Created up-front (rather than after interpretation) so the
    // partial module published below carries the SAME Environment instance that
    // later receives this module's declarations; a cyclic importer therefore
    // holds a live reference.
    final exportedEnv = Environment(enclosing: globalEnvironment);

    // Publish the partial module BEFORE walking any directive, so a
    // cycle back to this URI terminates.
    final inFlight = _InFlightModule(
      LoadedModule(ast: ast, exportedEnvironment: exportedEnv, uri: uri),
    );
    _inFlightModules[uri] = inFlight;

    // Process import directives first (before declarations)
    _processImports(uri, ast, moduleEnv);

    // Declaration pass — populate environment with names
    final declVisitor = DeclarationVisitor(moduleEnv);
    for (final decl in ast.declarations) {
      decl.accept<void>(declVisitor);
    }

    // Interpretation pass — initialize values, process class/enum bodies
    final interpreter = InterpreterVisitor(
      globalEnvironment: moduleEnv,
      moduleContext: this,
      initialLibrary: uri,
    );

    // Order matters: enums → classes/mixins → functions → extensions → variables
    _interpretDeclarations(ast, interpreter);

    // Build exported environment. `exportedEnv` was created up-front;
    // here it finally receives this module's own declarations, now that
    // moduleEnv holds their initialized values.
    // ONLY this module's own declarations. moduleEnv
    // also holds everything the module IMPORTED, and merging all of it
    // re-exported every import: with main -> a -> b, main could call a name
    // only b declares, which Dart rejects. What a module re-exports is what
    // its `export` directives name, merged below.
    // GitHub #32: without the module's unnamed extensions - an
    // unnamed extension is visible only in its own library.
    exportedEnv.importEnvironment(
      moduleEnv,
      show: _exportableNames(ast),
      unnamedExtensions: false,
    );

    // Process export directives
    _processExports(uri, ast, exportedEnv);

    // Cache and return. Reuse the very instance the cyclic importers
    // were handed, so every reference to this module is the same object.
    final module = inFlight.partial;
    _moduleCache[uri] = module;
    _inFlightModules.remove(uri);

    // This module's exports are complete now, so replay every merge
    // that was taken from it while it was still incomplete. Replays are
    // idempotent: `importEnvironment` skips names already bound to the
    // identical value.
    for (final replay in inFlight.deferredMerges) {
      replay();
    }

    // Restore previous library context
    currentLibrary = previousLibrary;

    Logger.debug('[AstModuleLoader] Finished loading bundle module: $uri');
    return module;
  }

  /// Processes import directives of a module, loading referenced modules
  /// and importing their environments.
  void _processImports(
    Uri moduleUri,
    SCompilationUnit ast,
    Environment moduleEnv,
  ) {
    for (final directive in ast.directives) {
      if (directive is! SImportDirective) continue;

      final uriLiteral = directive.uri;
      if (uriLiteral is! SSimpleStringLiteral) continue;
      final importUriString = uriLiteral.value;

      final importUri = Uri.parse(importUriString);
      // A moved library's old URI names the library that replaced it.
      final resolvedUri = resolveMovedLibrary(
        _resolveUri(importUri, moduleUri),
      );

      // Extract show/hide/prefix
      Set<String>? showNames;
      Set<String>? hideNames;
      final prefix = directive.prefix?.name;

      for (final combinator in directive.combinators) {
        if (combinator is SShowCombinator) {
          showNames ??= {};
          showNames.addAll(combinator.shownNames.map((id) => id.name));
        } else if (combinator is SHideCombinator) {
          hideNames ??= {};
          hideNames.addAll(combinator.hiddenNames.map((id) => id.name));
        }
      }

      Logger.debug(
        '[AstModuleLoader] Import: $importUriString → $resolvedUri '
        '(prefix: $prefix, show: $showNames, hide: $hideNames)',
      );

      // Name the module that ASKED for this target. Without it the
      // error only ever names the module that could not be found, which in a
      // barrel chain is the symptom rather than the file to edit.
      final LoadedModule loaded;
      try {
        loaded = loadModule(
          resolvedUri,
          showNames: showNames,
          hideNames: hideNames,
        );
      } on D4rtException catch (e) {
        throw wrapDirectiveError('import', moduleUri, resolvedUri, e);
      }

      if (prefix != null) {
        // `prefixSurface` snapshots, so a cyclic import needs the same
        // deferred replay as the plain case.
        _mergeFromModule(loaded, () {
          final filteredEnv = loaded.exportedEnvironment.prefixSurface(
            globalEnvironment,
            showNames: showNames,
            hideNames: hideNames,
          );
          if (directive.isDeferred) filteredEnv.markDeferred(prefix);
          moduleEnv.definePrefixedImport(prefix, filteredEnv);
        });
      } else {
        _mergeFromModule(
          loaded,
          () => moduleEnv.importEnvironment(
            loaded.exportedEnvironment,
            show: showNames,
            hide: hideNames,
          ),
        );
        // What an ambiguity is judged against. The surface
        // is read when a lookup needs it, so a cyclic import that is still
        // loading is seen whole by then.
        moduleEnv.recordUnprefixedImport(
          resolvedUri.toString(),
          loaded.exportedEnvironment,
          show: showNames,
          hide: hideNames,
        );
      }
    }
  }

  /// Processes export directives, merging exported modules into [exportedEnv].
  void _processExports(
    Uri moduleUri,
    SCompilationUnit ast,
    Environment exportedEnv,
  ) {
    for (final directive in ast.directives) {
      if (directive is! SExportDirective) continue;

      final uriLiteral = directive.uri;
      if (uriLiteral is! SSimpleStringLiteral) continue;
      final exportUriString = uriLiteral.value;

      final exportUri = Uri.parse(exportUriString);
      final resolvedUri = _resolveUri(exportUri, moduleUri);

      Set<String>? showNames;
      Set<String>? hideNames;

      for (final combinator in directive.combinators) {
        if (combinator is SShowCombinator) {
          showNames ??= {};
          showNames.addAll(combinator.shownNames.map((id) => id.name));
        } else if (combinator is SHideCombinator) {
          hideNames ??= {};
          hideNames.addAll(combinator.hiddenNames.map((id) => id.name));
        }
      }

      Logger.debug('[AstModuleLoader] Export: $exportUriString → $resolvedUri');

      // See the import branch. Barrels are where owner context matters
      // most: the failing barrel is rarely the file the user was editing.
      final LoadedModule loaded;
      try {
        loaded = loadModule(resolvedUri);
      } on D4rtException catch (e) {
        throw wrapDirectiveError('export', moduleUri, resolvedUri, e);
      }
      // Cluster EXPORT (I-MISC-40/41): pass errorOnConflict: true so that a
      // library that re-publishes two different definitions of the same name
      // (local vs re-export, or two re-exports) raises immediately instead of
      // silently overwriting.
      _mergeFromModule(
        loaded,
        () => exportedEnv.importEnvironment(
          loaded.exportedEnvironment,
          show: showNames,
          hide: hideNames,
          errorOnConflict: true,
        ),
      );
    }
  }

  /// The in-flight entry that owns [module], or null when the module
  /// is fully loaded.
  ///
  /// The scan is over the current import-nesting depth (one entry per module on
  /// the load stack), not over the module cache, so it stays tiny.
  _InFlightModule? _inFlightFor(LoadedModule module) {
    for (final entry in _inFlightModules.values) {
      if (identical(entry.partial, module)) return entry;
    }
    return null;
  }

  /// Runs [merge] now and schedules a replay when [source] is only
  /// partially loaded.
  ///
  /// `Environment.importEnvironment` copies bindings at call time; a merge that
  /// runs against a module still walking its own directives therefore captures
  /// an incomplete — often empty — export set and would never self-heal.
  /// Replaying once [source] finishes fills in the rest.
  void _mergeFromModule(LoadedModule source, void Function() merge) {
    merge();
    _inFlightFor(source)?.deferredMerges.add(merge);
  }

  /// Resolves an import/export URI relative to its containing module.
  Uri _resolveUri(Uri importUri, Uri moduleUri) {
    if (importUri.isScheme('dart') || importUri.isScheme('package')) {
      return importUri;
    }
    return moduleUri.resolveUri(importUri);
  }

  /// Runs the interpreter visitor across declarations in the correct order.
  ///
  /// Order:
  /// 1. Enums (so const values referencing enums work)
  /// 2. Classes and mixins (so constructor bodies are populated)
  /// 3. Functions (so top-level function bodies are ready)
  /// 4. Extensions (so extension methods are available)
  /// 5. Top-level variables (may reference any of the above)
  void _interpretDeclarations(
    SCompilationUnit ast,
    InterpreterVisitor interpreter,
  ) {
    /// Bind every type alias whose target resolves now, to a FIXPOINT so
    /// declaration order does not matter. Idempotent — an already-bound alias
    /// is skipped — which is what makes it safe to run more than once.
    void registerTypeAliases() {
      final typeAliases = ast.declarations.whereType<STypedefDeclaration>();
      for (var round = 0; round < typeAliases.length; round++) {
        var bound = false;
        for (final alias in typeAliases) {
          if (interpreter.registerTypeAlias(alias)) bound = true;
        }
        if (!bound) break;
      }
    }

    // The type-alias phase, as in `D4rtRunner` and the reference tree's
    // `module_loader.dart`: without it a `typedef` declared in a non-entry
    // MODULE is never registered on the analyzer-free line. Separate entry
    // points into the same ordering are a trap: a fix landing in one of them
    // passes the probe it was written against while another path still fails.
    //
    // Twice, for the reason the other two run it twice: a class's
    // type-parameter bounds, and those of its methods, are resolved when the
    // class is populated below and are never re-extracted, so an alias bound
    // on either has to resolve before that.
    registerTypeAliases();
    for (final decl in ast.declarations) {
      if (decl is SEnumDeclaration) decl.accept<Object?>(interpreter);
    }
    // Bug-43 / forward-class-reference FIX (mirrors D4rtRunner): defer
    // every class's static-field initializer evaluation until ALL class and
    // mixin members have been registered. Without this, a `static const`
    // list that uses a class defined later in source order fails with
    // "does not have an unnamed constructor that accepts arguments" because
    // the referenced class's constructors have not been populated yet.
    interpreter.deferStaticFieldInits = true;
    try {
      for (final decl in ast.declarations) {
        if (decl is SClassDeclaration || decl is SMixinDeclaration) {
          decl.accept<Object?>(interpreter);
        }
      }
    } finally {
      interpreter.deferStaticFieldInits = false;
    }
    interpreter.runDeferredStaticInitializers();
    registerTypeAliases();
    for (final decl in ast.declarations) {
      if (decl is SFunctionDeclaration) decl.accept<Object?>(interpreter);
    }
    for (final decl in ast.declarations) {
      if (decl is SExtensionDeclaration) decl.accept<Object?>(interpreter);
    }
    // Cluster EXTTYPE: Extension type declarations (Dart 3.3+). Without
    // this pass the wrapper class is never registered for imported
    // modules — consumers see "Undefined variable" when invoking the
    // constructor.
    for (final decl in ast.declarations) {
      if (decl is SExtensionTypeDeclaration) {
        decl.accept<Object?>(interpreter);
      }
    }
    for (final decl in ast.declarations) {
      if (decl is STopLevelVariableDeclaration) {
        decl.accept<Object?>(interpreter);
      }
    }
  }
}

/// A module whose load is still in flight.
///
/// Registered before a module's import/export directives are walked, so that a
/// cyclic re-entry gets this partial entry back instead of recursing forever.
/// Circular imports and exports are legal Dart and must load, so we support the
/// cycle rather than rejecting it.
///
/// [deferredMerges] exists because [Environment.importEnvironment] copies
/// bindings at call time rather than aliasing the source environment. A module
/// that merges from an in-flight module therefore copies an incomplete — often
/// empty — set of exports. Each such merge is recorded here and replayed once
/// the in-flight module finishes, at which point its exports are complete. The
/// replay is idempotent: `importEnvironment` skips names already bound to the
/// identical value, so re-merging costs nothing and cannot raise a spurious
/// conflict.
class _InFlightModule {
  final LoadedModule partial;
  final List<void Function()> deferredMerges = [];

  _InFlightModule(this.partial);
}

/// The names a module offers another library: what its exported
/// environment carries before its `export` directives are applied - its own
/// top-level names, without the library-private ones.
///
/// GitHub #21: a `_` name is private to its library, so an import (or an
/// export barrel) must not carry it. `class Child extends _PrivateBase` through
/// `export 'base.dart'` used to load and run; Dart reports the type as not
/// found.
Set<String> _exportableNames(SCompilationUnit unit) => {
  for (final name in _ownTopLevelNames(unit))
    if (!name.startsWith('_')) name,
};

/// The names a module declares at its top level. Imported names are
/// not among them.
Set<String> _ownTopLevelNames(SCompilationUnit unit) {
  final names = <String>{};
  void add(SSimpleIdentifier? id) {
    final name = id?.name;
    if (name != null && name.isNotEmpty) names.add(name);
  }

  for (final d in unit.declarations) {
    switch (d) {
      case SFunctionDeclaration():
        add(d.name);
      case SClassDeclaration():
        add(d.namePart.typeName);
      case SMixinDeclaration():
        add(d.name);
      case SEnumDeclaration():
        add(d.namePart.typeName);
      case SExtensionDeclaration():
        add(d.name);
      case STypedefDeclaration():
        add(d.name);
      case SExtensionTypeDeclaration():
        add(d.namePart.typeName);
      case STopLevelVariableDeclaration():
        for (final v
            in d.variables?.variables ?? const <SVariableDeclaration>[]) {
          add(v.name);
        }
      default:
        break;
    }
  }
  return names;
}
