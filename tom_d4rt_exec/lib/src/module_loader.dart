// ignore_for_file: implementation_imports

// Filesystem module sources. This loader is the CLI/server-side
// counterpart of tom_d4rt's ModuleLoader and, like it, may read a module's
// source off disk when `allowFileSystemImports` is enabled. It is deliberately
// NOT the zero-dependency `AstModuleLoader` in tom_d4rt_ast, which stays
// lookup-only so it remains usable where there is no filesystem. Note that
// `script_execution.dart` (exported from this package's barrel) already
// imports dart:io, so this adds no platform constraint the package did not
// already carry.
import 'dart:io';

import 'package:tom_d4rt_ast/runtime.dart';
import 'package:tom_d4rt_ast/src/runtime/execution_run.dart';
import 'package:tom_d4rt_ast/src/runtime/module_context.dart' as context;
import 'package:tom_d4rt_ast/src/runtime/stdlib/convert.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/isolate.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/math.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/collection.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/typed_data.dart';
import 'package:tom_d4rt_ast/src/runtime/stdlib/stdlib_io.dart'
    if (dart.library.html) 'package:tom_d4rt_ast/src/runtime/stdlib/stdlib_web.dart';

// Forward reference to D4rt - only used for permission checking
// ignore: always_use_package_imports
import 'd4rt_base.dart';
import 'moved_library_uris.dart';

// Represent a module of source code loaded and parsed.
// This extends the basic LoadedModule with environment for internal caching.
class LoadedModule {
  final Uri uri; // The canonical URI of the module
  final SCompilationUnit ast; // The AST of the module
  final Environment environment; // The environment of this module
  final Environment
  exportedEnvironment; // The environment of the exported symbols

  LoadedModule(this.uri, this.ast, this.environment, this.exportedEnvironment);

