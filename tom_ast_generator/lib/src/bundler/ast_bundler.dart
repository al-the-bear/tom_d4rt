/// AstBundler — Create [AstBundle]s from source code with import resolution.
///
/// This library requires the Dart analyzer to parse source code.
/// It produces bundles consumable by [D4rtRunner] which needs no analyzer.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:path/path.dart' as p;
import 'package:tom_d4rt_ast/ast.dart';
import 'package:tom_d4rt_ast/runtime.dart' show AstBundle;

import 'package:tom_ast_generator/src/converter/ast_converter.dart';
import 'package:tom_ast_generator/src/resolver/ast_resolver.dart';
import 'package:tom_ast_generator/src/resolver/dart_sdk_locator.dart';
import 'package:tom_ast_generator/src/version.versioner.dart';
import '../bundle_feature_set.dart';
import 'moved_library_uris.dart';

// =============================================================================
// Configuration
// =============================================================================

/// The platform a bundle is built for, as conditional imports see it.
///
/// A configuration `import 'a.dart' if (dart.library.io) 'b.dart';` is decided
/// by the environment declarations of the platform that loads the library.
/// The bundler resolves configurations when it builds the bundle, so a
/// bundle is specific to its target: one built for [vm] carries the
/// `dart.library.io` branch, one built for [web] carries the default.
///
/// `dart.library.<name>` holds (as `'true'`) when [libraries] contains
/// `<name>`; any other name is looked up in [declarations].
class BundleTarget {
  /// Label for diagnostics, e.g. `vm`.
  final String name;

  /// The `dart:` libraries the platform provides, without the `dart:` prefix.
  final Set<String> libraries;

  /// Further environment declarations a condition may test.
  final Map<String, String> declarations;

  /// A target with the given [libraries] and [declarations].
  const BundleTarget(
    this.name, {
    required this.libraries,
    this.declarations = const {},
  });

  /// The Dart VM, including Flutter on mobile and desktop.
  static const vm = BundleTarget(
    'vm',
    libraries: {
      'async',
      'collection',
      'convert',
      'core',
      'developer',
      'ffi',
      'io',
      'isolate',
      'math',
      'typed_data',
    },
  );

  /// Web compilers (dart2js / dart2wasm), including Flutter web.
  static const web = BundleTarget(
    'web',
    libraries: {
      'async',
      'collection',
      'convert',
      'core',
      'developer',
      'html',
      'js',
      'js_interop',
      'js_interop_unsafe',
      'js_util',
      'math',
      'typed_data',
    },
  );

  /// The value the platform declares for [declaration], or null.
  String? valueOf(String declaration) {
    const prefix = 'dart.library.';
    if (declaration.startsWith(prefix) &&
        libraries.contains(declaration.substring(prefix.length))) {
      return 'true';
    }
    return declarations[declaration];
  }

  /// Whether `if (<declaration> == '<value>')` holds on this platform; a
  /// missing [value] is Dart's implicit `== 'true'`.
  bool holds(String declaration, String? value) {
    final actual = valueOf(declaration);
    return actual != null && actual == (value ?? 'true');
  }

  @override
  String toString() => 'BundleTarget($name)';
}

/// Configuration for [AstBundler] import resolution behavior.
///
/// Controls which import schemes are auto-resolved, which are skipped,
/// and what constitutes an error.
class AstBundlerConfig {
  /// URI schemes that are always skipped (stdlib, always available at runtime).
  ///
  /// Default: `{'dart'}`.
  final Set<String> stdlibSchemes;

  /// Maximum recursion depth for following imports.
  ///
  /// Prevents infinite loops in circular import chains.
  /// Default: `64`.
  final int maxImportDepth;

  /// Whether to include part directives when scanning for imports.
  ///
  /// Default: `true`.
  final bool followPartDirectives;

