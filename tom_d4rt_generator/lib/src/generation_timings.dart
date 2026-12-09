/// Opt-in timing breakdown of a bridge-generation run (`d4rtgen --timings`).
///
/// A run with timings measures where its wall time goes, per phase, and
/// counts the per-file passes (how often a source file is resolved and walked,
/// and how many distinct files that is).
///
/// Off by default, and then free: every hook ([timedPhase], [timedPhaseSync],
/// [countFilePass]) first asks [GenerationTimings.current], which is null
/// outside [GenerationTimings.run], and calls straight through. The generated
/// output never depends on it.
///
/// **Self time and inclusive time.** Phases nest (library resolution runs
/// inside export parsing and inside module generation). Each phase records its
/// *self* time (elapsed minus the phases nested in it) and its *inclusive* time
/// (elapsed, counted once when a phase re-enters itself). Self times add up to
/// the measured total, which makes the table a breakdown. The nesting is
/// carried in zone values, not in a stack, so a phase started by a future that
/// runs interleaved with another still finds its own parent.
///
/// The same mechanics as tom_reflection_generator's `--timings`; the phases
/// and the counted passes are this generator's.
library;

import 'dart:async';

import 'element_mode_extractor.dart' show ElementExtractionCache;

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
  static const formatting = 'formatting (DartFormatter)';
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
    formatting,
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

  /// A generated file written unformatted: its emitted code is longer than
  /// the run's `formatMaxBytes`.
  static const formattingSkipped = 'written unformatted (above formatMaxBytes)';
}

/// Accumulated time of one phase.
class PhaseStats {
  /// Number of times the phase was entered.
  int calls = 0;

  /// Microseconds spent in the phase itself, nested phases excluded.
  int selfMicros = 0;

  /// Microseconds from entering the outermost instance to leaving it.
  int inclusiveMicros = 0;
}

/// Calls of one counted pass and the files they hit.
class PassStats {
  /// Number of calls.
  int calls = 0;

  /// The distinct files, by normalized path.
  final Set<String> files = {};
}

/// One entered phase; the zone value that gives nested phases their parent.
class _Frame {
  _Frame(this.name, this.parent);

  final String name;
  final _Frame? parent;

  /// Microseconds of the phases nested directly in this one.
  int childMicros = 0;

  bool hasAncestorNamed(String phase) {
    for (var frame = parent; frame != null; frame = frame.parent) {
      if (frame.name == phase) return true;
    }
    return false;
  }
}

/// Zone key of the active [GenerationTimings].
final Object _timingsKey = Object();

/// Zone key of the innermost entered phase.
final Object _frameKey = Object();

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

  /// Phase statistics by phase name.
  final Map<String, PhaseStats> phases = {};

  /// Pass statistics by pass name ([TimingPass]).
  final Map<String, PassStats> passes = {};

  final Stopwatch _total = Stopwatch();

  /// Microseconds from the start of [run] to its end (or to now, while it
  /// runs).
  int get totalMicros => _total.elapsedMicroseconds;

  /// Runs [body] with this collector active (see [current]).
  Future<T> run<T>(Future<T> Function() body) async {
    _total.start();
    try {
      return await runZoned(body, zoneValues: {_timingsKey: this});
    } finally {
      _total.stop();
    }
  }

  /// Measures [body] as phase [name].
  Future<T> phase<T>(String name, Future<T> Function() body) async {
    final frame = _Frame(name, Zone.current[_frameKey] as _Frame?);
    final stopwatch = Stopwatch()..start();
    try {
      return await runZoned(body, zoneValues: {_frameKey: frame});
    } finally {
      _close(frame, stopwatch.elapsedMicroseconds);
    }
  }

  /// Measures the synchronous [body] as phase [name].
  T phaseSync<T>(String name, T Function() body) {
    final frame = _Frame(name, Zone.current[_frameKey] as _Frame?);
    final stopwatch = Stopwatch()..start();
    try {
      return runZoned(body, zoneValues: {_frameKey: frame});
    } finally {
      _close(frame, stopwatch.elapsedMicroseconds);
    }
  }

  void _close(_Frame frame, int elapsed) {
    final stats = phases.putIfAbsent(frame.name, PhaseStats.new);
    stats.calls++;
    stats.selfMicros += elapsed - frame.childMicros;
    if (!frame.hasAncestorNamed(frame.name)) stats.inclusiveMicros += elapsed;
    frame.parent?.childMicros += elapsed;
  }

  /// Counts one call of [pass] for the file at [path].
  void count(String pass, String path) {
    final stats = passes.putIfAbsent(pass, PassStats.new);
    stats.calls++;
    stats.files.add(path);
  }

  /// The breakdown as text: the phase table and the pass counts.
  String report() {
    final total = totalMicros;
    final out = StringBuffer()
      ..writeln()
      ..writeln('d4rtgen timings (--timings), total ${_s(total)} s')
      ..writeln();

    final names = [
      ...TimingPhase.order.where(phases.containsKey),
      ...phases.keys.where((name) => !TimingPhase.order.contains(name)),
    ];
    var selfSum = 0;
    final rows = <List<String>>[];
    for (final name in names) {
      final stats = phases[name]!;
      selfSum += stats.selfMicros;
      rows.add([
        name,
        '${stats.calls}',
        _s(stats.selfMicros),
        _pct(stats.selfMicros, total),
        _s(stats.inclusiveMicros),
      ]);
    }
    rows.add([
      'unattributed',
      '',
      _s(total - selfSum),
      _pct(total - selfSum, total),
      '',
    ]);
    out.writeln(
      _table(
        ['Phase', 'Calls', 'Self s', 'Self %', 'Inclusive s'],
        rows,
        rightAligned: {1, 2, 3, 4},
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
        TimingPass.formattingSkipped,
      ];
      for (final name in [
        ...known,
        ...passes.keys.where((n) => !known.contains(n)),
      ]) {
        final stats = passes[name];
        if (stats == null) continue;
        out.writeln(
          '  $name: ${stats.calls} call(s), ${stats.files.length} distinct '
          'file(s)',
        );
      }
    }
    return out.toString();
  }

  static String _s(int micros) => (micros / 1e6).toStringAsFixed(2);

  static String _pct(int part, int whole) =>
      whole == 0 ? '' : '${(100 * part / whole).toStringAsFixed(1)} %';

  static String _table(
    List<String> header,
    List<List<String>> rows, {
    Set<int> rightAligned = const {},
  }) {
    final widths = [
      for (var i = 0; i < header.length; i++)
        [
          header[i],
          ...rows.map((r) => r[i]),
        ].map((cell) => cell.length).reduce((a, b) => a > b ? a : b),
    ];
    String line(List<String> cells) => [
      for (var i = 0; i < cells.length; i++)
        rightAligned.contains(i)
            ? cells[i].padLeft(widths[i])
            : cells[i].padRight(widths[i]),
    ].join('  ').trimRight();
    return [
      line(header),
      line([for (final w in widths) '-' * w]),
      ...rows.map(line),
    ].join('\n');
  }
}

/// Measures [body] as phase [name] when timings are on; otherwise just runs it.
Future<T> timedPhase<T>(String name, Future<T> Function() body) {
  final timings = GenerationTimings.current;
  return timings == null ? body() : timings.phase(name, body);
}

/// Synchronous [timedPhase].
T timedPhaseSync<T>(String name, T Function() body) {
  final timings = GenerationTimings.current;
  return timings == null ? body() : timings.phaseSync(name, body);
}

/// Counts one call of [pass] for the file at [path] when timings are on.
void countFilePass(String pass, String path) {
  GenerationTimings.current?.count(pass, path);
}
