/// Which `pubspec.lock` files in this repo resolve a `tom_*` package older
/// than one the pub cache already holds: the measurement of F-SCC45-2 in
/// `scc45_resolution_guard_test.dart`.
///
/// SCD206 split it out of the guard so the tool that cleared F-SCC45-2,
/// `tool/upgrade_stale_locks.dart`, read the same walk and comparison. That
/// tool is retired: `buildkit :locks --upgrade --path tom_ai/d4rt` is the
/// remedy (stalelocks1; last state in
/// `tom_archived/code/261224_d4rt-upgrade-stale-locks-tool`), and this file
/// is the guard's alone. buildkit judges currency against pub.dev; the guard
/// keeps its own discriminator, the pub cache (see [staleLocks]).
///
/// ZERO DEPENDENCIES, like the guard. The lock is parsed by hand rather than
/// with `package:yaml`: `tom_d4rt_ast` ships to Flutter apps and gains no
/// dev-dependency it does not need. A lock is machine-written and its shape
/// is fixed, so indentation is a reliable key — package names sit at two
/// spaces, their fields at four.
library;

import 'dart:io';

/// Packages whose presence identifies the d4rt repo root.
const repoMarkers = ['tom_d4rt', 'tom_d4rt_ast', 'tom_d4rt_exec'];

/// Prefix identifying the packages this cares about.
///
/// Third-party dependencies are out of scope: they are not published by this
/// workspace, so an unpropagated publish cannot happen to them.
const ownedPrefix = 'tom_';

/// A single dependency as recorded in a `pubspec.lock`.
class Resolution {
  const Resolution(this.name, this.source, this.version);

  final String name;

  /// `hosted`, `path`, `sdk`, or `git`.
  final String source;
  final String version;
}

/// One lock entry that is behind what the cache holds.
class StaleLock {
  const StaleLock(this.package, this.dependency, this.locked, this.cached);

  /// Repo-relative path of the package whose lock is stale.
  final String package;
  final String dependency;
  final String locked;
  final String cached;

  @override
  String toString() =>
      '$package locks $dependency $locked while $cached is already in the '
      'pub cache';
}

