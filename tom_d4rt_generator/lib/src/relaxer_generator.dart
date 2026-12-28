/// D4rt Relaxer Generator — Auto-generates GEN-079 type-relaxing wrappers.
///
/// Generates relaxer wrappers from pre-collected data gathered during bridge
/// code generation and the analyzer. The bridge generator records generic
/// extraction sites (e.g., `extractBridgedArg<Animation<double>>`) and GEN-075
/// class names during code emission, then passes them to this generator.
///
/// Produces:
///
/// 1. **Wrapper classes** (`$RelaxedAnimation<V>`, `$RelaxedValueNotifier<V>`, …)
///    that extend or implement the generic base type with correct delegation.
/// 2. **Per-module factory functions** with switch-based type-arg dispatch.
/// 3. **A `registerRelaxers()` function** that registers all factories with
///    `D4.registerGenericTypeWrapper()`.
///
/// See `doc/generics_wrapper_and_type_relaxation_strategy.md` for the full
/// design rationale and architecture.
library;

import 'dart:io';

import 'package:meta/meta.dart' show visibleForTesting;
import 'package:path/path.dart' as p;

import 'bounded_dispatch.dart';
import 'bridge_config.dart';
import 'bridge_generator.dart'
    show
        voidCallbackYieldStatement,
        ClassInfo,
        ConstructorInfo,
        FunctionTypeInfo,
        GenericExtractionSite,
        MemberInfo,
        ParameterInfo,
        rejectUnknownNamedArgsStatement;
import 'file_generators.dart' show ensureBDartExtension;
import 'generated_stamp.dart';
import 'imported_names.dart';
import 'type_arg_selector.dart';
import 'generic_constructor_generator.dart' show generateGenericConstructor;
import 'generic_interceptor_generator.dart' show generateGenericInterceptor;
import 'generation_timings.dart';

// =============================================================================
// Result types
// =============================================================================

/// Result of relaxer generation.
class RelaxerGenerationResult {
  /// The output file path written (null if generation was skipped).
  final String? outputFile;

  /// Number of wrapper classes generated.
  final int wrapperClassesGenerated;

  /// Number of factory functions generated.
  final int factoryFunctionsGenerated;

  /// Errors that prevented generation.
  final List<String> errors;

  /// Non-fatal warnings.
  final List<String> warnings;

  /// The part files written beside [outputFile] when the relaxer output was
  /// too large for one file; empty when it fits in one.
  final List<String> partFiles;

  /// Every file written: [outputFile] and its [partFiles].
  List<String> get writtenFiles => [?outputFile, ...partFiles];

  const RelaxerGenerationResult({
    this.outputFile,
    this.wrapperClassesGenerated = 0,
    this.factoryFunctionsGenerated = 0,
    this.errors = const [],
    this.warnings = const [],
    this.partFiles = const [],
  });

  bool get isSuccess => errors.isEmpty;
}

/// Collected information about a generic base type that needs a relaxer.
class _RelaxerTarget {
  /// The unparameterized class name (e.g., 'ValueNotifier').
  final String baseTypeName;

  /// ClassInfo from the global lookup (may be null if not found).
  final ClassInfo? classInfo;

  /// Whether this class has GEN-075 constructor switches (D4rt constructs it).
  final bool hasConstructorSwitch;

  /// Per-module type arguments: moduleName → `Set<innerTypeArgString>`.
  final Map<String, Set<String>> moduleTypeArgs;

  _RelaxerTarget({
    required this.baseTypeName,
    this.classInfo,
    this.hasConstructorSwitch = false,
    Map<String, Set<String>>? moduleTypeArgs,
  }) : moduleTypeArgs = moduleTypeArgs ?? {};

  /// All unique non-dynamic type args across all modules.
  Set<String> get allTypeArgs => moduleTypeArgs.values.expand((s) => s).toSet();
}

// =============================================================================
// Main entry point
// =============================================================================

/// The largest relaxer output, in bytes, that is written as one file.
///
/// Above it the generic constructor factories - one per constructor,
/// each a dispatch function with its bounded leaves - move into `part` files
/// beside the relaxer file, packed in order up to this size each. A part file
/// belongs to the same library, so the factories keep their private names
/// and the library's imports, and the code is the same as in one file.
///
/// Why: the Flutter twins' relaxer file reached 93 MB at generator 1.63.0,
/// and GitHub refuses a push with a file above 100 MB (and warns above
/// 50 MB). The files are written as emitted, without the formatter (which
/// would add about a quarter), so a part is at most
/// 25 MB, half the twins' 50 MB guard.
const int defaultRelaxerMaxFileBytes = 25 * 1000 * 1000;

/// The file name of part [index] (1-based) of the relaxer file
/// [relaxerFileName] (`flutter_relaxers.b.dart` → `flutter_relaxers_part1.b.dart`).
@visibleForTesting
String relaxerPartFileName(String relaxerFileName, int index) {
  final stem = relaxerFileName.endsWith('.b.dart')
      ? relaxerFileName.substring(0, relaxerFileName.length - 7)
      : p.basenameWithoutExtension(relaxerFileName);
  return '${stem}_part$index.b.dart';
}

/// Marks where the generic constructor factory functions go in the main
/// relaxer file: inline when the output fits in one file, removed when they
/// move to part files.
const String _rc2FactoriesMarker = '// @@d4rtgen-rc2-factories@@\n';

/// Generates relaxer wrapper classes and factory functions.
///
/// Uses pre-collected data from the bridge generator rather than scanning
/// generated files. The bridge generator records generic extraction sites
/// and GEN-075 class names during code emission.
///
/// Parameters:
/// - [config]: The bridge configuration.
/// - [projectPath]: Absolute path to the project root.
/// - [globalClassLookup]: Map of class name → ClassInfo from the orchestrator.
/// - [genericExtractionSites]: Pre-collected generic extraction sites from bridge generation.
/// - [gen075Classes]: Class names with GEN-075 type-dispatch constructor switches.
/// - [onWarning]: Optional callback for non-fatal warnings.
/// - [writeFile]: Optional sink that receives `(relativePath, content)` instead
///   of writing directly to the filesystem. The build_runner path passes this
///   so relaxer output is written through the build asset writer rather than
///   `dart:io`. When null, the file is written directly under [projectPath].
/// - [importedNames]: the names the relaxer file's imports
///   ([relaxerImportUris]) make nameable. Given, a bridged class
///   is a wrapper target or type argument exactly when its name is in it -
///   independent of how its source file is spelled; a bridged class whose
///   name is ambiguous there is skipped with a warning naming the libraries.
///   Null keeps the path-based scope rule ([bridgedClassNames] rescues a
///   bridged `package:<pkg>/src/` class).
/// - [maxFileBytes]: the largest output written as one file; above it the
///   generic constructor factories move into part files (see
///   [defaultRelaxerMaxFileBytes]).
///   Parts are written only when the generator writes the files itself: a
///   build_runner [writeFile] sink can only write its declared output, so
///   there the output stays one file and a warning names its size.
/// - [publicImportTargets]: with [importedNames], maps the declaring library
///   of a type the relaxer text names but its imports do not make nameable
///   (a parameter type from a library no module covers, e.g. Flutter's
///   `TextInputFormatter` in a `package:material_ui` bridge) to the library
///   the file imports it through, `show`n by name (02_flutterm6).
Future<RelaxerGenerationResult> generateRelaxers({
  required BridgeConfig config,
  required String projectPath,
  required Map<String, ClassInfo> globalClassLookup,
  List<GenericExtractionSite> genericExtractionSites = const [],
  Set<String> gen075Classes = const {},
  void Function(String)? onWarning,
  Future<void> Function(String relativePath, String content)? writeFile,
  int maxFileBytes = defaultRelaxerMaxFileBytes,
  Set<String>? bridgedClassNames,
  ImportedNames? importedNames,
  PublicImportTargets? publicImportTargets,
}) async {
  // relaxerOutputPath always has a value (auto-derived default), but guard
  // for programmatic callers who pass a config with the constructor default.
  final outputPath = config.relaxerOutputPath;
  final relaxerRelPath = ensureBDartExtension(outputPath);

  final errors = <String>[];
  final warnings = <String>[];

  void warn(String msg) {
    warnings.add(msg);
    onWarning?.call(msg);
  }

  // Writes [content] to the relaxer output (or to [relPath], a part file
  // beside it), honouring the [writeFile] sink when provided (build_runner)
  // and falling back to direct `dart:io` writes.
  Future<String> emit(String content, {String? relPath}) async {
    final target = relPath ?? relaxerRelPath;
    if (writeFile != null) {
      await timedPhase(
        TimingPhase.outputWrite,
        () => writeFile(target, content),
      );
      return target;
    }
    final outputFilePath = p.join(projectPath, target);
    final outputDir = Directory(p.dirname(outputFilePath));
    if (!outputDir.existsSync()) {
      outputDir.createSync(recursive: true);
    }
    await timedPhase(
      TimingPhase.outputWrite,
      () => writeGeneratedFile(outputFilePath, content),
    );
    return outputFilePath;
  }

  // Deletes the part files of an earlier run that this run does not write
  // (fewer parts, or none), so no stale part is left beside the relaxer file.
  // Only when the generator writes the files itself.
  void deleteStaleParts(Set<String> keep) {
    if (writeFile != null) return;
    final dir = Directory(p.dirname(p.join(projectPath, relaxerRelPath)));
    if (!dir.existsSync()) return;
    final mainName = p.basename(relaxerRelPath);
    final stem = mainName.substring(0, mainName.length - '.b.dart'.length);
    final partPattern = RegExp('^${RegExp.escape(stem)}_part\\d+\\.b\\.dart\$');
    for (final file in dir.listSync().whereType<File>()) {
      final name = p.basename(file.path);
      if (partPattern.hasMatch(name) && !keep.contains(name)) {
        file.deleteSync();
      }
    }
  }

  // Emits a no-op stub so the dartscript.b.dart import of `relaxers.b.dart`
  // (and its `registerGenericConstructors()` / `registerRelaxers()` calls)
  // always resolves, even when nothing relaxer-worthy was discovered.
  Future<RelaxerGenerationResult> emitStub(String reason) async {
    final stub = StringBuffer();
    _writeFileHeader(stub, config);
    stub.writeln();
    stub.writeln('// $reason');
    stub.writeln(
      '// Emitting empty stubs so the dartscript registration calls',
    );
    stub.writeln(
      '// to registerRelaxers() / registerGenericConstructors() resolve.',
    );
    stub.writeln();
    stub.writeln('/// No-op: no GEN-079 relaxer wrappers for this package.');
    stub.writeln('void registerRelaxers() {}');
    stub.writeln();
    stub.writeln(
      '/// No-op: no generic constructor factories for this package.',
    );
    stub.writeln('void registerGenericConstructors() {}');
    final outputFilePath = await emit(stub.toString());
    deleteStaleParts(const {});
    print('  RELAXER: Generated empty stub ($reason) → $outputFilePath');
    return RelaxerGenerationResult(
      outputFile: outputFilePath,
      warnings: warnings,
    );
  }

  // Scan for user-defined relaxers BEFORE the early bails.
  //
  // This used to run at Step 3, after both exits below had already returned a
  // stub — so a package whose only relaxer content is hand-written user
  // relaxers got an empty `relaxers.b.dart` and its relaxers were dropped
  // SILENTLY: nothing had looked for them yet, so no warning could name them.
  //
  // It is an inconsistency with the generator's own later intent rather than
  // an open question: the GEN-095 exit at Step 4 already includes
  // `userRelaxers.isEmpty` in its condition, so user relaxers alone were
  // always meant to keep the file non-stub. The two earlier exits predate that
  // and were never revisited.
  //
  // The scan is a filesystem walk of one directory and depends on nothing
  // computed below, so it moves freely.
  final userRelaxers = scanUserRelaxers(
    outputPath,
    projectPath,
    warn,
    packageName: config.name,
  );

  // -------------------------------------------------------------------------
  // Step 1: Use pre-collected generic extraction sites from bridge generator
  // -------------------------------------------------------------------------
  if (genericExtractionSites.isEmpty && userRelaxers.isEmpty) {
    warn('No generic extraction sites collected during bridge generation');
    return emitStub('No generic extraction sites collected');
  }

  // -------------------------------------------------------------------------
  // Step 2: Build RelaxerTarget list from pre-collected extraction data
  // -------------------------------------------------------------------------
  // Build set of in-scope package prefixes from module barrel URIs.
  // Types from external packages (package:meta, package:vector_math, etc.)
  // are not importable in the generated relaxer file and must be excluded.
  final inScopePackagePrefixes = <String>{};
  for (final module in config.modules) {
    final barrel = module.barrelImport;
    if (barrel == null) continue;
    if (barrel.startsWith('dart:')) {
      // dart: core libraries are always in scope
      final colonEnd = barrel.indexOf('/', 5);
      inScopePackagePrefixes.add(
        colonEnd > 0 ? barrel.substring(0, colonEnd + 1) : barrel,
      );
    } else if (barrel.startsWith('package:')) {
      // Extract package name: 'package:flutter/material.dart' → 'package:flutter/'
      final slashIdx = barrel.indexOf('/');
      if (slashIdx > 0) {
        inScopePackagePrefixes.add(barrel.substring(0, slashIdx + 1));
      }
    }
  }

  // Reduction knob: when `generateAllRelaxers` is false, restrict the
  // combinatorial `allConcreteBridgedTypes`/`allBridgedTypes` enumerations
  // (Categories B and C) to the union of the type-args discovered from real
  // extraction sites, the explicit `relaxerClasses`, and
  // `additionalRelaxerTypes`. A null allowlist means "generate everything"
  // (the default) and the enumerations are left untouched.
  final Set<String>? reducedTypeArgAllowlist = config.generateAllRelaxers
      ? null
      : _buildReducedTypeArgAllowlist(config, genericExtractionSites);

  // A bridged class whose name two imported libraries export
  // from different declarations cannot be written unprefixed; it is left out
  // (by [_isReachableViaBarrels]) and named here once.
  if (importedNames != null) {
    for (final name in globalClassLookup.keys.toList()..sort()) {
      final libraries = importedNames.ambiguous[name];
      if (libraries == null) continue;
      warn(
        '$name is exported by more than one imported library '
        '(${libraries.join(', ')}) - ambiguous in the relaxer file, skipped '
        'as a relaxer type',
      );
    }
  }

  final targets = _buildRelaxerTargets(
    genericExtractionSites,
    globalClassLookup,
    gen075Classes,
    inScopePackagePrefixes,
    warn,
    reducedTypeArgAllowlist,
    bridgedClassNames: bridgedClassNames,
    importedNames: importedNames,
  );

  // `userRelaxers.isEmpty` for the same reason as Step 1 — a package
  // with no class eligible for a generic constructor factory but a
  // hand-written relaxer has nothing to put in `targets` and still has
  // something to register.
  if (targets.isEmpty && userRelaxers.isEmpty) {
    warn('No relaxer targets identified after filtering');
    return emitStub('No relaxer targets after filtering');
  }

  // -------------------------------------------------------------------------
  // Step 3: Generate the output file
  // -------------------------------------------------------------------------
  final buffer = StringBuffer();

  // Header
  _writeFileHeader(buffer, config);

  // Imports — collect from module barrel URIs
  _writeImports(buffer, config);

  // Numeric coercion helper (int→double for d4rt integer literals)
  _writeNumericCoercionHelper(buffer);

  // Wrapper classes
  var wrappersGenerated = 0;
  for (final target in targets) {
    if (target.classInfo == null) {
      warn('No ClassInfo for ${target.baseTypeName} — skipping wrapper');
      continue;
    }
    // Only generate wrappers for single-type-parameter classes
    if (target.classInfo!.typeParameters.length != 1) {
      warn(
        '${target.baseTypeName} has ${target.classInfo!.typeParameters.length} '
        'type params — skipping wrapper (only single-param supported)',
      );
      continue;
    }
    // GEN-095: Skip wrappers for base types that live under a package's
    // private `lib/src/` tree — the relaxer file imports the barrel URI
    // (e.g. `package:dcli/dcli.dart`), so a private `ScopeKey` in
    // `package:dcli/src/...` cannot be referenced as a bare identifier
    // and the wrapper's `extends ScopeKey` won't resolve.
    if (!_isReachableViaBarrels(
      target.classInfo!,
      inScopePackagePrefixes,
      bridgedClassNames,
      importedNames,
    )) {
      warn(
        '${target.baseTypeName} is not re-exported by any barrel import — '
        'skipping wrapper',
      );
      continue;
    }
    final wrapperCode = _generateWrapperClass(
      target.baseTypeName,
      target.classInfo!,
      globalClassLookup,
      warn,
    );
    if (wrapperCode != null) {
      buffer.writeln(wrapperCode);
      wrappersGenerated++;
    }
  }

  // Per-module factory functions
  var factoriesGenerated = 0;
  final factoryNames = <String, List<String>>{}; // baseType → [factoryNames]
  for (final target in targets) {
    if (target.classInfo == null) continue;
    if (target.classInfo!.typeParameters.length != 1) continue;
    // GEN-095: Skip factory functions for base types whose wrapper was
    // skipped (unreachable via barrel imports). Emitting a factory that
    // references a nonexistent `$RelaxedX` class would leak a compile
    // error into the generated relaxer file.
    if (!_isReachableViaBarrels(
      target.classInfo!,
      inScopePackagePrefixes,
      bridgedClassNames,
      importedNames,
    )) {
      continue;
    }

    for (final entry in target.moduleTypeArgs.entries) {
      final moduleName = entry.key;
      final typeArgs = entry.value;
      if (typeArgs.isEmpty) continue;

      final funcName = _factoryFunctionName(target.baseTypeName, moduleName);
      // Check if the type parameter bound allows nullable type args.
      // If the bound is non-null and not 'Object?', then T? won't satisfy
      // `extends Bound` and we must NOT emit nullable factory variants.
      final bound = target.classInfo!.typeParameters.values.first;
      final nullableArgsOk = bound == null || bound == 'Object?';
      final code = _generateFactoryFunction(
        target.baseTypeName,
        moduleName,
        typeArgs,
        funcName,
        allowNullableVariants: nullableArgsOk,
      );
      if (code.isEmpty) {
        continue; // All type args were filtered (e.g., self-referential bounds)
      }
      buffer.writeln(code);
      factoriesGenerated++;
      (factoryNames[target.baseTypeName] ??= []).add(funcName);
    }
  }

  var userRelaxerImports = '';

  // Add user relaxer imports if any exist
  if (userRelaxers.isNotEmpty) {
    // Insert user imports into the import section (before wrapper classes)
    // We generate the import at the top of the file by prepending
    final userImportBuf = StringBuffer();
    final importedUris = <String>{};
    for (final entry in userRelaxers) {
      if (importedUris.add(entry.importUri)) {
        userImportBuf.writeln("import '${entry.importUri}';");
      }
    }
    for (final entry in userRelaxers) {
      (factoryNames[entry.baseTypeName] ??= []).add(entry.factoryFunctionName);
    }
    // These imports must reach the file: without them `registerRelaxers()`
    // references a hand-written `relax<Type>` function the file never
    // imports — an undefined name in generated code. The import block is
    // already in `buffer`, so they are spliced in after the last import rather
    // than appended (an import after a declaration is not valid Dart).
    userRelaxerImports = userImportBuf.toString();
  }

  // Build generic-widget re-creator blocks for the configured
  // `recreatorClasses`. These reconstruct immutable widgets with the script's
  // <T> (instead of relaxer-wrapping them). Independent of generateAllRelaxers.
  final recreatorBlocks = <String>[];
  for (final rc in config.recreatorClasses) {
    final info = globalClassLookup[rc.className];
    if (info == null) {
      warn(
        'Re-creator ${rc.className}: no ClassInfo in bridge analysis — '
        'skipping',
      );
      continue;
    }
    final block = generateWidgetReCreator(
      rc.className,
      info,
      rc.innerTypes,
      globalClassLookup,
      warn,
    );
    if (block != null) recreatorBlocks.add(block);
  }

  // Build generic re-dispatch interceptor blocks for the configured
  // `genericInterceptors`. Each templates the `switch (typeName)` re-dispatch
  // half of a type-arg-keyed lookup (e.g. `RadioGroup.maybeOf<T>(context)`),
  // emitted inline into `registerRelaxers()` alongside the re-creators. Dormant
  // by default — an empty list contributes nothing, so committed output is
  // unchanged until a buildkit.yaml declares an interceptor.
  final genericInterceptorBlocks = <String>[];
  for (final gi in config.genericInterceptors) {
    final block = generateGenericInterceptor(gi);
    if (block.isNotEmpty) genericInterceptorBlocks.add(block);
  }

  // Registration function
  _writeRegistrationFunction(
    buffer,
    factoryNames,
    recreatorBlocks,
    genericInterceptorBlocks,
  );

  // -------------------------------------------------------------------------
  // Step 3b: Generate generic constructor registrations
  // -------------------------------------------------------------------------
  final rc2Factories = <String>[];
  final genericCtorCount = _writeGenericConstructorSection(
    buffer,
    rc2Factories,
    globalClassLookup,
    inScopePackagePrefixes,
    warn,
    reducedTypeArgAllowlist,
    yieldVoidCallbacks: config.yieldVoidCallbacks,
    strictNamedArgs: config.strictNamedArgsInAnyModule,
    genericConstructors: config.genericConstructors,
    bridgedClassNames: bridgedClassNames,
    importedNames: importedNames,
  );

  // -------------------------------------------------------------------------
  // Step 4: Write the output file
  // -------------------------------------------------------------------------
  // GEN-095: The dartscript.b.dart orchestrator unconditionally imports the
  // relaxer file and calls both `registerGenericConstructors()` and
  // `registerRelaxers()` whenever `config.modules.isNotEmpty`. Historically
  // this code path returned early and left a stale file on disk (or no file
  // at all), which broke packages where the barrel-reachability filter left
  // nothing to emit. Emit a minimal stub instead so the import always
  // resolves.
  if (wrappersGenerated == 0 &&
      factoriesGenerated == 0 &&
      userRelaxers.isEmpty &&
      recreatorBlocks.isEmpty &&
      genericInterceptorBlocks.isEmpty &&
      genericCtorCount == 0) {
    return emitStub(
      'GEN-095: No relaxers or RC-2 generic constructors reachable via barrels',
    );
  }

  var mainSource = _withUserRelaxerImports(
    buffer.toString(),
    userRelaxerImports,
  );
  var oneFile = _replaceRc2Marker(mainSource, rc2Factories.join());
  if (importedNames != null && publicImportTargets != null) {
    final typeImports = await signatureTypeImports(
      oneFile,
      importedNames: importedNames,
      declaringLibraries: _declaringLibrariesOf(globalClassLookup),
      publicImportTargets: publicImportTargets,
    );
    if (typeImports.isNotEmpty) {
      mainSource = _withUserRelaxerImports(mainSource, typeImports);
      oneFile = _replaceRc2Marker(mainSource, rc2Factories.join());
    }
  }
  final totalBytes = oneFile.length;
  final split = writeFile == null && totalBytes > maxFileBytes;
  if (writeFile != null && totalBytes > maxFileBytes) {
    warn(
      'relaxer output is $totalBytes bytes, above '
      '$maxFileBytes; a build_runner sink writes it as one file '
      '(run d4rtgen to split it into part files)',
    );
  }

  final partFiles = <String>[];
  final String outputFilePath;
  if (!split) {
    outputFilePath = await emit(oneFile);
    deleteStaleParts(const {});
  } else {
    final mainName = p.basename(relaxerRelPath);
    final parts = _packRelaxerParts(rc2Factories, maxFileBytes);
    final partNames = [
      for (var i = 0; i < parts.length; i++)
        relaxerPartFileName(mainName, i + 1),
    ];
    outputFilePath = await emit(
      _withPartDirectives(_replaceRc2Marker(mainSource, ''), partNames),
    );
    for (var i = 0; i < parts.length; i++) {
      final partSource = StringBuffer();
      _writePartHeader(partSource, config, mainName, i + 1, parts.length);
      parts[i].forEach(partSource.write);
      partFiles.add(
        await emit(
          partSource.toString(),
          relPath: p.join(p.dirname(relaxerRelPath), partNames[i]),
        ),
      );
    }
    deleteStaleParts(partNames.toSet());
  }

  print(
    '  RELAXER: Generated $wrappersGenerated wrapper classes, '
    '$factoriesGenerated factory functions, '
    '$genericCtorCount generic constructor registrations → $outputFilePath'
    '${partFiles.isEmpty ? '' : ' (+ ${partFiles.length} part files)'}',
  );

  return RelaxerGenerationResult(
    outputFile: outputFilePath,
    wrapperClassesGenerated: wrappersGenerated,
    factoryFunctionsGenerated: factoriesGenerated,
    errors: errors,
    warnings: warnings,
    partFiles: partFiles,
  );
}

