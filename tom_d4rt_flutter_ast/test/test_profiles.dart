/// The twins' runs as their buildkit.yaml declares them, for the guards that
/// check them (scd142, scd164, framework_error_inventory_test): the test
/// profiles (`testkit :test --profile <name>`) and the run profiles
/// (`buildkit :run --profile <name>`). Read from the file rather than restated
/// in a guard, so a guard cannot pass while the profiles say otherwise.
library;

import 'dart:io';

import 'package:yaml/yaml.dart';

/// The YAML of [twin]'s buildkit.yaml; an empty map when it has none.
Map<String, Object?> buildkitYamlOf(String twin) {
  final file = File('$twin/buildkit.yaml');
  if (!file.existsSync()) return const {};
  final doc = loadYaml(file.readAsStringSync());
  if (doc is! YamlMap) return const {};
  return {for (final e in doc.entries) '${e.key}': e.value};
}

Map<String, Object?> _section(String twin, String key) {
  final section = buildkitYamlOf(twin)[key];
  if (section is! YamlMap) return const {};
  return {for (final e in section.entries) '${e.key}': e.value};
}

/// The `test-profiles:` of [twin], by name.
Map<String, Object?> testProfilesOf(String twin) =>
    _section(twin, 'test-profiles');

/// The `run:` profiles of [twin], by name.
Map<String, Object?> runProfilesOf(String twin) => _section(twin, 'run');

/// The `companion-app:` of [twin]'s test profile [profile], or null.
YamlMap? companionAppOf(String twin, String profile) {
  final p = testProfilesOf(twin)[profile];
  final app = p is YamlMap ? p['companion-app'] : null;
  return app is YamlMap ? app : null;
}

/// The strings of [value]: a string, or a list of them.
List<String> stringsOf(Object? value) => switch (value) {
  String s => [s],
  YamlList l => [for (final e in l) '$e'],
  _ => const [],
};

/// The `drive:` globs of [twin]'s profile [profile].
List<String> driveGlobs(String twin, String profile) =>
    stringsOf(companionAppOf(twin, profile)?['drive']);

/// A stage of a companion app: its name, when it runs, its command.
typedef Stage = ({String name, String at, String command});

/// The stages of [twin]'s profile [profile], in order.
List<Stage> stagesOf(String twin, String profile) {
  final stages = companionAppOf(twin, profile)?['stages'];
  if (stages is! YamlMap) return const [];
  return [
    for (final e in stages.entries)
      if (e.value is YamlMap)
        (
          name: '${e.key}',
          at: '${(e.value as YamlMap)['at'] ?? 'before'}',
          command: '${(e.value as YamlMap)['command']}',
        ),
  ];
}

/// The test files (`test/` off) [twin]'s profile [profile] lists under
/// `files:`.
Set<String> profileFiles(String twin, String profile) {
  final p = testProfilesOf(twin)[profile];
  return {
    for (final f in stringsOf(p is YamlMap ? p['files'] : null))
      if (f.startsWith('test/')) f.substring('test/'.length),
  };
}
