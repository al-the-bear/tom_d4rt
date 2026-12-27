// The twins' corpus runs as testkit profiles (`testkit :test --profile
// issue-analysis | base | harness`, buildkit.yaml): the two steps of a run
// that are the twins' own.
//
//   dart run <this> pods
//       A build step, run in the companion app's folder. On macOS, an app
//       with a Podfile needs its Pods in sync with Podfile.lock: when they
//       are not, it runs `pod install` (found on the PATH, else in
//       /opt/homebrew/bin or /usr/local/bin, which a non-login shell's PATH
//       lacks) with a UTF-8 locale. Exit 1, with the remedy, when there is
//       no `pod`, when `pod install` fails, or when LC_ALL names a locale
//       that is not UTF-8 (CocoaPods needs one).
//
//   dart run <this> attribution --out <folder> --app <app> --id <id>
//       [--file <dart file>]
//       A before stage, run in the twin's folder: the attribution header
//       (`dart run <file> . <app> <id>`, default test/run_attribution.dart,
//       SCD164) printed when the run starts (SCE228) and written to
//       <folder>/attribution.txt; its drift announcement (SCE63) goes to
//       stderr, never into the header. A failed call writes the FAILED line.
//
//   dart run <this> metrics --out <folder> [--inventory <dart file>]
//       An after stage, run in the twin's folder: writes <folder>/metrics.txt
//       - the Pods step's lines from build.log, the attribution header
//       (attribution.txt), one line per driven
//       file from testkit's drives.json (`<base>: exit=<n> +P ~S -F`, a file
//       testkit stopped `exit=124` with `(IDLE-KILLED after Ns of no
//       output)` or `(WALL-KILLED after the per-file wall-clock cap)`) and,
//       with --inventory, the framework-error trailer (`dart run <inventory>
//       <folder> --summary`, SCE247). It prints the file as well.
//
//   dart run <this> profile --out <folder>
//       An after stage of the profiling run: the `[PROFILE]` and `[METRIC]`
//       lines of every driven file's log, in the files' order, into
//       <folder>/profile.txt and <folder>/metric.txt (a note when there is
//       no `[PROFILE]` line: D4rtProfiler.enabled is false).
//
// Only dart:io and dart:convert: it runs with `dart run` from either twin.

import 'dart:convert';
import 'dart:io';

Future<void> main(List<String> args) async {
  if (args.isEmpty) _usage();
  switch (args.first) {
    case 'pods':
      exit(_pods());
    case 'attribution':
      exit(await _attributionStage(_options(args.skip(1).toList())));
    case 'metrics':
      exit(await _metrics(_options(args.skip(1).toList())));
    case 'profile':
      exit(_profile(_options(args.skip(1).toList())));
    default:
      _usage();
  }
}

Never _usage() {
  stderr.writeln(
    'usage: corpus_run.dart pods | attribution --out <folder> --app <app> '
    '--id <id> [--file <file>] | metrics --out <folder> [--inventory <file>] '
    '| profile --out <folder>',
  );
  exit(2);
}

Map<String, String> _options(List<String> args) {
  final options = <String, String>{};
  for (var i = 0; i < args.length; i++) {
    if (!args[i].startsWith('--') || i + 1 >= args.length) _usage();
    options[args[i].substring(2)] = args[++i];
  }
  return options;
}

const _podPlaces = ['/opt/homebrew/bin', '/usr/local/bin'];