  /// Whether each module's source text is carried in the bundle
  /// (`AstBundle.sources`).
  ///
  /// The analyzer-free interpreter has no `toSource()`, so a diagnostic about
  /// a node can only QUOTE the script when the bundle carries its source; the
  /// node's offset and length index into it. Without it, a message names the
  /// module and offset only. Off by default: it costs bundle size,
  /// and a release bundle may not want to ship its own source.
  ///
  /// Default: `false`.
  final bool includeSources;

  /// The platform conditional imports and exports are resolved for.
  ///
  /// Each configured directive is rewritten to the URI of its first branch
  /// whose condition holds on this target, or its default URI when none does,
  /// and only that module is bundled. The rewritten directive carries no
  /// configurations: the bundle has already chosen.
  ///
  /// Default: [BundleTarget.vm] — the platform the bundler itself runs on and
  /// the one `tom_d4rt_exec` executes on. Build with [BundleTarget.web] for a
  /// bundle a web app will load.
  final BundleTarget target;

  /// Whether the bundle's modules are resolved with the analyzer before the
  /// bundle is returned - the resolving check (GitHub #18, option 3).
  ///
  /// The check reports what Dart would reject: a name the script never
  /// imported, a type mismatch, a missing member. On an error the bundler
  /// throws [AstResolveException] with the errors and returns no bundle; the
  /// report of a passed check is [AstBundler.lastResolveReport]. Errors that
  /// come only from a library in [AstBundler.bridgedLibraries] that has
  /// neither source nor stub ([AstBundler.declarationStubs]) are left out and
  /// counted.
  ///
  /// The analyzer reads the Dart SDK ([sdkPath], else found from `DART_SDK`,
  /// the `dart` or `flutter` on `PATH`) and, in a project, the packages its
  /// `package_config.json` names; [AstBundler.fileAccessValidator] governs
  /// the bundler's own reads, not those. Bundle sources and stubs are
  /// analyzer overlays: nothing is written to disk.
  ///
  /// Off by default: plain bundling stays parse-only. Resolving costs about
  /// 0.2-0.6 s for a plain script and 3-4 s for the first Flutter script of a
  /// process.
  final bool resolve;

  /// The Dart SDK the resolving check analyzes against. When null it is found
  /// as [findDartSdk] describes.
  final String? sdkPath;

  /// Whether the resolving check also records the bundle's static facts
  /// (GitHub #18 option 3): the static receiver type, extension and type
  /// arguments of every extension member access, and the inferred type
  /// arguments of generic calls, instance creations and collection literals.
  /// The bundle then carries them in [AstBundle.facts], under the
  /// optional `facts` key, which readers that do not know it ignore. A
  /// runtime uses them where it would otherwise approximate (tom_d4rt_ast);
  /// see `doc/resolved_bundles.md`.
  ///
  /// Only with [resolve]. Default `true`; no table is written when there is
  /// no fact.
  final bool staticFacts;

  /// Default configuration.
  const AstBundlerConfig({
    this.stdlibSchemes = const {'dart'},
    this.maxImportDepth = 64,
    this.followPartDirectives = true,
    this.includeSources = false,
    this.target = BundleTarget.vm,
    this.resolve = false,
    this.sdkPath,
    this.staticFacts = true,
  });
}

// =============================================================================
// Import Resolution Result
// =============================================================================

/// Outcome of resolving a single import URI.
enum ImportAction {
  /// Include — parse the source and add to bundle.
  include,

  /// Skip — this URI is handled at runtime (stdlib, bridged library).
  skip,

  /// Error — cannot resolve this import.
  error,
}

/// Result of resolving a single import URI.
class ImportResolution {
  /// What to do with this import.
  final ImportAction action;

  /// For [ImportAction.include]: the source code to parse.
  /// For [ImportAction.error]: the error message.
  final String? value;

  /// The canonical URI string to use as the bundle key.
  final String canonicalUri;

  const ImportResolution._({
    required this.action,
    required this.canonicalUri,
    this.value,
  });

  /// Create an include resolution with source code.
  const ImportResolution.include(String source, {required String canonicalUri})
    : this._(
        action: ImportAction.include,
        canonicalUri: canonicalUri,
        value: source,
      );