  /// Convert to the interface-compatible LoadedModule from tom_d4rt_ast
  context.LoadedModule toContextLoadedModule() {
    return context.LoadedModule(
      ast: ast,
      exportedEnvironment: exportedEnvironment,
      uri: uri,
    );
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

class ModuleLoader implements context.ModuleContext {
  @override
  final Environment globalEnvironment;

  /// The run this loader loads for when the execution has hooks (GitHub
  /// #19): its `onImport` sees every library once. (Its permission set is
  /// consulted by [D4rt.checkPermission], from the run's Zone.)
  D4rtExecutionContext? executionContext;

  /// The scope the entry script's own declarations live in, enclosing
  /// [globalEnvironment]: the script sees everything registered there (the
  /// stdlib, bridges, what its imports bring in), while a loaded module, whose
  /// environment encloses [globalEnvironment] too, does not see the script (a
  /// library that names something it neither declares nor imports must not
  /// find a same-named script declaration).
  late final Environment scriptEnvironment = Environment(
    enclosing: globalEnvironment,
  );
  final Map<String, String> sources;
  final Map<Uri, LoadedModule> _moduleCache = {};

  /// The interpreted call stack of the run this loader serves.
  ///
  /// On the loader rather than on a visitor because a run has several
  /// visitors — one per loaded module — and every one of them calls into the
  /// others' functions; the loader is what they share, and a new run gets a
  /// new one.
  @override
  late final D4rtCallStack callStack = D4rtCallStack(_locateStatement);

  /// Every unit a trace can point into, with the text it was parsed from,
  /// keyed alike. The mirror AST carries offsets but no line table, so a
  /// position needs the text; tom_d4rt reads the analyzer's `lineInfo`
  /// instead, which is why this has no counterpart there.
  final Map<String, SCompilationUnit> _locatableUnits = {};
  final Map<String, String> _locatableTexts = {};

  /// The key the entry script is filed under. A frame in it reports no
  /// source, as tom_d4rt's does: the entry was never a module.
  static const String _entryKey = '#entry';

  /// Makes the entry script [unit], parsed from [source], locatable.
  void recordEntrySource(SCompilationUnit unit, String source) {
    _locatableUnits[_entryKey] = unit;
    _locatableTexts[_entryKey] = source;
  }

  /// The line, column and library of [statement], for a trace.
  ({int line, int column, Uri? source})? _locateStatement(Object statement) {
    if (statement is! SAstNode) return null;
    final where = locateNode(
      statement,
      modules: _locatableUnits,
      sources: _locatableTexts,
    );
    if (where == null) return null;
    if (where.source?.toString() == _entryKey) {
      return (line: where.line, column: where.column, source: null);
    }
    return where;
  }

  /// Modules currently being loaded, keyed like [_moduleCache]. A URI
  /// is present here only between the start of its directive processing and its
  /// completion.
  final Map<Uri, _InFlightModule> _inFlightModules = {};

  /// GEN-100 — one [Environment] per `dart:` library that registers on
  /// demand, built on first import and reused after. Isolating them is what
  /// keeps `dart:math`'s `Random` out of a script that never imported it.
  final Map<String, Environment> _stdlibEnvironments = {};

  /// GEN-100 — one [Environment] per bridged library URI. Before this,
  /// bridges were registered into `globalEnvironment`, so a bridge imported by
  /// one module was visible to every module and `show`/`hide` could not be
  /// expressed at all.
  final Map<String, Environment> _bridgedModuleEnvironments = {};
  final List<Map<String, LibraryEnum>> bridgedEnumDefinitions;
  final List<Map<String, LibraryClass>> bridgedClases;
  final D4rt? d4rt; // Reference to D4rt instance for permission checking

  /// Base directory for resolving relative
  /// filesystem imports.
  ///
  /// When [allowFileSystemImports] is enabled, a scheme-less relative import
  /// URI is resolved against `Directory(basePath).absolute.uri` before reading
  /// the module source off disk. `null` disables relative filesystem
  /// resolution (absolute `file:` URIs still resolve on their own).
  final String? basePath;

  /// When true, [_fetchModuleSource] may read
  /// a module's source from the filesystem (via [_resolveFileSystemUri]) if the
  /// URI is not already in [sources] and the resolved file exists. Defaults to
  /// `false` (sandboxed: only preloaded [sources] and bridged/stdlib modules
  /// are visible). Every such read is gated by
  /// [_checkFileSystemSourceReadPermission].
  final bool allowFileSystemImports;

  /// The current library URI for relative import resolution.
  Uri? _currentLibrary;

  @override
  Uri? get currentLibrary => _currentLibrary;

  @override
  set currentLibrary(Uri? uri) => _currentLibrary = uri;

  // Library-scoped globals (registered with library path) - added when import is processed
  // LibraryFunction wrapper includes sourceUri for deduplication across re-exports
  final List<Map<String, LibraryFunction>> libraryFunctions;
  final List<Map<String, LibraryVariable>> libraryVariables;
  final List<Map<String, LibraryGetter>> libraryGetters;
  final List<Map<String, LibrarySetter>> librarySetters;
  final List<Map<String, LibraryExtension>> bridgedExtensions;

  /// When true, registration errors are collected instead of thrown.
  ///
  /// Use this with [accumulatedRegistrationErrors] to validate all bridge
  /// registrations in a single run without aborting on the first error.
  bool collectRegistrationErrors;

  /// Accumulated registration errors when [collectRegistrationErrors] is true.
  ///
  /// These errors are collected across all import processing rather than
  /// being thrown immediately. Check this list after [D4rt.execute] completes
  /// to see all registration issues at once.
  final List<String> accumulatedRegistrationErrors = [];

  /// Set of stdlib module paths that have been auto-loaded for extension
  /// on-type resolution. Prevents redundant loading and avoids re-registration
  /// warnings when a module is later explicitly imported.
  final Set<String> _autoLoadedStdlibs = {};

  /// Callback for parsing source code into an SAstNode tree.
  /// When provided, this is used to convert raw source strings into
  /// [SCompilationUnit] nodes. When null, the module loader can only
  /// work with pre-parsed AST input.
  final SCompilationUnit Function(String sourceCode, Uri uri)?
  parseSourceCallback;

  /// Step #3 (retention) — number of source modules currently parsed and
  /// cached in [_moduleCache] (each entry holds a parsed unit). Read-only
  /// introspection so [D4rt] can assert that prior runs' ASTs are not
  /// accumulated. Bridged-module envs (which carry no user AST) are not
  /// counted.
  ///
  /// Mirrors `ModuleLoader.loadedModuleCount` on the reference. This
  /// file is one of the three the front-end parity guard compares, and the
  /// member was missing here — which is why `D4rt.dispose` and
  /// `D4rt.debugLoadedModuleCount` could not be forwarded.
  int get loadedModuleCount => _moduleCache.length;

  /// How many SOURCE modules (`file:` URIs, the entry script included) this
  /// loader holds — what a script runner reports as `sourcesLoaded`. Stdlib and
  /// bridged modules are cached here too and are not counted.
  int get loadedSourceModuleCount =>
      _moduleCache.keys.where((uri) => uri.scheme == 'file').length;

  /// Step #3 (retention) — drops the per-loader parsed-module cache so a
  /// finished run's parsed units become collectable. Only the per-loader
  /// [_moduleCache] is cleared; the process-global shared bridge caches hold
  /// no per-run state and are untouched. A subsequent execute re-parses and
  /// re-populates [_moduleCache] as usual.
  ///
  /// Mirrors `ModuleLoader.releaseLoadedModules` on the reference.
  void releaseLoadedModules() {
    _moduleCache.clear();
    // Nothing may be mid-load at this point; clearing guards against
    // a previously abandoned partial being handed out on the next execute.
    _inFlightModules.clear();
  }

  ModuleLoader(
    this.globalEnvironment,
    this.sources,
    this.bridgedEnumDefinitions,
    this.bridgedClases, {
    this.d4rt,
    this.libraryFunctions = const [],
    this.libraryVariables = const [],
    this.libraryGetters = const [],
    this.librarySetters = const [],
    this.bridgedExtensions = const [],
    this.collectRegistrationErrors = false,
    this.parseSourceCallback,
    this.basePath,
    this.allowFileSystemImports = false,
  }) {
    // A value's members need no import of its type's library.
    // tom_d4rt_ast's loader owns the process-wide stdlib registry; its stdlib
    // set is this loader's, so exec installs the same lookup rather than a
    // copy of it.
    globalEnvironment.latentBridgeLookup ??=
        AstModuleLoader.latentStdlibBridgeFor;
    Logger.debug(
      "[ModuleLoader] Initialized with ${sources.length} preloaded sources.",
    );
  }

  /// The URI the interpreter should treat as
  /// the initial library when the root source was supplied inline (no explicit
  /// `library:`) and filesystem imports are enabled.
  ///
  /// Relative imports in the root source are resolved against
  /// [currentLibrary], which is otherwise `null` for an inline source — so
  /// without this seed `import './utils.dart'` fails with "Base URI not defined
  /// in ModuleLoader" no matter what [basePath] says. Returns `null` when there
  /// is no filesystem base to seed from.
  Uri? get initialFileSystemLibraryUri =>
      (allowFileSystemImports && basePath != null)
      ? Directory(basePath!).absolute.uri
      : null;

  /// Maps a module [uri] to the `file:` URI it
  /// would be read from, or `null` when it is not a filesystem candidate.
  ///
  /// - `file:` URIs resolve to themselves (already absolute on disk).
  /// - Any other explicit scheme (`dart:`, `package:`, …) returns `null` — not
  ///   a filesystem import.
  /// - A scheme-less (relative) URI resolves against
  ///   `Directory(basePath).absolute.uri`; returns `null` when [basePath] is
  ///   unset (no base to resolve against).
  Uri? _resolveFileSystemUri(Uri uri) {
    if (uri.scheme == 'file') {
      return uri;
    }
    if (uri.scheme.isNotEmpty) {
      return null;
    }
    if (basePath == null) {
      return null;
    }
    return Directory(basePath!).absolute.uri.resolveUri(uri);
  }

  /// Canonicalizes a module [uri] to a single
  /// absolute spelling so the URI that flows through source reads, the
  /// read-permission gate and nested import resolution is always the same
  /// absolute `file:` form.
  ///
  /// This is load-bearing here, not cosmetic: a nested relative import is
  /// resolved by the interpreter against [currentLibrary], which this loader
  /// sets to the URI it is loading. Without canonicalization a module reached
  /// as `features/feature.dart` would resolve its own `messages/value.dart`
  /// against that *relative* spelling and miss the file.
  ///
  /// Deliberately does NOT resolve symlinks: the returned URI keeps the
  /// caller's directory spelling, so a [FilesystemPermission] granted on a
  /// (possibly symlinked) directory keeps matching the read. Symlink identity
  /// for cache deduplication is [_moduleIdentityUri]'s job.
  Uri _canonicalizeModuleUri(Uri uri) {
    final fileUri = _resolveFileSystemUri(uri);
    if (fileUri == null) {
      return uri;
    }
    return File.fromUri(fileUri).absolute.uri;
  }

  /// Computes the deduplication identity for a
  /// module [uri] used as the [_moduleCache] / [_inFlightModules] key, so
  /// different spellings of the same underlying file — including symlinked
  /// directories/files and `..`/`.` segments — collapse to a single cached
  /// module instance and load exactly once.
  ///
  /// For an existing filesystem file this is the real (symlink-resolved) path;
  /// when the file does not exist or the real-path call fails it falls back to
  /// the absolute spelling. Non-filesystem URIs (`dart:`, `package:`) are
  /// returned unchanged.
  Uri _moduleIdentityUri(Uri uri) {
    final fileUri = _resolveFileSystemUri(uri);
    if (fileUri == null) {
      return uri;
    }
    final file = File.fromUri(fileUri);
    if (file.existsSync()) {
      try {
        return File(file.resolveSymbolicLinksSync()).uri;
      } on FileSystemException {
        // Fall through to the absolute-spelling identity below.
      }
    }
    return file.absolute.uri;
  }

  /// Gates a filesystem module-source read
  /// behind a [FilesystemPermission] read check.
  ///
  /// The resolved [fileUri] is normalized to an absolute path and matched
  /// against the granted permissions via [D4rt.checkPermission]. An ungranted
  /// read throws a [RuntimeD4rtException] before any bytes are read. No-op when
  /// there is no owning [D4rt] instance (nothing to enforce against).
  void _checkFileSystemSourceReadPermission(Uri fileUri) {
    if (d4rt == null) return;

    final filePath = File.fromUri(fileUri).absolute.path;
    if (!d4rt!.checkPermission({
      'type': 'filesystem',
      'path': filePath,
      'read': true,
    })) {
      throw RuntimeD4rtException(
        'Reading module source from "$filePath" requires '
        'FilesystemPermission.',
      );
    }
  }

  /// Builds the exception for a module
  /// whose source could not be obtained, choosing the message that names the
  /// actual reason:
  ///
  /// - a filesystem candidate with imports disabled → says so, rather than
  ///   blaming the stdlib;
  /// - a filesystem candidate that simply is not there → reports the resolved
  ///   path so the caller can see where the loader looked;
  /// - a `package:` URI → package-specific guidance (preload or bridge it);
  /// - anything else → the generic "not preloaded / not a stdlib" message.
  SourceCodeD4rtException _missingModuleSourceError(Uri uri) {
    final uriString = uri.toString();
    final fileUri = _resolveFileSystemUri(uri);

    if (fileUri != null) {
      if (!allowFileSystemImports) {
        return SourceCodeD4rtException(
          "Module source not preloaded for URI: $uriString. Filesystem "
          "imports are disabled; enable allowFileSystemImports or preload "
          "the module source.",
          uriString,
        );
      }
      final resolvedPath = File.fromUri(fileUri).absolute.path;
      return SourceCodeD4rtException(
        "Module source not found on filesystem for URI: $uriString "
        "(resolved path: $resolvedPath).",
        uriString,
      );
    }

    if (uri.scheme == 'package') {
      return SourceCodeD4rtException(
        "Package module source not preloaded for URI: $uriString. Provide "
        "it in sources or register a bridge for that package library.",
        uriString,
      );
    }

    return SourceCodeD4rtException(
      "Module source not preloaded for URI: $uriString, and not a "
      "recognized Dart standard library.",
      uriString,
    );
  }

  @override
  bool checkPermission(dynamic operation) {
    if (d4rt == null) return true; // Permissive when no D4rt instance
    return d4rt!.checkPermission(operation);
  }

  /// Checks if the given URI requires special permissions and verifies they are granted.
  void _checkModulePermissions(Uri uri) {
    if (d4rt == null) return; // No permission checking if no D4rt instance

    final uriString = uri.toString();

    // Define dangerous modules that require permissions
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
      final hasFilesystem = d4rt!.checkPermission({
        'type': 'filesystem',
        'pathAgnostic': true,
      });
      final hasNetwork = d4rt!.checkPermission({'type': 'network'});
      // Process execution lives in dart:io too, so a script granted
      // only ProcessRunPermission can import the library its grant is for.
      final hasProcess = d4rt!.checkPermission({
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
      if (!d4rt!.checkPermission({'type': 'isolate'})) {
        throw RuntimeD4rtException(
          'Access to dart:isolate requires IsolatePermission. '
          'Use d4rt.grant(IsolatePermission.any) to allow isolate operations.',
        );
      }
    }
    // Add more dangerous modules as needed
  }

  // ===========================================================================
  // GEN-100: per-module / per-stdlib environment loading.
  // Mirrors ModuleLoader._loadStdlibModule / _tryLoadBridgedModule in
  // tom_d4rt and tom_d4rt_ast. Before this, both jobs were done inside
  // `_fetchModuleSource` as a side effect of being asked for source text.
  // ===========================================================================

  /// The `dart:` libraries this loader can register on demand.
  ///
  /// `dart:core` and `dart:async` are absent on purpose: they are
  /// pre-registered into `globalEnvironment` and stay ambient.
  static final Map<String, void Function(Environment)> _stdlibRegistrars = {
    'math': MathStdlib.register,
    'convert': ConvertStdlib.register,
    'io': StdlibIo.register,
    'collection': CollectionStdlib.register,
    'typed_data': TypedDataStdlib.register,
    'isolate': IsolateStdlib.register,
  };

  /// Loads a `dart:*` library into its own [Environment].
  ///
  /// Returns `null` when the library has bridged content instead, so the
  /// caller falls through to [_tryLoadBridgedModule]; throws when the library
  /// is genuinely unsupported.
  ///
  /// [identityUri] rather than [uri] is the cache key, because this
  /// loader dedupes modules by symlink-resolved identity. The reference has no
  /// such key and writes `_moduleCache[uri]`; copying that here would store the
  /// module where the reader never looks, so every import would rebuild it.
  LoadedModule? _loadStdlibModule(Uri uri, Uri identityUri) {
    final libName = uri.path;
    final uriString = uri.toString();

    final registrar = _stdlibRegistrars[libName];
    if (registrar != null) {
      Environment stdlibEnv;
      if (_stdlibEnvironments.containsKey(libName)) {
        stdlibEnv = _stdlibEnvironments[libName]!;
      } else {
        stdlibEnv = Environment(enclosing: globalEnvironment);
        registrar(stdlibEnv);
        // The lexical name (`Random`) stays isolated in stdlibEnv; only the
        // native-type -> bridge mapping is propagated, so that
        // `toBridgedInstance(rawNative)` can still find the bridge when a
        // script passes a native subtype through an interpreted function.
        stdlibEnv.propagateBridgeTypesTo(globalEnvironment);
        _stdlibEnvironments[libName] = stdlibEnv;
        Logger.debug(
          '[ModuleLoader] GEN-100: registered isolated stdlib dart:$libName',
        );
      }
      final module = LoadedModule(
        uri,
        _parseSource(uri, ''),
        stdlibEnv,
        stdlibEnv,
      );
      _moduleCache[identityUri] = module;
      return module;
    }

    // dart:core / dart:async are ambient.
    if (libName == 'core' || libName == 'async') {
      final module = LoadedModule(
        uri,
        _parseSource(uri, ''),
        globalEnvironment,
        globalEnvironment,
      );
      _moduleCache[identityUri] = module;
      return module;
    }

    // A `dart:` URI somebody bridged (e.g. `dart:ui`).
    if (_hasBridgedContentForUri(uriString)) return null;

    throw SourceCodeD4rtException("Dart library '$uriString' not supported.");
  }

  /// Loads a bridged library URI into its own [Environment], built once and
  /// cached.
  ///
  /// The env is built with show=null/hide=null so it holds everything the URI
  /// exports; the per-import filter is applied by the caller when it merges.
  /// Baking the filter into a cached env shared by every import of the URI
  /// would make the first importer's combinators decide what later ones see.
  /// Keyed by [identityUri]; see [_loadStdlibModule].
  LoadedModule _tryLoadBridgedModule(
    Uri uri,
    Uri identityUri,
    Set<String>? showNames,
    Set<String>? hideNames,
  ) {
    final uriString = uri.toString();
    Environment moduleEnv;
    if (_bridgedModuleEnvironments.containsKey(uriString)) {
      moduleEnv = _bridgedModuleEnvironments[uriString]!;
    } else {
      moduleEnv = Environment(enclosing: globalEnvironment);
      final pending = _beginAliasCollection();
      _registerBridgesForUriInto(uriString, null, null, moduleEnv);
      // GEN-107: merge the libraries this bridged library re-exports, as
      // tom_d4rt's and tom_d4rt_ast's loaders do.
      _mergeReExports(
        uriString,
        moduleEnv,
        null,
        null,
        <String, Set<String>?>{},
      );
      _retryPendingAliases(pending);
      _bridgedModuleEnvironments[uriString] = moduleEnv;
      Logger.debug(
        '[ModuleLoader] GEN-100: created per-module env for $uriString',
      );
    }
    final module = LoadedModule(
      uri,
      _parseSource(uri, ''),
      moduleEnv,
      moduleEnv,
    );
    _moduleCache[identityUri] = module;
    return module;
  }

  /// Checks if there are bridges registered for a specific URI.
  bool _hasBridgedContentForUri(String uriString) {
    for (final entry in bridgedEnumDefinitions) {
      if (entry.containsKey(uriString)) return true;
    }
    for (final entry in bridgedClases) {
      if (entry.containsKey(uriString)) return true;
    }
    for (final entry in libraryFunctions) {
      if (entry.containsKey(uriString)) return true;
    }
    for (final entry in libraryVariables) {
      if (entry.containsKey(uriString)) return true;
    }
    for (final entry in libraryGetters) {
      if (entry.containsKey(uriString)) return true;
    }
    for (final entry in librarySetters) {
      if (entry.containsKey(uriString)) return true;
    }
    for (final entry in bridgedExtensions) {
      if (entry.containsKey(uriString)) return true;
    }
    // A library whose bridges are only re-exports, class aliases or function
    // typedefs counts too: a pure export barrel (`export 'src/a.dart';`) is a
    // library a script imports like any other.
    final owner = d4rt;
    if (owner == null) return false;
    return (owner.libraryReExports[uriString]?.isNotEmpty ?? false) ||
        owner.classAliases.any((alias) => alias.library == uriString) ||
        owner.functionTypedefs.any((typedef) => typedef.library == uriString);
  }

  /// The deprecated library URIs this run's script imported, each warned
  /// about once.
  final Set<String> _warnedMovedLibraries = {};

  /// The library an import of [uri] loads: [uri] itself, or, for a library
  /// Flutter 3.50 moved into a standalone package ([movedLibraryUris]), the
  /// library that replaced it - when no bridge declares [uri] and a bridge
  /// declares the new URI. The first such import of each URI in a run warns
  /// through [D4rt.onWarning]. `ModuleContext.resolveMovedLibrary`, which
  /// the runtime's import visitor calls.
  @override
  Uri resolveMovedLibrary(Uri uri) {
    final oldUri = uri.toString();
    final newUri = movedLibraryUris[oldUri];
    if (newUri == null ||
        _hasBridgedContentForUri(oldUri) ||
        !_hasBridgedContentForUri(newUri)) {
      return uri;
    }
    if (_warnedMovedLibraries.add(oldUri)) {
      (d4rt?.onWarning ?? print)(movedLibraryWarning(oldUri, newUri));
    }
    return Uri.parse(newUri);
  }

  /// Merges, into [moduleEnv], the bridges of every library [sourceUri]
  /// re-exports (GEN-107, `D4rt.registerLibraryReExport`), transitively and
  /// under the combined `show` / `hide` filters. The port of tom_d4rt's
  /// `ModuleLoader._mergeReExports`: exec's loader registered each barrel's
  /// own content only, so a library reaching its names through a recorded
  /// re-export had none of them.
  ///
  /// [visitedShows] maps each visited URI to the broadest `show` it was
  /// merged with (null: everything), so a URI reached first through a narrow
  /// filter is merged again when a broader path arrives.
  void _mergeReExports(
    String sourceUri,
    Environment moduleEnv,
    Set<String>? outerShow,
    Set<String>? outerHide,
    Map<String, Set<String>?> visitedShows,
  ) {
    if (visitedShows.containsKey(sourceUri)) {
      final prevShow = visitedShows[sourceUri];
      if (prevShow == null) return;
      if (outerShow != null && outerShow.difference(prevShow).isEmpty) return;
      if (outerShow == null) {
        visitedShows[sourceUri] = null;
      } else {
        prevShow.addAll(outerShow);
      }
    } else {
      visitedShows[sourceUri] = outerShow != null ? Set.of(outerShow) : null;
    }

    final reExports = d4rt?.libraryReExports[sourceUri];
    if (reExports == null || reExports.isEmpty) return;

    for (final re in reExports) {
      final effectiveShow = _intersectShow(outerShow, re.show);
      final effectiveHide = _unionHide(outerHide, re.hide);

      final targetUri = Uri.parse(re.uri);
      if (targetUri.scheme == 'dart') {
        try {
          final stdlibModule = _loadStdlibModule(targetUri, targetUri);
          if (stdlibModule != null) {
            moduleEnv.importEnvironment(
              stdlibModule.exportedEnvironment,
              show: effectiveShow,
              hide: effectiveHide,
            );
          }
        } on SourceCodeD4rtException {
          // Re-export of an unsupported dart: library - ignored.
        }
      }

      _registerBridgesForUriInto(
        re.uri,
        effectiveShow,
        effectiveHide,
        moduleEnv,
      );
      _mergeReExports(
        re.uri,
        moduleEnv,
        effectiveShow,
        effectiveHide,
        visitedShows,
      );
    }
  }

  /// Intersection of two optional show-filters (null = show everything).
  Set<String>? _intersectShow(Set<String>? outer, Set<String>? inner) {
    if (outer == null) return inner;
    if (inner == null) return outer;
    return outer.intersection(inner);
  }

  /// Union of two optional hide-filters (null = hide nothing).
  Set<String>? _unionHide(Set<String>? outer, Set<String>? inner) {
    if (outer == null && inner == null) return null;
    return {...?outer, ...?inner};
  }

  /// Aliases whose target was not in their module environment yet, while a
  /// bridged module's environment is built; null outside a build. An alias's
  /// target may come from a library the module re-exports (`material.dart`'s
  /// `MaterialStateProperty` names `widgets.dart`'s `WidgetStateProperty`),
  /// and the aliases are registered before the re-exports are merged, so such
  /// an alias is retried after the merge ([_retryPendingAliases]).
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
  /// list that was being collected before.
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

  @override
  context.LoadedModule loadModule(
    Uri uri, {
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    return loadModuleInternal(
      uri,
      showNames: showNames,
      hideNames: hideNames,
    ).toContextLoadedModule();
  }

  /// Internal implementation that returns the full LoadedModule with environment.
  ///
  /// The real work lives in [_loadModuleInternal]; this wrapper only
  /// guarantees that a *failed* load drops its in-flight registration, so an
  /// abandoned partial is never handed out on a later execute.
  ///
  /// GitHub #9 — when the OUTERMOST load returns, what was handed to
  /// [deferUntilModulesLoaded] runs: by then every module of every import
  /// cycle has declared its names and every partial merge has been replayed.
  LoadedModule loadModuleInternal(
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
      module = _loadModuleInternal(
        uri,
        showNames: showNames,
        hideNames: hideNames,
      );
    } catch (_) {
      _inFlightModules.remove(_moduleIdentityUri(_canonicalizeModuleUri(uri)));
      if (--_loadDepth == 0) _deferredUntilLoaded.clear();
      rethrow;
    }
    if (--_loadDepth == 0) _runDeferredUntilLoaded();
    return module;
  }

  /// How many [loadModuleInternal] calls are on the stack.
  int _loadDepth = 0;

  /// Whether a module load is in progress, i.e. names a module declares may
  /// not be visible yet to a module of the same import cycle.
  @override
  bool get isLoadingModules => _loadDepth > 0;

  /// The work handed over by [deferUntilModulesLoaded], in order.
  final List<void Function()> _deferredUntilLoaded = [];

  /// Runs [resolve] once the outermost load returns, because it needs a name
  /// that is not declared yet (a supertype or type-parameter bound in a
  /// library still loading - an import cycle, or a barrel that has not reached
  /// the export declaring it). Returns false when no module load is in
  /// progress: then the name is genuinely undefined and the caller reports it.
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

  LoadedModule _loadModuleInternal(
    Uri uri, {
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    // Canonicalize filesystem module URIs to a single absolute spelling
    // so reads, the read-permission gate and nested import resolution all use
    // the same (grant-matching) form. No-op for non-filesystem URIs (`dart:`,
    // `package:`, unresolvable relative).
    uri = _canonicalizeModuleUri(uri);

    // The cache is keyed by the symlink-resolved identity so different
    // spellings of the same underlying file dedupe to one cached module and
    // load exactly once. Reads still use `uri` (the caller's spelling).
    final identityUri = _moduleIdentityUri(uri);

    // Check permissions for dangerous modules
    _checkModulePermissions(uri);

    // Save the current source URI for resolving relative exports of this module
    Uri? previousLibraryForRecursiveLoad = currentLibrary;
    currentLibrary = uri;
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Setting currentLibrary to: $uri (show: $showNames, hide: $hideNames)",
    );

    if (_moduleCache.containsKey(identityUri)) {
      Logger.debug(
        "[ModuleLoader loadModule for $uri] Module '${uri.toString()}' found in cache.",
      );
      // Restore the source URI before returning for parent calls
      currentLibrary = previousLibraryForRecursiveLoad;
      return _moduleCache[identityUri]!;
    }

    // A cycle: this module is already being loaded further up the
    // stack. Hand back its partial entry instead of recursing forever. The
    // partial's environments are the very objects the in-progress frame will
    // finish populating, and any merge taken from an incomplete export set is
    // replayed when that frame completes (see [_mergeFromModule]).
    final inFlightEntry = _inFlightModules[identityUri];
    if (inFlightEntry != null) {
      Logger.debug(
        "[ModuleLoader loadModule for $uri] Module '${uri.toString()}' is already in flight (circular import/export); returning partial module.",
      );
      currentLibrary = previousLibraryForRecursiveLoad;
      return inFlightEntry.partial;
    }
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Loading module: ${uri.toString()}",
    );
    // GEN-100 — resolve stdlib and bridged modules, each into its own
    // Environment, BEFORE falling through to source. The order is stdlib ->
    // bridged -> source, and it is a sequence a reader can see rather than
    // whatever the early returns inside `_fetchModuleSource` happen to do.
    if (uri.scheme == 'dart') {
      final stdlibModule = _loadStdlibModule(uri, identityUri);
      if (stdlibModule != null) {
        currentLibrary = previousLibraryForRecursiveLoad;
        return stdlibModule;
      }
      // A bridged `dart:` URI falls through to the bridged branch.
    }
    if (_hasBridgedContentForUri(uri.toString())) {
      final bridgedModule = _tryLoadBridgedModule(
        uri,
        identityUri,
        showNames,
        hideNames,
      );
      currentLibrary = previousLibraryForRecursiveLoad;
      return bridgedModule;
    }

    String sourceCode = _fetchModuleSource(uri);
    final SCompilationUnit libraryAst = _parseSource(uri, sourceCode);
    _locatableUnits[uri.toString()] = libraryAst;
    _locatableTexts[uri.toString()] = sourceCode;
    // GitHub #21: a part is not a library, and a library's parts are part of
    // it.
    SCompilationUnit ast = libraryUnit(uri, libraryAst);

    Environment moduleEnvironment = Environment(enclosing: globalEnvironment);
    // Must also enclose globalEnvironment. Created here rather than
    // just before the export directives so the partial module published below
    // carries the SAME Environment instance that later receives this module's
    // local declarations; a cyclic importer therefore holds a live reference.
    Environment exportedEnvironment = Environment(enclosing: globalEnvironment);

    // Publish the partial module BEFORE walking any directive, so a
    // cycle back to this URI terminates. Circular imports and exports are legal
    // Dart and must load; we support the cycle rather than rejecting it.
    final inFlight = _InFlightModule(
      LoadedModule(uri, ast, moduleEnvironment, exportedEnvironment),
    );
    _inFlightModules[identityUri] = inFlight;

    // Bug-72 FIX: Process import directives BEFORE declarations
    // This ensures imported classes/mixins are available when class declarations are visited
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Processing import directives first...",
    );
    for (final directive in ast.directives) {
      if (directive is SImportDirective) {
        final importedUriString = (directive.uri is SSimpleStringLiteral)
            ? (directive.uri as SSimpleStringLiteral).value
            : null;
        if (importedUriString == null) {
          Logger.warn(
            "[ModuleLoader loadModule for $uri] Import directive with null URI string in ${uri.toString()}",
          );
          continue;
        }
        try {
          // Resolve relative to the current module's URI; a moved library's
          // old URI names the library that replaced it.
          Uri resolvedImportUri = resolveMovedLibrary(
            uri.resolve(importedUriString),
          );
          Logger.debug(
            "[ModuleLoader loadModule for $uri]   Importing from ${uri.toString()}: URI '$importedUriString', resolved to '${resolvedImportUri.toString()}'",
          );
          LoadedModule importedModule = loadModuleInternal(
            resolvedImportUri,
          ); // Recursive call - this will check permissions

          // Get the show/hide combinators and prefix
          Set<String>? showNames;
          Set<String>? hideNames;
          String? prefix = directive.prefix?.name;

          for (final combinator in directive.combinators) {
            if (combinator is SShowCombinator) {
              showNames ??= {};
              showNames.addAll(combinator.shownNames.map((id) => id.name));
              Logger.debug(
                "[ModuleLoader loadModule for $uri]   Import combinator: show ${combinator.shownNames.map((id) => id.name).join(', ')}",
              );
            } else if (combinator is SHideCombinator) {
              hideNames ??= {};
              hideNames.addAll(combinator.hiddenNames.map((id) => id.name));
              Logger.debug(
                "[ModuleLoader loadModule for $uri]   Import combinator: hide ${combinator.hiddenNames.map((id) => id.name).join(', ')}",
              );
            }
          }

          // Import the environment of the imported module into the current module environment
          if (prefix != null) {
            // For prefixed imports, create a filtered environment and define it
            // with the prefix. `shallowCopyFiltered` snapshots, so a cyclic
            // import needs the same deferred replay as the plain case.
            _mergeFromModule(importedModule, () {
              Environment prefixedEnv = importedModule.exportedEnvironment
                  .shallowCopyFiltered(
                    showNames: showNames,
                    hideNames: hideNames,
                  );
              // `import ... deferred as z` in a loaded library.
              if (directive.isDeferred) prefixedEnv.markDeferred(prefix);
              moduleEnvironment.definePrefixedImport(prefix, prefixedEnv);
            });
            Logger.debug(
              "[ModuleLoader loadModule for $uri]   Successfully defined prefixed import '$prefix' from ${resolvedImportUri.toString()} into ${uri.toString()} (show: ${showNames?.join(", ")}, hide: ${hideNames?.join(", ")}).",
            );
          } else {
            // For regular imports, import directly into the module environment
            _mergeFromModule(
              importedModule,
              () => moduleEnvironment.importEnvironment(
                importedModule.exportedEnvironment,
                show: showNames,
                hide: hideNames,
              ),
            );
            // What an ambiguity is judged against. The
            // surface is read when a lookup needs it, so a cyclic import that
            // is still loading is seen whole by then.
            moduleEnvironment.recordUnprefixedImport(
              resolvedImportUri.toString(),
              importedModule.exportedEnvironment,
              show: showNames,
              hide: hideNames,
            );
            Logger.debug(
              "[ModuleLoader loadModule for $uri]   Successfully imported environment from ${resolvedImportUri.toString()} into ${uri.toString()} (show: ${showNames?.join(", ")}, hide: ${hideNames?.join(", ")}).",
            );
          }
        } catch (e, s) {
          Logger.error(
            "[ModuleLoader loadModule for $uri] Error processing import directive for '$importedUriString' from ${uri.toString()}: $e\nStackTrace: $s",
          );
          // The log line above has the owner/target context; the
          // exception the caller actually sees did not. Attach it there too.
          if (e is D4rtException) {
            throw wrapDirectiveError(
              'import',
              uri,
              uri.resolve(importedUriString),
              e,
            );
          }
          rethrow;
        }
      }
    }
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Finished processing import directives.",
    );

    DeclarationVisitor declarationVisitor = DeclarationVisitor(
      moduleEnvironment,
    );
    // Only declarations are visited to populate the local environment
    for (var declaration in ast.declarations) {
      declaration.accept(declarationVisitor);
    }

    // Interpretation of top-level initializers
    // Create an InterpreterVisitor for this specific module.
    // It will use moduleEnvironment to resolve types and execute initializers.
    // The moduleLoader is passed for potentially resolved imports by initializers (less common).
    InterpreterVisitor moduleInterpreter = InterpreterVisitor(
      globalEnvironment:
          moduleEnvironment, // Important: use the module's local environment as base
      moduleContext: this, // Pass the current loader as ModuleContext
      initialLibrary: uri, // The URI of the module being interpreted
    );

    Logger.debug(
      "[ModuleLoader loadModule for $uri] Executing InterpreterVisitor pass for initializers...",
    );

    // First, process enum declarations to populate enum values
    // This must happen before top-level variable declarations in case
    // const variables reference enum values
    for (final declaration in ast.declarations) {
      if (declaration is SEnumDeclaration) {
        declaration.accept(moduleInterpreter);
      }
    }

    // Process class and mixin declarations to populate their members (methods, constructors, etc.)
    // The DeclarationVisitor only creates placeholders with empty constructor maps.
    // Bug-59: Without this, imported classes have no constructors available!
    //
    // Mirrors AstModuleLoader: static-field initializers are
    // deferred until EVERY class and mixin is populated, so a `static final`
    // list that constructs a class declared later in the module does not fail
    // with "does not have an unnamed constructor".
    moduleInterpreter.deferStaticFieldInits = true;
    try {
      for (final declaration in ast.declarations) {
        if (declaration is SClassDeclaration ||
            declaration is SMixinDeclaration) {
          declaration.accept(moduleInterpreter);
        }
      }
    } finally {
      moduleInterpreter.deferStaticFieldInits = false;
    }
    moduleInterpreter.runDeferredStaticInitializers();

    // Process function declarations to populate interpreted functions properly
    for (final declaration in ast.declarations) {
      if (declaration is SFunctionDeclaration) {
        declaration.accept(moduleInterpreter);
      }
    }

    // Bug-91: Process extension declarations to populate extension methods
    // Extensions need to be processed by the interpreter to be available for imported modules
    for (final declaration in ast.declarations) {
      if (declaration is SExtensionDeclaration) {
        declaration.accept(moduleInterpreter);
      }
    }

    // Mirrors AstModuleLoader: extension type declarations.
    // Without this pass an imported extension type's wrapper is never
    // registered, and its importer sees "Undefined variable".
    for (final declaration in ast.declarations) {
      if (declaration is SExtensionTypeDeclaration) {
        declaration.accept(moduleInterpreter);
      }
    }

    // Then process top-level variable declarations
    for (final declaration in ast.declarations) {
      // We only care about the evaluation of STopLevelVariableDeclaration for their initializers.
      if (declaration is STopLevelVariableDeclaration) {
        declaration.accept(moduleInterpreter);
      }
    }
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Finished InterpreterVisitor pass for initializers.",
    );

