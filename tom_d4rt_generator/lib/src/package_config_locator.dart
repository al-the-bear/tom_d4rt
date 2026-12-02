/// Where a Dart project's packages resolve: the effective
/// `.dart_tool/package_config.json`, which for a member of a pub workspace is
/// the workspace root's, not the member's own (ghissues84, GitHub #26).
///
/// Every reader of the package config in the generator goes through
/// [effectivePackageConfig] and [packageRootsFromConfig], so a workspace
/// member resolves its `package:` barrels like any other package.
library;

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;

/// The package config [projectDir] resolves through, or null when the project
/// is not resolved.
///
/// 1. A workspace member: pub writes `.dart_tool/pub/workspace_ref.json`
///    (`{"workspaceRoot": "<relative path>"}`, relative to `.dart_tool/pub`)
///    and keeps the only package config at that root.
/// 2. Otherwise the project's own `.dart_tool/package_config.json`.
/// 3. Otherwise, when the project's pubspec declares `resolution: workspace`
///    (resolved before pub wrote the reference, or the reference was removed),
///    the nearest package config above it.
///
/// A project that is neither resolved nor a workspace member gets null, never
/// a stranger's config from a parent directory.
File? effectivePackageConfig(String projectDir) {
  final dir = p.normalize(p.absolute(projectDir));
  final reference = File(
    p.join(dir, '.dart_tool', 'pub', 'workspace_ref.json'),
  );
  if (reference.existsSync()) {
    try {
      final json = jsonDecode(reference.readAsStringSync());
      final root = json is Map ? json['workspaceRoot'] : null;
      if (root is String) {
        final config = _configIn(
          p.normalize(p.join(dir, '.dart_tool', 'pub', root)),
        );
        if (config.existsSync()) return config;
      }
    } on FormatException {
      // Fall through to the other rules.
    }
  }
  final own = _configIn(dir);
  if (own.existsSync()) return own;
  if (!_isWorkspaceMember(dir)) return null;
  var current = p.dirname(dir);
  while (true) {
    final config = _configIn(current);
    if (config.existsSync()) return config;
    final parent = p.dirname(current);
    if (parent == current) return null;
    current = parent;
  }
}

/// The directory whose `pubspec.lock` and `.dart_tool` belong to [projectDir]'s
/// resolution: the workspace root for a member, the project itself otherwise.
/// Falls back to [projectDir] when the project is not resolved.
String resolutionRoot(String projectDir) {
  final config = effectivePackageConfig(projectDir);
  return config == null
      ? p.normalize(p.absolute(projectDir))
      : p.dirname(config.parent.path);
}

/// Package name -> absolute package root directory, read from [config].
///
/// A relative `rootUri` is relative to the config file's own directory (the
/// `.dart_tool` it sits in), which for a workspace member is the workspace
/// root's, not the member's. Unreadable configs give an empty map.
Map<String, String> packageRootsFromConfig(File config) {
  final roots = <String, String>{};
  try {
    final json = jsonDecode(config.readAsStringSync());
    final packages = json is Map ? json['packages'] : null;
    if (packages is! List) return roots;
    final base = config.parent.absolute.uri;
    for (final entry in packages) {
      if (entry is! Map) continue;
      final name = entry['name'];
      final rootUri = entry['rootUri'];
      if (name is! String || rootUri is! String) continue;
      final resolved = base.resolve(
        rootUri.endsWith('/') ? rootUri : '$rootUri/',
      );
      roots[name] = p.normalize(resolved.toFilePath());
    }
  } on FormatException {
    // An unreadable config resolves nothing.
  } on FileSystemException {
    // Neither does a missing one.
  }
  return roots;
}

File _configIn(String dir) =>
    File(p.join(dir, '.dart_tool', 'package_config.json'));

bool _isWorkspaceMember(String dir) {
  final pubspec = File(p.join(dir, 'pubspec.yaml'));
  if (!pubspec.existsSync()) return false;
  return RegExp(
    r'^resolution:\s*workspace\s*$',
    multiLine: true,
  ).hasMatch(pubspec.readAsStringSync());
}
