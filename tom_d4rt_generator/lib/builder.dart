/// Builder for build_runner to generate D4rt bridges automatically.
///
/// This builder reads configuration from build.yaml options and generates
/// D4rt bridge files for the project.
library;

import 'dart:async';
import 'dart:io';

import 'package:build/build.dart';
import 'package:path/path.dart' as p;
import 'package:yaml/yaml.dart';

import 'src/bridge_config.dart';
import 'src/build_runner_file_writer.dart';
import 'src/file_generators.dart';
import 'src/file_writer.dart';
import 'src/generated_code_formatter.dart';
import 'src/per_package_orchestrator.dart';
import 'src/proxy_generator.dart' show gateStrictNamedArgs;
import 'src/relaxer_generator.dart';

/// Default library path for per-package bridge files.
///
/// Returns `lib/src/d4rt_library_bridges` if `lib/src/` exists (package projects),
/// otherwise returns `lib/d4rt_library_bridges` (console projects).
String _getDefaultLibraryPath(String projectRoot) {
  final srcDir = Directory(p.join(projectRoot, 'lib', 'src'));
  if (srcDir.existsSync()) {
    return 'lib/src/d4rt_library_bridges';
  }
  return 'lib/d4rt_library_bridges';
}

/// Builder that generates D4rt bridges from build.yaml configuration.
///
/// Configuration is specified in build.yaml under targets.$default.builders:
///
/// ```yaml
/// targets:
///   $default:
///     builders:
///       tom_d4rt_generator:d4rt_bridge_builder:
///         enabled: true
///         options:
///           name: my_package
///           modules:
///             - name: all
///               barrelFiles: [lib/my_package.dart]
///               outputPath: lib/src/d4rt_bridges/my_package_bridges.b.dart
///           generateBarrel: true
///           barrelPath: lib/d4rt_bridges.b.dart
///           generateDartscript: true
///           dartscriptPath: lib/dartscript.b.dart
/// ```
///
/// The builder triggers on any .dart file change and regenerates all bridges.
class D4rtBridgeBuilder implements Builder {
  /// The configuration for this builder.
  final BridgeConfig? config;

  /// Creates a new D4rtBridgeBuilder with the given config.
  const D4rtBridgeBuilder(this.config);

  @override
  Map<String, List<String>> get buildExtensions {
    // We trigger on .dart files and generate our outputs
    // The actual outputs depend on config, but we use a marker extension
    // to indicate this builder was run
    return const {
      r'$lib$': ['d4rt_bridges.g.info'],
    };
  }

  @override
  Future<void> build(BuildStep buildStep) =>
      // d4genspeed2: the configured size limit of formatting, as in the CLI.
      withFormatMaxBytes(
        config?.formatMaxBytes ?? defaultFormatMaxBytes,
        () => _build(buildStep),
      );

