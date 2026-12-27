/// Per-package bridge generation for build.yaml scope deduplication.
///
/// This module provides orchestration logic for generating per-package
/// bridge files and delegating barrel files, eliminating duplicate code
/// when the same package is re-exported by multiple barrels.
library;

import 'dart:io' as io;

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
// ignore: implementation_imports
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart'
    show AnalysisContextCollectionImpl;
import 'package:path/path.dart' as p;

import 'analysis_paths.dart' show analysisIncludedPath;
import 'bridge_config.dart';
import 'bridge_generator.dart';
import 'file_generators.dart' show ensureBDartExtension, toImportUri;
import 'file_writer.dart';
import 'generated_stamp.dart';
import 'sdk_utils.dart' show getSdkPath;
import 'source_package.dart';
import 'user_bridge_scanner.dart';

/// Information about a source package and its elements.
class PackageInfo {
  /// The package name (e.g., 'tom_basics').
  final String packageName;

  /// Source file paths belonging to this package.
  final Set<String> sourceFiles;

  /// Export info for filtering elements.
  final Map<String, ExportInfo> exportInfo;

  /// Map of source file -> barrel file URI that exports it.
  /// Multiple source files may be exported by different barrel files.
  final Map<String, String> sourceFileToBarrel;

  /// Whether to generate bridging code for deprecated elements.
  /// If any contributing module has this enabled, it will be true.
  bool generateDeprecatedElements;

  /// A.5: per-symbol opt-in for deprecated elements. The union of every
  /// contributing module's `deprecatedAllowlist`.
  final Set<String> deprecatedAllowlist;

  /// Whether the package's adapters refuse unknown named
  /// arguments. True when `strictNamedArgs` applies to any contributing
  /// module (`BridgeConfig.strictNamedArgsFor`).
  bool strictNamedArgs;

  PackageInfo({
    required this.packageName,
    required this.sourceFiles,
    required this.exportInfo,
    Map<String, String>? sourceFileToBarrel,
    this.generateDeprecatedElements = false,
    Set<String>? deprecatedAllowlist,
    this.strictNamedArgs = false,
  }) : sourceFileToBarrel = sourceFileToBarrel ?? {},
       deprecatedAllowlist = deprecatedAllowlist ?? {};

  /// Returns all unique barrel file URIs that export classes in this package.
  Set<String> get barrelFiles => sourceFileToBarrel.values.toSet();
}

/// Information about which packages a barrel needs.
class BarrelPackageMapping {
  /// The module name (e.g., 'tom_core_server').
  final String moduleName;

  /// The barrel import path.
  final String barrelImport;

  /// The output path for the barrel bridge file.
  final String outputPath;

  /// Package names this barrel needs bridges for.
  final Set<String> requiredPackages;

  BarrelPackageMapping({
    required this.moduleName,
    required this.barrelImport,
    required this.outputPath,
    required this.requiredPackages,
  });
}

/// Orchestrates per-package bridge generation.
///
/// This orchestrator implements a two-phase generation approach:
/// 1. Scan user bridge files from the build package's d4rt_user_bridges folder
/// 2. Collect all source files from all modules and group by source package
/// 3. Generate per-package bridge files containing deduplicated bridge code
/// 4. Generate delegating barrel files that import and combine per-package files
///
/// This eliminates duplicate code when the same package is re-exported
/// by multiple barrel files within a single build.yaml scope.
class PerPackageBridgeOrchestrator {
  final BridgeConfig config;
  final String projectRoot;
  final FileWriter fileWriter;
  final String buildPackageName;

  /// Optional callback for emitting warnings.
  void Function(String)? onWarning;

  /// Map of package name -> source files for that package.
  final Map<String, PackageInfo> _packageInfoMap = {};

  /// Map of module name -> packages it needs.
  final Map<String, BarrelPackageMapping> _barrelMappings = {};

  /// Shared user bridge scanner populated from build package's user bridge files.
  final UserBridgeScanner _userBridgeScanner = UserBridgeScanner();

  /// Per-module exclusions, keyed by module name.
  /// Exclusions are only applied to packages from their declaring module.
  final Map<String, _ModuleExclusions> _moduleExclusions = {};

  /// Global class lookup for cross-package inheritance resolution.
  /// Built by [buildGlobalClassLookup] before generating bridges.
  /// Key is class name, value is ClassInfo.
  final Map<String, ClassInfo> _globalClassLookup = {};

  /// Every barrel each source file was reached through, across all modules.
  ///
  /// The orchestrator's dedup is keyed by SOURCE FILE, so a class
  /// re-exported through several barrels is one entry and never meets a name
  /// comparison. Recorded so that dedup is observable rather than inferred.
  final Map<String, Set<String>> _barrelsBySourceFile = {};

