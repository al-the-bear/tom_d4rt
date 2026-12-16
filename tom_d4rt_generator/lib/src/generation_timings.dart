/// Opt-in timing breakdown of a bridge-generation run (`d4rtgen --timings`).
///
/// A run with timings measures where its wall time goes, per phase, and
/// counts the per-file passes (how often a source file is resolved and walked,
/// and how many distinct files that is).
///
/// Off by default, and then free: every hook ([timedPhase], [timedPhaseSync],
/// [countFilePass]) calls straight through outside [GenerationTimings.run].
/// The generated output never depends on it.
///
/// The mechanics — phases nested through zone values with self and inclusive
/// time, counted lookups, the phase table — are tom_analyzer_shared's
/// [PhaseTimings], shared with tom_reflection_generator's `--timings`; the
/// phases, the counted passes and their report section are this generator's.
library;

import 'dart:async';

import 'package:tom_analyzer_shared/phase_timings.dart';

import 'element_mode_extractor.dart' show ElementExtractionCache;

export 'package:tom_analyzer_shared/phase_timings.dart'
    show CountStats, PhaseStats, timedPhase, timedPhaseSync;

/// The phase names, in the order the report lists them.
///
/// A phase that never ran is left out of the report; a phase name not in this
/// list is listed after these.
abstract final class TimingPhase {
  static const pubCachePreflight = 'pub-cache preflight';
  static const summaryCacheStage = 'summary cache stage';
  static const userBridgePrescan = 'user-bridge pre-scan';
  static const moduleGeneration = 'module generation (emission, the rest)';
  static const exportParsing = 'export parsing';
  static const analysisContextCreation = 'analysis context creation';
  static const libraryResolution = 'library resolution (getLibraryByUri)';
  static const elementExtraction = 'element extraction (classes)';
  static const globalsExtraction = 'element extraction (globals)';
  static const registrationFiles =
      'registration files (barrel, dartscript, test runner)';
  static const proxies = 'proxies';
  static const relaxers = 'relaxers';
  static const outputWrite = 'output write';
  static const verifyOutput = 'verify output (dart analyze)';

  /// The report order.
  static const order = <String>[
    pubCachePreflight,
    summaryCacheStage,
    userBridgePrescan,
    moduleGeneration,
    exportParsing,
    analysisContextCreation,
    libraryResolution,
    elementExtraction,
    globalsExtraction,
    registrationFiles,
    proxies,
    relaxers,
    outputWrite,
    verifyOutput,
  ];
}

/// The counted per-file passes: calls and the distinct files they hit.
abstract final class TimingPass {
  /// `BridgeGenerator.parseFile`: resolve a file and extract its classes.
  static const parseFile = 'parseFile (classes)';

  /// The globals pass: resolve a file and extract its functions, variables,
  /// enums and extensions.
  static const globals = 'globals pass';

  /// Every library resolution, whichever pass asked for it.
  static const libraryResolution = 'library resolution';

  /// An element extraction served from the run's [ElementExtractionCache]
  /// instead of walking the library again.
  static const extractionCacheHit = 'element extraction from the run cache';
}

/// Calls of one counted pass and the distinct files they hit
/// ([CountStats.keys]).
typedef PassStats = CountStats;

/// The timing breakdown of one run, activated with [run].
///
/// ```dart
/// final timings = GenerationTimings();
/// await timings.run(() => generateBridges(config: config, projectPath: dir));
/// print(timings.report());
/// ```
class GenerationTimings {
  /// The collector of the run in progress, null when timings are off.
  static GenerationTimings? get current =>
      Zone.current[_timingsKey] as GenerationTimings?;

  final PhaseTimings _timings = PhaseTimings();

  /// Phase statistics by phase name ([TimingPhase]).
  Map<String, PhaseStats> get phases => _timings.phases;

  /// Pass statistics by pass name ([TimingPass]).
  Map<String, PassStats> get passes => _timings.counts;

  /// Microseconds from the start of [run] to its end (or to now, while it
  /// runs).
  int get totalMicros => _timings.totalMicros;

  /// Runs [body] with this collector active (see [current]).
  Future<T> run<T>(Future<T> Function() body) =>
      _timings.run(() => runZoned(body, zoneValues: {_timingsKey: this}));

  /// Measures [body] as phase [name].
  Future<T> phase<T>(String name, Future<T> Function() body) =>
      _timings.phase(name, body);

  /// Measures the synchronous [body] as phase [name].
  T phaseSync<T>(String name, T Function() body) =>
      _timings.phaseSync(name, body);

  /// Counts one call of [pass] for the file at [path].
  void count(String pass, String path) => _timings.count(pass, path);

  /// The breakdown as text: the phase table and the pass counts.
  String report() {
    final out = StringBuffer(
      _timings.report(
        title: 'd4rtgen timings (--timings)',
        order: TimingPhase.order,
      ),
    );
    if (passes.isNotEmpty) {
      out
        ..writeln()
        ..writeln('Per-file passes');
      const known = [
        TimingPass.parseFile,
        TimingPass.globals,
        TimingPass.libraryResolution,
        TimingPass.extractionCacheHit,
      ];
      for (final name in [
        ...known,
        ...passes.keys.where((n) => !known.contains(n)),
      ]) {
        final stats = passes[name];
        if (stats == null) continue;
        out.writeln(
          '  $name: ${stats.calls} call(s), ${stats.keys.length} distinct '
          'file(s)',
        );
      }
    }
    return out.toString();
  }
}

/// Zone key of the active [GenerationTimings].
final Object _timingsKey = Object();

/// Counts one call of [pass] for the file at [path] when timings are on.
void countFilePass(String pass, String path) => timedCount(pass, path);