    // PREPARATION OF THE EXPORTED ENVIRONMENT
    // `exportedEnvironment` was created up-front so cyclic importers
    // hold a live reference; here it finally receives this module's own
    // declarations, now that moduleEnvironment holds their initialized values.
    // ONLY this module's own declarations. moduleEnvironment
    // also holds everything the module IMPORTED, and merging all of it
    // re-exported every import: with main -> a -> b, main could call a name
    // only b declares, which Dart rejects. What a module re-exports is what
    // its `export` directives name, merged below.
    // GitHub #32: without the module's unnamed extensions - an
    // unnamed extension is visible only in its own library.
    exportedEnvironment.importEnvironment(
      moduleEnvironment,
      show: _exportableNames(ast),
      unnamedExtensions: false,
    );
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Initialized exportedEnvironment with local declarations (post-initialization).",
    );

    // Process the export directives of this module to populate its exportedEnvironment
    // Must be done before caching to avoid recursion problems if A exports B and B exports A.
    // The cache is checked at the beginning of the function.
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Processing export directives for ${uri.toString()}...",
    );
    for (final directive in ast.directives) {
      if (directive is SExportDirective) {
        final exportedUriString = (directive.uri is SSimpleStringLiteral)
            ? (directive.uri as SSimpleStringLiteral).value
            : null;
        if (exportedUriString == null) {
          Logger.warn(
            "[ModuleLoader loadModule for $uri] Export directive with null URI string in ${uri.toString()}",
          );
          continue;
        }
        try {
          Uri resolvedExportUri = uri.resolve(
            exportedUriString,
          ); // Resolve relative to the current module's URI
          Logger.debug(
            "[ModuleLoader loadModule for $uri]   Exporting from ${uri.toString()}: URI '$exportedUriString', resolved to '${resolvedExportUri.toString()}'",
          );
          LoadedModule subModule = loadModuleInternal(
            resolvedExportUri,
          ); // Recursive call

          // Get the show/hide combinators
          Set<String>? showNames;
          Set<String>? hideNames;

          for (final combinator in directive.combinators) {
            if (combinator is SShowCombinator) {
              showNames ??= {}; // Initialize if it's the first show combinator
              showNames.addAll(
                combinator.shownNames.map((id) => id.name),
              ); // Use id.name
              Logger.debug(
                "[ModuleLoader loadModule for $uri]   Export combinator: show ${combinator.shownNames.map((id) => id.name).join(', ')}",
              );
            } else if (combinator is SHideCombinator) {
              hideNames ??= {}; // Initialize if it's the first hide combinator
              hideNames.addAll(
                combinator.hiddenNames.map((id) => id.name),
              ); // Use id.name
              Logger.debug(
                "[ModuleLoader loadModule for $uri]   Export combinator: hide ${combinator.hiddenNames.map((id) => id.name).join(', ')}",
              );
            }
          }

          // Import the environment of the sub-module by applying the show/hide filters.
          // Cluster EXPORT (I-MISC-40/41): pass errorOnConflict: true so that a
          // library that re-publishes two different definitions of the same
          // name (local vs re-export, or two re-exports) raises immediately
          // instead of silently overwriting.
          _mergeFromModule(
            subModule,
            () => exportedEnvironment.importEnvironment(
              subModule.exportedEnvironment,
              show: showNames,
              hide: hideNames,
              errorOnConflict: true,
            ),
          );
          Logger.debug(
            "[ModuleLoader loadModule for $uri]   Successfully merged exported environment from ${resolvedExportUri.toString()} into ${uri.toString()} (show: ${showNames?.join(", ")}, hide: ${hideNames?.join(", ")}).",
          );
        } catch (e, s) {
          Logger.error(
            "[ModuleLoader loadModule for $uri] Error processing export directive for '$exportedUriString' from ${uri.toString()}: $e\nStackTrace: $s",
          );
          // See the import branch. Barrels are where this matters
          // most: the failing barrel is rarely the file the user was editing.
          if (e is D4rtException) {
            throw wrapDirectiveError(
              'export',
              uri,
              uri.resolve(exportedUriString),
              e,
            );
          }
          rethrow;
        }
      }
      // Note: SImportDirective is now processed earlier, before declarations
    }
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Finished processing export directives for ${uri.toString()}.",
    );

    try {
      final testGetSymbol = moduleEnvironment.get('getMessage');
      Logger.debug(
        "[ModuleLoader loadModule for $uri] Test get 'getMessage' from module env for $uri: SUCCESS, value: ${testGetSymbol?.runtimeType}",
      );
    } catch (e) {
      // Silently ignore if not found
    }

    // Reuse the very instance the cyclic importers were handed, so
    // every reference to this module (partial or final) is the same object.
    final loadedModule = inFlight.partial;
    _moduleCache[identityUri] = loadedModule;
    _inFlightModules.remove(identityUri);

    // This module's exports are complete now, so replay every merge
    // that was taken from it while it was still incomplete. Replays are
    // idempotent: `importEnvironment` skips names already bound to the
    // identical value.
    for (final replay in inFlight.deferredMerges) {
      replay();
    }
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Module '${uri.toString()}' chargé et mis en cache.",
    );

    // Restore the source URI before returning
    currentLibrary = previousLibraryForRecursiveLoad;
    Logger.debug(
      "[ModuleLoader loadModule for $uri] Restored currentLibrary to: $currentLibrary",
    );
    return loadedModule;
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

  /// Helper to check if a name should be registered based on show/hide filters.
  bool _shouldRegisterName(
    String name, {
    Set<String>? showNames,
    Set<String>? hideNames,
  }) {
    // If hideNames is specified and contains this name, skip it
    if (hideNames != null && hideNames.contains(name)) {
      return false;
    }
    // If showNames is specified, only include if the name is in the list
    if (showNames != null && !showNames.contains(name)) {
      return false;
    }
    return true;
  }

  /// Reads a module's source text. Nothing else.
  ///
  /// GEN-100 — stdlib and bridged URIs are resolved by [_loadStdlibModule]
  /// and [_tryLoadBridgedModule] BEFORE this is called, so by the time a URI
  /// arrives here it is either preloaded, on disk, or an error. It performs no
  /// bridge registration: as a side effect here, behind the preloaded-sources
  /// check, `'test:beep': ''` would win and the bridged names would never be
  /// registered (`Undefined variable: Beep`). Resolution order is a visible
  /// sequence in [_loadModuleInternal] rather than the order of early returns
  /// here.
  String _fetchModuleSource(Uri uri) {
    final uriString = uri.toString();
    Logger.debug("[ModuleLoader] Fetching source for: $uriString");

    // The preloaded sources. No bridge check is needed: a URI with
    // bridged content never reaches this function.
    if (sources.containsKey(uriString)) {
      Logger.debug("[ModuleLoader] Source found for $uriString in sources.");
      return sources[uriString]!;
    }

    // As in tom_d4rt: when filesystem imports are enabled, a URI not in the
    // preloaded sources may be read off disk. Relative URIs resolve against
    // basePath; `file:` URIs read directly. Every on-disk read is gated by a
    // per-read FilesystemPermission check, which throws before any bytes are
    // read. The stdlib branch runs earlier, in [_loadModuleInternal], so a
    // `dart:` URI never reaches here.
    if (allowFileSystemImports) {
      final fileUri = _resolveFileSystemUri(uri);
      if (fileUri != null) {
        final file = File.fromUri(fileUri);
        if (file.existsSync()) {
          _checkFileSystemSourceReadPermission(fileUri);
          Logger.debug(
            "[ModuleLoader] Source loaded from filesystem for $fileUri.",
          );
          return file.readAsStringSync();
        }
        Logger.debug(
          "[ModuleLoader] Filesystem import enabled, but no file found at "
          "${file.absolute.path}.",
        );
      }
    }

    // Neither preloaded nor on disk. A `dart:` URI that is neither a known
    // stdlib library nor bridged was already rejected by [_loadStdlibModule].
    Logger.error(
      "[ModuleLoader] Source not preloaded and not a recognized Dart standard library for URI: $uriString",
    );
    // The reason a module could not be loaded decides the
    // message: a filesystem candidate reports either the disabled flag or the
    // path the loader looked at, a `package:` URI gets package-specific
    // guidance, and only the genuine leftovers get the generic stdlib tail.
    throw _missingModuleSourceError(uri);
  }

  /// Registers every bridged definition for [uriString] into
  /// [targetEnvironment], and reports whether the URI had any.
  ///
  /// Lifted out of `_fetchModuleSource`, which registered into
  /// `globalEnvironment` as a side effect of being asked for source text.
  /// The target is a parameter now, which is what lets a bridged URI own a
  /// module environment instead of leaking its names to every other module.
  /// Lookups still reach the global scope: a module env encloses it.
  bool _registerBridgesForUriInto(
    String uriString,
    Set<String>? showNames,
    Set<String>? hideNames,
    Environment targetEnvironment,
  ) {
    // Check if this URI has any bridged types or library-scoped globals registered
    final hasBridgedContent =
        bridgedClases.isNotEmpty ||
        bridgedEnumDefinitions.isNotEmpty ||
        libraryFunctions.isNotEmpty ||
        libraryVariables.isNotEmpty ||
        libraryGetters.isNotEmpty ||
        librarySetters.isNotEmpty ||
        bridgedExtensions.isNotEmpty;

    if (hasBridgedContent) {
      // Track if this specific URI has any content registered
      bool hasContentForUri = false;
      final registrationErrors = <String>[];

      // Which names this call has registered, and from which canonical source
      // library (not the import barrel), so a re-export of one declaration is
      // registered once. These are per call, i.e. per module env. Kept on
      // the loader they would outlive the env they describe: a second barrel
      // re-exporting a declaration would find it "already registered" and
      // skip it, so its own module env would never get it and a library
      // importing only that barrel would read `Undefined variable`. tom_d4rt's
      // per-module registration has no such skip either.
      final registeredFunctions = <String, String>{};
      final registeredVariables = <String, String>{};
      final registeredGetters = <String, String>{};
      final registeredSetters = <String, String>{};
      final registeredClasses = <String, String>{};
      final registeredEnums = <String, String>{};
      final registeredExtensions = <String, String>{};

      for (var bridgedEnumDefinition in bridgedEnumDefinitions) {
        if (bridgedEnumDefinition.containsKey(uriString)) {
          hasContentForUri = true;
          final libEnum = bridgedEnumDefinition[uriString]!;
          final definition = libEnum.enumDefinition;
          final enumName = definition.name;

          // Check show/hide filters
          if (!_shouldRegisterName(
            enumName,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            Logger.debug(
              " [execute] Skipping enum '$enumName' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libEnum.sourceUri ?? uriString;

          if (registeredEnums.containsKey(enumName)) {
            final existingSourceUri = registeredEnums[enumName]!;
            if (existingSourceUri == sourceUri) {
              // Same enum from same canonical source - silently skip (re-export case)
              Logger.debug(
                " [execute] Skipping duplicate enum '$enumName' from same source: $sourceUri",
              );
              continue;
            }
            // Two libraries registering an enum of one name is not
            // an error here, as it is not for classes (B2 below) and not in
            // tom_d4rt's per-module registration. Flutter's bridge files
            // register WidgetState from three libraries; refusing the second
            // made a script importing two of them fail to load. Each library
            // gets its own module env, so register this one too, with its
            // source, and let the environment decide: one native enum is one
            // type, two enums from two packages leave the bare
            // name ambiguous.
            Logger.debug(
              " [execute] Same-name enum '$enumName' from a different "
              "source ($existingSourceUri vs $sourceUri); registering both.",
            );
          }

          registeredEnums[enumName] = sourceUri;

          try {
            final bridgedEnum = definition.buildBridgedEnum();
            targetEnvironment.defineBridgedEnum(
              bridgedEnum,
              sourceUri: sourceUri,
            );
            Logger.debug(
              " [execute] Registered bridged enum: $enumName from $sourceUri",
            );
          } catch (e) {
            Logger.error("registering bridged enum '$enumName': $e");
            registrationErrors.add(
              "Failed to register bridged enum '$enumName': $e",
            );
          }
        }
      }

      for (var bridgedClass in bridgedClases) {
        if (bridgedClass.containsKey(uriString)) {
          hasContentForUri = true;
          final libClass = bridgedClass[uriString]!;
          final className = libClass.name;

          // Check show/hide filters
          if (!_shouldRegisterName(
            className,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            Logger.debug(
              " [execute] Skipping class '$className' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libClass.sourceUri ?? uriString;

          if (registeredClasses.containsKey(className)) {
            final existingSourceUri = registeredClasses[className]!;
            if (existingSourceUri == sourceUri) {
              // Same class from same canonical source - silently skip (re-export case)
              Logger.debug(
                " [execute] Skipping duplicate class '$className' from same source: $sourceUri",
              );
              continue;
            }
            // B2 MarkdownParser clash: two different libraries declare a
            // same-name bridge. Do NOT error here — register this one too and
            // let the environment decide. Two package peers leave the bare
            // name with no winner and `Environment.lookup` rejects it, while a
            // platform declaration losing to a package one is silent; either
            // way both classes stay reachable as `<package>.Foo`.
            Logger.debug(
              " [execute] Same-name class '$className' from a different "
              "source ($existingSourceUri vs $sourceUri); registering both "
              "with shadow fallback.",
            );
          }

          registeredClasses[className] = sourceUri;

          try {
            // Step #17 — transfer the deferred thunk (build on first resolve).
            // `sourceUri` is what makes two same-named bridges distinguishable:
            // without it the environment cannot derive a package qualifier for
            // either candidate, so it falls back to last-registration-wins and
            // binds the bare name to a class the script never named.
            targetEnvironment.defineBridgeLazy(
              libClass.name,
              libClass.nativeType,
              libClass.thunk,
              sourceUri: sourceUri,
            );
            Logger.debug(
              " [execute] Registered bridged class: $className from $sourceUri",
            );
          } catch (e) {
            Logger.error("registering bridged class '$className': $e");
            registrationErrors.add(
              "Failed to register bridged class '$className': $e",
            );
          }
        }
      }

      // GEN-078: class aliases (e.g. MaterialStateProperty → WidgetStateProperty),
      // mirroring tom_d4rt's loader. This copy never registered them,
      // so no bridged alias — class or enum — resolved in exec.
      if (d4rt != null) {
        for (final alias in d4rt!.classAliases) {
          if (alias.library != uriString) continue;
          if (!_shouldRegisterName(
            alias.aliasName,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            continue;
          }
          try {
            _defineAlias(targetEnvironment, alias.aliasName, alias.targetName);
            Logger.debug(
              ' [execute] Registered alias: ${alias.aliasName} → ${alias.targetName} from $uriString',
            );
          } catch (e) {
            Logger.error(
              "registering alias '${alias.aliasName}' into module env: $e",
            );
          }
        }
        // GEN-079: function typedefs as BridgedClass(nativeType: Function),
        // mirroring tom_d4rt's loader. This copy never registered them, so a
        // bridged typedef (`GestureTapCallback`) was undefined in exec
        // wherever a script named it: `is`, a type argument (GEN-144).
        for (final typedef in d4rt!.functionTypedefs) {
          if (typedef.library != uriString) continue;
          if (!_shouldRegisterName(
            typedef.name,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            continue;
          }
          try {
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
            Logger.debug(
              ' [execute] Registered function typedef: ${typedef.name} from $uriString',
            );
          } catch (e) {
            Logger.error(
              "registering function typedef '${typedef.name}' into module env: $e",
            );
          }
        }
      }

      // Register library-scoped functions for this import
      for (var entry in libraryFunctions) {
        if (entry.containsKey(uriString)) {
          hasContentForUri = true;
          final libFunc = entry[uriString]!;
          final nativeFunc = libFunc.function;
          final funcName = nativeFunc.name;

          // Check show/hide filters first
          if (!_shouldRegisterName(
            funcName,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            Logger.debug(
              " [execute] Skipping function '$funcName' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libFunc.sourceUri ?? uriString;

          // Check for duplicate registration
          if (registeredFunctions.containsKey(funcName)) {
            final existingSourceUri = registeredFunctions[funcName]!;
            if (existingSourceUri == sourceUri) {
              // Same function from same canonical source - silently skip (re-export case)
              Logger.debug(
                " [execute] Skipping duplicate function '$funcName' from same source: $sourceUri",
              );
              continue;
            } else {
              // Different source - this is an actual duplicate, error
              registrationErrors.add(
                "Duplicate function '$funcName' exists from source '$existingSourceUri' and source '$sourceUri'. "
                "Use import show/hide clauses to resolve the conflict.",
              );
              continue;
            }
          }

          try {
            targetEnvironment.define(funcName, nativeFunc);
            registeredFunctions[funcName] = sourceUri;
            Logger.debug(
              " [execute] Registered library function: $funcName from $sourceUri",
            );
          } catch (e) {
            Logger.error("registering library function '$funcName': $e");
            registrationErrors.add(
              "Failed to register function '$funcName': $e",
            );
          }
        }
      }

      // Register library-scoped variables for this import
      for (var entry in libraryVariables) {
        if (entry.containsKey(uriString)) {
          hasContentForUri = true;
          final libVar = entry[uriString]!;
          final varName = libVar.name;

          // Check show/hide filters first
          if (!_shouldRegisterName(
            varName,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            Logger.debug(
              " [execute] Skipping variable '$varName' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libVar.sourceUri ?? uriString;

          // Check for duplicate registration
          if (registeredVariables.containsKey(varName)) {
            final existingSourceUri = registeredVariables[varName]!;
            if (existingSourceUri == sourceUri) {
              // Same variable from same canonical source - silently skip (re-export case)
              Logger.debug(
                " [execute] Skipping duplicate variable '$varName' from same source: $sourceUri",
              );
              continue;
            } else {
              // Different source - this is an actual duplicate, error
              registrationErrors.add(
                "Duplicate variable '$varName' exists from source '$existingSourceUri' and source '$sourceUri'. "
                "Use import show/hide clauses to resolve the conflict.",
              );
              continue;
            }
          }

          try {
            targetEnvironment.define(varName, libVar.value);
            registeredVariables[varName] = sourceUri;
            Logger.debug(
              " [execute] Registered library variable: $varName from $sourceUri",
            );
          } catch (e) {
            Logger.error("registering library variable '$varName': $e");
            registrationErrors.add(
              "Failed to register variable '$varName': $e",
            );
          }
        }
      }

      // Register library-scoped getters for this import
      for (var entry in libraryGetters) {
        if (entry.containsKey(uriString)) {
          hasContentForUri = true;
          final libGetter = entry[uriString]!;
          final getterName = libGetter.name;

          // Check show/hide filters first
          if (!_shouldRegisterName(
            getterName,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            Logger.debug(
              " [execute] Skipping getter '$getterName' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libGetter.sourceUri ?? uriString;

          // Check for duplicate registration
          if (registeredGetters.containsKey(getterName)) {
            final existingSourceUri = registeredGetters[getterName]!;
            if (existingSourceUri == sourceUri) {
              // Same getter from same canonical source - silently skip (re-export case)
              Logger.debug(
                " [execute] Skipping duplicate getter '$getterName' from same source: $sourceUri",
              );
              continue;
            } else {
              // Different source - this is an actual duplicate, error
              registrationErrors.add(
                "Duplicate getter '$getterName' exists from source '$existingSourceUri' and source '$sourceUri'. "
                "Use import show/hide clauses to resolve the conflict.",
              );
              continue;
            }
          }

          try {
            targetEnvironment.define(
              getterName,
              GlobalGetter(libGetter.getter),
            );
            registeredGetters[getterName] = sourceUri;
            Logger.debug(
              " [execute] Registered library getter: $getterName from $sourceUri",
            );
          } catch (e) {
            Logger.error("registering library getter '$getterName': $e");
            registrationErrors.add(
              "Failed to register getter '$getterName': $e",
            );
          }
        }
      }

      // Register library-scoped setters for this import
      // Setters update existing GlobalGetters to include setter support
      for (var entry in librarySetters) {
        if (entry.containsKey(uriString)) {
          hasContentForUri = true;
          final libSetter = entry[uriString]!;
          final setterName = libSetter.name;

          // Check show/hide filters first
          if (!_shouldRegisterName(
            setterName,
            showNames: showNames,
            hideNames: hideNames,
          )) {
            Logger.debug(
              " [execute] Skipping setter '$setterName' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libSetter.sourceUri ?? uriString;

          // Check for duplicate registration
          if (registeredSetters.containsKey(setterName)) {
            final existingSourceUri = registeredSetters[setterName]!;
            if (existingSourceUri == sourceUri) {
              // Same setter from same canonical source - silently skip (re-export case)
              Logger.debug(
                " [execute] Skipping duplicate setter '$setterName' from same source: $sourceUri",
              );
              continue;
            } else {
              // Different source - this is an actual duplicate, error
              registrationErrors.add(
                "Duplicate setter '$setterName' exists from source '$existingSourceUri' and source '$sourceUri'. "
                "Use import show/hide clauses to resolve the conflict.",
              );
              continue;
            }
          }

          try {
            // Find the corresponding getter and update it to include the setter
            final existingValue = targetEnvironment.getRawValueIfDefined(
              setterName,
            );
            if (existingValue is GlobalGetter) {
              // Replace GlobalGetter with one that includes the setter
              targetEnvironment.define(
                setterName,
                GlobalGetter(existingValue.getter, setter: libSetter.setter),
              );
              Logger.debug(
                " [execute] Added setter to existing getter: $setterName from $sourceUri",
              );
            } else {
              // No getter yet - create a GlobalGetter that only has a setter
              // This allows assignment to work, but reading will return null
              Logger.warn(
                " [execute] Setter '$setterName' registered without corresponding getter",
              );
              targetEnvironment.define(
                setterName,
                GlobalGetter(
                  () => null, // No getter - reading returns null
                  setter: libSetter.setter,
                ),
              );
            }
            registeredSetters[setterName] = sourceUri;
            Logger.debug(
              " [execute] Registered library setter: $setterName from $sourceUri",
            );
          } catch (e) {
            Logger.error("registering library setter '$setterName': $e");
            registrationErrors.add(
              "Failed to register setter '$setterName': $e",
            );
          }
        }
      }

      // Register bridged extensions for this import
      for (var entry in bridgedExtensions) {
        if (entry.containsKey(uriString)) {
          hasContentForUri = true;
          final libExt = entry[uriString]!;
          final definition = libExt.extensionDefinition;
          final extName = definition.name ?? '<unnamed>';

          // Named extensions are subject to show/hide filters;
          // unnamed extensions are always registered since they cannot be hidden by name.
          if (definition.name != null &&
              !_shouldRegisterName(
                definition.name!,
                showNames: showNames,
                hideNames: hideNames,
              )) {
            Logger.debug(
              " [execute] Skipping extension '$extName' due to show/hide filter",
            );
            continue;
          }

          // Use sourceUri for deduplication if available, otherwise fall back to import URI
          final sourceUri = libExt.sourceUri ?? uriString;

          // Use a deduplication key that combines name + onType to allow
          // extensions with different target types but same name.
          final deduplicationKey = '$extName@${definition.onTypeName}';

          if (registeredExtensions.containsKey(deduplicationKey)) {
            final existingSourceUri = registeredExtensions[deduplicationKey]!;
            if (existingSourceUri == sourceUri) {
              Logger.debug(
                " [execute] Skipping duplicate extension '$extName on ${definition.onTypeName}' from same source: $sourceUri",
              );
              continue;
            } else {
              registrationErrors.add(
                "Duplicate extension '$extName on ${definition.onTypeName}' exists from source '$existingSourceUri' and source '$sourceUri'.",
              );
              continue;
            }
          }

          registeredExtensions[deduplicationKey] = sourceUri;

          try {
            // Resolve the onType from the environment.
            //
            // `lookup`, not `get`: this probe misses by design whenever the
            // importing script does not also import the on-type's own library
            // (the `_resolveTypeForExtension` fallback below is what handles
            // that case). The throwing `get` turned every such routine miss
            // into a reported `Undefined variable` error that nothing ever
            // revoked, so a host collecting reported errors as its pass/fail
            // signal — the REPL in `-test` mode — failed runs in which nothing
            // went wrong.
            final typeObj = targetEnvironment.lookup(definition.onTypeName);
            var onType = typeObj is RuntimeType ? typeObj : null;

            // GEN-056 FIX: If the type isn't found in the environment, try
            // resolving it from registered bridge classes and stdlib modules.
            // This handles cases where a bridge extension targets a type from
            // a different package or stdlib (e.g., PlatformEx on Platform from
            // dart:io) that hasn't been explicitly imported by the script.
            onType ??= _resolveTypeForExtension(definition.onTypeName);

            if (onType == null) {
              // Cross-sync with tom_d4rt/lib/src/module_loader.dart:409-413:
              // in normal execute() mode an unresolved on-type is a
              // non-fatal skip — a bridge package may declare an extension
              // (e.g., DCli's DigestHelper on crypto.Digest) whose on-type
              // is never bridged because no consumer script uses it. The
              // analyzer-based runtime warns and continues; this path
              // matches that behaviour.
              //
              // In validate mode (collectRegistrationErrors == true) the
              // caller is `D4rt.validateRegistrations()` which is
              // expected to surface every unresolved registration —
              // including unresolved on-types — to the test/IDE. There
              // we still record the error so it ends up in the returned
              // list (and only the returned list — collectRegistrationErrors
              // also suppresses the throw below).
              Logger.warn(
                " [execute] Could not resolve type '${definition.onTypeName}' for extension '$extName'. "
                "Extension will not be registered.",
              );
              if (collectRegistrationErrors) {
                registrationErrors.add(
                  "Could not resolve type '${definition.onTypeName}' for extension '$extName'.",
                );
              }
              continue;
            }

            final interpretedExt = definition.buildInterpretedExtension(onType);

            // Named extensions are defined by name; unnamed are added as unnamed extensions
            if (definition.name != null) {
              targetEnvironment.define(definition.name!, interpretedExt);
              Logger.debug(
                " [execute] Registered named bridged extension: ${definition.name} on ${definition.onTypeName} from $sourceUri",
              );
            } else {
              targetEnvironment.addUnnamedExtension(interpretedExt);
              Logger.debug(
                " [execute] Registered unnamed bridged extension on ${definition.onTypeName} from $sourceUri",
              );
            }
          } catch (e) {
            Logger.error("registering bridged extension '$extName': $e");
            registrationErrors.add(
              "Failed to register extension '$extName': $e",
            );
          }
        }
      }

      if (registrationErrors.isNotEmpty) {
        if (collectRegistrationErrors) {
          // Accumulate errors instead of throwing — allows collecting all errors
          accumulatedRegistrationErrors.addAll(registrationErrors);
        } else {
          final errorList = registrationErrors.map((e) => '- $e').join('\n');
          throw RuntimeD4rtException(
            'Errors during bridge registration:\n$errorList',
          );
        }
      }

      return hasContentForUri;
    }
    return false;
  }

  /// GEN-056 FIX: Resolve a RuntimeType for an extension's on-type by
  /// searching registered bridge classes and auto-loading stdlib modules.
  ///
  /// This handles cases where:
  /// 1. An extension targets a type from another bridge package that may
  ///    already be registered (e.g., MyClassExt on MyClass from pkg_a)
  /// 2. An extension targets a stdlib type (e.g., PlatformEx on Platform
  ///    from dart:io) that hasn't been explicitly imported by the script
  ///
  /// Returns the RuntimeType if found, or null if the type cannot be resolved.
  RuntimeType? _resolveTypeForExtension(String typeName) {
    // Fallback 1: Search all registered BridgedClass definitions.
    // These are bridge classes registered with the interpreter (via
    // registerBridgedClass) that may not yet be loaded into the environment.
    for (final classMap in bridgedClases) {
      for (final libClass in classMap.values) {
        // Step #17 — compare by name without forcing a build; only the matched
        // class is materialized (it is genuinely being resolved here).
        if (libClass.name == typeName) {
          // Register the class in globalEnvironment so it's available
          // for extension type matching
          globalEnvironment.defineBridgeLazy(
            libClass.name,
            libClass.nativeType,
            libClass.thunk,
          );
          Logger.debug(
            "[ModuleLoader] Resolved extension on-type '$typeName' from registered bridge class",
          );
          return libClass.bridgedClass;
        }
      }
    }

    // Fallback 2: Try auto-loading known stdlib modules.
    // Bridge packages may depend on stdlib types (e.g., DCli uses Platform
    // from dart:io). In real Dart, these would be transitively available.
    // We auto-load stdlib modules to find the type.
    final stdlibRegistrars = <String, void Function()>{
      'io': () => StdlibIo.register(globalEnvironment),
      'math': () => MathStdlib.register(globalEnvironment),
      'convert': () => ConvertStdlib.register(globalEnvironment),
      'collection': () => CollectionStdlib.register(globalEnvironment),
      'typed_data': () => TypedDataStdlib.register(globalEnvironment),
    };

    for (final entry in stdlibRegistrars.entries) {
      if (_autoLoadedStdlibs.contains(entry.key)) continue;

      // Load the stdlib module
      entry.value();
      _autoLoadedStdlibs.add(entry.key);

      // Check if the type is now available. `lookup`, not `get`: missing here
      // is the loop's normal outcome — every module that does not carry the
      // type misses, and a type that resolves nowhere misses in all of them,
      // which the caller handles by warning and skipping the extension. The
      // throwing `get` left one reported `Undefined variable` behind per miss,
      // failing any host that reads the ErrorReporter as its pass/fail signal.
      final typeObj = globalEnvironment.lookup(typeName);
      if (typeObj is RuntimeType) {
        Logger.debug(
          "[ModuleLoader] Auto-loaded stdlib '${entry.key}' to resolve extension on-type '$typeName'",
        );
        return typeObj;
      }
    }

    return null; // Type not found anywhere
  }

  /// The module [unit] at [uri] as a LIBRARY: its parts merged in, the Dart
  /// rules for parts checked (tom_d4rt's `ModuleLoader.parseLibrary`,
  /// tom_d4rt_ast's `AstModuleLoader.libraryUnit`).
  ///
  /// GitHub #21. A part (`part of 'owner.dart';`) is not a library: importing,
  /// exporting or running it is refused, as Dart refuses it. A library's
  /// `part 'piece.dart';` makes the part's declarations its own - they share
  /// its imports and its private names - so each part is fetched and parsed on
  /// its own (its syntax errors name the part), checked to name this library
  /// in its `part of` and to have no directive of its own (Dart before
  /// enhanced parts), and its declarations are appended to the library's. The
  /// part is recorded as a locatable unit of its own, so a diagnostic still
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
      final partUri = _canonicalizeModuleUri(uri.resolve(partString));
      final partSource = _fetchModuleSource(partUri);
      final partUnit = _parseSource(partUri, partSource);
      _locatableUnits[partUri.toString()] = partUnit;
      _locatableTexts[partUri.toString()] = partSource;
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
  void _checkPartOwner(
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
      final named = _canonicalizeModuleUri(partUri.resolve(ofUri));
      if (_moduleIdentityUri(named) != _moduleIdentityUri(ownerUri)) {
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

  SCompilationUnit _parseSource(Uri uri, String sourceCode) {
    Logger.debug("[ModuleLoader] Parsing source for module: ${uri.toString()}");
    if (parseSourceCallback == null) {
      throw StateError(
        'ModuleLoader: no parseSourceCallback provided. '
        'Cannot parse source code for module ${uri.toString()}. '
        'Provide a parseSourceCallback to the ModuleLoader constructor.',
      );
    }
    final result = parseSourceCallback!(sourceCode, uri);
    Logger.debug(
      "[ModuleLoader] Module ${uri.toString()} parsed successfully.",
    );
    return result;
  }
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