  /// Class names declared by more than one source file, collected by
  /// [buildGlobalClassLookup]: name -> the distinct declaring source files, in
  /// arrival order.
  final Map<String, List<String>> _classNameCollisions = {};

  /// Source files reached through more than one barrel — the re-exports the
  /// path-keyed dedup absorbs. Populated by [collectPackageInfo].
  int get reExportedSourceFileCount =>
      _barrelsBySourceFile.values.where((b) => b.length > 1).length;

  /// Class names that more than one source file declares, as seen by
  /// [buildGlobalClassLookup]. These are NOT re-exports (those were absorbed
  /// per source file before any name was compared): they are distinct classes
  /// sharing a simple name, and the global lookup keeps the last one parsed.
  /// Within one package GEN-045 already reports and resolves this (first
  /// wins); this is the cross-package view nothing else reports.
  Map<String, List<String>> get classNameCollisions =>
      Map.unmodifiable(_classNameCollisions);

  /// Generic extraction sites accumulated across every per-package generator
  /// run by [generatePerPackageFiles]. Consumed by `generateRelaxers` on the
  /// build_runner path so the orchestrator emits the same `relaxers.b.dart`
  /// the standalone/CLI path produces.
  final List<GenericExtractionSite> _genericExtractionSites = [];

  /// GEN-075 classes accumulated across per-package generators (relaxer input).
  final Set<String> _gen075Classes = {};

  /// Class lookup accumulated across per-package generators, seeded from
  /// [_globalClassLookup]. Used as the relaxer generator's class lookup.
  final Map<String, ClassInfo> _relaxerClassLookup = {};

  /// Generic extraction sites collected during per-package generation.
  /// Empty until [generatePerPackageFiles] has run.
  List<GenericExtractionSite> get genericExtractionSites =>
      List.unmodifiable(_genericExtractionSites);

  /// GEN-075 classes collected during per-package generation.
  Set<String> get gen075Classes => Set.unmodifiable(_gen075Classes);

  /// Class lookup for relaxer generation (global lookup plus per-package
  /// contributions). Empty until [generatePerPackageFiles] has run.
  Map<String, ClassInfo> get relaxerClassLookup =>
      Map.unmodifiable(_relaxerClassLookup);

  /// Counter for deprecated elements skipped during generation.
  int skippedDeprecatedCount = 0;

  /// Optional analyzer-summary (`.sum`) paths shared across all
  /// [BridgeGenerator] instances created by this orchestrator.
  ///
  /// Populated by callers from `package:tom_analyzer_shared`'s
  /// `runSummaryCacheStage` so every per-package generation run
  /// reuses the same cached dependency summaries.
  final List<String>? librarySummaryPaths;

  /// Optional pre-built SDK summary `.sum` path (paired with
  /// [librarySummaryPaths]).
  final String? sdkSummaryPath;

  PerPackageBridgeOrchestrator({
    required this.config,
    required this.projectRoot,
    required this.fileWriter,
    required this.buildPackageName,
    this.onWarning,
    this.librarySummaryPaths,
    this.sdkSummaryPath,
  }) {
    // Set up warning callback for user bridge scanner
    _userBridgeScanner.onWarning = (msg) {
      onWarning?.call('Warning: $msg');
    };
  }

  /// Returns the user bridge scanner for access by generators.
  UserBridgeScanner get userBridgeScanner => _userBridgeScanner;