/// The Pods check of the companion app in the current folder.
int _pods() {
  if (!Platform.isMacOS) return 0;
  final lcAll = Platform.environment['LC_ALL'] ?? '';
  if (lcAll.isNotEmpty && !_isUtf8(lcAll)) {
    stdout.writeln(
      'companion app: LC_ALL=$lcAll is not UTF-8, which CocoaPods needs.\n'
      '  remedy: unset LC_ALL, or set it to en_US.UTF-8',
    );
    return 1;
  }
  var pod = _onPath('pod');
  for (final dir in _podPlaces) {
    if (pod == null && File('$dir/pod').existsSync()) pod = '$dir/pod';
  }
  const macos = 'macos';
  if (!File('$macos/Podfile').existsSync()) return 0;
  final lock = File('$macos/Podfile.lock');
  final manifest = File('$macos/Pods/Manifest.lock');
  if (lock.existsSync() &&
      manifest.existsSync() &&
      lock.readAsStringSync() == manifest.readAsStringSync()) {
    return 0;
  }
  final app = Directory.current.path;
  if (pod != null) {
    stdout.writeln(
      '== $app/$macos: Pods missing or out of date; running pod install '
      '($pod) ==',
    );
    final r = Process.runSync(
      pod,
      ['install'],
      workingDirectory: macos,
      environment: {'LANG': 'en_US.UTF-8'},
    );
    stdout.write(r.stdout);
    stderr.write(r.stderr);
    if (r.exitCode == 0) return 0;
    stdout.writeln(
      'companion app: pod install failed in $app/$macos (exit '
      '${r.exitCode}).\n'
      '  remedy: cd $app/$macos && LANG=en_US.UTF-8 pod install',
    );
    return 1;
  }
  stdout.writeln(
    'companion app: $app/$macos has no Pods in sync with its Podfile.lock, '
    "and no 'pod' on PATH to install them.\n"
    '  remedy: cd $app/$macos && LANG=en_US.UTF-8 pod install\n'
    "  (with CocoaPods' directory on PATH; it is not on a non-login shell's)",
  );
  return 1;
}

bool _isUtf8(String locale) =>
    RegExp(r'utf-?8', caseSensitive: false).hasMatch(locale);

String? _onPath(String name) {
  for (final dir in (Platform.environment['PATH'] ?? '').split(':')) {
    if (dir.isNotEmpty && File('$dir/$name').existsSync()) return '$dir/$name';
  }
  return null;
}

/// Writes metrics.txt of the run in `--out`.
Future<int> _metrics(Map<String, String> options) async {
  final out = options['out'];
  if (out == null) _usage();
  final attribution = File('$out/$_attributionFile');
  final lines = <String>[
    ..._podsLines(File('$out/build.log')),
    if (attribution.existsSync())
      ..._nonEmptyLines(attribution.readAsStringSync()),
    ..._fileLines(out),
    ...await _inventory(options['inventory'], out),
  ];
  final text = '${lines.join('\n')}\n';
  File('$out/metrics.txt').writeAsStringSync(text);
  stdout.write(text);
  return 0;
}

/// What the Pods step printed, from the build log.
List<String> _podsLines(File buildLog) {
  if (!buildLog.existsSync()) return const [];
  final result = <String>[];
  var inPods = false;
  for (final line in buildLog.readAsLinesSync()) {
    if (line.startsWith(r'$ ')) {
      inPods = line.contains('corpus_run.dart pods');
      continue;
    }
    if (inPods && line.trim().isNotEmpty) result.add(line);
  }
  return result;
}

/// The header attribution.txt holds, for metrics.txt.
const _attributionFile = 'attribution.txt';

/// Prints the run's attribution header and writes it to attribution.txt.
Future<int> _attributionStage(Map<String, String> options) async {
  final out = options['out'];
  final app = options['app'];
  final id = options['id'];
  if (out == null || app == null || id == null) _usage();
  final file = options['file'] ?? 'test/run_attribution.dart';
  final r = await _dartRun([file, '.', app, id]);
  if (r != null) stderr.write(r.stderr);
  final header = r == null
      ? const ['# attribution: FAILED — no dart on PATH']
      : r.exitCode != 0
      ? ['# attribution: FAILED — dart run $file exited non-zero']
      : _nonEmptyLines(r.stdout.toString());
  final text = '${header.join('\n')}\n';
  File('$out/$_attributionFile').writeAsStringSync(text);
  stdout.write(text);
  return 0;
}