  /// Create a skip resolution.
  const ImportResolution.skip({required String canonicalUri})
    : this._(action: ImportAction.skip, canonicalUri: canonicalUri);

  /// Create an error resolution.
  const ImportResolution.error(String message, {required String canonicalUri})
    : this._(
        action: ImportAction.error,
        canonicalUri: canonicalUri,
        value: message,
      );
}

// =============================================================================
// AstBundler
// =============================================================================

/// Creates [AstBundle]s from Dart source code by parsing the entry point
/// and recursively resolving all imports.
///
/// ## Import Resolution Rules
///
/// | Import Type | Resolution |
/// |-------------|------------|
/// | `dart:*` | Skip (stdlib, always available) |
/// | Match in [bridgedLibraries] | Skip (native bridge handles it) |
/// | A moved library's old URI whose new URI is in [bridgedLibraries] | Skip, with a deprecation warning |
/// | `package:same_package/*` | Auto-include (parse from disk) |
/// | Relative import within package | Auto-include (parse from disk) |
/// | Match in [explicitSources] | Include provided source |
/// | Other `package:*` | **Error** — not bridged |
/// | Unresolvable relative import | **Error** |
///
/// ## Example
///
/// ```dart
/// final bundler = AstBundler(
///   bridgedLibraries: {'package:my_lib/my_lib.dart'},
/// );
///
/// // From a source string
/// final bundle = await bundler.createFromSource(
///   'void main() => print("hello");',
///   sourcePath: 'bin/main.dart',
/// );
///
/// // From a file
/// final bundle = await bundler.createFromFile('bin/main.dart');
/// ```

/// Callback type for validating file system access during bundling.
///
/// Returns `true` if reading the file at [canonicalPath] is permitted.
/// The path is always canonicalized (absolute, symlinks resolved) before
/// being passed to this callback.
typedef FileAccessValidator = bool Function(String canonicalPath);

class AstBundler {
  /// Library URIs handled by native bridges at runtime (skipped during bundling).
  final Set<String> bridgedLibraries;

  /// Additional source code keyed by URI string, for imports that cannot
  /// be resolved from disk.
  final Map<String, String> explicitSources;

  /// The package name of the entry point project.
  /// Used to determine which `package:*` imports are "same-package"
  /// and should be auto-included.
  final String? packageName;

  /// The project root directory for resolving file paths.
  /// This is the directory containing `pubspec.yaml`.
  final String? projectRoot;

  /// Configuration for import resolution behavior.
  final AstBundlerConfig config;

  /// Optional validator for file system access.
  ///
  /// When set, every file path resolved during bundling is passed through
  /// this callback before being read. If the callback returns `false`,
  /// the import is rejected with an error.
  ///
  /// When `null` (default), all file system access is unrestricted.
  /// This is typically wired to the [FilesystemPermission] set on the
  /// [D4rt] instance.
  final FileAccessValidator? fileAccessValidator;

  /// Dart declarations, keyed by library URI, of libraries that exist only at
  /// run time - a host function registered with `registerTopLevelFunction`,
  /// a bridged library whose source is not at hand. Only the resolving check
  /// ([AstBundlerConfig.resolve]) reads them: they are never bundled.
  ///
  /// A stub declares what the script uses, e.g. for
  /// `package:map_repro/native.dart`:
  /// `Map<String, int> sameMap() => throw UnimplementedError();`.
  final Map<String, String> declarationStubs;

  /// The language version (`major.minor`) of each package by name, for the
  /// resolving check ([AstBundlerConfig.resolve]) of [explicitSources] and
  /// [declarationStubs]: the analyzer reads a package under the language
  /// version it was written for (its `languageVersion` in a
  /// `package_config.json`). A package without an entry is read under the
  /// SDK's language version. In a project, a package the project's package
  /// configuration knows keeps the language version it has there.
  final Map<String, String> packageLanguageVersions;

  /// Receives the bundler's warnings, one line each: an import of a
  /// deprecated library URI accepted as the bridged library that replaced it
  /// (Flutter 3.50's Material and Cupertino URIs). Printed by default.
  final void Function(String message) onWarning;