  /// Scans user bridge files from the build package's d4rt_user_bridges folder.
  ///
  /// User bridge files should be placed in:
  /// - `lib/src/d4rt_user_bridges/` for package projects
  /// - `lib/d4rt_user_bridges/` for console projects
  ///
  /// Classes extending D4UserBridge must have @D4rtUserBridge or
  /// @D4rtGlobalsUserBridge annotation, otherwise a warning is emitted.
  Future<void> scanUserBridges() async {
    // Try lib/src/d4rt_user_bridges first, then lib/d4rt_user_bridges
    final userBridgeDirs = [
      p.join(projectRoot, 'lib', 'src', 'd4rt_user_bridges'),
      p.join(projectRoot, 'lib', 'd4rt_user_bridges'),
    ];

    // Collect all user-bridge .dart files on disk first; only spin up an
    // analyzer context if there's something to resolve.
    final dartFiles = <String>[];
    for (final dirPath in userBridgeDirs) {
      final dir = io.Directory(dirPath);
      if (!dir.existsSync()) continue;

      onWarning?.call('Scanning user bridges in $dirPath');

      await for (final entity in dir.list(recursive: true)) {
        if (entity is! io.File) continue;
        if (!entity.path.endsWith('.dart')) continue;
        dartFiles.add(entity.path);
      }
    }

    if (dartFiles.isNotEmpty) {
      // Phase 5 (summary-refactoring-plan): the scanner is an element
      // walker, so resolve each user-bridge file into a [LibraryElement].
      // Forward the shared summary bundles so that `D4UserBridge` (from
      // tom_d4rt) and `@D4rtUserBridge` resolve against the same `.sum`
      // cache used by the BridgeGenerator instances this orchestrator
      // spawns.
      // GEN-123: `projectRoot` arrives relative whenever d4rtgen is invoked
      // as `d4rtgen -s .`, and the analyzer requires an absolute normalized
      // path.
      final normalizedProjectRoot = analysisIncludedPath(projectRoot);
      final hasSummaries =
          (librarySummaryPaths != null && librarySummaryPaths!.isNotEmpty) ||
          sdkSummaryPath != null;
      final AnalysisContextCollection collection = hasSummaries
          ? AnalysisContextCollectionImpl(
              includedPaths: [normalizedProjectRoot],
              sdkPath: sdkSummaryPath == null ? getSdkPath() : null,
              sdkSummaryPath: sdkSummaryPath,
              librarySummaryPaths: librarySummaryPaths ?? const [],
            )
          : AnalysisContextCollection(
              includedPaths: [normalizedProjectRoot],
              sdkPath: getSdkPath(),
            );

      for (final filePath in dartFiles) {
        try {
          final context = collection.contextFor(filePath);
          final result = await context.currentSession.getResolvedLibrary(
            filePath,
          );
          if (result is ResolvedLibraryResult) {
            _userBridgeScanner.scanLibrary(result.element, filePath);
          } else {
            onWarning?.call(
              'Warning: Failed to resolve user bridge $filePath '
              '(analyzer result: ${result.runtimeType})',
            );
          }
        } catch (e) {
          onWarning?.call(
            'Warning: Failed to resolve user bridge $filePath: $e',
          );
        }
      }
    }

    // Report what was found
    final classCount = _userBridgeScanner.userBridges.length;
    final globalsCount = _userBridgeScanner.globalsUserBridges.length;
    if (classCount > 0 || globalsCount > 0) {
      onWarning?.call(
        'Found $classCount class user bridges and $globalsCount globals user bridges',
      );
    }
  }