// =============================================================================
// Step 2: Building relaxer targets
// =============================================================================

/// Builds the list of [_RelaxerTarget] from pre-collected extraction sites.
///
/// Groups extractions by base type, resolves ClassInfo from the global lookup,
/// and marks classes with GEN-075 constructor switches.
///
/// [inScopePackagePrefixes] limits type args in Step 2b/2c to types whose
/// sourceFile matches a module barrel package (e.g., 'package:flutter/').
/// Builds the reduced type-arg allowlist used when
/// `BridgeConfig.generateAllRelaxers` is `false`.
///
/// The allowlist is the union of: the bare type-arg names discovered from real
/// generic extraction sites (excluding `dynamic`), the configured
/// [BridgeConfig.relaxerClasses] class names, and the bare type names parsed
/// from [BridgeConfig.additionalRelaxerTypes] (which may be package-qualified
/// `package:uri:Type` entries).
Set<String> _buildReducedTypeArgAllowlist(
  BridgeConfig config,
  List<GenericExtractionSite> extractions,
) {
  return <String>{
    for (final site in extractions)
      if (site.typeArg != 'dynamic') site.typeArg,
    for (final rc in config.relaxerClasses) rc.className,
    for (final t in config.additionalRelaxerTypes) _bareRelaxerTypeName(t),
  };
}

/// Extracts the bare type name from an `additionalRelaxerTypes` entry.
///
/// Accepts a plain name (`'Duration'` → `'Duration'`) or a package-qualified
/// `'package:my_pkg/types.dart:MyType'` form (→ `'MyType'`), matching the
/// `recursiveBoundTypes` syntax.
String _bareRelaxerTypeName(String entry) {
  final lastColon = entry.lastIndexOf(':');
  if (lastColon < 0) return entry;
  return entry.substring(lastColon + 1);
}

