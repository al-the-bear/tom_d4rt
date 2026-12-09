/// Formats generated Dart exactly as `dart format` would in the package that
/// receives it (SCG5, from sce123).
///
/// The generator assembles `*.b.dart` by string concatenation, and `dart
/// format` rewrote 18 of 27 files in each Flutter twin's `lib/`. Formatting
/// the output by hand afterwards starts a fight nobody wins: format,
/// regenerate, and the diff is back. So the repo's format guards had to
/// exclude generated files. Formatting in the generator's write path ends
/// that. Every consumer's output is `dart format`-clean the moment it is
/// written, whichever regen tool wrote it.
///
/// THE LANGUAGE VERSION IS THE TARGET PACKAGE'S, not the generator's. `dart
/// format` chooses its style from the language version of the package a file
/// belongs to (the tall style from 3.7), read from that package's
/// `.dart_tool/package_config.json`. Formatting with any other version gives
/// output that the consumer's own `dart format` then rewrites, so this reads the
/// same source, falling back to the pubspec's SDK lower bound and then to the
/// formatter's latest version.
///
/// LARGE FILES ARE WRITTEN AS EMITTED (d4genspeed2). Formatting is most of a
/// large run's time (measured with `d4rtgen --timings`: 74-83 % of the Flutter
/// bridges, 84-97 % of tom_spec_engine's, where one 41 MB file took about
/// 500 s), and a file of many megabytes is read through the generator, not in
/// a diff. So a file whose emitted code is longer than [defaultFormatMaxBytes]
/// (or the configuration's `formatMaxBytes`) is written unformatted, with
/// [unformattedNote] as its first line. Smaller files are formatted as before.
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dart_style/dart_style.dart';
import 'package:path/path.dart' as p;

import 'package_config_locator.dart';
import 'generation_timings.dart';
import 'package:pub_semver/pub_semver.dart';

/// Language versions already resolved, by package root.
final Map<String, Version> _languageVersions = {};

/// The longest emitted code, in characters (about bytes: generated code is
/// ASCII apart from string contents), that is formatted; longer code is written
/// as emitted. The formatter adds about a quarter, so the limit sits between
/// the Flutter twins' largest bridge files (8.4 MB formatted, formatted as
/// before) and their relaxer parts (up to 25 MB emitted) and tom_spec_engine's
/// 41 MB file, which are not.
const int defaultFormatMaxBytes = 10 * 1000 * 1000;

/// Zone key of the run's size limit ([withFormatMaxBytes]).
final Object _formatMaxBytesKey = Object();

/// Runs [body] with [maxBytes] as the size limit of every
/// [formatGeneratedDart] call in it that names none; zero or less formats
/// every file whatever its size.
Future<T> withFormatMaxBytes<T>(int maxBytes, Future<T> Function() body) =>
    runZoned(body, zoneValues: {_formatMaxBytesKey: maxBytes});

/// The size limit in force: the innermost [withFormatMaxBytes], else
/// [defaultFormatMaxBytes].
int get currentFormatMaxBytes =>
    Zone.current[_formatMaxBytesKey] as int? ?? defaultFormatMaxBytes;

/// What [unformattedNote] starts with.
const String unformattedNotePrefix = '// Not formatted:';

/// The first line of a file written unformatted under [maxBytes].
String unformattedNote(int maxBytes) =>
    '$unformattedNotePrefix longer than d4rtgen\'s formatMaxBytes '
    '($maxBytes); formatting it would take most of the generation run.';

/// [code] formatted for the package containing [outputPath].
///
/// Code longer than [maxBytes] (default [currentFormatMaxBytes]; zero or less:
/// no limit) is returned as emitted, behind [unformattedNote].
///
/// Code the formatter cannot parse is returned unchanged: generated output that
/// does not parse is a defect the consumer's analyzer reports with a location,
/// and failing the whole generation here would hide which file was bad.
String formatGeneratedDart(
  String code, {
  required String outputPath,
  int? maxBytes,
}) {
  final limit = maxBytes ?? currentFormatMaxBytes;
  if (limit > 0 && code.length > limit) {
    countFilePass(TimingPass.formattingSkipped, outputPath);
    return '${unformattedNote(limit)}\n$code';
  }
  return timedPhaseSync(
    TimingPhase.formatting,
    () => _formatGeneratedDart(code, outputPath: outputPath),
  );
}

String _formatGeneratedDart(String code, {required String outputPath}) {
  final formatter = DartFormatter(
    languageVersion: _languageVersionFor(outputPath),
  );
  try {
    return formatter.format(code, uri: outputPath);
  } on FormatterException {
    return code;
  }
}

Version _languageVersionFor(String outputPath) {
  final root = _packageRootOf(p.absolute(outputPath));
  if (root == null) return DartFormatter.latestLanguageVersion;
  return _languageVersions[root] ??= _readLanguageVersion(root);
}

/// The nearest ancestor directory holding a `pubspec.yaml`.
String? _packageRootOf(String path) {
  var dir = p.dirname(path);
  while (true) {
    if (File(p.join(dir, 'pubspec.yaml')).existsSync()) return dir;
    final parent = p.dirname(dir);
    if (parent == dir) return null;
    dir = parent;
  }
}

Version _readLanguageVersion(String root) {
  final name = _pubspecName(root);
  // ghissues84: a pub workspace member's languageVersion is in the root's
  // config.
  final config = effectivePackageConfig(root);
  if (name != null && config != null) {
    try {
      final json =
          jsonDecode(config.readAsStringSync()) as Map<String, Object?>;
      for (final entry in json['packages'] as List<Object?>) {
        if (entry is Map && entry['name'] == name) {
          final version = entry['languageVersion'];
          if (version is String) return Version.parse('$version.0');
        }
      }
    } on FormatException {
      // Fall through to the pubspec.
    }
  }
  final floor = _sdkFloor(root);
  if (floor != null) return Version(floor.major, floor.minor, 0);
  return DartFormatter.latestLanguageVersion;
}

String? _pubspecName(String root) {
  final match = RegExp(
    r'^name:\s*(\S+)',
    multiLine: true,
  ).firstMatch(File(p.join(root, 'pubspec.yaml')).readAsStringSync());
  return match?.group(1);
}

/// The lower bound of the pubspec's `environment: sdk:` constraint.
Version? _sdkFloor(String root) {
  final pubspec = File(p.join(root, 'pubspec.yaml')).readAsStringSync();
  final match = RegExp(
    r'''^\s+sdk:\s*['"]?([^'"\n]+)''',
    multiLine: true,
  ).firstMatch(pubspec);
  if (match == null) return null;
  try {
    final constraint = VersionConstraint.parse(match.group(1)!.trim());
    if (constraint is VersionRange) return constraint.min;
    if (constraint is Version) return constraint;
  } on FormatException {
    return null;
  }
  return null;
}