  /// Collects source files from all modules and groups them by source package.
  /// Stores exclusions per-module for scoped application during generation.
  Future<void> collectPackageInfo() async {
    for (final module in config.modules) {
      // Store exclusions per module (not merged globally)
      _moduleExclusions[module.name] = _ModuleExclusions(
        excludeClasses: module.excludeClasses.toSet(),
        excludeFunctions: module.excludeFunctions.toSet(),
        excludeConstructors: module.excludeConstructors.toSet(),
        excludeVariables: module.excludeVariables.toSet(),
        excludeSourcePatterns: module.excludeSourcePatterns.toSet(),
      );

      final sourceImport = module.scriptImport(config.name);

      final generator = BridgeGenerator(
        workspacePath: projectRoot,
        packageName: config.name,
        sourceImport: sourceImport,
        helpersImport: config.helpersImport ?? 'package:tom_d4rt/tom_d4rt.dart',
        d4rtImport: config.d4rtImport ?? 'package:tom_d4rt/d4rt.dart',
        librarySummaryPaths: librarySummaryPaths,
        sdkSummaryPath: sdkSummaryPath,
      );

      // Resolve barrel files and track which one is which
      final resolvedBarrels =
          <String, String>{}; // resolved path -> original URI
      for (final f in module.barrelFiles) {
        if (f.startsWith('dart:')) {
          // dart: library (e.g., dart:ui, dart:core)
          final resolved = generator.resolveDartUri(f);
          if (resolved != null) resolvedBarrels[resolved] = f;
        } else if (f.startsWith('package:')) {
          final resolved = await generator.resolvePackageUri(f);
          if (resolved != null) resolvedBarrels[resolved] = f;
        } else {
          final resolved = p.join(projectRoot, f);
          resolvedBarrels[resolved] = f;
        }
      }

      // Parse exports from each barrel file separately to track origin
      final allExports = <String, ExportInfo>{};
      final sourceFileToBarrel =
          <String, String>{}; // source file -> barrel URI

      for (final entry in resolvedBarrels.entries) {
        final resolvedPath = entry.key;
        final barrelUri = entry.value;

        final exports = await generator.parseExportFiles(
          [resolvedPath],
          followAllReExports: module.followAllReExports,
          skipReExports: module.skipReExports,
          followReExports: module.followReExports,
        );

        for (final sourceFile in exports.keys) {
          _barrelsBySourceFile
              .putIfAbsent(sourceFile, () => <String>{})
              .add(barrelUri);
          // Track which barrel exports this source file
          // Preference order:
          // 1. Primary barrel (barrelImport) - always preferred for consistency
          // 2. Barrels from the same package as the source file
          // 3. First barrel that exports it (fallback)
          final existingBarrel = sourceFileToBarrel[sourceFile];
          final isPrimaryBarrel = barrelUri == sourceImport;

          if (existingBarrel == null) {
            // Not yet tracked - use this barrel
            sourceFileToBarrel[sourceFile] = barrelUri;
          } else if (isPrimaryBarrel) {
            // This is the primary barrel (barrelImport) - always prefer it
            sourceFileToBarrel[sourceFile] = barrelUri;
          } else if (existingBarrel != sourceImport) {
            // Existing is not primary, so consider same-package preference
            final sourcePackage = _extractPackageName(sourceFile);
            final barrelPackage = _extractPackageNameFromUri(barrelUri);
            if (sourcePackage != null && barrelPackage == sourcePackage) {
              final existingBarrelPackage = _extractPackageNameFromUri(
                existingBarrel,
              );
              if (existingBarrelPackage != sourcePackage) {
                // Existing barrel is from a different package - override with same-package barrel
                sourceFileToBarrel[sourceFile] = barrelUri;
              }
            }
          }
          allExports[sourceFile] = exports[sourceFile]!;
        }
      }

      // Group source files by package
      final requiredPackages = <String>{};
      for (final sourceFile in allExports.keys) {
        final pkgName = _extractPackageName(sourceFile);
        if (pkgName == null) continue;

        requiredPackages.add(pkgName);

        _packageInfoMap.putIfAbsent(
          pkgName,
          () => PackageInfo(
            packageName: pkgName,
            sourceFiles: {},
            exportInfo: {},
          ),
        );

        _packageInfoMap[pkgName]!.sourceFiles.add(sourceFile);
        _packageInfoMap[pkgName]!.exportInfo[sourceFile] =
            allExports[sourceFile]!;

        // If any module enables deprecated generation, enable it for the package
        if (module.generateDeprecatedElements) {
          _packageInfoMap[pkgName]!.generateDeprecatedElements = true;
        }

        // Strict when any contributing module is strict.
        if (config.strictNamedArgsFor(module)) {
          _packageInfoMap[pkgName]!.strictNamedArgs = true;
        }

        // A.5: union the per-symbol deprecated allowlists across modules.
        if (module.deprecatedAllowlist.isNotEmpty) {
          _packageInfoMap[pkgName]!.deprecatedAllowlist.addAll(
            module.deprecatedAllowlist,
          );
        }

        // Track which barrel this source file came from
        // Preference order:
        // 1. Primary barrel (sourceImport) - always preferred for consistency
        // 2. Barrels from the same package as the source file
        // 3. Keep existing barrel (fallback)
        if (sourceFileToBarrel.containsKey(sourceFile)) {
          final barrelUri = sourceFileToBarrel[sourceFile]!;
          final existingBarrel =
              _packageInfoMap[pkgName]!.sourceFileToBarrel[sourceFile];
          final isPrimaryBarrel = barrelUri == sourceImport;

          if (existingBarrel == null) {
            _packageInfoMap[pkgName]!.sourceFileToBarrel[sourceFile] =
                barrelUri;
          } else if (isPrimaryBarrel) {
            // Primary barrel always wins
            _packageInfoMap[pkgName]!.sourceFileToBarrel[sourceFile] =
                barrelUri;
          } else if (existingBarrel != sourceImport) {
            // Existing is not primary, apply same-package preference
            if (barrelUri.startsWith('package:$pkgName/') &&
                !existingBarrel.startsWith('package:$pkgName/')) {
              // Prefer barrel from same package over re-exporting package
              _packageInfoMap[pkgName]!.sourceFileToBarrel[sourceFile] =
                  barrelUri;
            }
          }
        }
      }

      // Record which packages this barrel needs
      _barrelMappings[module.name] = BarrelPackageMapping(
        moduleName: module.name,
        barrelImport: sourceImport,
        outputPath: ensureBDartExtension(module.outputPath),
        requiredPackages: requiredPackages,
      );
    }
  }

