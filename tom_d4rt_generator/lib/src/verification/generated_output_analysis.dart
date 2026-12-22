/// The one definition of what counts as a bad emission.
///
/// Both `d4rtgen --verify-output` and the GEN-121 test gate answer the same
/// question — does the code the generator just wrote survive `dart analyze`? —
/// so they answer it with the same code. Two copies of a severity policy drift,
/// and the entire value of the gate is that the tool and the test agree on what
/// "broken output" means.
///
/// Why this is needed at all: consumers exclude their generated bridge
/// directory in `analysis_options.yaml` (`lib/src/d4rt_bridges/**` is the usual
/// spelling), so `dart analyze` reports the project clean while the generated
/// file imports a URI that resolves nowhere. GEN-119 and GEN-120 both shipped
/// that way and were found by hand afterwards.
///
/// What counts as broken is the GENERATOR's policy, not the consumer's: the
/// written files are analysed in the consumer's package resolution but under
/// [verificationAnalysisOptions], never under the consumer's
/// `analysis_options.yaml`. A consumer's settings would otherwise decide the
/// verdict both ways: a strict mode or a lint raised to `warning` failed a
/// regeneration, and an error code set to `ignore` (`uri_does_not_exist:
/// ignore`) made the verification blind to the very defects it exists for.
///
/// The policy is the analyzer's defaults: output that compiles and resolves.
/// Strict modes are not part of it; the generated header ignores the codes
/// only they report (`strict_raw_type`, `inference_failure_on_*`), so a
/// consumer that enables them sees nothing in its bridges either.
library;

import 'dart:convert';
import 'dart:io';

import 'package:analyzer/dart/analysis/results.dart';
// ignore: implementation_imports
import 'package:analyzer/src/dart/analysis/analysis_context_collection.dart'
    show AnalysisContextCollectionImpl;
import 'package:tom_build_base/tom_build_base_v2.dart';

import 'package:path/path.dart' as p;

import '../sdk_utils.dart' show getSdkPath;

/// The analysis options generated output is verified under: the analyzer's
/// defaults, written out so no consumer setting applies.
///
/// No strict modes and no lints. A lint is a style rule, and the generated
/// files silence them for the consumer's own analysis
/// (`// ignore_for_file: type=lint`).
const verificationAnalysisOptions = '''
# Written by tom_d4rt_generator: the options its output verification uses.
# The analyzer's defaults - no strict modes, no lints - so that no consumer
# setting can fail the verification or hide a defect from it.
analyzer:
  language:
    strict-casts: false
    strict-inference: false
    strict-raw-types: false
''';

/// Diagnostic severities that do not count as a bad emission.
///
/// `INFO` covers hints and lints, which depend on the ambient SDK's default
/// rule set. Gating on them would fail a generation because the SDK moved,
/// which is not a generator defect.
const nonFatalSeverities = {'INFO'};

/// Diagnostic types that never count as a bad emission, whatever their
/// severity: a lint stays a style rule when an options file raises it.
const nonFatalTypes = {'LINT'};

/// Analyzer warning codes that are known, reviewed, and accepted.
///
/// Spelled as `dart analyze --format=machine` spells them — `UPPER_SNAKE_CASE`,
/// e.g. `UNUSED_IMPORT`, not the `unused_import` of the human-readable format.
/// Matched case-insensitively so an entry written the other way still works.
///
/// Deliberately empty. An entry here is a standing statement that a generated
/// file may carry that warning forever, so each addition wants a comment saying
/// who reviewed it and why it cannot be fixed at the generator.
const allowedWarningCodes = <String>{};

/// One diagnostic line of `dart analyze --format=machine`.
///
/// The machine format is `SEVERITY|TYPE|CODE|FILE|LINE|COL|LENGTH|MESSAGE`.
class Diagnostic {
  /// Creates a diagnostic.
  Diagnostic({
    required this.severity,
    required this.code,
    required this.file,
    required this.line,
    required this.message,
    this.type = '',
  });

  /// `ERROR`, `WARNING` or `INFO`.
  final String severity;

  /// Where the diagnostic comes from, e.g. `COMPILE_TIME_ERROR`,
  /// `STATIC_WARNING` or `LINT`; empty when unknown.
  final String type;

  /// The analyzer's code for the rule or error, e.g. `uri_does_not_exist`.
  final String code;

  /// Absolute path of the file the diagnostic is reported against.
  final String file;

  /// 1-based line number, as the analyzer printed it.
  final String line;