  /// The deprecated library URIs the current bundle imports, each warned
  /// about once.
  final Set<String> _warnedMovedLibraries = {};

  /// The [AstConverter] used for parsing. Injected for testability.
  final AstConverter _converter;

  /// The resolver of the resolving check; one per bundler unless passed.
  final AstResolver _resolver;

  /// The report of the last resolving check this bundler ran, or null.
  ResolveReport? get lastResolveReport => _lastResolveReport;
  ResolveReport? _lastResolveReport;

  /// Creates an [AstBundler].
  ///
  /// - [bridgedLibraries] — URIs of libraries handled by native bridges
  /// - [explicitSources] — additional source code keyed by URI
  /// - [packageName] — the current package name (auto-detected from pubspec if null)
  /// - [projectRoot] — project root directory (auto-detected if null)
  /// - [config] — import resolution configuration
  /// - [fileAccessValidator] — optional callback that gates file reads
  /// - [converter] — custom [AstConverter] (defaults to a new instance)
  /// - [declarationStubs] — declarations the resolving check reads
  /// - [packageLanguageVersions] — each package's language version for the
  ///   resolving check
  /// - [resolver] — the [AstResolver] for the resolving check (a new one by
  ///   default; pass one to share its SDK lookup)
  /// - [onWarning] — receives the bundler's warnings (printed by default)
  AstBundler({
    this.bridgedLibraries = const {},
    this.explicitSources = const {},
    this.packageName,
    this.projectRoot,
    this.config = const AstBundlerConfig(),
    this.fileAccessValidator,
    this.declarationStubs = const {},
    this.packageLanguageVersions = const {},
    this.onWarning = print,
    AstConverter? converter,
    AstResolver? resolver,
  }) : _converter = converter ?? AstConverter(),
       _resolver = resolver ?? AstResolver(sdkPath: config.sdkPath);

  // ===========================================================================
  // Public API
  // ===========================================================================

  /// Creates an [AstBundle] from a source code string.
  ///
  /// [source] is parsed as a Dart compilation unit. All imports are
  /// recursively resolved according to the resolution rules.
  ///
  /// [sourcePath] is the logical path for the entry point (used as the
  /// bundle's entry point URI and for resolving relative imports).
  /// Defaults to `'main.dart'`.
  Future<AstBundle> createFromSource(
    String source, {
    String sourcePath = 'main.dart',
  }) async {
    final entryUri = sourcePath;
    final modules = <String, SCompilationUnit>{};

    // Parse and collect entry point
    final entryAst = _parseSourceCode(source, path: sourcePath);
    modules[entryUri] = entryAst;
    _startCollecting(entryUri, source);

    // Recursively resolve imports
    await _resolveImports(entryAst, Uri.parse(entryUri), modules, depth: 0);

    await _check(projectRoot);
    return _bundle(entryUri, modules);
  }

  /// Creates an [AstBundle] from a file path.
  ///
  /// The file is read and parsed. The [entryPointPath] is used as the
  /// entry point URI. If [packageName] is set, relative paths are
  /// converted to `package:` URIs where appropriate.
  Future<AstBundle> createFromFile(String entryPointPath) async {
    final file = File(entryPointPath);
    if (!file.existsSync()) {
      throw ArgumentError('Entry point file not found: $entryPointPath');
    }

    final source = await file.readAsString();

    // Determine the entry point URI
    final root = projectRoot ?? _detectProjectRoot(entryPointPath);
    final entryUri = root != null
        ? p.relative(entryPointPath, from: root)
        : entryPointPath;

    final modules = <String, SCompilationUnit>{};

    // Parse entry point
    final entryAst = _parseSourceCode(source, path: entryPointPath);
    modules[entryUri] = entryAst;
    _startCollecting(entryUri, source);

    // Recursively resolve imports
    await _resolveImports(
      entryAst,
      Uri.parse(entryUri),
      modules,
      depth: 0,
      fileSystemRoot: root,
    );

    await _check(root);
    return _bundle(entryUri, modules);
  }