  Future<void> _build(BuildStep buildStep) async {
    if (config == null) {
      log.warning('D4rt bridge builder: no configuration found in build.yaml');
      return;
    }

    final packageName = buildStep.inputId.package;
    log.info('Generating D4rt bridges for $packageName...');

    final fileWriter = BuildRunnerFileWriter(buildStep, packageName);
    final projectRoot = p.current; // build_runner runs from package root

    try {
      var totalClasses = 0;
      final outputFiles = <String>[];

      // Determine library path for per-package files
      // Use configured path or default based on project structure
      final libraryPath =
          config!.libraryPath ?? _getDefaultLibraryPath(projectRoot);

      // ghissues88: strictNamedArgs only where the interpreter has the helper.
      final gatedConfig = gateStrictNamedArgs(
        config!,
        projectRoot,
        (msg) => log.warning('  $msg'),
      );

      // Create config with resolved libraryPath
      final effectiveConfig = gatedConfig.libraryPath != null
          ? gatedConfig
          : gatedConfig.copyWith(libraryPath: libraryPath);

      // Use orchestrator for per-package deduplication
      final orchestrator = PerPackageBridgeOrchestrator(
        config: effectiveConfig,
        projectRoot: projectRoot,
        fileWriter: fileWriter,
        buildPackageName: packageName,
        onWarning: (msg) => log.info('  $msg'),
      );

      log.info('  Per-package library path: $libraryPath');

      // Phase 0: Scan for user bridge files in build package
      await orchestrator.scanUserBridges();

      // Phase 1: Collect package info from all modules
      await orchestrator.collectPackageInfo();

      // Phase 1.5: Build global class lookup for cross-package inheritance
      await orchestrator.buildGlobalClassLookup();

      // Phase 2: Generate per-package bridge files
      final packageFiles = await orchestrator.generatePerPackageFiles();
      outputFiles.addAll(packageFiles.values);
      log.info('  Generated ${packageFiles.length} per-package bridge files');

      // Phase 3: Generate delegating barrel files
      await orchestrator.generateDelegatingBarrelFiles(packageFiles);
      for (final module in config!.modules) {
        outputFiles.add(module.outputPath);
      }
      log.info('  Generated ${config!.modules.length} delegating barrel files');

      // RC-2 / GEN-079: Generate the relaxer file. The dartscript.b.dart
      // template unconditionally imports `relaxers.b.dart` and calls
      // registerGenericConstructors() / registerRelaxers() whenever the config
      // has modules, so the build_runner path must emit it too (the standalone
      // CLI path already does). generateRelaxers emits a no-op stub when no
      // relaxers are reachable, so the import always resolves and compiles.
      if (config!.modules.isNotEmpty) {
        await generateRelaxers(
          config: gatedConfig,
          projectPath: projectRoot,
          globalClassLookup: orchestrator.relaxerClassLookup,
          genericExtractionSites: orchestrator.genericExtractionSites,
          gen075Classes: orchestrator.gen075Classes,
          onWarning: (msg) => log.info('  $msg'),
          writeFile: (relativePath, content) async {
            await fileWriter.writeFile(
              FileId(packageName, ensureBDartExtension(relativePath)),
              content,
            );
            outputFiles.add(relativePath);
          },
        );
      }

      // Count total classes from package files (approximate)
      totalClasses = packageFiles.length * 10; // Approximation for now

      // Generate barrel file if requested
      if (config!.generateBarrel && config!.barrelPath != null) {
        final normalizedBarrelPath = ensureBDartExtension(config!.barrelPath!);
        final barrelContent = generateBarrelFileContent(config!);
        await fileWriter.writeFile(
          FileId(packageName, normalizedBarrelPath),
          barrelContent,
        );
        outputFiles.add(normalizedBarrelPath);
      }

      // Generate dartscript file if requested
      if (config!.generateDartscript && config!.dartscriptPath != null) {
        final normalizedDartscriptPath = ensureBDartExtension(
          config!.dartscriptPath!,
        );
        final dartscriptContent = generateDartscriptFileContent(
          config!,
          dartscriptPath: normalizedDartscriptPath,
        );
        await fileWriter.writeFile(
          FileId(packageName, normalizedDartscriptPath),
          dartscriptContent,
        );
        outputFiles.add(normalizedDartscriptPath);
      }

      // Generate test runner file if requested
      if (config!.generateTestRunner && config!.testRunnerPath != null) {
        final normalizedTestRunnerPath = ensureBDartExtension(
          config!.testRunnerPath!,
        );
        final testRunnerContent = generateTestRunnerContent(
          config!,
          testRunnerPath: normalizedTestRunnerPath,
        );
        await fileWriter.writeFile(
          FileId(packageName, normalizedTestRunnerPath),
          testRunnerContent,
        );
        outputFiles.add(normalizedTestRunnerPath);
        log.info('  Generated test runner: $normalizedTestRunnerPath');
      }

      // Write a trigger file to the source tree that can be deleted to force regeneration
      // This is necessary because build_runner doesn't detect changes in external packages
      final triggerPath = '$libraryPath/bridges_trigger.b.dart';
      final triggerContent =
          '''
// GENERATED FILE - DO NOT EDIT
// This file triggers bridge regeneration when deleted before build_runner.
// Delete this file to force all bridges to be regenerated.
// Generated: ${DateTime.now().toIso8601String()}

/// Marker class for bridge regeneration trigger.
/// 
/// Delete this file to force bridge regeneration when source packages
/// (like tom_vscode_scripting_api) have changed but build_runner doesn't
/// detect the changes because they're external dependencies.
class BridgesTrigger {
  BridgesTrigger._();
  
  /// Last bridge build timestamp.
  static const String lastBuildTime = '${DateTime.now().toIso8601String()}';
  
  /// Number of modules generated.
  static const int moduleCount = ${config!.modules.length};
}
''';
      await fileWriter.writeFile(
        FileId(packageName, triggerPath),
        triggerContent,
      );
      outputFiles.add(triggerPath);

      // Write a marker file to track that generation completed
      final markerContent =
          '''
// D4rt bridge generation marker
// Generated: ${DateTime.now().toIso8601String()}
// Classes: $totalClasses
// Modules: ${config!.modules.length}
// Outputs: ${outputFiles.join(', ')}
''';
      await buildStep.writeAsString(
        AssetId(packageName, 'lib/d4rt_bridges.g.info'),
        markerContent,
      );

      log.info(
        '✓ Generated $totalClasses classes across ${config!.modules.length} modules',
      );
    } catch (e, stackTrace) {
      log.severe('Error generating D4rt bridges', e, stackTrace);
      rethrow;
    }
  }
}

/// Creates the D4rt bridge builder for build_runner.
///
/// Reads configuration from BuilderOptions.config which comes from build.yaml.
Builder d4rtBridgeBuilder(BuilderOptions options) {
  BridgeConfig? config;

  if (options.config.isNotEmpty) {
    try {
      // Convert config map to BridgeConfig, handling nested YamlMaps
      config = BridgeConfig.fromJson(_deepConvertMap(options.config));
    } catch (e) {
      log.warning('Failed to parse D4rt bridge config: $e');
    }
  }

  return D4rtBridgeBuilder(config);
}

/// Recursively converts a map containing YamlMaps and YamlLists to regular
/// Dart Maps and Lists.
Map<String, dynamic> _deepConvertMap(Map<dynamic, dynamic> input) {
  final result = <String, dynamic>{};
  for (final entry in input.entries) {
    final key = entry.key.toString();
    result[key] = _deepConvertValue(entry.value);
  }
  return result;
}

/// Recursively converts a value, handling YamlMap and YamlList.
dynamic _deepConvertValue(dynamic value) {
  if (value is YamlMap) {
    return _deepConvertMap(value);
  } else if (value is Map) {
    return _deepConvertMap(value);
  } else if (value is YamlList) {
    return value.map((item) => _deepConvertValue(item)).toList();
  } else if (value is List) {
    return value.map((item) => _deepConvertValue(item)).toList();
  } else {
    return value;
  }
}