/// The d4rt repo root, found by walking up from [from].
///
/// Looks for a directory holding all the marker packages rather than counting
/// `..` segments, so it survives being run from a nested fixture.
Directory? repoRoot({Directory? from}) {
  var dir = (from ?? Directory.current).absolute;
  for (var i = 0; i < 6; i++) {
    if (repoMarkers.every((p) => Directory('${dir.path}/$p').existsSync())) {
      return dir;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  return null;
}

/// Every directory beneath [root] that holds both a pubspec and a lock.
///
/// `.dart_tool`, `build` and `node_modules` are pruned: pub materialises
/// package skeletons under them that are not packages anyone maintains.
List<Directory> packagesUnder(Directory root) {
  final found = <Directory>[];
  void walk(Directory dir, int depth) {
    if (depth > 5) return;
    final name = dir.path.split(Platform.pathSeparator).last;
    if (name.startsWith('.') || name == 'build' || name == 'node_modules') {
      return;
    }
    if (File('${dir.path}/pubspec.yaml').existsSync() &&
        File('${dir.path}/pubspec.lock').existsSync()) {
      found.add(dir);
    }
    for (final child in dir.listSync().whereType<Directory>()) {
      walk(child, depth + 1);
    }
  }

  walk(root, 0);
  return found;
}

/// The `tom_*` entries of [package]'s `pubspec.lock`.
List<Resolution> lockedTomPackages(Directory package) {
  final lockFile = File('${package.path}/pubspec.lock');
  if (!lockFile.existsSync()) return const [];
  final namePattern = RegExp(r'^  ([A-Za-z0-9_]+):\s*$');
  final fieldPattern = RegExp(r'^    (source|version):\s*"?([^"]*)"?\s*$');

  final out = <Resolution>[];
  String? current;
  String? source;
  String? version;

  void flush() {
    if (current != null &&
        current!.startsWith(ownedPrefix) &&
        source != null &&
        version != null) {
      out.add(Resolution(current!, source!, version!));
    }
    current = null;
    source = null;
    version = null;
  }

  for (final line in lockFile.readAsLinesSync()) {
    final name = namePattern.firstMatch(line);
    if (name != null) {
      flush();
      current = name.group(1);
      continue;
    }
    final field = fieldPattern.firstMatch(line);
    if (field == null || current == null) continue;
    if (field.group(1) == 'source') {
      source = field.group(2);
    } else {
      version = field.group(2);
    }
  }
  flush();
  return out;
}

/// `-1`, `0` or `1` comparing [a] and [b] by major.minor.patch.
///
/// Pre-release and build metadata are dropped rather than ordered: a cache
/// holding `2.9.0-dev` is not evidence that `2.9.0` exists, and
/// [newestCachedVersion] filters them out before this is reached.
int compareVersions(String a, String b) {
  List<int> parts(String v) => v
      .split(RegExp(r'[-+]'))
      .first
      .split('.')
      .map((p) => int.tryParse(p) ?? 0)
      .toList();
  final pa = parts(a);
  final pb = parts(b);
  for (var i = 0; i < 3; i++) {
    final x = i < pa.length ? pa[i] : 0;
    final y = i < pb.length ? pb[i] : 0;
    if (x != y) return x.compareTo(y);
  }
  return 0;
}

/// This machine's pub cache root, resolved the way pub itself resolves it.
///
/// SCE147, and it is a defect found by RUNNING somewhere else. Two callers
/// resolved this independently and both were wrong on Windows: this file
/// honoured `PUB_CACHE` but fell back to `$HOME/.pub-cache`, and the guard's
/// own `_cacheSensitivity` honoured neither. On legiondary01 the cache lives at
/// `%LOCALAPPDATA%\Pub\Cache` and holds 622 packages, 60 of them `tom_*` —
/// and the guard reported **zero**, which SCD130's floor then turned into a
/// SKIP whose message told the reader to run `dart pub get`. A correct
/// mechanism firing on a false premise, and the remedy it printed could not
/// have helped.
///
/// THE ORDER IS PUB'S OWN: `PUB_CACHE` when set, then the platform default —
/// `%LOCALAPPDATA%\Pub\Cache` on Windows, `$HOME/.pub-cache` elsewhere. An
/// EMPTY `PUB_CACHE` is treated as unset rather than as the root directory:
/// legiondary01 reports it as an empty string through the Git-Bash wrapper, and
/// taking that literally points the walk at the filesystem root.
///
/// One resolver with two callers rather than two that agree by coincidence —
/// the argument `port_recipe.dart` makes for its table.
Directory pubCacheRoot() {
  final explicit = Platform.environment['PUB_CACHE'];
  if (explicit != null && explicit.trim().isNotEmpty) {
    return Directory(explicit);
  }
  if (Platform.isWindows) {
    final localAppData = Platform.environment['LOCALAPPDATA'];
    if (localAppData != null && localAppData.isNotEmpty) {
      return Directory('$localAppData\\Pub\\Cache');
    }
  }
  return Directory('${Platform.environment['HOME'] ?? ''}/.pub-cache');
}

/// Every version of [name] in this machine's hosted pub cache.
List<String> cachedVersions(String name) {
  final dir = Directory('${pubCacheRoot().path}/hosted/pub.dev');
  if (!dir.existsSync()) return const [];
  final prefix = '$name-';
  return dir
      .listSync()
      .whereType<Directory>()
      .map((d) => d.path.split(Platform.pathSeparator).last)
      .where((n) => n.startsWith(prefix))
      .map((n) => n.substring(prefix.length))
      .toList();
}

/// The newest STABLE version of [name] in the cache, or null; with [below],
/// the newest one older than it.
String? newestCachedVersion(String name, {String? below}) {
  final stable = cachedVersions(name)
      .where((v) => !v.contains('-'))
      .where((v) => below == null || compareVersions(v, below) < 0)
      .toList();
  if (stable.isEmpty) return null;
  stable.sort(compareVersions);
  return stable.last;
}

/// A range of cached versions of one package that no lock here can take.
class HeldBack {
  const HeldBack({
    required this.from,
    required this.owner,
    required this.reason,
  });

  /// The first held-back version: it and every later one are ignored.
  final String from;

  /// The todo whose work lets the locks take them, and deletes this entry.
  final String owner;

  /// Why no lock here can resolve them.
  final String reason;
}

/// Cached versions the staleness check ignores, by package name.
///
/// THE CACHE PROVES A VERSION WAS ON HAND, NOT THAT IT WAS ADMISSIBLE. A newer
/// release can require something every package here excludes: a lock then
/// lags it however often it is upgraded, and F-SCC45-2 would report it
/// "still stale" every run. A hold names that range, the todo that lifts it,
/// and why, so the check stays red for everything else in those packages.
/// F-SCC45-8 fails once a hold no longer holds anything back.
const Map<String, HeldBack> heldBackVersions = <String, HeldBack>{};

/// [root]-relative path of [dir], always `/`-separated.
String relativeTo(Directory root, Directory dir) {
  final path = dir.path.startsWith(root.path)
      ? dir.path.substring(root.path.length + 1)
      : dir.path;
  return path.replaceAll(r'\', '/');
}

/// Every lock under [root] resolving a hosted `tom_*` older than the cache
/// holds, skipping packages whose top-level owner is in [exceptions].
///
/// THE CACHE IS THE DISCRIMINATOR, and the inference is one-directional on
/// purpose. Comparing a lock against a sibling's `pubspec.yaml` cannot tell a
/// frozen lock from an UNPUBLISHED sibling — both present as "the lock is
/// behind". A newer version sitting in the cache proves pub HAD it available
/// and did not take it. The cost is that a cold cache under-reports, so every
/// count this returns is a floor rather than a total.
///
/// [heldBack] ranges are ignored (default [heldBackVersions]): a lock is behind
/// the newest cached version older than the held-back range.
List<StaleLock> staleLocks(
  Directory root, {
  Map<String, String> exceptions = const {},
  Map<String, HeldBack> heldBack = heldBackVersions,
}) {
  final out = <StaleLock>[];
  for (final package in packagesUnder(root)) {
    final rel = relativeTo(root, package);
    // Keyed on the owning top-level package, so an exception covers a
    // companion app nested under its `test/` too.
    if (exceptions.containsKey(rel.split('/').first)) continue;
    for (final res in lockedTomPackages(package)) {
      if (res.source != 'hosted') continue;
      final newest = newestCachedVersion(
        res.name,
        below: heldBack[res.name]?.from,
      );
      if (newest == null) continue;
      if (compareVersions(res.version, newest) < 0) {
        out.add(StaleLock(rel, res.name, res.version, newest));
      }
    }
  }
  return out;
}