  /// Source text by module URI for the resolving check, when
  /// [AstBundlerConfig.resolve] is on; `null` otherwise.
  Map<String, String>? _checkedSources;

  void _startCollecting(String entryUri, String source) {
    _collectedSources = config.includeSources ? {entryUri: source} : null;
    _checkedSources = config.resolve ? {entryUri: source} : null;
    _lastResolveReport = null;
    _warnedMovedLibraries.clear();
  }

  /// The resolving check over the collected modules, in the project at
  /// [root] when there is one; throws [AstResolveException] on an error.
  Future<void> _check(String? root) async {
    final sources = _checkedSources;
    _checkedSources = null;
    if (sources == null) return;
    final report = await _resolver.checkModules(
      modules: sources,
      stubs: declarationStubs,
      runtimeOnlyLibraries: bridgedLibraries,
      projectRoot: root,
      collectFacts: config.staticFacts,
      languageVersions: packageLanguageVersions,
    );
    _lastResolveReport = report;
    if (!report.passed) {
      _collectedSources = null;
      throw AstResolveException(report);
    }
  }

  /// Source text by module URI for the bundle being built, when
  /// [AstBundlerConfig.includeSources] is on; `null` otherwise. Reset at the
  /// start of every `create*` call.
  Map<String, String>? _collectedSources;

  AstBundle _bundle(String entryUri, Map<String, SCompilationUnit> modules) {
    final sources = _collectedSources;
    _collectedSources = null;
    return AstBundle(
      entryPointUri: entryUri,
      modules: modules,
      sources: sources,
      facts: _lastResolveReport?.facts,
      // Name the producer, so a bundle that misbehaves on a
      // device can say which astgen built it. The versioner stamp is the value
      // `astgen --version` prints and that version_stamp_test holds equal to
      // pubspec.yaml, so a bundle cannot disagree with the tool's banner.
      generator: 'tom_ast_generator ${AstgenVersionInfo.version}',
    );
  }

  // ===========================================================================
  // Import Resolution
  // ===========================================================================

  /// Recursively resolves imports from an AST, adding discovered modules
  /// to [modules].
  Future<void> _resolveImports(
    SCompilationUnit ast,
    Uri moduleUri,
    Map<String, SCompilationUnit> modules, {
    required int depth,
    String? fileSystemRoot,
  }) async {
    if (depth >= config.maxImportDepth) {
      throw StateError(
        'Import depth exceeded ${config.maxImportDepth} '
        'while processing $moduleUri. Possible circular import chain.',
      );
    }

    for (final directive in ast.directives) {
      String? uriString;

      if (directive is SImportDirective) {
        uriString = _extractUriString(directive.uri);
      } else if (directive is SExportDirective) {
        uriString = _extractUriString(directive.uri);
      } else if (config.followPartDirectives && directive is SPartDirective) {
        uriString = _extractUriString(directive.uri);
      }

      if (uriString == null) continue;

      final importUri = Uri.parse(uriString);
      final resolvedUri = _resolveUri(importUri, moduleUri);
      final canonicalUri = resolvedUri.toString();

      // Skip if already processed
      if (modules.containsKey(canonicalUri)) continue;

      // Resolve the import
      final resolution = await _resolveImportUri(
        resolvedUri,
        moduleUri: moduleUri,
        fileSystemRoot: fileSystemRoot,
      );

      switch (resolution.action) {
        case ImportAction.skip:
          // dart:*, bridged — nothing to add
          break;

        case ImportAction.include:
          final importedAst = _parseSourceCode(
            resolution.value!,
            path: resolution.canonicalUri,
          );
          modules[resolution.canonicalUri] = importedAst;
          _collectedSources?[resolution.canonicalUri] = resolution.value!;
          _checkedSources?[resolution.canonicalUri] = resolution.value!;

          // Recurse into the imported module's imports
          await _resolveImports(
            importedAst,
            resolvedUri,
            modules,
            depth: depth + 1,
            fileSystemRoot: fileSystemRoot,
          );

        case ImportAction.error:
          throw StateError(
            'Cannot resolve import "$uriString" '
            'from $moduleUri: ${resolution.value}',
          );
      }
    }
  }