  /// The human-readable message.
  final String message;

  /// Parses one machine-format line, or returns null when [raw] is not one.
  static Diagnostic? tryParse(String raw) {
    final parts = raw.split('|');
    if (parts.length < 8) return null;
    return Diagnostic(
      severity: parts[0],
      type: parts[1],
      code: parts[2],
      file: parts[3],
      line: parts[4],
      // The message may itself contain `|`; rejoin whatever follows.
      message: parts.sublist(7).join('|'),
    );
  }

  @override
  String toString() => '$severity $code ($file:$line): $message';
}

/// Thrown when `dart analyze` could not run at all.
///
/// Distinct from "the analyzer ran and found problems": a tool that cannot
/// verify must say so rather than report success by default.
class AnalyzeInvocationException implements Exception {
  /// Creates the exception.
  AnalyzeInvocationException(this.stdout, this.stderr);

  /// What the process wrote to stdout.
  final String stdout;

  /// What the process wrote to stderr.
  final String stderr;

  @override
  String toString() =>
      'dart analyze could not run (exit 1).\nstdout: $stdout\nstderr: $stderr';
}

/// Runs `dart analyze --format=machine` over [paths] and parses the result.
///
/// SCE51: the executable comes from [resolveDartExecutable], NOT from
/// [Platform.resolvedExecutable]. That property is the Dart runtime only under
/// `dart run`; the compiled `d4rtgen` is its own `resolvedExecutable`, so this
/// used to spawn `d4rtgen analyze --format=machine ...`. The child parsed
/// `analyze` as a positional, generated bridges in the working directory,
/// printed nothing this parser recognised and exited 0 — so verification
/// reported "analysed clean" having analysed nothing, in every compiled run.
/// It surfaced only when `--verify-output` became default-on and the child
/// began verifying too.
Future<List<Diagnostic>> analyzePaths(List<String> paths) async {
  if (paths.isEmpty) return const [];

  final result = await Process.run(resolveDartExecutable(), [
    'analyze',
    '--format=machine',
    ...paths,
  ]);

  // Exit codes: 0 none, 1 usage/crash, 2 warnings only, 3 errors present.
  if (result.exitCode == 1) {
    throw AnalyzeInvocationException('${result.stdout}', '${result.stderr}');
  }

  return const LineSplitter()
      .convert(result.stdout as String)
      .where((l) => l.trim().isNotEmpty)
      .map(Diagnostic.tryParse)
      .whereType<Diagnostic>()
      .toList();
}

/// The package root holding [path]: the nearest folder above it with a
/// `pubspec.yaml`, or the file's own folder when there is none.
String _packageRootOf(String path) {
  var dir = p.dirname(path);
  while (true) {
    if (File(p.join(dir, 'pubspec.yaml')).existsSync()) return dir;
    final parent = p.dirname(dir);
    if (parent == dir) return p.dirname(path);
    dir = parent;
  }
}

/// Analyses [paths] in-process under [verificationAnalysisOptions], in the
/// package resolution of the package that holds them.
///
/// The consumer's `analysis_options.yaml` is not read: the options file is
/// written to the package's `.dart_tool/tom_d4rt_generator/` and handed to the
/// analyzer as the one options file. `// ignore` comments in the files still
/// apply, as in any analysis.
Future<List<Diagnostic>> analyzeUnderGeneratorPolicy(
  List<String> paths,
) async {
  if (paths.isEmpty) return const [];
  final absolute = [for (final f in paths) p.normalize(p.absolute(f))];
  final optionsDir = Directory(
    p.join(_packageRootOf(absolute.first), '.dart_tool', 'tom_d4rt_generator'),
  )..createSync(recursive: true);
  final optionsFile = File(
    p.join(optionsDir.path, 'verify_analysis_options.yaml'),
  )..writeAsStringSync(verificationAnalysisOptions);

  final collection = AnalysisContextCollectionImpl(
    includedPaths: absolute,
    optionsFile: optionsFile.path,
    sdkPath: getSdkPath(),
  );
  try {
    final diagnostics = <Diagnostic>[];
    for (final path in absolute) {
      final session = collection.contextFor(path).currentSession;
      final result = await session.getErrors(path);
      if (result is! ErrorsResult) {
        throw AnalyzeInvocationException(
          '',
          'the analyzer gave no errors result for $path '
              '(${result.runtimeType})',
        );
      }
      for (final d in result.diagnostics) {
        final location = result.lineInfo.getLocation(d.offset);
        diagnostics.add(
          Diagnostic(
            severity: d.diagnosticCode.severity.name.toUpperCase(),
            type: d.diagnosticCode.type.name.toUpperCase(),
            code: d.diagnosticCode.name.toUpperCase(),
            file: path,
            line: '${location.lineNumber}',
            message: d.message,
          ),
        );
      }
    }
    return diagnostics;
  } finally {
    await collection.dispose();
  }
}