Future<List<String>> _inventory(String? file, String out) async {
  if (file == null) return const [];
  final r = await _dartRun([file, out, '--summary']);
  if (r != null) stderr.write(r.stderr);
  if (r == null || r.exitCode != 0) {
    return ['## framework-errors: FAILED — dart run $file --summary did not '
        'complete'];
  }
  return _nonEmptyLines(r.stdout.toString());
}

/// One line per driven file of testkit's drives.json.
List<String> _fileLines(String out) {
  final record = File('$out/drives.json');
  if (!record.existsSync()) return const [];
  final drives = (jsonDecode(record.readAsStringSync()) as List)
      .cast<Map<String, Object?>>();
  return [
    for (final d in drives) _fileLine(d, File('$out/${d['base']}.log.txt')),
  ];
}

String _fileLine(Map<String, Object?> d, File log) {
  final killed = d['killed'];
  final exitCode = killed == null ? d['exitCode'] : 124;
  final passed = d['passed'] as int? ?? 0;
  final skipped = d['skipped'] as int? ?? 0;
  final failed = d['failed'] as int? ?? 0;
  final summary = passed + skipped + failed == 0
      ? '<no summary>'
      : [
          '+$passed',
          if (skipped > 0) '~$skipped',
          if (failed > 0) '-$failed',
        ].join(' ');
  final note = switch (killed) {
    'idle' => ' (IDLE-KILLED after ${_idleSeconds(log)}s of no output)',
    'timeout' => ' (WALL-KILLED after the per-file wall-clock cap)',
    _ => '',
  };
  return '${d['base']}: exit=$exitCode $summary$note';
}

/// The idle timeout testkit's kill line in [log] names.
String _idleSeconds(File log) {
  if (!log.existsSync()) return '?';
  final m = RegExp(
    r'== testkit: killed after (\d+)s without output ==',
  ).firstMatch(log.readAsStringSync());
  return m?.group(1) ?? '?';
}

Future<ProcessResult?> _dartRun(List<String> args) async {
  try {
    return await Process.run(Platform.isWindows ? 'dart.bat' : 'dart', [
      'run',
      ...args,
    ]);
  } on ProcessException {
    return null;
  }
}

List<String> _nonEmptyLines(String text) => [
  for (final l in const LineSplitter().convert(text))
    if (l.trim().isNotEmpty) l,
];

/// The profiler's lines of the run in `--out`.
int _profile(Map<String, String> options) {
  final out = options['out'];
  if (out == null) _usage();
  final record = File('$out/drives.json');
  final drives = record.existsSync()
      ? (jsonDecode(record.readAsStringSync()) as List)
            .cast<Map<String, Object?>>()
      : const <Map<String, Object?>>[];
  final profile = <String>[];
  final metric = <String>[];
  for (final d in drives) {
    final log = File('$out/${d['base']}.log.txt');
    if (!log.existsSync()) continue;
    for (final line in log.readAsLinesSync()) {
      if (line.startsWith('[PROFILE]')) profile.add(line);
      if (line.startsWith('[METRIC]')) metric.add(line);
    }
  }
  String text(List<String> lines) =>
      lines.isEmpty ? '' : '${lines.join('\n')}\n';
  File('$out/profile.txt').writeAsStringSync(text(profile));
  File('$out/metric.txt').writeAsStringSync(text(metric));
  stdout.writeln('[PROFILE]: $out/profile.txt (${profile.length} lines)');
  stdout.writeln('[METRIC]:  $out/metric.txt (${metric.length} lines)');
  if (profile.isEmpty) {
    stdout.writeln(
      'NOTE: no [PROFILE] lines - D4rtProfiler.enabled is false (profiler '
      'compiled out); flip it to true in the interpreter and rebuild the app '
      'to capture init-path spans.',
    );
  }
  return 0;
}