  /// Resolves a single import URI to an [ImportResolution].
  Future<ImportResolution> _resolveImportUri(
    Uri resolvedUri, {
    required Uri moduleUri,
    String? fileSystemRoot,
  }) async {
    final uriString = resolvedUri.toString();

    // 1. Stdlib schemes (dart:*)
    if (config.stdlibSchemes.contains(resolvedUri.scheme)) {
      return ImportResolution.skip(canonicalUri: uriString);
    }

    // 2. Bridged libraries
    if (bridgedLibraries.contains(uriString)) {
      return ImportResolution.skip(canonicalUri: uriString);
    }

    // 2b. A library Flutter 3.50 moved: its old URI is bridged through the
    // library that replaced it, which the runtimes load for it.
    final movedTo = movedLibraryUris[uriString];
    if (movedTo != null && bridgedLibraries.contains(movedTo)) {
      if (_warnedMovedLibraries.add(uriString)) {
        onWarning(movedLibraryWarning(uriString, movedTo));
      }
      return ImportResolution.skip(canonicalUri: uriString);
    }

    // 3. Explicit sources
    if (explicitSources.containsKey(uriString)) {
      return ImportResolution.include(
        explicitSources[uriString]!,
        canonicalUri: uriString,
      );
    }

    // 4. Same-package imports (package:packageName/*)
    if (resolvedUri.isScheme('package') && packageName != null) {
      final packagePath = resolvedUri.pathSegments.firstOrNull;
      if (packagePath == packageName) {
        return _resolveFromFileSystem(
          resolvedUri,
          fileSystemRoot: fileSystemRoot,
        );
      }
    }

    // 5. Relative imports (no scheme) — resolve from file system
    if (!resolvedUri.hasScheme || resolvedUri.scheme.isEmpty) {
      return _resolveFromFileSystem(
        resolvedUri,
        fileSystemRoot: fileSystemRoot,
      );
    }

    // 6. Unresolvable package: import — not bridged, not same package
    if (resolvedUri.isScheme('package')) {
      return ImportResolution.error(
        'Package import "$uriString" is not bridged and not in the same package. '
        'Either add it to bridgedLibraries or provide it via explicitSources.',
        canonicalUri: uriString,
      );
    }

    // 7. Unknown scheme
    return ImportResolution.error(
      'Unsupported import scheme "${resolvedUri.scheme}" in "$uriString".',
      canonicalUri: uriString,
    );
  }

  /// Resolves an import from the file system.
  Future<ImportResolution> _resolveFromFileSystem(
    Uri uri, {
    String? fileSystemRoot,
  }) async {
    final uriString = uri.toString();
    String? filePath;

    if (uri.isScheme('package') && packageName != null) {
      // package:packageName/path → projectRoot/lib/path
      final pathInPackage = uri.pathSegments
          .skip(1)
          .join(Platform.pathSeparator);
      final root = fileSystemRoot ?? projectRoot;
      if (root != null) {
        filePath = p.join(root, 'lib', pathInPackage);
      }
    } else {
      // Relative or absolute file path
      filePath = uri.toFilePath();
      if (fileSystemRoot != null && !p.isAbsolute(filePath)) {
        filePath = p.join(fileSystemRoot, filePath);
      }
    }

    if (filePath == null) {
      return ImportResolution.error(
        'Cannot determine file path for "$uriString". '
        'Set projectRoot or provide the source via explicitSources.',
        canonicalUri: uriString,
      );
    }

    // Canonicalize path for security checks — resolve '..' and '.' segments.
    // File.absolute.path does NOT normalize '..'; Uri.normalizePath() does.
    final absolutePath = File(filePath).absolute.path;
    final canonicalPath = Uri.file(absolutePath).normalizePath().toFilePath();

    // Check file access permission if a validator is configured
    if (fileAccessValidator != null && !fileAccessValidator!(canonicalPath)) {
      return ImportResolution.error(
        'File access denied: $canonicalPath '
        '(for import "$uriString"). '
        'Grant a FilesystemPermission covering this path.',
        canonicalUri: uriString,
      );
    }

    final file = File(canonicalPath);
    if (!file.existsSync()) {
      return ImportResolution.error(
        'Source file not found: $canonicalPath (for import "$uriString").',
        canonicalUri: uriString,
      );
    }

    final source = await file.readAsString();
    return ImportResolution.include(source, canonicalUri: uriString);
  }