/// The diagnostics from [all] that count as a bad emission.
List<Diagnostic> fatalDiagnostics(Iterable<Diagnostic> all) {
  final allowed = allowedWarningCodes.map((c) => c.toUpperCase()).toSet();
  return all
      .where((d) => !nonFatalSeverities.contains(d.severity.toUpperCase()))
      .where((d) => !nonFatalTypes.contains(d.type.toUpperCase()))
      .where(
        (d) =>
            !(d.severity.toUpperCase() == 'WARNING' &&
                allowed.contains(d.code.toUpperCase())),
      )
      .toList();
}

/// What [verifyGeneratedOutput] found.
class OutputVerification {
  /// Creates a verification report.
  const OutputVerification({
    required this.analysed,
    required this.fatal,
    required this.ignored,
  });

  /// The files that were analysed, as given.
  final List<String> analysed;

  /// Diagnostics that fail the verification.
  final List<Diagnostic> fatal;

  /// Diagnostics that were found but do not fail it — informational only.
  final List<Diagnostic> ignored;

  /// Whether the emission is acceptable.
  bool get ok => fatal.isEmpty;

  /// A report suitable for printing to a terminal.
  String describe({required String label}) {
    if (ok) {
      return '  VERIFY: ${analysed.length} generated file(s) analysed clean'
          '${ignored.isEmpty ? '' : ' (${ignored.length} non-fatal)'}';
    }
    final buffer = StringBuffer()
      ..writeln(
        '  VERIFY FAILED: $label emitted ${fatal.length} '
        'analyzer problem(s) the generator is responsible for:',
      );
    for (final d in fatal) {
      buffer.writeln('    $d');
    }
    buffer.write(
      '  These are diagnostics inside generated files only; diagnostics '
      'elsewhere in the package were not considered.',
    );
    return buffer.toString();
  }
}

/// The path [path] canonicalised for comparison.
///
/// `dart analyze` reports diagnostics against the REAL path, with every symlink
/// resolved, while a caller naturally passes the path it used to write the
/// file. On macOS those differ for anything under the system temp directory
/// (`/tmp` is a symlink to `/private/tmp`), and they differ anywhere a
/// repository sits under a symlinked home.
///
/// Getting this wrong is not a cosmetic bug: the scoping filter would match
/// nothing, every diagnostic would be discarded as "not in a generated file",
/// and the verification would report success having checked nothing. A gate
/// that passes vacuously is worse than no gate, because it is believed.
String _canonical(String path) {
  try {
    return File(path).resolveSymbolicLinksSync();
  } on FileSystemException {
    // The file may not exist (a diagnostic against a phantom URI). Falling back
    // to the lexical form is right: two paths that are both unresolvable can
    // still be compared.
    return p.normalize(p.absolute(path));
  }
}

/// Analyses [generatedFiles] and reports only the problems inside them.
///
/// Scoping to the generated files is what makes this safe to run on a real
/// consumer: a package with a pre-existing, unrelated warning of its own must
/// not fail a regeneration. The analyzer still resolves each file in its
/// package context, so imports, part-of relationships and transitive
/// dependencies behave exactly as they do in an ordinary analysis.
///
/// Files that do not exist are skipped — a module that generated nothing is not
/// a failure.
Future<OutputVerification> verifyGeneratedOutput({
  required List<String> generatedFiles,
}) async {
  final existing =
      generatedFiles
          .map((f) => p.normalize(p.absolute(f)))
          .where((f) => File(f).existsSync())
          .toSet()
          .toList()
        ..sort();

  final all = await analyzeUnderGeneratorPolicy(existing);

  // The analyzer reports against every file it had to resolve, not only the
  // ones named on the command line, so restrict to the generated set.
  final generated = existing.map(_canonical).toSet();
  final mine = all.where((d) => generated.contains(_canonical(d.file)));

  final fatal = fatalDiagnostics(mine);
  final fatalSet = fatal.toSet();
  return OutputVerification(
    analysed: existing,
    fatal: fatal,
    ignored: mine.where((d) => !fatalSet.contains(d)).toList(),
  );
}
