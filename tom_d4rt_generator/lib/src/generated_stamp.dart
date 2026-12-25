/// The provenance line every file this generator writes carries: when it was
/// generated, and by which generator.
///
/// WHY THE VERSION IS HERE. Without it, "Which generator produced these
/// committed bridges?" is answerable only by reading each consumer's
/// `.dart_tool/package_config.json` — and that says which generator a
/// regeneration WOULD use today, not which one wrote the files, so a sweep
/// can produce a baseline from three different generators without anything
/// showing it. With the version in the file, a grep of the committed tree
/// answers the question.
///
/// WHY ON THIS LINE. Every comparison of generated output — the freshness
/// gate, the example ratchet, the flutter corpus — ignores lines starting with
/// `// Generated:`, because the timestamp differs on every run. Putting the
/// version on the same line keeps it out of those comparisons: a new
/// generator release that produces the same code does not make every
/// consumer's bridges read as stale.
///
/// WHICH RUN IT NAMES. A run whose code comes out the same leaves the file as
/// it is ([writeGeneratedFile]), so the stamp names the run, and the
/// generator, that last changed the file's code; `d4rtgen --force` rewrites
/// it with a stamp of now.
library;

import 'dart:async';
import 'dart:io';

import 'version.versioner.dart';

/// What every provenance line starts with.
const generatedStampPrefix = '// Generated:';

/// The provenance line for a file generated now (or at [at]) by this
/// generator (or by [generatorVersion], for tests).
String generatedStampLine({DateTime? at, String? generatorVersion}) =>
    '$generatedStampPrefix ${(at ?? DateTime.now()).toIso8601String()} '
    'by tom_d4rt_generator ${generatorVersion ?? D4rtGenVersionInfo.version}';

/// A provenance line read back from generated content.
class GeneratedStamp {
  /// Creates a stamp record.
  const GeneratedStamp({required this.generatedAt, this.generatorVersion});

  /// When the file was generated, or null when the line carries no parseable
  /// timestamp.
  final DateTime? generatedAt;

  /// The generator version that wrote the file, or null for files written
  /// before the version was recorded (tom_d4rt_generator < 1.20.0).
  final String? generatorVersion;
}

final _stampPattern = RegExp(
  r'^// Generated:\s*(\S+)(?:\s+by tom_d4rt_generator\s+(\S+))?\s*$',
);

/// The provenance line of generated [content], or null when it has none.
///
/// Only the head of the file is searched — the stamp is written in the first
/// few lines — so a `// Generated:` string inside generated code cannot be
/// mistaken for it.
GeneratedStamp? parseGeneratedStamp(String content) {
  for (final line in content.split('\n').take(20)) {
    final match = _stampPattern.firstMatch(line.trimRight());
    if (match == null) continue;
    return GeneratedStamp(
      generatedAt: DateTime.tryParse(match.group(1)!),
      generatorVersion: match.group(2),
    );
  }
  return null;
}

/// Drop the `// Generated:` line, the one line that legitimately differs
/// between two generations of identical input — it carries the time, and the
/// generator version.
String normaliseGeneratedContent(String content) => content
    .split('\n')
    .where((line) => !line.trimLeft().startsWith(generatedStampPrefix))
    .join('\n');

/// The zone key [runForcingGeneratedWrites] sets.
const Symbol _forceGeneratedWrites = #tomD4rtGeneratorForceWrites;

/// Runs [body] so that every [writeGeneratedFile] in it writes, also over a
/// file that already holds the same code: what `d4rtgen --force` does.
R runForcingGeneratedWrites<R>(R Function() body) =>
    runZoned(body, zoneValues: {_forceGeneratedWrites: true});

/// Writes generated [content] to [path], creating its folder, unless the file
/// there already holds the same code and differs only in its provenance line
/// ([normaliseGeneratedContent]); answers whether it wrote.
///
/// WHY. A run whose code comes out the same (a new generator release, a
/// build that regenerates every consumer) would otherwise rewrite every file
/// with nothing but a new timestamp: a working tree full of changes nobody
/// made, which release checks read as library changes. Such a file is fresh;
/// it keeps the stamp of the run that last changed it. [force] (or a body of
/// [runForcingGeneratedWrites]) writes it anyway.
Future<bool> writeGeneratedFile(
  String path,
  String content, {
  bool force = false,
}) async {
  final file = File(path);
  if (!force &&
      Zone.current[_forceGeneratedWrites] != true &&
      file.existsSync() &&
      normaliseGeneratedContent(await file.readAsString()) ==
          normaliseGeneratedContent(content)) {
    return false;
  }
  await file.parent.create(recursive: true);
  await file.writeAsString(content);
  return true;
}

/// The second `// ignore_for_file:` line of every generated Dart file: what a
/// consumer's own analysis must not report in code it did not write.
///
/// `type=lint` silences every lint, also one the consumer raises to an error
/// in its `analysis_options.yaml`: a lint is a style rule for hand-written
/// code. The three codes are what only the strict language modes report
/// (`strict-raw-types`, `strict-inference`); the generator does not write to
/// them, and its output verification runs without them. `strict-casts` is not
/// silenced: its findings are compile-time-error codes, which could hide a
/// real defect.
const String generatedFileIgnoreLine =
    '// ignore_for_file: type=lint, strict_raw_type, '
    'inference_failure_on_instance_creation, '
    'inference_failure_on_function_invocation';

final _plainDoubleQuoted = RegExp(r'''^"([^"'\\$\n\r]*)"$''');

/// [source], a default value's source text, with a plain double-quoted string
/// literal (no quote, backslash or `$` inside) written single-quoted, as Dart
/// style has it; anything else unchanged, since re-quoting it could change
/// its value.
String singleQuotedLiteral(String source) {
  final m = _plainDoubleQuoted.firstMatch(source.trim());
  return m == null ? source : "'${m.group(1)}'";
}