  /// Builds the global class lookup for cross-package inheritance resolution.
  ///
  /// This parses all source files from all packages and builds a map of
  /// class name -> ClassInfo. This allows inheritance resolution across
  /// packages (e.g., TomException extends TomBaseException from tom_basics).
  ///
  /// Call this after [collectPackageInfo] and before [generatePerPackageFiles].
  Future<void> buildGlobalClassLookup() async {
    _globalClassLookup.clear();
    _classNameCollisions.clear();

    for (final entry in _packageInfoMap.entries) {
      final pkgName = entry.key;
      final pkgInfo = entry.value;

      // Get barrel files for this package
      final barrelFiles = pkgInfo.barrelFiles;
      final ownPackageBarrels = barrelFiles
          .where((b) => b.startsWith('package:$pkgName/'))
          .toList();

      final sourceImports = ownPackageBarrels.isNotEmpty
          ? ownPackageBarrels
          : ['package:$pkgName/$pkgName.dart'];

      final generator = BridgeGenerator(
        workspacePath: projectRoot,
        packageName: config.name,
        sourceImports: sourceImports,
        sourceFileToBarrel: pkgInfo.sourceFileToBarrel,
        helpersImport: config.helpersImport ?? 'package:tom_d4rt/tom_d4rt.dart',
        d4rtImport: config.d4rtImport ?? 'package:tom_d4rt/d4rt.dart',
        userBridgeScanner: _userBridgeScanner,
        librarySummaryPaths: librarySummaryPaths,
        sdkSummaryPath: sdkSummaryPath,
      );
      // 02_flutterm4: the class lookup leaves out the same deprecated members
      // as the generation, so an inheriting class does not get them back.
      generator.omitDeprecatedBefore = config.omitDeprecatedBeforeVersion;

      // Parse all classes from this package's source files
      for (final sourceFile in pkgInfo.sourceFiles) {
        try {
          final classes = await generator.parseFile(sourceFile);
          for (final cls in classes) {
            final prior = _globalClassLookup[cls.name];
            if (prior != null && prior.sourceFile != cls.sourceFile) {
              final files = _classNameCollisions.putIfAbsent(
                cls.name,
                () => [prior.sourceFile],
              );
              if (!files.contains(cls.sourceFile)) files.add(cls.sourceFile);
            }
            // Add to global lookup (later packages may override earlier ones)
            _globalClassLookup[cls.name] = cls;
          }
        } catch (e) {
          onWarning?.call(
            'Warning: Failed to parse $sourceFile for class lookup: $e',
          );
        }
      }
    }

    onWarning?.call(
      'Built global class lookup with ${_globalClassLookup.length} classes',
    );
    // Say what the dedup did, both halves. A build-time refusal of
    // colliding names was deferred until something is red; these two numbers
    // are the evidence that decision wanted.
    onWarning?.call(
      'Dedup: $reExportedSourceFileCount source file(s) reached through more '
      'than one barrel (re-exports, absorbed per source file); '
      '${_classNameCollisions.length} class name(s) declared by more than one '
      'source file (the global lookup keeps the last)',
    );
    for (final name in (_classNameCollisions.keys.toList()..sort())) {
      onWarning?.call(
        '  NAME COLLISION (cross-package lookup): $name <- '
        '${_classNameCollisions[name]!.join(' | ')}',
      );
    }
  }

  /// Generates per-package bridge files.
  ///
  /// Returns a map of package name -> generated file path.
  Future<Map<String, String>> generatePerPackageFiles() async {
    final libraryPath = config.libraryPath;
    if (libraryPath == null) {
      throw StateError('libraryPath must be set for per-package generation');
    }

    final generatedFiles = <String, String>{};

    // Seed the relaxer class lookup with the cross-package global lookup;
    // per-package contributions are merged in as each generator runs.
    _relaxerClassLookup.addAll(_globalClassLookup);

    for (final entry in _packageInfoMap.entries) {
      final pkgName = entry.key;
      final pkgInfo = entry.value;

      // Generate file name: package_tom_basics_bridges.b.dart
      final fileName = 'package_${pkgName.replaceAll('-', '_')}_bridges.b.dart';
      final outputPath = p.join(libraryPath, fileName);

      // Get all unique barrel files for this package
      // Filter to only include barrels from the same package, or if none,
      // use the package's own barrel as fallback
      final barrelFiles = pkgInfo.barrelFiles;
      final ownPackageBarrels = barrelFiles
          .where((b) => b.startsWith('package:$pkgName/'))
          .toList();

      final sourceImports = ownPackageBarrels.isNotEmpty
          ? ownPackageBarrels
          : ['package:$pkgName/$pkgName.dart'];

      final generator = BridgeGenerator(
        workspacePath: projectRoot,
        packageName: config.name,
        sourceImports: sourceImports,
        sourceFileToBarrel: pkgInfo.sourceFileToBarrel,
        helpersImport: config.helpersImport ?? 'package:tom_d4rt/tom_d4rt.dart',
        d4rtImport: config.d4rtImport ?? 'package:tom_d4rt/d4rt.dart',
        userBridgeScanner: _userBridgeScanner,
        librarySummaryPaths: librarySummaryPaths,
        sdkSummaryPath: sdkSummaryPath,
      );

      // Set per-package option for deprecated element generation
      generator.generateDeprecatedElements = pkgInfo.generateDeprecatedElements;
      // A.5: per-symbol allowlist union for this package.
      generator.deprecatedAllowlist = pkgInfo.deprecatedAllowlist;
      // B.14: cooperative-yield switch for void bridged callbacks (global,
      // off by default — only the tom_d4rt_flutter* configs turn it on).
      generator.yieldVoidCallbacks = config.yieldVoidCallbacks;
      generator.stableCallbackWrappers = config.stableCallbackWrappers;
      // Strict named arguments (off by default).
      generator.strictNamedArgs = pkgInfo.strictNamedArgs;
      // 02_flutterm4: leave out what was deprecated before the cutoff.
      generator.omitDeprecatedBefore = config.omitDeprecatedBeforeVersion;

      // Pass global class lookup for cross-package inheritance resolution
      generator.externalClassLookup = Map.of(_globalClassLookup);

      // Collect exclusions only from modules that include this package
      final exclusions = _getExclusionsForPackage(pkgName);

      // Generate bridges for this package's source files
      // Apply only exclusions from modules that declared this package
      final result = await generator.generateBridgesWithWriter(
        sourceFiles: pkgInfo.sourceFiles.toList(),
        outputFileId: FileId(buildPackageName, outputPath),
        moduleName: 'package_$pkgName',
        exportInfo: pkgInfo.exportInfo,
        fileWriter: fileWriter,
        excludeClasses: exclusions.excludeClasses.toList(),
        excludeFunctions: exclusions.excludeFunctions.toList(),
        excludeConstructors: exclusions.excludeConstructors.toList(),
        excludeVariables: exclusions.excludeVariables.toList(),
        excludeSourcePatterns: exclusions.excludeSourcePatterns.toList(),
      );

      // Accumulate skipped deprecated count
      skippedDeprecatedCount += generator.skippedDeprecatedCount;

      // Accumulate relaxer inputs (GEN-079) so the build_runner path
      // can emit the same `relaxers.b.dart` the standalone/CLI path produces.
      _genericExtractionSites.addAll(generator.genericExtractionSites);
      _gen075Classes.addAll(generator.gen075Classes);
      _relaxerClassLookup.addAll(generator.classLookup);

      // Only include packages that have actual content
      final hasContent =
          result.classesGenerated > 0 ||
          result.globalFunctionsGenerated > 0 ||
          result.globalVariablesGenerated > 0;
      if (hasContent) {
        generatedFiles[pkgName] = outputPath;
      }
    }

    // Report skipped deprecated elements if any
    if (skippedDeprecatedCount > 0) {
      onWarning?.call(
        'Generation of bridging code for deprecated elements is not enabled. '
        '$skippedDeprecatedCount element${skippedDeprecatedCount == 1 ? '' : 's'} skipped.',
      );
    }

    return generatedFiles;
  }