List<_RelaxerTarget> _buildRelaxerTargets(
  List<GenericExtractionSite> extractions,
  Map<String, ClassInfo> globalClassLookup,
  Set<String> gen075Classes,
  Set<String> inScopePackagePrefixes,
  void Function(String) warn,
  Set<String>? reducedTypeArgAllowlist, {
  Set<String>? bridgedClassNames,
  ImportedNames? importedNames,
}) {
  // Group by base type → module → Set<typeArg>
  final grouped = <String, Map<String, Set<String>>>{};
  for (final site in extractions) {
    // Skip 'dynamic' — no mismatch possible
    if (site.typeArg == 'dynamic') continue;

    final moduleMap = grouped.putIfAbsent(site.baseTypeName, () => {});
    moduleMap.putIfAbsent(site.moduleName, () => {}).add(site.typeArg);
  }

  final targets = <_RelaxerTarget>[];
  for (final entry in grouped.entries) {
    final baseTypeName = entry.key;
    final moduleTypeArgs = entry.value;

    // Skip SDK generics (dart:core collections + dart:async types) — these are
    // handled by .cast() / stdlib bridges, not by relaxer wrappers.
    if (_sdkGenericTypesWithoutRelaxers.contains(baseTypeName)) continue;

    final classInfo = globalClassLookup[baseTypeName];
    if (classInfo == null) {
      warn(
        'No ClassInfo for generic base type "$baseTypeName" '
        '— it may be from dart:core or an unscanned package',
      );
    }

    targets.add(
      _RelaxerTarget(
        baseTypeName: baseTypeName,
        classInfo: classInfo,
        hasConstructorSwitch: gen075Classes.contains(baseTypeName),
        moduleTypeArgs: moduleTypeArgs,
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Step 2b: Add the classes with generic constructor factories that aren't
  // already targets.
  //
  // These classes have generic constructors and can be constructed with
  // erased type args (e.g., ButtonSegment<dynamic>). When such objects are
  // later passed into typed collection parameters (List<ButtonSegment<String>>),
  // the GEN-079 wrapper resolution in D4.coerceList needs a registered factory
  // to re-type them. Without this, Fix A cannot handle these classes.
  // -------------------------------------------------------------------------
  final existingTargetNames = targets.map((t) => t.baseTypeName).toSet();
  // GEN-095: Restrict type args to classes reachable via the barrel
  // imports (excludes `package:<pkg>/src/` private types).
  // When reduced, restrict the injected candidate type-args to the
  // allowlist (discovered extraction sites ∪ relaxerClasses ∪
  // additionalRelaxerTypes). Null allowlist ⇒ generate-everything (default).
  final allConcreteBridgedTypes =
      globalClassLookup.entries
          .where((e) => !e.value.isAbstract && !e.value.isSealed)
          .where(
            (e) => _isReachableViaBarrels(
              e.value,
              inScopePackagePrefixes,
              bridgedClassNames,
              importedNames,
            ),
          )
          .where(
            (e) =>
                reducedTypeArgAllowlist == null ||
                reducedTypeArgAllowlist.contains(e.key),
          )
          .map((e) => e.key)
          .toList()
        ..sort();

  for (final className in gen075Classes) {
    if (existingTargetNames.contains(className)) continue;
    if (_sdkGenericTypesWithoutRelaxers.contains(className)) continue;

    final classInfo = globalClassLookup[className];
    if (classInfo == null) continue;
    if (classInfo.typeParameters.length != 1) continue;
    if (classInfo.isAbstract || classInfo.isSealed) continue;

    // Build eligible type args: primitives + concrete bridged types satisfying
    // the type parameter bound, matching generic constructor coverage.
    final typeParamBound = classInfo.typeParameters.values.first;
    final isUnbounded = typeParamBound == null || typeParamBound == 'Object?';
    final eligibleTypeArgs = <String>{};

    // Always include primitives for unbounded type params
    if (isUnbounded) {
      eligibleTypeArgs.addAll(_rc2PrimitiveTypes);
      eligibleTypeArgs.addAll(const ['dynamic', 'Object', 'Object?']);
    }

    // Add concrete bridged types that satisfy the bound
    for (final typeName in allConcreteBridgedTypes) {
      if (typeName == className) continue;
      if (!isUnbounded &&
          !_rc2SatisfiesBound(typeName, typeParamBound, globalClassLookup)) {
        continue;
      }
      eligibleTypeArgs.add(typeName);
    }

    if (eligibleTypeArgs.isEmpty) continue;

    targets.add(
      _RelaxerTarget(
        baseTypeName: className,
        classInfo: classInfo,
        hasConstructorSwitch: true,
        moduleTypeArgs: {'rc2': eligibleTypeArgs},
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Step 2c: Expand existing targets with type args from generic
  // constructor nested generics.
  //
  // When a class with a generic constructor factory has a constructor param
  // like `Animatable<T>`, and the class handles T=Color (etc.), we need the
  // Animatable relaxer factory to have a 'Color' case. Without this,
  // D4.extractBridgedArg can't create $RelaxedAnimatable<Color> for the
  // ColorTween→Animatable<Color> nullability mismatch (Fix D, failure #8).
  // -------------------------------------------------------------------------
  final targetByName = {for (final t in targets) t.baseTypeName: t};

  // GEN-094: Iterate every class that will get a generic constructor
  // factory, not just `gen075Classes`. The factory for class X is emitted
  // by `_writeGenericConstructorSection` for every non-abstract, non-sealed
  // single-type-param class in globalClassLookup — so the set of classes
  // whose factories pass nested `Animatable<T>`-style args is strictly
  // larger than `gen075Classes`. Without this expansion, a script like
  // `TweenSequenceItem<Color?>(tween: ColorTween(...))` hits the 'Color'
  // case in the TweenSequenceItem factory (nullability is erased to base
  // typeName), tries to extract `Animatable<Color>` from an `Animatable<Color?>`
  // value, and fails — because the Animatable relaxer factory has no 'Color'
  // case to bridge the generic invariance.
  final rc2EligibleClasses = <String>{
    ...gen075Classes,
    for (final entry in globalClassLookup.entries)
      if (entry.value.typeParameters.length == 1 &&
          !entry.value.isAbstract &&
          !entry.value.isSealed &&
          entry.value.constructors.any((c) => !c.isFactory))
        entry.key,
  };

  for (final className in rc2EligibleClasses) {
    final classInfo = globalClassLookup[className];
    if (classInfo == null) continue;
    if (classInfo.typeParameters.length != 1) continue;

    final typeParamName = classInfo.typeParameters.keys.first;
    final tPattern = RegExp('\\b${RegExp.escape(typeParamName)}\\b');

    // Scan all constructor params for nested generic references
    for (final ctor in classInfo.constructors) {
      if (ctor.isFactory) continue;
      for (final param in ctor.parameters) {
        final pType = param.type.replaceAll('?', '');
        // Skip exact T match (handled by direct cast, not nested generic)
        if (pType == typeParamName) continue;
        // Check if param type contains T in a nested generic position
        if (!tPattern.hasMatch(pType)) continue;
        // Must be a generic type (contains <...>)
        if (!pType.contains('<')) continue;

        // Extract the nested base type (e.g., Animatable<T> → Animatable)
        final nestedBaseType = pType.substring(0, pType.indexOf('<'));
        if (_sdkGenericTypesWithoutRelaxers.contains(nestedBaseType)) continue;

        final existingTarget = targetByName[nestedBaseType];
        if (existingTarget == null) continue;

        // Add all concrete bridged types to this target's `rc2` module,
        // ensuring the factory covers all types the generic class handles.
        // GEN-094: Respect the existingTarget's type parameter bound —
        // `$RelaxedRenderObjectWithChildMixin<num>` is invalid because V
        // extends RenderObject. Only add type args that satisfy the bound.
        var rc2Set = existingTarget.moduleTypeArgs['rc2'];
        if (rc2Set == null) {
          rc2Set = <String>{};
          existingTarget.moduleTypeArgs['rc2'] = rc2Set;
        }
        final targetBound =
            existingTarget.classInfo?.typeParameters.values.firstOrNull;
        final targetIsUnbounded =
            targetBound == null || targetBound == 'Object?';
        if (targetIsUnbounded) {
          rc2Set.addAll(_rc2PrimitiveTypes);
        } else {
          for (final prim in _rc2PrimitiveTypes) {
            if (_rc2SatisfiesBound(prim, targetBound, globalClassLookup)) {
              rc2Set.add(prim);
            }
          }
        }
        for (final typeName in allConcreteBridgedTypes) {
          if (!targetIsUnbounded &&
              !_rc2SatisfiesBound(typeName, targetBound, globalClassLookup)) {
            continue;
          }
          rc2Set.add(typeName);
        }
        break; // One param is enough to trigger expansion for this class
      }
    }
  }

  // Sort by name for deterministic output
  targets.sort((a, b) => a.baseTypeName.compareTo(b.baseTypeName));
  return targets;
}

/// SDK generic base types that never get a GEN-079 relaxer wrapper.
///
/// Relaxer wrappers only apply to *application-package* generics scanned from
/// module barrels. Two families of SDK generic are handled elsewhere and must
/// be skipped here — silently, since there is no scanned `ClassInfo` for an SDK
/// type and attempting a wrapper is impossible:
///
///  * **`dart:core` collections** (`List`, `Set`, `Map`, `Iterable`,
///    `Iterator`, `Comparable`) — relaxed by the bridge generator via `.cast()`
///    conversions instead of wrapper classes.
///  * **`dart:async` generics** (`Future`, `Stream`, `FutureOr`,
///    `StreamSubscription`, `StreamConsumer`, `StreamTransformer`, `EventSink`,
///    `StreamSink`) — provided by D4rt's stdlib bridges
///    (`tom_d4rt/lib/src/stdlib/async/`), so no application-level relaxer is
///    needed. `FutureOr` is a union type (`Future<T> | T`), not a class, and can
///    never be wrapped at all.
///
/// Listing these by name keeps the relaxer output free of spurious
/// "No ClassInfo for generic base type" / "skipping wrapper" warnings for SDK
/// generics that appear in bridged method signatures.
const _sdkGenericTypesWithoutRelaxers = {
  // dart:core collections — relaxed via .cast().
  'List',
  'Set',
  'Map',
  'Iterable',
  'Iterator',
  'Comparable',
  // dart:async generics — provided by stdlib bridges.
  'Future',
  'Stream',
  'FutureOr',
  'StreamSubscription',
  'StreamConsumer',
  'StreamTransformer',
  'EventSink',
  'StreamSink',
};

// =============================================================================
// Step 3a: File header and imports
// =============================================================================

/// The analyzer ignores of every relaxer file; a part file needs its own.
const String _ignoreForFileLine =
    '// ignore_for_file: unused_import, invalid_implementation_override, deprecated_member_use, sort_child_properties_last, invalid_use_of_protected_member, unnecessary_non_null_assertion, invalid_use_of_visible_for_testing_member, unused_local_variable, unintended_html_in_doc_comment, non_constant_identifier_names, unreachable_switch_case, must_call_super, no_logic_in_create_state, unused_field, unused_element, unnecessary_cast, no_leading_underscores_for_local_identifiers, prefer_is_empty, unnecessary_question_mark, empty_constructor_bodies, prefer_const_constructors_in_immutables, prefer_final_fields, use_key_in_widget_constructors, annotate_overrides, unnecessary_import\n'
    '$generatedFileIgnoreLine';

void _writeFileHeader(StringBuffer buffer, BridgeConfig config) {
  buffer.writeln(generatedStampLine());
  buffer.writeln('/// D4rt GEN-079 Relaxer Wrappers for ${config.name}');
  buffer.writeln('///');
  buffer.writeln(
    '/// Auto-generated wrapper classes and factory functions for generic',
  );
  buffer.writeln(
    '/// type relaxation. These enable `extractBridgedArg<Base<Arg>>` to',
  );
  buffer.writeln(
    '/// succeed when the runtime value has `<dynamic>` type arguments.',
  );
  buffer.writeln('///');
  buffer.writeln('/// DO NOT EDIT — generated by d4rtgen relaxer generator.');
  buffer.writeln('library;');
  buffer.writeln();
  buffer.writeln(_ignoreForFileLine);
  buffer.writeln();
}

/// Emits the numeric coercion helper into the generated file (called once,
/// immediately after imports).
///
/// D4rt returns `int` for integer literals even when the declared return type
/// is `double` or `double?`.  Without coercion, `as V` casts in relaxer
/// wrapper `resolve()` methods throw "type 'int' is not a subtype of type
/// 'double?'" when the wrapped callback yields an int.
void _writeNumericCoercionHelper(StringBuffer buffer) {
  buffer.writeln(
    '/// Numeric coercion helper: converts int→double when needed for type V.',
  );
  buffer.writeln('/// D4rt returns `int` for integer literals even when');
  buffer.writeln('/// the declared return type is `double` or `double?`.');
  buffer.writeln('V _coerceToV<V>(dynamic v) {');
  buffer.writeln('  if (v is int && v is! V) {');
  buffer.writeln('    final d = v.toDouble();');
  buffer.writeln('    if (d is V) return d as V;');
  buffer.writeln('  }');
  buffer.writeln('  return v as V;');
  buffer.writeln('}');
  buffer.writeln();
}

void _writeImports(StringBuffer buffer, BridgeConfig config) {
  // Import D4 runtime for registration
  final d4rtImport = config.d4rtImport ?? 'package:tom_d4rt/d4rt.dart';
  buffer.writeln("import '$d4rtImport' show D4;");
  buffer.writeln();

  // Import all barrel files from modules to get access to all types
  final uris = relaxerImportUris(config);
  final dartImports = uris.where((u) => u.startsWith('dart:')).toList();
  final packageImports = uris.where((u) => u.startsWith('package:')).toList();

  for (final uri in dartImports) {
    buffer.writeln("import '$uri';");
  }
  if (dartImports.isNotEmpty) buffer.writeln();
  for (final uri in packageImports) {
    buffer.writeln("import '$uri';");
  }
  buffer.writeln();
}

/// The unprefixed imports the relaxer file of [config] writes besides the D4
/// runtime's (which is `show D4` only): `dart:async`, then every module's
/// `barrelImport`, `dart:` before `package:`, each sorted. Their export
/// namespaces are resolved to learn what the file can name.
List<String> relaxerImportUris(BridgeConfig config) {
  final dartImports = <String>{};
  final packageImports = <String>{};
  for (final module in config.modules) {
    final barrel = module.barrelImport;
    if (barrel == null) continue;
    if (barrel.startsWith('dart:')) {
      dartImports.add(barrel);
    } else if (barrel.startsWith('package:')) {
      packageImports.add(barrel);
    }
  }
  final sortedDart = dartImports.toList()..sort();
  // Always include dart:async for FutureOr used in method delegates.
  if (!sortedDart.contains('dart:async')) sortedDart.insert(0, 'dart:async');
  return [...sortedDart, ...(packageImports.toList()..sort())];
}

// =============================================================================
// Step 3b: Wrapper class generation
// =============================================================================

/// Generates a `$Relaxed{BaseType}<V>` wrapper class from ClassInfo.
///
/// Returns the generated code as a string, or null if generation fails.
String? _generateWrapperClass(
  String baseTypeName,
  ClassInfo classInfo,
  Map<String, ClassInfo> globalClassLookup,
  void Function(String) warn,
) {
  final typeParamName = classInfo.typeParameters.keys.first;
  final typeParamBound = classInfo.typeParameters.values.first;
  final wrapperName = '\$Relaxed$baseTypeName';

  // Determine extends vs implements
  final useExtends = _canExtend(classInfo, globalClassLookup, typeParamName);

  final buf = StringBuffer();

  // Bound declaration (e.g., `<V extends Object>` or just `<V>`)
  // Replace the original type param name with V in the bound too (handles
  // self-referential bounds like ThemeExtension<T extends ThemeExtension<T>>)
  final rawBound = typeParamBound != null
      ? _replaceTypeParam(typeParamBound, typeParamName, 'V')
      : null;
  final boundDecl = rawBound != null ? '<V extends $rawBound>' : '<V>';
  final keyword = useExtends ? 'extends' : 'implements';

  buf.writeln(
    '// ---------------------------------------------------------------------------',
  );
  buf.writeln('// $wrapperName');
  buf.writeln(
    '// ---------------------------------------------------------------------------',
  );
  buf.writeln();
  buf.writeln(
    '/// Auto-generated GEN-079 relaxer wrapper for $baseTypeName<V>.',
  );
  buf.writeln('class $wrapperName$boundDecl $keyword $baseTypeName<V> {');
  buf.writeln('  final $baseTypeName _inner;');

  // Detect ChangeNotifier pattern for bidirectional sync
  final isChangeNotifier = _isChangeNotifierSubclass(
    classInfo,
    globalClassLookup,
  );

  if (isChangeNotifier) {
    buf.writeln('  bool _syncing = false;');
  }

  buf.writeln();

  // Constructor
  _writeConstructor(
    buf,
    wrapperName,
    baseTypeName,
    classInfo,
    globalClassLookup,
    typeParamName,
    useExtends,
    isChangeNotifier,
  );

  // Listener forwarding for ChangeNotifier subclasses
  if (isChangeNotifier && useExtends) {
    buf.writeln();
    buf.writeln('  /// Forward notifications from _inner → wrapper.');
    buf.writeln('  void _forwardNotify() {');
    buf.writeln('    if (!_syncing) {');
    buf.writeln('      _syncing = true;');

    // Find the primary T-valued getter (usually 'value')
    final tGetter = _findPrimaryTGetter(
      classInfo,
      globalClassLookup,
      typeParamName,
    );
    if (tGetter != null) {
      buf.writeln('      super.${tGetter.name} = _inner.${tGetter.name} as V;');
    } else {
      buf.writeln('      notifyListeners();');
    }

    buf.writeln('      _syncing = false;');
    buf.writeln('    }');
    buf.writeln('  }');
  }

  // Member overrides
  final tPattern = RegExp('\\b${RegExp.escape(typeParamName)}\\b');

  // Collect all instance members (including inherited)
  final allGetters = classInfo.allInstanceGetters(globalClassLookup);
  final allSetters = classInfo.allInstanceSetters(globalClassLookup);
  final allMethods = classInfo.allInstanceMethods(globalClassLookup);

  // Filter to members involving T (or abstract members we must override)
  final tGetters = allGetters
      .where((m) => tPattern.hasMatch(m.returnType))
      .toList();

  final tSetters = allSetters
      .where((m) => m.parameters.any((p) => tPattern.hasMatch(p.type)))
      .toList();

  final tMethods = allMethods
      .where(
        (m) =>
            tPattern.hasMatch(m.returnType) ||
            m.parameters.any((p) => tPattern.hasMatch(p.type)),
      )
      .toList();

  // For `implements`, we also need to override all abstract non-T members.
  // For `extends`, we only override T-involving members.
  // In practice, for the relaxer wrapper, overriding T-involving members
  // is the core requirement. Non-T abstract members are handled by the base
  // class (for extends) or need delegation (for implements).
  if (!useExtends) {
    // For implements: add noSuchMethod to suppress unimplemented member errors,
    // then only override T-involving members that need type casts.
    // Dart's implicit noSuchMethod forwarders handle all other interface members.
    _writeImplementsDelegation(
      buf,
      classInfo,
      globalClassLookup,
      typeParamName,
      tPattern,
      tGetters,
      tSetters,
      tMethods,
      allGetters,
      allMethods,
    );
  } else {
    // For extends: only override T-involving members
    _writeExtendsDelegation(
      buf,
      tGetters,
      tSetters,
      tMethods,
      typeParamName,
      isChangeNotifier,
    );
  }

  // Dispose override for ChangeNotifier subclasses
  if (isChangeNotifier && useExtends) {
    buf.writeln();
    buf.writeln('  @override');
    buf.writeln('  void dispose() {');
    buf.writeln('    _inner.removeListener(_forwardNotify);');
    buf.writeln('    super.dispose();');
    buf.writeln('  }');
  }

  buf.writeln('}');
  buf.writeln();

  return buf.toString();
}

/// Whether the class can be extended (has a suitable constructor).
///
/// Returns false for abstract classes, sealed classes, and classes without
/// a suitable unnamed constructor. Also rejects constructors with required
/// positional parameters that can't be satisfied from `_inner`, such as:
/// - More than 1 required positional param
/// - A T-typed required positional param with no public T-getter to source
///   the value from (e.g., DisposableBuildContext stores T in a private field)
bool _canExtend(
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
  String typeParamName,
) {
  if (classInfo.isAbstract || classInfo.isSealed) return false;
  if (classInfo.constructors.isEmpty) return false;

  final tPattern = RegExp('\\b${RegExp.escape(typeParamName)}\\b');

  // Check for default or simple constructor
  for (final ctor in classInfo.constructors) {
    if (ctor.isFactory) continue;
    if (ctor.name != null) continue; // Only unnamed constructors

    final requiredPositional = ctor.parameters
        .where((p) => p.isRequired && !p.isNamed)
        .toList();

    // Reject constructors with >1 required positional param
    if (requiredPositional.length > 1) return false;

    // If the single required positional param involves T, verify we can get
    // the value from _inner via a public getter
    if (requiredPositional.length == 1 &&
        tPattern.hasMatch(requiredPositional.first.type)) {
      final tGetter = _findPrimaryTGetter(
        classInfo,
        classLookup,
        typeParamName,
      );
      if (tGetter == null) return false; // Can't source T value
    }

    return true;
  }

  return false;
}

/// Checks if the class is a ChangeNotifier subclass by walking the
/// inheritance chain.
bool _isChangeNotifierSubclass(
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
) {
  var current = classInfo;
  final visited = <String>{};

  while (true) {
    if (current.name == 'ChangeNotifier') return true;
    if (current.superclass == null) return false;
    if (visited.contains(current.name)) return false; // cycle guard
    visited.add(current.name);

    final parent = classLookup[current.superclass];
    if (parent == null) {
      // Check by name only (might not be in lookup)
      return current.superclass == 'ChangeNotifier';
    }
    current = parent;
  }
}

/// Checks if the class is a Listenable subclass by walking the chain.
// ignore: unused_element
bool _isListenableSubclass(
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
) {
  var current = classInfo;
  final visited = <String>{};

  while (true) {
    if (current.name == 'Listenable' || current.name == 'Animation') {
      return true;
    }
    if (current.superclass == null) return false;
    if (visited.contains(current.name)) return false;
    visited.add(current.name);

    final parent = classLookup[current.superclass];
    if (parent == null) {
      return const {
        'Listenable',
        'Animation',
        'ChangeNotifier',
      }.contains(current.superclass);
    }
    current = parent;
  }
}

/// Finds the primary T-valued getter (typically 'value') for ChangeNotifier.
MemberInfo? _findPrimaryTGetter(
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
  String typeParamName,
) {
  final tPattern = RegExp('\\b${RegExp.escape(typeParamName)}\\b');
  final allGetters = classInfo.allInstanceGetters(classLookup);

  // Prefer 'value' if it exists and involves T
  for (final g in allGetters) {
    if (g.name == 'value' && tPattern.hasMatch(g.returnType)) return g;
  }

  // Otherwise return the first T-involving getter
  for (final g in allGetters) {
    if (tPattern.hasMatch(g.returnType)) return g;
  }

  return null;
}

/// Writes the constructor for the wrapper class.
void _writeConstructor(
  StringBuffer buf,
  String wrapperName,
  String baseTypeName,
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
  String typeParamName,
  bool useExtends,
  bool isChangeNotifier,
) {
  final tPattern = RegExp('\\b${RegExp.escape(typeParamName)}\\b');

  if (!useExtends) {
    // implements → simple constructor, no super call
    buf.writeln('  $wrapperName(this._inner);');
    return;
  }

  // extends → need super call
  final defaultCtor = classInfo.constructors
      .where((c) => !c.isFactory && c.name == null)
      .firstOrNull;

  if (defaultCtor == null) {
    // No default constructor — shouldn't happen since _canExtend checks this
    buf.writeln('  $wrapperName(this._inner);');
    return;
  }

  // Check if constructor has T-typed required parameters.
  // Only match when T IS the param type (possibly nullable), not when T
  // appears inside a complex type like `T Function()` or `Container<T>`.
  final exactTPattern = RegExp('^${RegExp.escape(typeParamName)}\\??\$');
  final requiredParams = defaultCtor.parameters.where((p) => p.isRequired);
  final hasTPosParam = requiredParams.any(
    (p) => !p.isNamed && exactTPattern.hasMatch(p.type.trim()),
  );

  if (defaultCtor.parameters.isEmpty) {
    // Parameterless constructor
    buf.writeln('  $wrapperName(this._inner)${isChangeNotifier ? ' {' : ';'}');
    if (isChangeNotifier) {
      buf.writeln('    _inner.addListener(_forwardNotify);');
      buf.writeln('  }');
    }
  } else if (hasTPosParam) {
    // Constructor takes T value — pass _inner's primary value
    final tGetter = _findPrimaryTGetter(classInfo, classLookup, typeParamName);
    if (tGetter == null) {
      // Can't find a suitable T-typed getter — treat as implements instead.
      // This returns null to signal the caller to switch strategies.
      // For now, use a safe fallback constructor.
      buf.writeln(
        '  $wrapperName(this._inner) : super(_coerceToV<V>(_inner)) {',
      );
    } else {
      // Use _coerceToV to handle d4rt int→double literals in constructor arg.
      final valueExpr = '_coerceToV<V>(_inner.${tGetter.name})';
      buf.writeln('  $wrapperName(this._inner) : super($valueExpr) {');
    }
    if (isChangeNotifier) {
      buf.writeln('    _inner.addListener(_forwardNotify);');
    }
    buf.writeln('  }');
  } else {
    // Constructor has required params — forward from _inner with casts
    // for T-involving parameters.
    final args = <String>[];
    for (final param in defaultCtor.parameters.where((p) => p.isRequired)) {
      final involvesT = tPattern.hasMatch(param.type);
      final value = _ctorArgForwardingExpr(param, typeParamName, involvesT);
      if (param.isNamed) {
        args.add('${param.name}: $value');
      } else {
        args.add(value);
      }
    }
    buf.writeln(
      '  $wrapperName(this._inner) : super(${args.join(', ')})${isChangeNotifier ? ' {' : ';'}',
    );
    if (isChangeNotifier) {
      buf.writeln('    _inner.addListener(_forwardNotify);');
      buf.writeln('  }');
    }
  }
}

/// GEN-118c: builds the forwarding expression for a single constructor
/// argument when forwarding `_inner.${name}` into `super(...)`.
///
/// The naive form — `_inner.${name} as <V-replaced-type>` — is unsafe for
/// **function-typed** parameters that involve the type parameter `T`
/// (e.g. `ValueGetter<T> constructor` on `Factory<T>`). Dart's function-
/// type casts are strict: `() => dynamic as () => OneSequenceGestureRecognizer`
/// throws at runtime even though every value the inner closure produces
/// could legally satisfy the target type.
///
/// For function-typed params we emit a closure of the same arity that
/// invokes `_inner.${name}(...)` and casts the **result** (not the
/// function) to the V-replaced return type. Non-function params keep the
/// existing direct cast.
String _ctorArgForwardingExpr(
  ParameterInfo param,
  String typeParamName,
  bool involvesT,
) {
  if (!involvesT) {
    return '_inner.${param.name}';
  }
  if (_isFunctionTypedParam(param)) {
    return _buildForwardingClosure(param, typeParamName);
  }
  final castType = _replaceTypeParam(param.type, typeParamName, 'V');
  return '_inner.${param.name} as $castType';
}

/// Returns true when [param] carries a function-shape value — either a
/// function typedef alias (`ValueGetter<T>`, `ValueChanged<T>`, …) or an
/// inline `... Function(...)` form.
bool _isFunctionTypedParam(ParameterInfo param) {
  if (param.functionTypeInfo != null) return true;
  // Fallback string-shape detection if the extractor didn't populate
  // functionTypeInfo (defensive — should not be needed in practice).
  return param.type.contains(' Function(');
}

/// Builds a closure that forwards a function-typed constructor argument
/// from `_inner.${param.name}` to the super-constructor, casting the
/// result to the V-replaced return type instead of casting the function
/// reference itself.
///
/// Without [ParameterInfo.functionTypeInfo] we cannot reconstruct the
/// arity reliably, so we fall back to a zero-arg getter shape (which
/// matches the only function-typed T-involving constructor params we
/// have observed in the flutter corpus — `ValueGetter<T>`).
String _buildForwardingClosure(ParameterInfo param, String typeParamName) {
  final ft = param.functionTypeInfo;
  if (ft == null) {
    // No detailed info — assume zero-arg getter shape.
    return '() => _inner.${param.name}() as V';
  }
  final posDecls = <String>[];
  final posArgs = <String>[];
  for (var i = 0; i < ft.positionalParamTypes.length; i++) {
    final t = _replaceTypeParam(ft.positionalParamTypes[i], typeParamName, 'V');
    final n = 'p$i';
    posDecls.add('$t $n');
    posArgs.add(n);
  }
  final namedDecls = <String>[];
  final namedArgs = <String>[];
  ft.namedParamTypes.forEach((name, type) {
    final t = _replaceTypeParam(type, typeParamName, 'V');
    final required = ft.namedParamRequired[name] == true ? 'required ' : '';
    namedDecls.add('$required$t $name');
    namedArgs.add('$name: $name');
  });
  final paramList = [...posDecls];
  if (namedDecls.isNotEmpty) paramList.add('{${namedDecls.join(', ')}}');
  final paramSig = paramList.join(', ');
  final callArgs = [...posArgs, ...namedArgs].join(', ');
  final returnTypeV = _replaceTypeParam(ft.returnType, typeParamName, 'V');
  if (ft.returnType == 'void') {
    return '($paramSig) { _inner.${param.name}($callArgs); }';
  }
  return '($paramSig) => _inner.${param.name}($callArgs) as $returnTypeV';
}

/// Writes member overrides for `extends` wrappers (only T-involving members).
void _writeExtendsDelegation(
  StringBuffer buf,
  List<MemberInfo> tGetters,
  List<MemberInfo> tSetters,
  List<MemberInfo> tMethods,
  String typeParamName,
  bool isChangeNotifier,
) {
  for (final getter in tGetters) {
    final castReturn = _replaceTypeParam(getter.returnType, typeParamName, 'V');
    buf.writeln();
    buf.writeln('  @override');
    // GEN-118c: if the getter's value is a function type involving T,
    // emit a forwarding closure (`() => _inner.foo() as V`) rather than
    // an unsafe function-type cast (`_inner.foo as ValueGetter<V>`).
    final getterExpr = castReturn == 'V'
        ? '_coerceToV<V>(_inner.${getter.name})'
        : _isFunctionTypedMember(getter)
        ? _buildForwardingClosureFromMember(getter, typeParamName)
        : '_inner.${getter.name} as $castReturn';
    buf.writeln('  $castReturn get ${getter.name} => $getterExpr;');
  }

  for (final setter in tSetters) {
    final param = setter.parameters.first;
    final castType = _replaceTypeParam(param.type, typeParamName, 'V');
    // Add covariant when the setter parameter involves the type param V.
    // Parent classes may declare the setter with a wider type (e.g., V? vs V).
    // covariant tells Dart the narrowing is valid — safe because the wrapper
    // forwards to _inner which has the correct runtime types.
    final covariantPrefix = castType.contains('V') ? 'covariant ' : '';
    buf.writeln();
    buf.writeln('  @override');
    if (isChangeNotifier) {
      buf.writeln(
        '  set ${setter.name}($covariantPrefix$castType ${param.name}) {',
      );
      buf.writeln('    if (!_syncing) {');
      buf.writeln('      _syncing = true;');
      buf.writeln('      _inner.${setter.name} = ${param.name};');
      buf.writeln('      super.${setter.name} = ${param.name};');
      buf.writeln('      _syncing = false;');
      buf.writeln('    }');
      buf.writeln('  }');
    } else {
      buf.writeln(
        '  set ${setter.name}($covariantPrefix$castType ${param.name}) { _inner.${setter.name} = ${param.name}; }',
      );
    }
  }

  for (final method in tMethods) {
    // Skip methods with their own type parameters — these can't be properly
    // delegated without matching the generic signature (e.g., drive<U>)
    if (method.hasTypeParameters) continue;

    final castReturn = _replaceTypeParam(method.returnType, typeParamName, 'V');
    final paramSig = _buildMethodParamSignature(method, typeParamName);
    final callArgs = _buildMethodCallArgs(method);
    final needsCast = RegExp(
      '\\b${RegExp.escape(typeParamName)}\\b',
    ).hasMatch(method.returnType);

    buf.writeln();
    buf.writeln('  @override');
    if (method.returnType == 'void') {
      buf.writeln(
        '  void ${method.name}($paramSig) => _inner.${method.name}($callArgs);',
      );
    } else if (needsCast) {
      // Use _coerceToV for bare-V returns to handle d4rt int→double literals.
      final callExpr = '_inner.${method.name}($callArgs)';
      final returnExpr = castReturn == 'V'
          ? '_coerceToV<V>($callExpr)'
          : '$callExpr as $castReturn';
      buf.writeln('  $castReturn ${method.name}($paramSig) => $returnExpr;');
    } else {
      buf.writeln(
        '  ${method.returnType} ${method.name}($paramSig) => _inner.${method.name}($callArgs);',
      );
    }
  }
}

/// GEN-118c: detects whether a member's return type is a **zero-arg
/// function-returning-T** shape that we know how to forward via a simple
/// closure (`() => _inner.foo() as V`). Only those shapes are claimed
/// here — wider function-typedef patterns (e.g. `ValueChanged<T>`) are
/// left to the unsafe cast path until they actually appear in a relaxer
/// target, since their forwarding closures need arity and arg-direction
/// information that the rendered string does not carry.
bool _isFunctionTypedMember(MemberInfo member) {
  return _looksLikeZeroArgGetterTypedef(member.returnType);
}

/// Heuristic match for zero-arg-returning-T function typedef aliases.
bool _looksLikeZeroArgGetterTypedef(String type) {
  const zeroArgGetterTypedefs = {'ValueGetter', 'AsyncValueGetter'};
  for (final td in zeroArgGetterTypedefs) {
    if (type.startsWith('$td<')) return true;
  }
  return false;
}

/// Builds a forwarding closure for a function-typed member getter when
/// only the rendered return type string is available (no detailed
/// FunctionTypeInfo). Assumes zero-arg getter shape — sufficient for the
/// `ValueGetter<T>`-style cases observed in the flutter corpus. If new
/// shapes appear, extend this with parsed-arity emission.
String _buildForwardingClosureFromMember(
  MemberInfo getter,
  String typeParamName,
) {
  return '() => _inner.${getter.name}() as V';
}

/// Writes member overrides for `implements` wrappers.
///
/// Uses Dart's implicit noSuchMethod forwarding: by overriding `noSuchMethod`,
/// unimplemented interface members get automatic stub methods that call
/// `noSuchMethod` instead of producing compilation errors. We only explicitly
/// override T-involving members that need type casts.
void _writeImplementsDelegation(
  StringBuffer buf,
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
  String typeParamName,
  RegExp tPattern,
  List<MemberInfo> tGetters,
  List<MemberInfo> tSetters,
  List<MemberInfo> tMethods,
  List<MemberInfo> allGetters,
  List<MemberInfo> allMethods,
) {
  // noSuchMethod override — suppresses all unimplemented member errors.
  // At runtime, unimplemented members throw NoSuchMethodError which is
  // acceptable since bridge code only accesses T-involving members.
  buf.writeln();
  buf.writeln('  @override');
  buf.writeln('  dynamic noSuchMethod(Invocation invocation) =>');
  buf.writeln('    super.noSuchMethod(invocation);');
  buf.writeln();

  // GEN-079: Detect if the class hierarchy has a non-standard toString
  // signature (e.g., Diagnosticable.toString({DiagnosticLevel minLevel})).
  // Object.toString() is already concrete, so noSuchMethod can't handle it.
  // We generate an override only when the analyzer data shows parameters.
  final toStringOverride = _findNonStandardToString(classInfo, classLookup);
  if (toStringOverride != null) {
    buf.writeln('  @override');
    buf.writeln('  String toString($toStringOverride) =>');
    buf.writeln("    _inner.toString();");
    buf.writeln();
  }

  // Override T-involving getters with cast
  for (final getter in tGetters) {
    final castReturn = _replaceTypeParam(getter.returnType, typeParamName, 'V');
    buf.writeln('  @override');
    // Use _coerceToV for bare-V returns to handle d4rt int→double literals.
    final getterExpr = castReturn == 'V'
        ? '_coerceToV<V>(_inner.${getter.name})'
        : '_inner.${getter.name} as $castReturn';
    buf.writeln('  $castReturn get ${getter.name} => $getterExpr;');
    buf.writeln();
  }

  // Override T-involving setters
  for (final setter in tSetters) {
    final param = setter.parameters.first;
    final castType = _replaceTypeParam(param.type, typeParamName, 'V');
    buf.writeln('  @override');
    buf.writeln(
      '  set ${setter.name}($castType ${param.name}) { _inner.${setter.name} = ${param.name}; }',
    );
    buf.writeln();
  }

  // Override T-involving methods (skip methods with method-level type params)
  for (final method in tMethods) {
    // Skip methods with their own type parameters — these can't be properly
    // delegated without matching the generic signature
    if (method.hasTypeParameters) continue;

    final castReturn = _replaceTypeParam(method.returnType, typeParamName, 'V');
    final paramSig = _buildMethodParamSignature(method, typeParamName);
    final callArgs = _buildMethodCallArgs(method);
    final needsCast = tPattern.hasMatch(method.returnType);

    buf.writeln('  @override');
    if (method.returnType == 'void') {
      buf.writeln(
        '  void ${method.name}($paramSig) => _inner.${method.name}($callArgs);',
      );
    } else if (needsCast) {
      // Use _coerceToV for bare-V returns to handle d4rt int→double literals.
      final callExpr = '_inner.${method.name}($callArgs)';
      final returnExpr = castReturn == 'V'
          ? '_coerceToV<V>($callExpr)'
          : '$callExpr as $castReturn';
      buf.writeln('  $castReturn ${method.name}($paramSig) => $returnExpr;');
    } else {
      buf.writeln(
        '  ${method.returnType} ${method.name}($paramSig) => _inner.${method.name}($callArgs);',
      );
    }
    buf.writeln();
  }

  // GEN-094: Forward every abstract non-T-involving method on the interface
  // to `_inner`. Without these, a script calling e.g.
  // `$RelaxedAnimation<Offset>.addListener(cb)` lands in the default
  // noSuchMethod and throws — because addListener doesn't reference T, it's
  // absent from tMethods, and `implements Animation<V>` does not inherit a
  // concrete implementation. This emits one-line delegating overrides for
  // every such method, turning the wrapper into a transparent proxy.
  final tMethodNames = tMethods.map((m) => m.name).toSet();
  // Object's default methods are concrete — don't override them.
  const objectMethods = {'toString', 'hashCode', 'noSuchMethod', 'runtimeType'};
  for (final method in allMethods) {
    if (tMethodNames.contains(method.name)) continue;
    if (method.hasTypeParameters) continue;
    if (objectMethods.contains(method.name)) continue;
    // Skip methods that reference T in any way — already handled above.
    if (tPattern.hasMatch(method.returnType)) continue;
    if (method.parameters.any((p) => tPattern.hasMatch(p.type))) continue;
    // Skip operators — they use special syntax and are handled by operator
    // bridging separately.
    if (method.isOperator) continue;

    final paramSig = _buildMethodParamSignature(method, typeParamName);
    final callArgs = _buildMethodCallArgs(method);
    buf.writeln('  @override');
    if (method.returnType == 'void') {
      buf.writeln(
        '  void ${method.name}($paramSig) => _inner.${method.name}($callArgs);',
      );
    } else {
      buf.writeln(
        '  ${method.returnType} ${method.name}($paramSig) => _inner.${method.name}($callArgs);',
      );
    }
    buf.writeln();
  }

  // GEN-094: Forward abstract non-T-involving getters too (e.g.
  // Animation.status, Animation.isCompleted). Same reasoning as methods —
  // the script reading a getter through the relaxer wrapper should reach
  // `_inner`, not noSuchMethod.
  final tGetterNames = tGetters.map((m) => m.name).toSet();
  const objectGetters = {'hashCode', 'runtimeType'};
  for (final getter in allGetters) {
    if (tGetterNames.contains(getter.name)) continue;
    if (objectGetters.contains(getter.name)) continue;
    if (tPattern.hasMatch(getter.returnType)) continue;
    buf.writeln('  @override');
    buf.writeln(
      '  ${getter.returnType} get ${getter.name} => _inner.${getter.name};',
    );
    buf.writeln();
  }
}

// =============================================================================
// Step 3c: Factory function generation
// =============================================================================

/// Generates a per-module factory function.
///
/// Example output:
/// ```dart
/// Object? _relaxValueNotifier$widgets(Object value, String innerTypeArg) {
///   if (value is! ValueNotifier) return null;
///   return switch (innerTypeArg) {
///     'MagnifierInfo' => $RelaxedValueNotifier<MagnifierInfo>(value),
///     'EdgeInsets' => $RelaxedValueNotifier<EdgeInsets>(value),
///     _ => null,
///   };
/// }
/// ```
String _generateFactoryFunction(
  String baseTypeName,
  String moduleName,
  Set<String> typeArgs,
  String funcName, {
  bool allowNullableVariants = false,
}) {
  final wrapperName = '\$Relaxed$baseTypeName';
  // Filter out type args that reference the base type itself (self-referential
  // bounds like ThemeExtension<ThemeExtension<T>> produce invalid factory cases).
  // Use word-boundary matching to avoid false positives (e.g., "StatefulWidget"
  // should NOT be filtered for base type "State").
  final selfRefPattern = RegExp('\\b${RegExp.escape(baseTypeName)}\\b');
  final sortedArgs =
      typeArgs.where((arg) => !selfRefPattern.hasMatch(arg)).toList()..sort();

  // If all args were filtered, skip this factory entirely
  if (sortedArgs.isEmpty) return '';

  final buf = StringBuffer();
  buf.writeln(
    '/// Auto-generated relaxer factory for $baseTypeName — $moduleName layer types.',
  );
  buf.writeln('Object? $funcName(Object value, String innerTypeArg) {');
  buf.writeln('  if (value is! $baseTypeName) return null;');

  final arms = <DispatchArm>[];
  for (final arg in sortedArgs) {
    arms.add(DispatchArm([arg], '$wrapperName<$arg>(value)'));
    // GEN-079b: Also generate nullable variant so that e.g.
    // WidgetStateProperty<Color?> resolves through WidgetStateProperty<Color?>
    // rather than failing because only 'Color' (non-nullable) is in the switch.
    // Only safe when the wrapper's type param has no upper bound (or Object?),
    // otherwise T? violates `extends Bound`.
    if (allowNullableVariants && !arg.endsWith('?') && !arg.endsWith('>')) {
      arms.add(DispatchArm(['$arg?'], '$wrapperName<$arg?>(value)'));
    }
  }
  // #11: past the selector bound the arms move into leaf functions, which
  // take `value` as the type the guard above promoted it to.
  final dispatch = writeBoundedSelectorDispatch(
    selector: 'innerTypeArg',
    arms: arms,
    fallback: 'null',
    returnType: 'Object?',
    leafPrefix: funcName,
    parameters: [(type: baseTypeName, name: 'value')],
  );
  buf.write(dispatch.statements);
  buf.writeln('}');
  buf.writeln();
  buf.write(dispatch.leafFunctions);

  return buf.toString();
}

/// Generates the factory function name: `_relax{Base}${module}`.
String _factoryFunctionName(String baseTypeName, String moduleName) {
  // Clean module name: flutter_foundation → foundation, dart_ui → dartUi
  final cleanModule = moduleName
      .replaceAll(RegExp(r'^flutter_'), '')
      .replaceAll(RegExp(r'^dart_'), 'dart')
      .replaceAllMapped(RegExp(r'_(\w)'), (m) => m.group(1)!.toUpperCase());
  return '_relax$baseTypeName\$$cleanModule';
}

// =============================================================================
// Step 3d: Registration function
// =============================================================================

/// The `name:` a project's `pubspec.yaml` declares, or null.
///
/// Used when no package name was passed, so a user-relaxer import still names
/// the package that owns the file rather than emitting an unresolvable URI.
String? _packageNameOf(String projectPath) {
  final pubspec = File(p.join(projectPath, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return null;
  for (final line in pubspec.readAsLinesSync()) {
    final match = RegExp(r'^name:\s*([A-Za-z0-9_]+)').firstMatch(line);
    if (match != null) return match.group(1);
  }
  return null;
}

/// Splices [imports] in after the last `import` directive of [source].
///
/// Dart requires directives to precede declarations, and the relaxer file's
/// import block is written long before the user-relaxer scan runs, so these
/// cannot simply be appended.
/// Puts [factories] (or nothing) where [_rc2FactoriesMarker] stands.
String _replaceRc2Marker(String source, String factories) {
  final at = source.indexOf(_rc2FactoriesMarker);
  if (at < 0) return source;
  return source.replaceRange(at, at + _rc2FactoriesMarker.length, factories);
}

/// Inserts a `part` directive for each of [partNames] after the last import
/// (directives must precede every declaration).
String _withPartDirectives(String source, List<String> partNames) {
  final lines = source.split('\n');
  var lastImport = -1;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].startsWith('import ')) lastImport = i;
  }
  final directives = [
    '',
    for (final name in partNames) "part '$name';",
  ].join('\n');
  lines.insert(lastImport + 1, directives);
  return lines.join('\n');
}

/// Packs [factories] in order into parts of at most [maxBytes] each; a
/// factory larger than [maxBytes] gets a part of its own.
List<List<String>> _packRelaxerParts(List<String> factories, int maxBytes) {
  final parts = <List<String>>[];
  var current = <String>[];
  var size = 0;
  for (final factory in factories) {
    if (current.isNotEmpty && size + factory.length > maxBytes) {
      parts.add(current);
      current = <String>[];
      size = 0;
    }
    current.add(factory);
    size += factory.length;
  }
  if (current.isNotEmpty) parts.add(current);
  return parts;
}

/// The header of part [index] of [count] of the relaxer file [mainName].
void _writePartHeader(
  StringBuffer buffer,
  BridgeConfig config,
  String mainName,
  int index,
  int count,
) {
  buffer.writeln(generatedStampLine());
  buffer.writeln(
    '/// D4rt generic constructor factories for ${config.name}, '
    'part $index of $count of `$mainName`.',
  );
  buffer.writeln('///');
  buffer.writeln(
    '/// The relaxer output is split into part files when it is too large '
    'for one file.',
  );
  buffer.writeln('///');
  buffer.writeln('/// DO NOT EDIT — generated by d4rtgen relaxer generator.');
  buffer.writeln("part of '$mainName';");
  buffer.writeln();
  buffer.writeln(_ignoreForFileLine);
  buffer.writeln();
}

/// Maps declaring library URIs to the library a generated file imports each
/// through (`BridgeGenerator.publicImportTargetsFor`).
typedef PublicImportTargets =
    Future<Map<String, String>> Function(Iterable<String> declaringUris);

/// The type names the classes of [lookup] use in their signatures, each with
/// the URI of its declaring library, as the extractor recorded them.
Map<String, String> _declaringLibrariesOf(Map<String, ClassInfo> lookup) {
  final result = <String, String>{};
  void addParameters(List<ParameterInfo> parameters) {
    for (final parameter in parameters) {
      result.addAll(parameter.typeToUri);
    }
  }

  for (final info in lookup.values) {
    for (final member in info.members) {
      result.addAll(member.returnTypeToUri);
      addParameters(member.parameters);
    }
    for (final constructor in info.constructors) {
      addParameters(constructor.parameters);
    }
    final superclass = info.superclass;
    final superclassUri = info.superclassUri;
    if (superclass != null && superclassUri != null) {
      result[superclass.split('<').first] = superclassUri;
    }
  }
  return result;
}

/// 02_flutterm6: the import lines that make every type name [source] uses
/// in code nameable when its imports ([importedNames]) do not: a relaxer
/// override repeats the bridged member's signature, whose types may come
/// from a library no module's barrel exports (`TextInputFormatter` from
/// `package:flutter/services.dart` in a `package:material_ui` bridge,
/// `ImageFilter` from `dart:ui`). Each name found in [declaringLibraries] is
/// imported `show`n by name through [publicImportTargets] (a package's
/// public library, never its `src/` file where one exports it), so no other
/// name of that library can clash with the file's. Ambiguous names and
/// names already nameable are left alone; `dart:_` libraries are never
/// imported. Empty when nothing is missing.
@visibleForTesting
Future<String> signatureTypeImports(
  String source, {
  required ImportedNames importedNames,
  required Map<String, String> declaringLibraries,
  required PublicImportTargets publicImportTargets,
}) async {
  final code = source
      .replaceAll(RegExp(r"'(?:[^'\\\n]|\\.)*'"), "''")
      .replaceAll(RegExp(r'//[^\n]*'), '');
  final missing = <String, String>{};
  for (final match in RegExp(r'(?<![\w$.])[A-Z]\w*').allMatches(code)) {
    final name = match.group(0)!;
    if (missing.containsKey(name) ||
        importedNames.nameable.contains(name) ||
        importedNames.ambiguous.containsKey(name)) {
      continue;
    }
    final uri = declaringLibraries[name];
    if (uri == null || uri.startsWith('dart:_')) continue;
    if (!uri.startsWith('dart:') && !uri.startsWith('package:')) continue;
    missing[name] = uri;
  }
  if (missing.isEmpty) return '';
  final targets = await publicImportTargets(missing.values.toSet());
  final byTarget = <String, Set<String>>{};
  for (final entry in missing.entries) {
    final target = targets[entry.value] ?? entry.value;
    byTarget.putIfAbsent(target, () => {}).add(entry.key);
  }
  final lines = StringBuffer();
  for (final target in byTarget.keys.toList()..sort()) {
    final names = byTarget[target]!.toList()..sort();
    lines.writeln("import '$target' show ${names.join(', ')};");
  }
  return lines.toString();
}

String _withUserRelaxerImports(String source, String imports) {
  if (imports.trim().isEmpty) return source;
  final lines = source.split('\n');
  var lastImport = -1;
  for (var i = 0; i < lines.length; i++) {
    if (lines[i].startsWith('import ')) lastImport = i;
  }
  if (lastImport == -1) return '$imports$source';
  lines.insert(lastImport + 1, imports.trimRight());
  return lines.join('\n');
}

/// Writes the `registerRelaxers()` function.
void _writeRegistrationFunction(
  StringBuffer buffer,
  Map<String, List<String>> factoryNames, [
  List<String> recreatorBlocks = const [],
  List<String> genericInterceptorBlocks = const [],
]) {
  buffer.writeln(
    '// =============================================================================',
  );
  buffer.writeln('// Registration');
  buffer.writeln(
    '// =============================================================================',
  );
  buffer.writeln();
  buffer.writeln(
    '/// Register all auto-generated relaxer factories with the D4 runtime.',
  );
  buffer.writeln('///');
  buffer.writeln(
    '/// Call this once during bridge setup — replaces the old hand-written',
  );
  buffer.writeln('/// `registerGenericTypeRelaxers()` function.');
  buffer.writeln('void registerRelaxers() {');

  // Sort by base type for deterministic output
  final sortedBaseTypes = factoryNames.keys.toList()..sort();
  for (final baseType in sortedBaseTypes) {
    final names = factoryNames[baseType]!;
    for (final funcName in names) {
      buffer.writeln(
        "  D4.registerGenericTypeWrapper('$baseType', $funcName);",
      );
    }
  }

  // Generic-widget re-creators (immutable widgets reconstructed
  // with the script's <T> rather than relaxer-wrapped). Emitted inline inside
  // the registration body, after the factory registrations.
  for (final block in recreatorBlocks) {
    buffer.writeln();
    buffer.write(block);
  }

  // Generic re-dispatch interceptors (templated from
  // `BridgeConfig.genericInterceptors`). Each block is a single
  // `D4.registerBridged{,Static}MethodInterceptor(...)` statement, 2-space
  // indented and ready to drop inside the registration body — emitted after the
  // re-creators.
  for (final block in genericInterceptorBlocks) {
    buffer.writeln();
    buffer.write(block);
  }

  buffer.writeln('}');
  buffer.writeln();
}

/// Emits a `D4.registerGenericTypeWrapper` re-creator block for a single
/// type-parameter immutable widget [className] (`recreatorClasses`).
///
/// Some Flutter widgets (`DropdownMenuItem<T>`, `DropdownMenuEntry<T>`,
/// `ButtonSegment<T>`) cannot be wrapped by a `$Relaxed` subclass — they are
/// immutable and drive complex rendering. Instead they are RE-CONSTRUCTED with
/// the correct `<T>` by reading each constructor parameter back from its
/// same-named instance getter. This replaces the hand-written re-creators in
/// `d4rt_runtime_registrations.dart`.
///
/// The emitted block is 2-space-indented, ready to drop inside
/// `registerRelaxers()`. The switch has a leading `dynamic`/`Object`/`Object?`
/// arm (no value cast), one arm per [innerTypes] entry (the single type-param
/// constructor parameter cast to that type), and a `_ => null` fallthrough.
///
/// Returns `null` (and calls [warn]) when the class cannot be safely
/// re-created: not exactly one type parameter, no default constructor, a
/// constructor parameter without a matching instance getter, more than one
/// parameter referencing the type parameter, or a parameter that references
/// the type parameter in a non-bare form (e.g. `List<T>`).
String? generateWidgetReCreator(
  String className,
  ClassInfo info,
  List<String> innerTypes,
  Map<String, ClassInfo> globalClassLookup,
  void Function(String) warn,
) {
  if (info.typeParameters.length != 1) {
    warn(
      'Re-creator $className: expected exactly 1 type parameter, found '
      '${info.typeParameters.length} — skipping',
    );
    return null;
  }
  final typeParam = info.typeParameters.keys.first;

  ConstructorInfo? ctor;
  for (final c in info.constructors) {
    if (c.name == null) {
      ctor = c;
      break;
    }
  }
  if (ctor == null) {
    warn('Re-creator $className: no default (unnamed) constructor — skipping');
    return null;
  }

  final getterNames = info
      .allInstanceGetters(globalClassLookup)
      .map((m) => m.name)
      .toSet();

  String? typeParamField;
  var typeParamNullable = false;
  for (final p in ctor.parameters) {
    if (!getterNames.contains(p.name)) {
      warn(
        'Re-creator $className: constructor parameter "${p.name}" has no '
        'matching instance getter — skipping',
      );
      return null;
    }
    final stripped = _stripNullableSuffix(p.type).trim();
    if (stripped == typeParam) {
      if (typeParamField != null) {
        warn(
          'Re-creator $className: multiple parameters reference type '
          'parameter $typeParam — skipping',
        );
        return null;
      }
      typeParamField = p.name;
      typeParamNullable = p.type.trim().endsWith('?');
    } else if (_referencesTypeParam(p.type, typeParam)) {
      warn(
        'Re-creator $className: parameter "${p.name}" references type '
        'parameter $typeParam in a non-bare form (${p.type}) — skipping',
      );
      return null;
    }
  }

  final b = StringBuffer();
  b.writeln("  D4.registerGenericTypeWrapper('$className', (");
  b.writeln('    Object value,');
  b.writeln('    String innerTypeArg,');
  b.writeln('  ) {');
  b.writeln('    if (value is! $className) return null;');
  b.writeln('    final v = value;');
  b.writeln('    return switch (innerTypeArg) {');
  _writeReCreatorArm(
    b,
    className,
    'dynamic',
    "'dynamic' || 'Object' || 'Object?'",
    ctor.parameters,
    typeParamField,
    null,
  );
  for (final inner in innerTypes) {
    _writeReCreatorArm(
      b,
      className,
      inner,
      "'$inner'",
      ctor.parameters,
      typeParamField,
      typeParamNullable ? '$inner?' : inner,
    );
  }
  b.writeln('      _ => null,');
  b.writeln('    };');
  b.writeln('  });');
  return b.toString();
}

/// Writes one `switch` arm of a widget re-creator (see [generateWidgetReCreator]).
///
/// [innerGeneric] is the type argument placed in `Class<...>`; [pattern] is the
/// arm's match expression (e.g. `'String'`). When [castType] is non-null the
/// [typeParamField] parameter is emitted as `name: v.name as <castType>`,
/// otherwise as a plain `name: v.name`.
void _writeReCreatorArm(
  StringBuffer b,
  String className,
  String innerGeneric,
  String pattern,
  List<ParameterInfo> params,
  String? typeParamField,
  String? castType,
) {
  b.writeln('      $pattern => $className<$innerGeneric>(');
  for (final p in params) {
    if (p.name == typeParamField && castType != null) {
      b.writeln('        ${p.name}: v.${p.name} as $castType,');
    } else {
      b.writeln('        ${p.name}: v.${p.name},');
    }
  }
  b.writeln('      ),');
}

/// Strips a single trailing `?` (nullable suffix) from a type string.
String _stripNullableSuffix(String type) {
  final t = type.trim();
  return t.endsWith('?') ? t.substring(0, t.length - 1) : t;
}

/// Whether [type] references the type parameter [tp] anywhere as a whole word
/// (e.g. `List<T>`, `ValueChanged<T>`, `Map<String, T>`).
bool _referencesTypeParam(String type, String tp) {
  return RegExp('\\b${RegExp.escape(tp)}\\b').hasMatch(type);
}

// =============================================================================
// Step 4: User relaxer scanner
// =============================================================================

/// A discovered user-defined relaxer extension.
class UserRelaxerEntry {
  /// The base type name this relaxer handles (e.g., 'MyGenericType').
  final String baseTypeName;

  /// The factory function name from the user file.
  final String factoryFunctionName;

  /// Import URI for the user relaxer file.
  final String importUri;

  const UserRelaxerEntry({
    required this.baseTypeName,
    required this.factoryFunctionName,
    required this.importUri,
  });
}

/// Scans for user-defined relaxer files matching `*_user_relaxer.dart`
/// in the `user_relaxers/` subdirectory relative to the relaxer output path.
///
/// User relaxer files allow hand-written relaxer factories for types that
/// the auto-generator can't handle (e.g., multi-type-parameter generics,
/// special construction patterns).
///
/// Expected file structure:
/// ```dart
/// // my_type_user_relaxer.dart
/// Object? relaxMyType(Object value, String innerTypeArg) {
///   // Custom relaxer logic
/// }
/// ```
///
/// The scanner looks for top-level functions matching `relax{TypeName}`.
List<UserRelaxerEntry> scanUserRelaxers(
  String relaxerOutputPath,
  String projectPath,
  void Function(String) warn, {
  String? packageName,
}) {
  final results = <UserRelaxerEntry>[];
  final outputDir = p.dirname(p.join(projectPath, relaxerOutputPath));
  final userRelaxerDir = Directory(p.join(outputDir, 'user_relaxers'));

  if (!userRelaxerDir.existsSync()) return results;

  final relaxerFiles = userRelaxerDir.listSync().whereType<File>().where(
    (f) => f.path.endsWith('_user_relaxer.dart'),
  );

  final funcPattern = RegExp(
    r'^\s*Object\?\s+(relax\w+)\s*\(',
    multiLine: true,
  );

  for (final file in relaxerFiles) {
    try {
      final content = file.readAsStringSync();
      final matches = funcPattern.allMatches(content);

      for (final match in matches) {
        final funcName = match.group(1)!;
        // Extract base type from function name: relax{TypeName} → TypeName
        if (funcName.length <= 5) continue; // 'relax' + at least 1 char
        final baseTypeName = funcName.substring(5); // Strip 'relax'

        // Compute the import URI relative to the project. The package name
        // is required: stripping `lib/` and only prefixing `package:` yields
        // `package:src/user_relaxers/x.dart`, which resolves nowhere. That is
        // the GEN-119 failure mode in this path: an emitted import that no
        // consumer can resolve.
        final relativePath = p.relative(file.path, from: projectPath);
        final withinLib = p.split(relativePath).skip(1).join('/');
        final owner = packageName ?? _packageNameOf(projectPath);
        final importUri = owner == null
            ? 'package:$withinLib'
            : 'package:$owner/$withinLib';

        results.add(
          UserRelaxerEntry(
            baseTypeName: baseTypeName,
            factoryFunctionName: funcName,
            importUri: importUri,
          ),
        );
      }
    } catch (e) {
      warn('Failed to scan user relaxer ${file.path}: $e');
    }
  }

  return results;
}

// =============================================================================
// Helper functions
// =============================================================================

/// Checks if the class hierarchy has a `toString` with a non-standard
/// signature (i.e., with parameters beyond Object's parameterless `toString()`).
///
/// Returns the parameter signature string (e.g., `{dynamic minLevel}`) if a
/// non-standard toString is found, or null if `Object.toString()` suffices.
///
/// This replaces the previous hardcoded `toString({dynamic minLevel})` override
/// that was specific to Flutter's `Diagnosticable` hierarchy. Now it detects
/// the actual signature from the analyzer data.
String? _findNonStandardToString(
  ClassInfo classInfo,
  Map<String, ClassInfo> classLookup,
) {
  // Walk the inheritance chain looking for a toString with parameters
  final allMethods = classInfo.allInstanceMethods(classLookup);
  for (final method in allMethods) {
    if (method.name == 'toString' && method.parameters.isNotEmpty) {
      // Found a toString with parameters — build the parameter signature
      // Use 'dynamic' for parameter types to avoid import dependencies
      // in the generated relaxer file.
      final paramParts = <String>[];
      for (final param in method.parameters) {
        if (param.isNamed) {
          paramParts.add('dynamic ${param.name}');
        } else {
          paramParts.add('dynamic ${param.name}');
        }
      }
      // All known cases use named parameters (e.g., {DiagnosticLevel minLevel})
      final hasNamed = method.parameters.any((p) => p.isNamed);
      if (hasNamed) {
        return '{${paramParts.join(', ')}}';
      }
      return paramParts.join(', ');
    }
  }
  return null;
}

/// Replaces occurrences of a type parameter name with 'V' in a type string.
///
/// Uses word boundary matching to avoid replacing partial matches
/// (e.g., 'T' in 'TextStyle').
String _replaceTypeParam(
  String typeStr,
  String typeParamName,
  String replacement,
) {
  return typeStr.replaceAll(
    RegExp('\\b${RegExp.escape(typeParamName)}\\b'),
    replacement,
  );
}

/// Builds a method parameter signature with T replaced by V.
///
/// Handles required positional, optional positional (`[T? arg]`), and
/// named parameters (`{required T arg}` or `{T? arg}`).
String _buildMethodParamSignature(MemberInfo method, String typeParamName) {
  if (method.parameters.isEmpty) return '';

  final parts = <String>[];
  final requiredPos = method.parameters
      .where((p) => !p.isNamed && p.isRequired)
      .toList();
  final optionalPos = method.parameters
      .where((p) => !p.isNamed && !p.isRequired)
      .toList();
  final named = method.parameters.where((p) => p.isNamed).toList();

  for (final param in requiredPos) {
    final type = _replaceTypeParam(param.type, typeParamName, 'V');
    parts.add('$type ${param.name}');
  }

  if (optionalPos.isNotEmpty) {
    final optParts = <String>[];
    for (final param in optionalPos) {
      final type = _replaceTypeParam(param.type, typeParamName, 'V');
      optParts.add('$type ${param.name}');
    }
    parts.add('[${optParts.join(', ')}]');
  }

  if (named.isNotEmpty) {
    final namedParts = <String>[];
    for (final param in named) {
      final type = _replaceTypeParam(param.type, typeParamName, 'V');
      final prefix = param.isRequired ? 'required ' : '';
      // GEN-094: Emit a default value when one is available and the param
      // type is non-nullable. Without this, forwarders for methods with
      // named optional non-nullable params (e.g.
      // `toStringShallow({String joiner = ', '})`) fail to compile since
      // the implicit `null` default violates the declared type. If no
      // default was captured, fall back to making the type nullable so
      // the signature is still a valid implementer of the interface.
      String suffix = '';
      var effectiveType = type;
      if (!param.isRequired) {
        if (param.defaultValue != null && param.defaultValue!.isNotEmpty) {
          suffix = ' = ${param.defaultValue}';
        } else if (!type.endsWith('?')) {
          effectiveType = '$type?';
        }
      }
      namedParts.add('$prefix$effectiveType ${param.name}$suffix');
    }
    parts.add('{${namedParts.join(', ')}}');
  }

  return parts.join(', ');
}

/// Builds the call arguments for delegating to _inner.method(...).
String _buildMethodCallArgs(MemberInfo method) {
  if (method.parameters.isEmpty) return '';

  final parts = <String>[];
  for (final param in method.parameters) {
    if (param.isNamed) {
      parts.add('${param.name}: ${param.name}');
    } else {
      parts.add(param.name);
    }
  }

  return parts.join(', ');
}

// =============================================================================
// Generic Constructor Auto-Generation
// =============================================================================

/// Primitive types that are always included in dispatches for unbounded type
/// parameters.
const _rc2PrimitiveTypes = ['String', 'int', 'double', 'bool', 'num'];

/// GEN-081: A "primitive-castable" type is one that we can emit as a direct
/// `value as T` cast in the generated factory without risking
/// "InterpretedInstance is not a subtype of T". Primitives + explicit
/// dynamic/Object/Type-argument escapes qualify; anything else is a bridged
/// reference type and must route through `extractBridgedArg<T>` so
/// interface-proxy / wrapper resolution kicks in.
bool _rc2IsPrimitiveCastable(String baseType) {
  return _rc2PrimitiveTypes.contains(baseType) ||
      baseType == 'dynamic' ||
      baseType == 'Object' ||
      baseType == 'Never' ||
      baseType == 'Null';
}

/// Types to skip in dispatches (core Dart types, not useful as type args).
const _rc2SkipTypes = {
  // Core Dart types
  'Object',
  'dynamic',
  'void',
  'Null',
  'Never',
  'Function',
  'Record',
  'Type',
  'Symbol',
  'Enum',
  'Pattern',
  'RegExp',
  'StackTrace',
  'Comparable',
  'Invocation',
  'Match',
  'BidirectionalIterator',
  'Iterator',
  'MapEntry',
  'Stopwatch',
  'StringSink',
  'Sink',
  'StringBuffer',
  'RuneIterator',
  'Runes',
  'UriData',
  'int',
  'double',
  'String',
  'bool',
  'num',
  'FutureOr', // async primitive, not a concrete type
  // Common type parameter names (not actual types)
  'T',
  'E',
  'K',
  'V',
  'R',
  'S',
  // package:meta annotations (not instantiable)
  'Immutable',
  'Required',
  'Sealed',
  'UseResult',
  // package:vector_math types (not imported in relaxer output)
  'Vector2',
  'Vector3',
  'Vector4',
  'Matrix2',
  'Matrix3',
  'Matrix4',
  'Quaternion',
  'Aabb2',
  'Aabb3',
  'Obb3',
  'Plane',
  'Ray',
  'Sphere',
  'Triangle',
  'Frustum',
};

/// Generates the generic constructor registration section.
///
/// Returns the number of generic constructor registrations generated.
///
/// Each factory function (dispatch and leaves) is written to its own entry of
/// [factories], in order; [buffer] gets [_rc2FactoriesMarker] where they go,
/// so the caller can put them inline or into part files.
int _writeGenericConstructorSection(
  StringBuffer buffer,
  List<String> factories,
  Map<String, ClassInfo> globalClassLookup,
  Set<String> inScopePackagePrefixes,
  void Function(String) warn,
  Set<String>? reducedTypeArgAllowlist, {
  bool yieldVoidCallbacks = false,
  bool strictNamedArgs = false,
  List<GenericConstructorConfig> genericConstructors = const [],
  Set<String>? bridgedClassNames,
  ImportedNames? importedNames,
}) {
  // Templated generic-constructor reifiers for the configured
  // `genericConstructors`. Each emits a `switch (typeName)` that reifies a
  // script-supplied `<T>` into a concrete native generic over a declared
  // type-arg allow-list (e.g. `GlobalKey<NavigatorState>()`). Dormant by
  // default — an empty list contributes nothing, so committed output is
  // unchanged until a buildkit.yaml declares a generic constructor.
  final templatedBlocks = <String>[];
  for (final gc in genericConstructors) {
    final block = generateGenericConstructor(gc);
    if (block.isNotEmpty) templatedBlocks.add(block);
  }
  // Find all eligible generic classes: single type param, non-abstract,
  // non-sealed, has at least one non-factory constructor.
  // GEN-095: Also require the class to be importable via the relaxer's
  // barrel-import set — generic classes defined in a package's private
  // `lib/src/` are not reachable from the generated relaxer file and
  // attempting to emit a factory for them produces `non_type_as_type_argument`
  // errors (e.g. `PathMap<D4rt>` where `D4rt` lives in `dcli/lib/src/`).
  final eligible = <String, ClassInfo>{};
  for (final entry in globalClassLookup.entries) {
    final cls = entry.value;
    if (cls.typeParameters.isEmpty) continue;
    if (cls.typeParameters.length != 1) continue; // Single type param only
    if (cls.isAbstract || cls.isSealed) continue;
    if (!cls.constructors.any((c) => !c.isFactory)) continue;
    if (!_isReachableViaBarrels(
      cls,
      inScopePackagePrefixes,
      bridgedClassNames,
      importedNames,
    )) {
      continue;
    }
    eligible[entry.key] = cls;
  }

  if (eligible.isEmpty && templatedBlocks.isEmpty) {
    // `dartscript.b.dart` calls `registerGenericConstructors()`
    // unconditionally, and the stub path below defines it — but the stub only
    // fires when NOTHING at all was emitted. A file that has user relaxers and
    // no class eligible for a generic constructor factory falls between the
    // two and would define only `registerRelaxers()`, so the generated
    // dartscript would not compile.
    buffer.writeln(
      '/// No generic constructor factories were reachable here; the '
      'orchestrator calls this unconditionally, so it is defined empty.',
    );
    buffer.writeln('void registerGenericConstructors() {}');
    buffer.writeln();
    return 0;
  }

  // Collect all concrete bridged class names for type dispatches.
  // GEN-095: Exclude types from a package's private `lib/src/` (not reachable
  // via the barrel import) and types from packages not imported at all.
  // Reduce the per-factory case enumeration to the allowlist when
  // `generateAllRelaxers` is false. Null allowlist ⇒ generate-everything.
  final allBridgedTypes =
      globalClassLookup.entries
          .where(
            (e) =>
                !e.value.isAbstract &&
                !e.value.isSealed &&
                !_rc2SkipTypes.contains(e.key) &&
                _isReachableViaBarrels(
                  e.value,
                  inScopePackagePrefixes,
                  bridgedClassNames,
                  importedNames,
                ) &&
                (reducedTypeArgAllowlist == null ||
                    reducedTypeArgAllowlist.contains(e.key)),
          )
          .map((e) => e.key)
          .toList()
        ..sort();

  buffer.writeln(
    '// =============================================================================',
  );
  buffer.writeln('// Generic Constructor Registrations');
  buffer.writeln(
    '// =============================================================================',
  );
  buffer.writeln();

  // Generate per-class factory functions
  final registrations =
      <({String className, String ctorName, String funcName})>[];
  buffer.write(_rc2FactoriesMarker);

  for (final entry
      in eligible.entries.toList()..sort((a, b) => a.key.compareTo(b.key))) {
    final className = entry.key;
    final cls = entry.value;

    for (final ctor in cls.constructors) {
      if (ctor.isFactory) continue;

      final ctorName = ctor.name ?? '';
      final safeName = ctorName.isEmpty ? '' : '_$ctorName';
      final funcName = '_rc2$className$safeName';

      final factory = StringBuffer();
      _writeGenericConstructorFactory(
        factory,
        cls,
        ctor,
        className,
        funcName,
        allBridgedTypes,
        globalClassLookup,
        yieldVoidCallbacks: yieldVoidCallbacks,
        strictNamedArgs: strictNamedArgs,
      );
      factories.add(factory.toString());
      registrations.add((
        className: className,
        ctorName: ctorName,
        funcName: funcName,
      ));
    }
  }

  // Write registerGenericConstructors() function
  buffer.writeln(
    '/// Register auto-generated generic constructor factories.',
  );
  buffer.writeln('///');
  buffer.writeln(
    '/// Enables scripts to construct generic classes with explicit type',
  );
  buffer.writeln(
    "/// arguments (e.g., `GlobalKey<NavigatorState>()`). Uses chaining —",
  );
  buffer.writeln(
    '/// downstream packages can register additional type dispatches.',
  );
  buffer.writeln('void registerGenericConstructors() {');
  for (final r in registrations) {
    buffer.writeln(
      "  D4.registerGenericConstructor('${r.className}', '${r.ctorName}', ${r.funcName});",
    );
  }
  // Emit the templated reifier switches after the auto-generated
  // factory registrations. Each block is a self-contained
  // `D4.registerGenericConstructor(class, '', (…) {…})` statement.
  for (var i = 0; i < templatedBlocks.length; i++) {
    if (registrations.isNotEmpty || i > 0) buffer.writeln();
    buffer.write(templatedBlocks[i]);
  }
  buffer.writeln('}');
  buffer.writeln();

  return registrations.length + templatedBlocks.length;
}

/// Generates a single generic constructor factory function.
void _writeGenericConstructorFactory(
  StringBuffer buffer,
  ClassInfo cls,
  ConstructorInfo ctor,
  String className,
  String funcName,
  List<String> allBridgedTypes,
  Map<String, ClassInfo> globalClassLookup, {
  bool yieldVoidCallbacks = false,
  bool strictNamedArgs = false,
}) {
  final typeParamName = cls.typeParameters.keys.first;
  final typeParamBound = cls.typeParameters.values.first;
  final ctorSuffix = ctor.name != null ? '.${ctor.name}' : '';

  final positionalParams = ctor.parameters.where((p) => !p.isNamed).toList();
  final namedParams = ctor.parameters.where((p) => p.isNamed).toList();

  // Determine which params are typed with the class type parameter.
  // This includes both exact matches (T, T?) and types containing the
  // type param (e.g., MessageCodec<T>, List<T>).
  bool isTypeParamTyped(ParameterInfo p) {
    final t = p.type.replaceAll('?', '');
    // Exact match
    if (t == typeParamName) return true;
    // Contains the type param as a type argument (e.g., Foo<T>)
    if (RegExp('\\b$typeParamName\\b').hasMatch(t)) return true;
    return false;
  }

  // Is the type parameter bounded to a non-trivial type?
  // Note: 'Object' (non-nullable) is NOT unbounded since 'dynamic' doesn't satisfy it.
  // Only 'Object?' (nullable) and no bound at all are truly unbounded.
  final isUnbounded = typeParamBound == null || typeParamBound == 'Object?';

  buffer.writeln(
    '/// Generic constructor factory for `$className<$typeParamName>$ctorSuffix`.',
  );
  // Use the GenericConstructorFactory signature with inferred types via lambda
  // in the registration call. Here we declare a plain function.
  buffer.writeln('Object? $funcName(');
  buffer.writeln('  dynamic visitor,');
  buffer.writeln('  List<Object?> positional,');
  buffer.writeln('  Map<String, Object?> named,');
  buffer.writeln('  List<dynamic>? typeArgs,');
  buffer.writeln(') {');
  // A type argument's name keeps its `?` and its own type
  // arguments (`int?`, `List<int>`). The switch matches the name with the
  // type arguments taken off - `List<int>` dispatches as `List`, `List<int>?`
  // as `List?` - and keeps the `?`, which selects a nullable arm or none.
  buffer.writeln(
    '  final rawTypeName = typeArgs?.isNotEmpty == true '
    "? typeArgs!.first.name as String? : null;",
  );
  buffer.writeln('  if (rawTypeName == null) return null;');
  // A call with a type argument lands here instead of the bridge
  // constructor, so it refuses unknown named arguments as that one does.
  if (strictNamedArgs) {
    final check = rejectUnknownNamedArgsStatement(
      ctor.parameters,
      '$className$ctorSuffix',
    );
    if (check != null) buffer.writeln('  $check');
  }
  buffer.writeln(
    '  final typeName = ${typeArgNameWithoutTypeArgs('rawTypeName')};',
  );

  // Extract fixed-type params before the switch
  for (var i = 0; i < positionalParams.length; i++) {
    final p = positionalParams[i];
    if (!isTypeParamTyped(p)) {
      final safeName = _rc2SafeName(p.name);
      final baseType = p.type.replaceAll('?', '');
      if (baseType == 'double') {
        // GEN-075: int→double coercion for extraction
        buffer.writeln(
          '  final $safeName = positional.length > $i '
          '? (positional[$i] as num?)?.toDouble() : null;',
        );
      } else if (_rc2IsInlineFunctionType(p.type) || p.isFunctionType) {
        // GEN-075 / Phase 2: Function types can't be cast from
        // InterpretedFunction — extract as dynamic, wrapper applied in the
        // constructor call below. Typedef aliases (e.g. `ValueChanged<T>?`)
        // don't match the `Function(` regex, so also honor `p.isFunctionType`
        // (backed by `functionTypeInfo`) — element-mode preserves alias names
        // in `p.type`.
        buffer.writeln(
          '  final $safeName = positional.length > $i '
          '? positional[$i] : null;',
        );
      } else if (p.type.contains('<')) {
        // GEN-079c: Generic types need D4.extractBridgedArg for wrapper
        // resolution (invariant generics: WidgetStatePropertyAll<dynamic>
        // can't be cast to WidgetStateProperty<Color?>? directly).
        final castType = _rc2NullableCast(p.type);
        buffer.writeln(
          '  final $safeName = positional.length > $i '
          '? D4.extractBridgedArg<$castType>(positional[$i], \x27${p.name}\x27) : null;',
        );
      } else {
        final castType = _rc2NullableCast(p.type);
        if (_rc2IsPrimitiveCastable(baseType)) {
          buffer.writeln(
            '  final $safeName = positional.length > $i '
            '? positional[$i] as $castType : null;',
          );
        } else {
          // GEN-081: mirror of the named-branch fix — route non-primitive
          // reference types through extractBridgedArg so InterpretedInstance
          // script subclasses get wrapped by the registered interface-proxy
          // factory instead of failing the direct cast.
          buffer.writeln(
            '  final $safeName = positional.length > $i '
            '? D4.extractBridgedArg<$castType>(positional[$i], \x27${p.name}\x27) : null;',
          );
        }
      }
    } else {
      // Type-param-typed positional: extract as dynamic
      buffer.writeln(
        '  final ${_rc2SafeName(p.name)} = positional.length > $i '
        '? positional[$i] : null;',
      );
    }
  }
  for (final p in namedParams) {
    if (!isTypeParamTyped(p)) {
      final safeName = _rc2SafeName(p.name);
      final baseType = p.type.replaceAll('?', '');
      if (baseType == 'double') {
        // GEN-075: int→double coercion for extraction
        buffer.writeln(
          "  final $safeName = named.containsKey('${p.name}') "
          "? (named['${p.name}'] as num?)?.toDouble() : null;",
        );
      } else if (_rc2IsInlineFunctionType(p.type) || p.isFunctionType) {
        // GEN-075 / Phase 2: Function types can't be cast from
        // InterpretedFunction — extract as dynamic, wrapper applied in the
        // constructor call below. See sibling positional branch.
        buffer.writeln(
          "  final $safeName = named.containsKey('${p.name}') "
          "? named['${p.name}'] : null;",
        );
      } else if (p.type.contains('<')) {
        // GEN-079c: Generic types need D4.extractBridgedArg for wrapper
        // resolution (invariant generics).
        final castType = _rc2NullableCast(p.type);
        buffer.writeln(
          "  final $safeName = named.containsKey('${p.name}') "
          "? D4.extractBridgedArg<$castType>(named['${p.name}'], '${p.name}') : null;",
        );
      } else {
        final castType = _rc2NullableCast(p.type);
        if (_rc2IsPrimitiveCastable(baseType)) {
          // Primitives (int, bool, String, num, Object, dynamic) cast
          // directly from the AST value produced by the interpreter.
          buffer.writeln(
            "  final $safeName = named.containsKey('${p.name}') "
            "? named['${p.name}'] as $castType : null;",
          );
        } else {
          // GEN-081: non-primitive reference types (Widget, Color, Decoration,
          // CustomClipper<Path>, etc.) may arrive as an InterpretedInstance
          // of a script subclass. Route through extractBridgedArg so the
          // registered interface-proxy factory wraps the value into a
          // native instance of the expected type. Plain direct casts
          // used to fail with "InterpretedInstance is not a subtype of
          // Widget?".
          buffer.writeln(
            "  final $safeName = named.containsKey('${p.name}') "
            "? D4.extractBridgedArg<$castType>(named['${p.name}'], '${p.name}') : null;",
          );
        }
      }
    } else {
      buffer.writeln(
        "  final ${_rc2SafeName(p.name)} = named.containsKey('${p.name}') "
        "? named['${p.name}'] : null;",
      );
    }
  }

  // GEN-102: Null-guard exact-T non-nullable required params.
  //
  // A non-nullable arm emits `ValueNotifier<int>(_value as int)`, which
  // crashes on `null as int`. When a required T-typed value is null and the
  // type argument is not nullable (`ValueNotifier<int>(null)` is a script
  // error the default constructor reports, and a nullable `int?` has its own
  // arm), return null to fall through to the default bridge
  // constructor. Its runtime-type switch sends null values to the `default:`
  // branch, producing `ValueNotifier<dynamic>(null)`.
  final guardNames = <String>[
    for (final p in positionalParams)
      if (p.type == typeParamName && p.isRequired) _rc2SafeName(p.name),
    for (final p in namedParams)
      if (p.type == typeParamName && p.isRequired) _rc2SafeName(p.name),
  ];
  if (guardNames.isNotEmpty) {
    buffer.writeln(
      '  // GEN-102: Fall through to default bridge constructor when a required',
    );
    buffer.writeln(
      '  // T-typed value is null and the type argument is not nullable.',
    );
    buffer.writeln(
      "  if (!typeName.endsWith('?') && "
      "(${guardNames.map((n) => '$n == null').join(' || ')})) return null;",
    );
  }

  final arms = <DispatchArm>[];

  // Primitive dispatches (for unbounded type params)
  if (isUnbounded) {
    arms.add(
      _rc2Arm(
        className,
        ctorSuffix,
        'dynamic',
        const ['dynamic', 'Object', 'Object?'],
        positionalParams,
        namedParams,
        typeParamName,
        yieldVoidCallbacks: yieldVoidCallbacks,
      ),
    );
    for (final prim in _rc2PrimitiveTypes) {
      arms.add(
        _rc2Arm(
          className,
          ctorSuffix,
          prim,
          [prim],
          positionalParams,
          namedParams,
          typeParamName,
          yieldVoidCallbacks: yieldVoidCallbacks,
        ),
      );
    }
    // `X<int?>` builds `X<int?>`. Only the primitives get a
    // nullable arm: one per bridged class would double the ~134k arms of the
    // Flutter relaxers. A nullable class argument (`X<Widget?>`) matches no
    // arm and takes the default - the bridge constructor, which infers T -
    // rather than the non-null instantiation.
    for (final prim in _rc2PrimitiveTypes) {
      arms.add(
        _rc2Arm(
          className,
          ctorSuffix,
          '$prim?',
          ['$prim?'],
          positionalParams,
          namedParams,
          typeParamName,
          yieldVoidCallbacks: yieldVoidCallbacks,
        ),
      );
    }
  }

  // Bridged class dispatches
  for (final typeName in allBridgedTypes) {
    if (typeName == className) continue;

    // If bounded, check superclass chain
    if (!isUnbounded) {
      if (!_rc2SatisfiesBound(typeName, typeParamBound, globalClassLookup)) {
        continue;
      }
    }

    arms.add(
      _rc2Arm(
        className,
        ctorSuffix,
        typeName,
        [typeName],
        positionalParams,
        namedParams,
        typeParamName,
        yieldVoidCallbacks: yieldVoidCallbacks,
      ),
    );
  }

  // #11: past the selector bound the arms move into leaf functions. They read
  // the extracted arguments and `visitor` (callback wrappers), so each leaf
  // takes those, typed as the extraction above types them.
  String localType(ParameterInfo p) {
    if (isTypeParamTyped(p)) return 'Object?';
    if (p.type.replaceAll('?', '') == 'double') return 'double?';
    if (_rc2IsInlineFunctionType(p.type) || p.isFunctionType) return 'Object?';
    return _rc2NullableCast(p.type);
  }

  final dispatch = writeBoundedSelectorDispatch(
    selector: 'typeName',
    arms: arms,
    fallback: 'null',
    returnType: 'Object?',
    leafPrefix: funcName,
    parameters: [
      (type: 'dynamic', name: 'visitor'),
      for (final p in [...positionalParams, ...namedParams])
        (type: localType(p), name: _rc2SafeName(p.name)),
    ],
  );
  buffer.write(dispatch.statements);
  buffer.writeln('}');
  buffer.writeln();
  buffer.write(dispatch.leafFunctions);
}

/// The switch arm of a generic constructor dispatch for [typeArg], matched by
/// [selectors].
DispatchArm _rc2Arm(
  String className,
  String ctorSuffix,
  String typeArg,
  List<String> selectors,
  List<ParameterInfo> positionalParams,
  List<ParameterInfo> namedParams,
  String typeParamName, {
  bool yieldVoidCallbacks = false,
}) {
  final args = <String>[];

  // Helper: check if type exactly matches or contains the type param
  bool containsTypeParam(String type) {
    final t = type.replaceAll('?', '');
    if (t == typeParamName) return true;
    return RegExp('\\b$typeParamName\\b').hasMatch(t);
  }

  // Helper: substitute type param with concrete type arg
  String substituteTypeParam(String type) =>
      _rc2SubstituteTypeArg(type, typeParamName, typeArg);
  // A nullable type argument (`int?`) - the exact-T params below
  // read it as nullable, and its `double?` widens like `double`.
  final typeArgIsNullable = typeArg.endsWith('?');
  final typeArgBase = typeArgIsNullable
      ? typeArg.substring(0, typeArg.length - 1)
      : typeArg;

  // Helper: check if type is an inline function type (not castable via as)
  // Inline: "void Function(bool, T?)?", "Object? Function(T)"
  // NOT inline: "OnInvokeCallback<T>", "ValueGetter<T>" (these are typedef names)
  bool isInlineFunctionType(String type) {
    // Inline function types have 'Function' as a standalone token followed by ( or <
    return RegExp(r'\bFunction\s*[<(]').hasMatch(type);
  }

  // Positional args
  for (final p in positionalParams) {
    final safeName = _rc2SafeName(p.name);
    final isExactTypeParam = p.type.replaceAll('?', '') == typeParamName;
    final hasTypeParam = containsTypeParam(p.type);
    final isNullable =
        p.type.endsWith('?') ||
        !p.isRequired ||
        (isExactTypeParam && typeArgIsNullable);
    // GEN-075: Use actual type nullability for coercion (not optional-ness)
    final isTypeNullable = p.type.endsWith('?');

    if (hasTypeParam) {
      if (isExactTypeParam) {
        // Exact type param match (T or T?)
        if (typeArg == 'dynamic') {
          // `dynamic` admits null: the arm also serves `Object?`, which the
          // GEN-102 guard lets through with a null value.
          args.add(safeName);
        } else if (typeArgBase == 'double') {
          // GEN-075c: int → double widening for primitive type-param dispatch.
          // Scripts pass `ValueNotifier<double>(0)` literally; the value is
          // an int and a strict `as double` cast would fail. Coerce via num.
          args.add(
            isNullable
                ? '($safeName as num?)?.toDouble()'
                : '($safeName as num).toDouble()',
          );
        } else {
          args.add('$safeName as $typeArgBase${isNullable ? '?' : ''}');
        }
      } else if (_rc2IsListType(p.type)) {
        // GEN-075: List/Iterable containing type param → D4.coerceList
        final substitutedType = substituteTypeParam(p.type);
        final elementType = _rc2ExtractListElementType(substitutedType);
        args.add(
          isTypeNullable
              ? 'D4.coerceListOrNull<$elementType>($safeName, \'${p.name}\')'
              : 'D4.coerceList<$elementType>($safeName, \'${p.name}\')',
        );
      } else if (_rc2IsSetType(p.type)) {
        // GEN-075: Set containing type param → D4.coerceSet
        final substitutedType = substituteTypeParam(p.type);
        final elementType = _rc2ExtractSetElementType(substitutedType);
        args.add(
          isTypeNullable
              ? 'D4.coerceSetOrNull<$elementType>($safeName, \'${p.name}\')'
              : 'D4.coerceSet<$elementType>($safeName, \'${p.name}\')',
        );
      } else if (_rc2IsMapType(p.type)) {
        // GEN-075: Map containing type param → D4.coerceMap
        final substitutedType = substituteTypeParam(p.type);
        final (keyType, valueType) = _rc2ExtractMapTypeArgs(substitutedType);
        args.add(
          isTypeNullable
              ? 'D4.coerceMapOrNull<$keyType, $valueType>($safeName, \'${p.name}\')'
              : 'D4.coerceMap<$keyType, $valueType>($safeName, \'${p.name}\')',
        );
      } else if (_rc2IsFutureType(p.type)) {
        // GEN-075: Future containing type param → .then() coercion
        final substitutedType = substituteTypeParam(p.type);
        final innerType = _rc2ExtractFutureInnerType(substitutedType);
        args.add(
          isTypeNullable
              ? '($safeName as Future?)?.then<$innerType>((v) => v as $innerType)'
              : '($safeName as Future).then<$innerType>((v) => v as $innerType)',
        );
      } else if (_rc2IsStreamType(p.type)) {
        // GEN-075: Stream containing type param → .map() coercion
        final substitutedType = substituteTypeParam(p.type);
        final innerType = _rc2ExtractStreamInnerType(substitutedType);
        args.add(
          isTypeNullable
              ? '($safeName as Stream?)?.map<$innerType>((v) => v as $innerType)'
              : '($safeName as Stream).map<$innerType>((v) => v as $innerType)',
        );
      } else if (p.isFunctionType) {
        // GEN-075 / Phase 2: Function type with known signature → generate
        // wrapper. Covers both inline `void Function(T?)?` shapes AND typedef
        // aliases like `ValueChanged<T?>?` — element-mode preserves the alias
        // in `p.type`, so we can no longer rely on the `Function(` regex.
        // `p.isFunctionType` ⇔ `functionTypeInfo != null` is the canonical
        // signal that the analyzer resolved this parameter to a function type.
        args.add(
          _rc2GenerateFunctionWrapper(
            safeName,
            p.functionTypeInfo!,
            isTypeNullable,
            typeParamName,
            typeArg,
            yieldVoidCallbacks: yieldVoidCallbacks,
          ),
        );
      } else if (isInlineFunctionType(p.type)) {
        // Inline function type without signature info → cast to dynamic (fallback)
        args.add('$safeName as dynamic');
      } else {
        // Contains type param (e.g., Animatable<T>) — substitute and use
        // extractBridgedArg for GEN-079 wrapper resolution. Raw `as` casts
        // fail when nullability differs (e.g., Animatable<Color?> vs
        // Animatable<Color>). extractBridgedArg handles this via wrapper
        // factories that create properly typed proxies.
        final substitutedType = substituteTypeParam(p.type);
        if (isNullable) {
          args.add(
            'D4.extractBridgedArg<$substitutedType>($safeName, \'${p.name}\')',
          );
        } else {
          // GEN-094: Extract with the non-nullable target type directly.
          // Emitting `extractBridgedArg<Animatable<Color>?>(..)!` — the old
          // "nullable then assert" pattern — is broken when the relaxer
          // resolution fires: `null is T?` is true, the `as T?` path at
          // the top of extractBridgedArg succeeds on a raw type-erased cast
          // for certain shapes (ColorTween → Animatable<Color?> → erased
          // to Animatable<dynamic>), and the function returns before it
          // ever consults the registered generic wrapper factories. The
          // non-nullable variant forces the wrapper resolution path
          // (GEN-079) to run and correctly wraps a ColorTween as
          // `$RelaxedAnimatable<Color>`. `extractBridgedArg<T>` already
          // throws for null / wrong-type values, so no explicit `!` is
          // required.
          args.add(
            'D4.extractBridgedArg<$substitutedType>($safeName, \'${p.name}\')',
          );
        }
      }
    } else if (p.type == 'double' || p.type == 'double?') {
      // GEN-075: int→double coercion (D4rt int literals don't auto-promote)
      if (isTypeNullable) {
        args.add('($safeName as num?)?.toDouble()');
      } else if (p.defaultValue != null &&
          !p.isRequired &&
          !RegExp(r'\b_').hasMatch(p.defaultValue!)) {
        args.add('($safeName as num?)?.toDouble() ?? ${p.defaultValue}');
      } else {
        args.add('($safeName as num).toDouble()');
      }
    } else if (p.isFunctionType) {
      // GEN-075 / Phase 2: Non-type-param function type → generate wrapper.
      // Accepts inline `Function(...)` shapes and typedef aliases
      // (`VoidCallback`, `ValueChanged<T>`, …) alike.
      args.add(
        _rc2GenerateFunctionWrapper(
          safeName,
          p.functionTypeInfo!,
          isTypeNullable,
          '__none__',
          '__none__',
          yieldVoidCallbacks: yieldVoidCallbacks,
        ),
      );
    } else {
      // Non-type-param-typed: add ! if param type is non-nullable
      final needsAssert = !p.type.endsWith('?');
      if (needsAssert &&
          p.defaultValue != null &&
          !p.isRequired &&
          !RegExp(r'\b_').hasMatch(p.defaultValue!)) {
        // GEN-075: Use default value fallback for optional non-nullable params
        args.add('$safeName ?? ${p.defaultValue}');
      } else {
        args.add(needsAssert ? '$safeName!' : safeName);
      }
    }
  }

  // Named args — only include if they have a value
  final namedArgParts = <String>[];
  for (final p in namedParams) {
    final safeName = _rc2SafeName(p.name);
    final isExactTypeParam = p.type.replaceAll('?', '') == typeParamName;
    final hasTypeParam = containsTypeParam(p.type);
    final isNullable =
        p.type.endsWith('?') ||
        !p.isRequired ||
        (isExactTypeParam && typeArgIsNullable);
    // GEN-075: Use actual type nullability for coercion (not optional-ness)
    final isTypeNullable = p.type.endsWith('?');

    if (hasTypeParam) {
      if (isExactTypeParam) {
        if (typeArg == 'dynamic') {
          // `dynamic` admits null (see the positional branch).
          namedArgParts.add('${p.name}: $safeName');
        } else if (typeArgBase == 'double') {
          // GEN-075c: int → double widening (see positional branch).
          namedArgParts.add(
            isNullable
                ? '${p.name}: ($safeName as num?)?.toDouble()'
                : '${p.name}: ($safeName as num).toDouble()',
          );
        } else {
          namedArgParts.add(
            '${p.name}: $safeName as $typeArgBase${isNullable ? '?' : ''}',
          );
        }
      } else if (_rc2IsListType(p.type)) {
        // GEN-075: List/Iterable containing type param → D4.coerceList
        final substitutedType = substituteTypeParam(p.type);
        final elementType = _rc2ExtractListElementType(substitutedType);
        namedArgParts.add(
          isTypeNullable
              ? '${p.name}: D4.coerceListOrNull<$elementType>($safeName, \'${p.name}\')'
              : '${p.name}: D4.coerceList<$elementType>($safeName, \'${p.name}\')',
        );
      } else if (_rc2IsSetType(p.type)) {
        // GEN-075: Set containing type param → D4.coerceSet
        final substitutedType = substituteTypeParam(p.type);
        final elementType = _rc2ExtractSetElementType(substitutedType);
        namedArgParts.add(
          isTypeNullable
              ? '${p.name}: D4.coerceSetOrNull<$elementType>($safeName, \'${p.name}\')'
              : '${p.name}: D4.coerceSet<$elementType>($safeName, \'${p.name}\')',
        );
      } else if (_rc2IsMapType(p.type)) {
        // GEN-075: Map containing type param → D4.coerceMap
        final substitutedType = substituteTypeParam(p.type);
        final (keyType, valueType) = _rc2ExtractMapTypeArgs(substitutedType);
        namedArgParts.add(
          isTypeNullable
              ? '${p.name}: D4.coerceMapOrNull<$keyType, $valueType>($safeName, \'${p.name}\')'
              : '${p.name}: D4.coerceMap<$keyType, $valueType>($safeName, \'${p.name}\')',
        );
      } else if (_rc2IsFutureType(p.type)) {
        // GEN-075: Future containing type param → .then() coercion
        final substitutedType = substituteTypeParam(p.type);
        final innerType = _rc2ExtractFutureInnerType(substitutedType);
        namedArgParts.add(
          isTypeNullable
              ? '${p.name}: ($safeName as Future?)?.then<$innerType>((v) => v as $innerType)'
              : '${p.name}: ($safeName as Future).then<$innerType>((v) => v as $innerType)',
        );
      } else if (_rc2IsStreamType(p.type)) {
        // GEN-075: Stream containing type param → .map() coercion
        final substitutedType = substituteTypeParam(p.type);
        final innerType = _rc2ExtractStreamInnerType(substitutedType);
        namedArgParts.add(
          isTypeNullable
              ? '${p.name}: ($safeName as Stream?)?.map<$innerType>((v) => v as $innerType)'
              : '${p.name}: ($safeName as Stream).map<$innerType>((v) => v as $innerType)',
        );
      } else if (p.isFunctionType) {
        // GEN-075 / Phase 2: Function type with known signature → generate
        // wrapper. See sibling positional branch for the full rationale — the
        // element-mode type-renderer keeps typedef aliases intact so the
        // `Function(` regex no longer fires on `ValueChanged<T?>?` etc.
        namedArgParts.add(
          '${p.name}: ${_rc2GenerateFunctionWrapper(safeName, p.functionTypeInfo!, isTypeNullable, typeParamName, typeArg, yieldVoidCallbacks: yieldVoidCallbacks)}',
        );
      } else if (isInlineFunctionType(p.type)) {
        // Inline function type without signature info → cast to dynamic (fallback)
        namedArgParts.add('${p.name}: $safeName as dynamic');
      } else {
        // Contains type param (e.g., Animatable<T>) — substitute and use
        // extractBridgedArg for GEN-079 wrapper resolution (see Fix D).
        // GEN-094: Emit the non-nullable target type directly. The old
        // "<T?>(..)!" pattern silently bypasses the generic wrapper
        // resolution (see sibling positional path for the full story) so
        // a TweenSequenceItem<Color?>(tween: ColorTween(...)) call null-
        // asserts on a failed Animatable<Color>? extract.
        final substitutedType = substituteTypeParam(p.type);
        namedArgParts.add(
          '${p.name}: D4.extractBridgedArg<$substitutedType>($safeName, \'${p.name}\')',
        );
      }
    } else if (p.type == 'double' || p.type == 'double?') {
      // GEN-075: int→double coercion (D4rt int literals don't auto-promote)
      if (isTypeNullable) {
        namedArgParts.add('${p.name}: ($safeName as num?)?.toDouble()');
      } else if (p.defaultValue != null &&
          !p.isRequired &&
          !RegExp(r'\b_').hasMatch(p.defaultValue!)) {
        namedArgParts.add(
          '${p.name}: ($safeName as num?)?.toDouble() ?? ${p.defaultValue}',
        );
      } else {
        namedArgParts.add('${p.name}: ($safeName as num).toDouble()');
      }
    } else if (p.isFunctionType) {
      // GEN-075 / Phase 2: Non-type-param function type → generate wrapper.
      // Accepts inline `Function(...)` shapes and typedef aliases alike.
      namedArgParts.add(
        '${p.name}: ${_rc2GenerateFunctionWrapper(safeName, p.functionTypeInfo!, isTypeNullable, '__none__', '__none__', yieldVoidCallbacks: yieldVoidCallbacks)}',
      );
    } else {
      // Non-type-param-typed: add ! if param type is non-nullable
      final needsAssert = !p.type.endsWith('?');
      if (needsAssert &&
          p.defaultValue != null &&
          !p.isRequired &&
          !RegExp(r'\b_').hasMatch(p.defaultValue!)) {
        // GEN-075: Use default value fallback for optional non-nullable params
        namedArgParts.add('${p.name}: $safeName ?? ${p.defaultValue}');
      } else {
        namedArgParts.add(
          '${p.name}: ${needsAssert ? '$safeName!' : safeName}',
        );
      }
    }
  }

  // GEN-141: a non-nullable function parameter with a default the script
  // left out must stay out — its wrapper would call null. The default may be
  // private (`_kDefaultSemanticIndexCallback`), so the arm cannot write it;
  // a call cannot omit an argument conditionally, so such a constructor's
  // tear-off is called through `Function.apply` with `if (x != null)`
  // entries. Constructors without such a parameter keep their plain call.
  final omittable = {
    for (final p in namedParams)
      if (_rc2IsOmittableCallback(p)) p.name,
  };
  if (omittable.isNotEmpty) {
    assert(namedArgParts.length == namedParams.length);
    final entries = <String>[
      for (var i = 0; i < namedParams.length; i++)
        _rc2NamedApplyEntry(
          namedParams[i],
          namedArgParts[i],
          omittable: omittable.contains(namedParams[i].name),
        ),
    ];
    final tearOff =
        '$className<$typeArg>${ctorSuffix.isEmpty ? '.new' : ctorSuffix}';
    final positional = args.isEmpty ? 'const []' : '[${args.join(', ')}]';
    return DispatchArm(
      selectors,
      'Function.apply($tearOff, $positional, {${entries.join(', ')}})',
    );
  }

  final allArgs = [...args, ...namedArgParts].join(', ');
  return DispatchArm(selectors, '$className<$typeArg>$ctorSuffix($allArgs)');
}

/// Whether the named parameter [p] is an optional, non-nullable function
/// parameter with a default value: the relaxer passes it only when the script
/// did (GEN-141).
bool _rc2IsOmittableCallback(ParameterInfo p) =>
    p.isFunctionType &&
    !p.type.endsWith('?') &&
    !p.isRequired &&
    p.defaultValue != null;

/// The `Function.apply` named-map entry of [p] from its `name: expr` argument
/// [part]; an [omittable] one only when the script gave a value.
String _rc2NamedApplyEntry(
  ParameterInfo p,
  String part, {
  required bool omittable,
}) {
  final expr = part.substring('${p.name}: '.length);
  return omittable
      ? 'if (${_rc2SafeName(p.name)} != null) #${p.name}: $expr'
      : '#${p.name}: $expr';
}

/// [type] with the class type parameter [typeParamName] replaced by [typeArg].
///
/// A nullable [typeArg] (`int?`) absorbs a `?` already on the parameter: `T?`
/// becomes `int?`, not `int??`.
String _rc2SubstituteTypeArg(
  String type,
  String typeParamName,
  String typeArg,
) {
  final pattern = RegExp('\\b${RegExp.escape(typeParamName)}\\b(\\?)?');
  return type.replaceAllMapped(pattern, (m) {
    if (typeArg.endsWith('?')) return typeArg;
    return '$typeArg${m[1] ?? ''}';
  });
}

/// Checks if [typeName] satisfies the [bound] using the class hierarchy.
bool _rc2SatisfiesBound(
  String typeName,
  String bound,
  Map<String, ClassInfo> classLookup,
) {
  // Direct match
  if (typeName == bound) return true;

  // Walk superclass chain
  var current = typeName;
  final visited = <String>{};
  while (classLookup.containsKey(current) && visited.add(current)) {
    final cls = classLookup[current]!;
    final superclass = cls.superclass;
    if (superclass == null) break;
    if (superclass == bound) return true;
    current = superclass;
  }
  return false;
}

/// Checks if [type] is an inline function type (not castable via `as`).
///
/// Inline: `void Function(bool, T?)?`, `Object? Function(T)`.
/// NOT inline: `OnInvokeCallback<T>`, `ValueGetter<T>` (these are typedef names).
bool _rc2IsInlineFunctionType(String type) {
  return RegExp(r'\bFunction\s*[<(]').hasMatch(type);
}

/// Checks if a [ClassInfo]'s source file is from an in-scope package.
///
/// Types from external packages (e.g., package:meta, package:vector_math)
/// cannot be used as type arguments in the generated relaxer file because
/// they're not imported. Only types from the module's own packages or
/// dart:core are safe to use.
bool _isTypeInScope(ClassInfo classInfo, Set<String> inScopePackagePrefixes) =>
    _isSourceInScope(classInfo.sourceFile, inScopePackagePrefixes);

/// Test-only accessor for [_generateFactoryFunction] (#11, bounded dispatch).
@visibleForTesting
String generateRelaxerFactoryFunctionForTesting(
  String baseTypeName,
  String moduleName,
  Set<String> typeArgs,
  String funcName, {
  bool allowNullableVariants = false,
}) => _generateFactoryFunction(
  baseTypeName,
  moduleName,
  typeArgs,
  funcName,
  allowNullableVariants: allowNullableVariants,
);

/// Test-only accessor for [_writeGenericConstructorFactory] (#11, bounded
/// dispatch): the generic constructor factory of [ctor] of [cls],
/// dispatching over [allBridgedTypes].
@visibleForTesting
String generateGenericConstructorFactoryForTesting(
  ClassInfo cls,
  ConstructorInfo ctor,
  String funcName,
  List<String> allBridgedTypes,
  Map<String, ClassInfo> globalClassLookup,
) {
  final buffer = StringBuffer();
  _writeGenericConstructorFactory(
    buffer,
    cls,
    ctor,
    cls.name,
    funcName,
    allBridgedTypes,
    globalClassLookup,
  );
  return buffer.toString();
}

/// Test-only accessor for the scope check behind [_isTypeInScope].
@visibleForTesting
bool isSourceInScopeForTesting(
  String sourceFile,
  Set<String> inScopePackagePrefixes,
) => _isSourceInScope(sourceFile, inScopePackagePrefixes);

bool _isSourceInScope(String sourceFile, Set<String> inScopePackagePrefixes) {
  // The path fragments below are `/`-separated, and a Windows source
  // path is not. Unnormalised, every Flutter class read as out of scope there
  // and the relaxer came out as an empty stub.
  final src = sourceFile.replaceAll(r'\', '/');
  if (src.startsWith('dart:')) return true; // dart:core, dart:ui, etc.
  for (final prefix in inScopePackagePrefixes) {
    if (src.startsWith(prefix)) return true;
  }
  // GEN-094: `sourceFile` may be an absolute filesystem path (e.g.
  // /srv/flutter/flutter/bin/cache/pkg/sky_engine/lib/ui/ui.dart) rather
  // than a package:/ URI. Map known Flutter/engine path fragments to the
  // corresponding package: URIs and retry.
  //
  // Without this, every Flutter class shows up as "not in scope" and the
  // generic constructor factory expansion in Step 2c gets an empty
  // `allConcreteBridgedTypes` — so e.g. `$RelaxedAnimatable<Color>` never
  // lands in the relaxer, and scripts like
  // `TweenSequenceItem<Color?>(tween: ColorTween(...))` hit the 'Color' case
  // and null-assert on a failed extractBridgedArg.
  String? mapped;
  if (src.contains('/sky_engine/lib/ui/')) {
    mapped = 'dart:ui';
  } else if (src.contains('/flutter/packages/flutter/lib/')) {
    mapped = 'package:flutter/';
  } else if (src.contains('/flutter/packages/flutter_web_plugins/lib/')) {
    mapped = 'package:flutter_web_plugins/';
  } else if (src.contains('/flutter/packages/flutter_test/lib/')) {
    mapped = 'package:flutter_test/';
  }
  if (mapped != null) {
    if (mapped == 'dart:ui') return true;
    for (final prefix in inScopePackagePrefixes) {
      if (mapped.startsWith(prefix)) return true;
    }
  }
  return false;
}

/// GEN-095: Checks whether a type is reachable via the relaxer's barrel
/// imports.
///
/// The generated relaxer file imports each module's barrel URI (e.g.
/// `package:dcli/dcli.dart`) — it does **not** reach into a package's
/// private `lib/src/` tree. Types whose `sourceFile` is under
/// `package:<pkg>/src/…` are therefore **not** usable as type arguments
/// or bare identifiers in the relaxer output.
///
/// This check layers on top of [_isTypeInScope]: first the type must be
/// in a package that's imported at all, and second its source file must
/// not live under that package's `src/` directory.
///
/// Returns `true` for types whose source file is either a `dart:` URI,
/// a top-level file in an in-scope package (i.e. not under `/src/`), or a
/// mapped engine/Flutter path whose target URI is in scope.
bool _isReachableViaBarrels(
  ClassInfo classInfo,
  Set<String> inScopePackagePrefixes, [
  Set<String>? bridgedClassNames,
  ImportedNames? importedNames,
]) {
  // Given the names the relaxer file's imports make nameable
  // (their export namespaces, ambiguous names removed), that set decides -
  // whatever the class's source file looks like (a `package:` URI or a
  // pub-cache / Flutter SDK path). The path rules below are the fallback
  // for callers that cannot resolve the imports.
  if (importedNames != null) {
    return importedNames.nameable.contains(classInfo.name);
  }
  if (!_isTypeInScope(classInfo, inScopePackagePrefixes)) return false;
  final src = classInfo.sourceFile;
  if (src.startsWith('dart:')) return true;
  // Private under package: package:<pkg>/src/... is not re-exported via
  // the barrel and cannot be referenced by bare identifier - unless a barrel
  // does export it.
  // A package: URI looks like 'package:<pkg>/<path>'. Check whether the
  // first path segment after the slash is 'src'.
  if (src.startsWith('package:')) {
    final afterPkg = src.indexOf('/');
    if (afterPkg > 0 && src.substring(afterPkg + 1).startsWith('src/')) {
      // GitHub #16: `package:flutter/src/animation/tween.dart`
      // is under src/, yet `package:flutter/animation.dart` exports Tween.
      // Judged by the path alone, every such class was refused and the
      // relaxer file came out empty wherever a source file arrived as a
      // `package:` URI (the reporter's Flutter 3.50 setup; ours keeps
      // filesystem paths, which this test never matches). A src/ class a
      // module bridged from a barrel the relaxer file imports
      // ([bridgedClassNames]) is exported by that barrel, so it stays.
      //
      // Only here: being bridged is not proof that the relaxer file can name
      // a class in general - a module may bridge a class its barrel does not
      // export (flutter/foundation bridges meta's `Immutable` but exports
      // only `immutable`), and two imported barrels may both export a name
      // (`Colors`: material and vector_math), so the scope rule above stays
      // the deciding one.
      return bridgedClassNames != null &&
          bridgedClassNames.contains(classInfo.name);
    }
  }
  return true;
}

/// Makes a type nullable for safe null-coalescing casts.
String _rc2NullableCast(String type) {
  if (type.endsWith('?')) return type;
  return '$type?';
}

/// Ensures a parameter name is safe (avoids Dart keywords).
String _rc2SafeName(String name) {
  const keywords = {'default', 'class', 'abstract', 'switch', 'case', 'new'};
  if (keywords.contains(name)) return '$name\$';
  return name;
}

// =============================================================================
// GEN-075: generic constructor type detection and coercion helpers
// =============================================================================

/// Checks if a type is a List or Iterable type (e.g., `List<Widget>`, `Iterable<T>`).
bool _rc2IsListType(String type) {
  final baseType = type.endsWith('?')
      ? type.substring(0, type.length - 1)
      : type;
  return (baseType.startsWith('List<') || baseType.startsWith('Iterable<')) &&
      baseType.endsWith('>');
}

/// Checks if a type is a Set type (e.g., `Set<WidgetState>`).
bool _rc2IsSetType(String type) {
  final baseType = type.endsWith('?')
      ? type.substring(0, type.length - 1)
      : type;
  return baseType.startsWith('Set<') && baseType.endsWith('>');
}

/// Checks if a type is a Map type (e.g., `Map<String, int>`).
bool _rc2IsMapType(String type) {
  final baseType = type.endsWith('?')
      ? type.substring(0, type.length - 1)
      : type;
  return baseType.startsWith('Map<') && baseType.endsWith('>');
}

/// Checks if a type is a Future type (e.g., `Future<String>?`).
bool _rc2IsFutureType(String type) {
  final baseType = type.endsWith('?')
      ? type.substring(0, type.length - 1)
      : type;
  return baseType.startsWith('Future<') && baseType.endsWith('>');
}

/// Checks if a type is a Stream type (e.g., `Stream<String>?`).
bool _rc2IsStreamType(String type) {
  final baseType = type.endsWith('?')
      ? type.substring(0, type.length - 1)
      : type;
  return baseType.startsWith('Stream<') && baseType.endsWith('>');
}

/// Extracts the inner type from a Future type.
/// E.g., `Future<String>?` → `String`.
String _rc2ExtractFutureInnerType(String futureType) {
  final baseType = futureType.endsWith('?')
      ? futureType.substring(0, futureType.length - 1)
      : futureType;
  return baseType.substring(7, baseType.length - 1); // 'Future<'.length == 7
}

/// Extracts the inner type from a Stream type.
/// E.g., `Stream<String>?` → `String`.
String _rc2ExtractStreamInnerType(String streamType) {
  final baseType = streamType.endsWith('?')
      ? streamType.substring(0, streamType.length - 1)
      : streamType;
  return baseType.substring(7, baseType.length - 1); // 'Stream<'.length == 7
}

/// Extracts the element type from a List or Iterable type.
/// E.g., `List<TweenSequenceItem<double>>` → `TweenSequenceItem<double>`.
String _rc2ExtractListElementType(String listType) {
  final baseType = listType.endsWith('?')
      ? listType.substring(0, listType.length - 1)
      : listType;
  final prefixLen = baseType.startsWith('Iterable<') ? 9 : 5;
  return baseType.substring(prefixLen, baseType.length - 1);
}

/// Extracts the element type from a Set type.
/// E.g., `Set<WidgetState>` → `WidgetState`.
String _rc2ExtractSetElementType(String setType) {
  final baseType = setType.endsWith('?')
      ? setType.substring(0, setType.length - 1)
      : setType;
  return baseType.substring(4, baseType.length - 1);
}

/// Extracts key and value types from a Map type, handling nested generics.
/// E.g., `Map<TargetPlatform, PageTransitionsBuilder>` → `('TargetPlatform', 'PageTransitionsBuilder')`.
(String, String) _rc2ExtractMapTypeArgs(String mapType) {
  final baseType = mapType.endsWith('?')
      ? mapType.substring(0, mapType.length - 1)
      : mapType;
  final argsStr = baseType.substring(4, baseType.length - 1);
  // Parse two type arguments, respecting nested angle brackets
  var depth = 0;
  var splitIndex = -1;
  for (var i = 0; i < argsStr.length; i++) {
    final char = argsStr[i];
    if (char == '<') {
      depth++;
    } else if (char == '>') {
      depth--;
    } else if (char == ',' && depth == 0) {
      splitIndex = i;
      break;
    }
  }
  if (splitIndex == -1) return ('Object', 'Object');
  return (
    argsStr.substring(0, splitIndex).trim(),
    argsStr.substring(splitIndex + 1).trim(),
  );
}

/// Generates a wrapper closure expression for an inline function type
/// in a generic constructor factory.
///
/// Generates a properly-typed closure that dispatches to
/// `D4.callInterpreterCallback` so that `InterpretedFunction` values
/// are wrapped with the correct Dart function signature.
String _rc2GenerateFunctionWrapper(
  String safeName,
  FunctionTypeInfo funcInfo,
  bool isNullable,
  String typeParamName,
  String typeArg, {
  bool yieldVoidCallbacks = false,
}) {
  // Substitute type param with concrete type arg
  String substitute(String type) =>
      _rc2SubstituteTypeArg(type, typeParamName, typeArg);

  // Generate positional parameter list: `T0 p0, [T1? p1]`.
  final paramList = <String>[];
  final positionalTypes = [
    for (final type in funcInfo.positionalParamTypes) substitute(type),
  ];
  if (positionalTypes.isNotEmpty) {
    paramList.add(funcInfo.positionalParameterList(positionalTypes));
  }

  // Handle named parameters
  if (funcInfo.namedParamTypes.isNotEmpty) {
    final namedParams = <String>[];
    for (final entry in funcInfo.namedParamTypes.entries) {
      final paramType = substitute(entry.value);
      final isRequired = funcInfo.namedParamRequired[entry.key] ?? false;
      if (isRequired) {
        namedParams.add('required $paramType ${entry.key}');
      } else if (paramType.endsWith('?')) {
        namedParams.add('$paramType ${entry.key}');
      } else {
        // Non-nullable, non-required: fall back to required (safest)
        namedParams.add('required $paramType ${entry.key}');
      }
    }
    paramList.add('{${namedParams.join(', ')}}');
  }

  final paramsStr = paramList.join(', ');
  final argsStr = funcInfo.positionalArgumentList([
    for (var i = 0; i < positionalTypes.length; i++) 'p$i',
  ]);

  // Generate named args map if there are named parameters
  String namedArgsExpr = '';
  if (funcInfo.namedParamTypes.isNotEmpty) {
    final namedArgEntries = funcInfo.namedParamTypes.keys
        .map((name) => "'$name': $name")
        .join(', ');
    namedArgsExpr = ', {$namedArgEntries}';
  }

  // Build the call expression
  final callExpr =
      'D4.callInterpreterCallback(visitor, $safeName, $argsStr$namedArgsExpr)';

  // Build wrapper body based on return type
  final returnType = substitute(funcInfo.returnType);
  String wrapperBody;
  if (funcInfo.isVoid) {
    // B.14: when cooperative yielding is on, emit the void callback as an
    // `async` closure ending with [voidCallbackYieldStatement]. Off (default)
    // ⇒ the historical synchronous wrapper (byte-identical output). A
    // `Future<void> Function(...)` is assignable to a `void Function(...)` slot.
    wrapperBody = yieldVoidCallbacks
        ? '{ $callExpr; $voidCallbackYieldStatement }'
        : '{ $callExpr; }';
  } else {
    // GEN-081b: route the callback result through extractBridgedArg so an
    // InterpretedInstance of a script subclass (e.g. script's
    // StatelessWidget) gets wrapped by the registered interface-proxy
    // factory before the direct cast would fail. Pass `visitor` so the
    // proxy resolver has a viable context — `_activeVisitor` is typically
    // null when Flutter fires the callback from its widget machinery.
    wrapperBody =
        "{ return D4.extractBridgedArg<$returnType>($callExpr, 'callback', visitor); }";
  }

  // B.14: the yielded void wrapper body uses `await`, so the closure must be
  // `async`. Every other wrapper stays synchronous (byte-identical output).
  final asyncModifier = (yieldVoidCallbacks && funcInfo.isVoid) ? 'async ' : '';
  final wrapper = '($paramsStr) $asyncModifier$wrapperBody';

  if (isNullable) {
    return '$safeName == null ? null : $wrapper';
  } else {
    return wrapper;
  }
}