  // ===========================================================================
  // Helpers
  // ===========================================================================

  /// Extracts the URI string from a directive's URI node.
  String? _extractUriString(SStringLiteral? uriNode) {
    if (uriNode is SSimpleStringLiteral) return uriNode.value;
    return null;
  }

  /// Resolves an import URI relative to the containing module.
  Uri _resolveUri(Uri importUri, Uri moduleUri) {
    if (importUri.isScheme('dart') || importUri.isScheme('package')) {
      return importUri;
    }
    return moduleUri.resolveUri(importUri);
  }

  /// Parses source code into an [SCompilationUnit] using the analyzer.
  SCompilationUnit _parseSourceCode(String source, {String? path}) {
    final parseResult = parseString(
      content: source,
      path: path,
      throwIfDiagnostics: false,
      featureSet: bundleFeatureSet,
    );

    if (parseResult.errors.isNotEmpty) {
      final errors = parseResult.errors
          .map((e) => '  ${e.message} (offset ${e.offset})')
          .join('\n');
      throw FormatException('Parse errors in ${path ?? "<source>"}:\n$errors');
    }

    return _resolveConfigurations(
      _converter.convertCompilationUnit(parseResult.unit),
    );
  }

  /// [unit] with every conditional import and export rewritten to the branch
  /// [AstBundlerConfig.target] selects. The unit is returned unchanged when it
  /// has no configured directive.
  SCompilationUnit _resolveConfigurations(SCompilationUnit unit) {
    if (!unit.directives.any(
      (d) =>
          (d is SImportDirective && d.configurations.isNotEmpty) ||
          (d is SExportDirective && d.configurations.isNotEmpty),
    )) {
      return unit;
    }
    return SCompilationUnit(
      offset: unit.offset,
      length: unit.length,
      scriptTag: unit.scriptTag,
      directives: [
        for (final d in unit.directives)
          switch (d) {
            SImportDirective(:final configurations)
                when configurations.isNotEmpty =>
              SImportDirective(
                offset: d.offset,
                length: d.length,
                metadata: d.metadata,
                uri: _selectBranch(d.uri, configurations),
                prefix: d.prefix,
                combinators: d.combinators,
                isDeferred: d.isDeferred,
              ),
            SExportDirective(:final configurations)
                when configurations.isNotEmpty =>
              SExportDirective(
                offset: d.offset,
                length: d.length,
                metadata: d.metadata,
                uri: _selectBranch(d.uri, configurations),
                combinators: d.combinators,
              ),
            _ => d,
          },
      ],
      declarations: unit.declarations,
      comments: unit.comments,
      hasParseErrors: unit.hasParseErrors,
    );
  }

  /// The URI Dart would load: the first configuration whose condition holds on
  /// the target, else [defaultUri].
  SStringLiteral? _selectBranch(
    SStringLiteral? defaultUri,
    List<SConfiguration> configurations,
  ) {
    for (final configuration in configurations) {
      final name = configuration.name?.name;
      if (name == null) continue;
      final value = _extractUriString(configuration.value);
      if (config.target.holds(name, value)) return configuration.uri;
    }
    return defaultUri;
  }

  /// Detects the project root by searching upward for `pubspec.yaml`.
  String? _detectProjectRoot(String filePath) {
    var dir = Directory(p.dirname(p.absolute(filePath)));
    while (dir.path != dir.parent.path) {
      if (File(p.join(dir.path, 'pubspec.yaml')).existsSync()) {
        return dir.path;
      }
      dir = dir.parent;
    }
    return null;
  }
}