  /// Generates delegating barrel files.
  Future<void> generateDelegatingBarrelFiles(
    Map<String, String> packageFiles,
  ) async {
    for (final mapping in _barrelMappings.values) {
      final content = _generateDelegatingBarrelContent(mapping, packageFiles);
      final fileId = FileId(buildPackageName, mapping.outputPath);
      await fileWriter.writeFile(fileId, content);
    }
  }

  /// Test-only seam exposing [_generateDelegatingBarrelContent] so the
  /// build_runner compile regression test can assemble and analyze the
  /// delegating barrel ↔ dartscript ↔ relaxer contract without driving the
  /// full multi-package build pipeline.
  String generateDelegatingBarrelContentForTest(
    BarrelPackageMapping mapping,
    Map<String, String> packageFiles,
  ) => _generateDelegatingBarrelContent(mapping, packageFiles);

  /// Generates content for a delegating barrel file.
  String _generateDelegatingBarrelContent(
    BarrelPackageMapping mapping,
    Map<String, String> packageFiles,
  ) {
    final buffer = StringBuffer();
    final capitalizedModuleName = _toPascalCase(mapping.moduleName);

    buffer.writeln('// D4rt Bridge - Generated file, do not edit');
    buffer.writeln('// Delegating barrel for ${mapping.moduleName}');
    buffer.writeln(generatedStampLine());
    buffer.writeln();
    buffer.writeln(
      '// ignore_for_file: unused_import, deprecated_member_use, sort_child_properties_last, invalid_use_of_protected_member, unnecessary_non_null_assertion, invalid_use_of_visible_for_testing_member',
    );
    buffer.writeln(generatedFileIgnoreLine);
    buffer.writeln();
    buffer.writeln(
      "import '${config.d4rtImport ?? 'package:tom_d4rt/d4rt.dart'}';",
    );
    buffer.writeln(
      "import '${config.helpersImport ?? 'package:tom_d4rt/tom_d4rt.dart'}';",
    );
    buffer.writeln();

    // Import per-package files
    final sortedPackages = mapping.requiredPackages.toList()..sort();
    for (final pkgName in sortedPackages) {
      final pkgFile = packageFiles[pkgName];
      if (pkgFile != null) {
        // Calculate relative import from outputPath to pkgFile
        final relPath = _relativeImportPath(mapping.outputPath, pkgFile);
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        buffer.writeln("import '$relPath' as $alias;");
      }
    }

    buffer.writeln();
    buffer.writeln('/// Bridge class for ${mapping.moduleName} module.');
    buffer.writeln('class ${capitalizedModuleName}Bridge {');

    // bridgeClasses()
    buffer.writeln('  /// Returns all bridge class definitions.');
    buffer.writeln('  ///');
    buffer.writeln(
      '  /// Eager. Prefer [bridgeClassThunks] + [bridgeClassTypes] for lazy',
    );
    buffer.writeln('  /// registration (Step #17).');
    buffer.writeln('  static List<BridgedClass> bridgeClasses() {');
    buffer.writeln('    return [');
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln('      ...$alias.$pkgClassName.bridgeClasses(),');
      }
    }
    buffer.writeln('    ];');
    buffer.writeln('  }');
    buffer.writeln();

    // Step #17 — bridgeClassThunks(): aggregated deferred factory thunks.
    buffer.writeln('  /// Returns deferred factory thunks keyed by class name');
    buffer.writeln(
      '  /// (Step #17), aggregated across the required packages.',
    );
    buffer.writeln(
      '  static Map<String, BridgedClass Function()> bridgeClassThunks() {',
    );
    buffer.writeln('    return {');
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln('      ...$alias.$pkgClassName.bridgeClassThunks(),');
      }
    }
    buffer.writeln('    };');
    buffer.writeln('  }');
    buffer.writeln();

    // Step #17 — bridgeClassTypes(): aggregated native types keyed by name.
    buffer.writeln(
      '  /// Returns native [Type]s keyed by class name (Step #17),',
    );
    buffer.writeln('  /// parallel to [bridgeClassThunks].');
    buffer.writeln('  static Map<String, Type> bridgeClassTypes() {');
    buffer.writeln('    return {');
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln('      ...$alias.$pkgClassName.bridgeClassTypes(),');
      }
    }
    buffer.writeln('    };');
    buffer.writeln('  }');
    buffer.writeln();

    // classSourceUris()
    buffer.writeln(
      '  /// Returns a map of class names to their canonical source URIs.',
    );
    buffer.writeln('  ///');
    buffer.writeln(
      '  /// Used for deduplication when the same class is exported through',
    );
    buffer.writeln(
      '  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).',
    );
    buffer.writeln('  static Map<String, String> classSourceUris() {');
    buffer.writeln('    return {');
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln('      ...$alias.$pkgClassName.classSourceUris(),');
      }
    }
    buffer.writeln('    };');
    buffer.writeln('  }');
    buffer.writeln();

    // bridgedEnums()
    buffer.writeln('  /// Returns all bridged enum definitions.');
    buffer.writeln('  static List<BridgedEnumDefinition> bridgedEnums() {');
    buffer.writeln('    return [');
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln('      ...$alias.$pkgClassName.bridgedEnums(),');
      }
    }
    buffer.writeln('    ];');
    buffer.writeln('  }');
    buffer.writeln();

    // globalFunctions()
    buffer.writeln('  /// Returns all global functions.');
    buffer.writeln(
      '  static Map<String, NativeFunctionImpl> globalFunctions() {',
    );
    buffer.writeln('    return {');
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln('      ...$alias.$pkgClassName.globalFunctions(),');
      }
    }
    buffer.writeln('    };');
    buffer.writeln('  }');
    buffer.writeln();

    // registerBridges()
    buffer.writeln('  /// Register all bridges with the interpreter.');
    buffer.writeln(
      '  static void registerBridges(D4rt interpreter, String importPath, {bool onlyOwnPackage = false}) {',
    );
    for (final pkgName in sortedPackages) {
      if (packageFiles.containsKey(pkgName)) {
        final alias = 'pkg_${pkgName.replaceAll('-', '_')}';
        final pkgClassName = 'Package${_toPascalCase(pkgName)}Bridge';
        buffer.writeln(
          '    $alias.$pkgClassName.registerBridges(interpreter, importPath, onlyOwnPackage: onlyOwnPackage);',
        );
      }
    }
    buffer.writeln('  }');
    buffer.writeln();

    // getImportBlock()
    buffer.writeln('  /// Returns the import block for scripts.');
    buffer.writeln('  static String getImportBlock() {');
    buffer.writeln("    return \"import '${mapping.barrelImport}';\\n\";");
    buffer.writeln('  }');
    buffer.writeln();

    // subPackageBarrels() — must match the API surface of the standalone
    // module bridge (bridge_generator.dart) because the generated
    // dartscript.b.dart unconditionally calls `<Module>Bridge.subPackageBarrels()`.
    // Returns barrel URIs for the module's required sub-packages that have
    // bridged content (every package other than the module's primary package),
    // mirroring the standalone path so registration behaviour is identical.
    final primaryPackage = _packageNameFromBarrelUri(mapping.barrelImport);
    final subPackageBarrels =
        sortedPackages
            .where(
              (pkg) => packageFiles.containsKey(pkg) && pkg != primaryPackage,
            )
            .map((pkg) => 'package:$pkg/$pkg.dart')
            .toList()
          ..sort();
    buffer.writeln(
      '  /// Returns barrel import URIs for sub-packages with bridged content.',
    );
    buffer.writeln('  static List<String> subPackageBarrels() {');
    if (subPackageBarrels.isEmpty) {
      buffer.writeln('    return const [];');
    } else {
      buffer.writeln('    return const [');
      for (final barrel in subPackageBarrels) {
        buffer.writeln("      '$barrel',");
      }
      buffer.writeln('    ];');
    }
    buffer.writeln('  }');

    buffer.writeln('}');

    return buffer.toString();
  }

  /// Extracts the package name from a `package:<pkg>/<path>` barrel URI.
  /// Returns null for non-package URIs (e.g. `dart:ui`, relative paths).
  String? _packageNameFromBarrelUri(String barrelUri) {
    const prefix = 'package:';
    if (!barrelUri.startsWith(prefix)) return null;
    final rest = barrelUri.substring(prefix.length);
    final slash = rest.indexOf('/');
    return slash > 0 ? rest.substring(0, slash) : rest;
  }

  /// Extracts package name from a source file path.
  String? _extractPackageName(String sourceFile) {
    final package = SourcePackage.of(sourceFile);
    if (package == null) return null;
    // Fall back to the directory name when the pubspec cannot be read.
    return package.name ?? p.posix.basename(package.root);
  }

  /// Extracts package name from a package URI (e.g., 'package:dcli_core/dcli_core.dart' -> 'dcli_core').
  String? _extractPackageNameFromUri(String uri) {
    if (!uri.startsWith('package:')) return null;
    final match = RegExp(r'^package:([^/]+)/').firstMatch(uri);
    return match?.group(1);
  }

  /// Returns combined exclusions for modules that include the given package.
  ///
  /// Looks up which modules have this package in their `requiredPackages` set
  /// and returns the merged exclusions from only those modules.
  _ModuleExclusions _getExclusionsForPackage(String packageName) {
    final excludeClasses = <String>{};
    final excludeFunctions = <String>{};
    final excludeConstructors = <String>{};
    final excludeVariables = <String>{};
    final excludeSourcePatterns = <String>{};

    // Find all modules that include this package
    for (final mapping in _barrelMappings.values) {
      if (mapping.requiredPackages.contains(packageName)) {
        final moduleExclusions = _moduleExclusions[mapping.moduleName];
        if (moduleExclusions != null) {
          excludeClasses.addAll(moduleExclusions.excludeClasses);
          excludeFunctions.addAll(moduleExclusions.excludeFunctions);
          excludeConstructors.addAll(moduleExclusions.excludeConstructors);
          excludeVariables.addAll(moduleExclusions.excludeVariables);
          excludeSourcePatterns.addAll(moduleExclusions.excludeSourcePatterns);
        }
      }
    }

    return _ModuleExclusions(
      excludeClasses: excludeClasses,
      excludeFunctions: excludeFunctions,
      excludeConstructors: excludeConstructors,
      excludeVariables: excludeVariables,
      excludeSourcePatterns: excludeSourcePatterns,
    );
  }

  /// Calculates relative import path from one file to another.
  String _relativeImportPath(String from, String to) {
    // Both paths should be lib/ relative
    final fromDir = p.dirname(from);
    final toFile = to;

    // Strip lib/ prefix for calculation
    final fromDirClean = fromDir.startsWith('lib/')
        ? fromDir.substring(4)
        : fromDir;
    final toFileClean = toFile.startsWith('lib/')
        ? toFile.substring(4)
        : toFile;

    // Calculate relative path (POSIX separators for valid Dart import URIs).
    return toImportUri(p.relative(toFileClean, from: fromDirClean));
  }

  /// Converts a snake_case or kebab-case string to PascalCase.
  String _toPascalCase(String input) {
    return input
        .split(RegExp(r'[_-]'))
        .map(
          (part) => part.isEmpty
              ? ''
              : part[0].toUpperCase() + part.substring(1).toLowerCase(),
        )
        .join();
  }
}

/// Stores exclusion patterns for a single module.
class _ModuleExclusions {
  final Set<String> excludeClasses;
  final Set<String> excludeFunctions;
  final Set<String> excludeConstructors;
  final Set<String> excludeVariables;
  final Set<String> excludeSourcePatterns;

  _ModuleExclusions({
    Set<String>? excludeClasses,
    Set<String>? excludeFunctions,
    Set<String>? excludeConstructors,
    Set<String>? excludeVariables,
    Set<String>? excludeSourcePatterns,
  }) : excludeClasses = excludeClasses ?? {},
       excludeFunctions = excludeFunctions ?? {},
       excludeConstructors = excludeConstructors ?? {},
       excludeVariables = excludeVariables ?? {},
       excludeSourcePatterns = excludeSourcePatterns ?? {};
}
