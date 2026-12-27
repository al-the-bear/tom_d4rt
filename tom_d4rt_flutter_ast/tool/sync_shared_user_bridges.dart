// ignore_for_file: avoid_print
/// Copy-generator pilot for the AST/non-AST `d4rt_user_bridges/`
/// de-duplication.
///
/// The shared user-bridge files are byte-identical across the two flutter twins
/// **except for a single interpreter-package import line**
/// (`package:tom_d4rt_ast/...` in the AST twin vs `package:tom_d4rt/...` in the
/// source-direct twin). They were previously hand-maintained in both packages.
///
/// **Which files those are is DERIVED, not listed** — see
/// [sharedUserBridgeBasenames]. This header used to name three of them, and the
/// naming was the bug: a fourth (`text_user_bridge.dart`) was duplicated in both
/// packages with the same one-line difference and was in neither the list nor
/// this comment, so the tool reported success without ever looking at it.
///
/// This tool makes the **AST twin the single source-of-truth** and derives the
/// `tom_d4rt_flutter` (non-AST) copies from it by rewriting only the
/// interpreter-package import prefix. Dart's `import x if (...) y` cannot help
/// here: conditional imports branch on `dart.library.*` environment constants,
/// never on which application package (`tom_d4rt` vs `tom_d4rt_ast`) is on the
/// dependency path — so a template + copy-generator is the only viable
/// mechanism (see `../../tom_d4rt/doc/manual_bridge_interventions.md` §1).
///
/// The AST-only `scene_builder_user_bridge.dart` is a legitimate VM↔web
/// divergence (see `manual_bridge_interventions.md` §4.5) and is
/// **deliberately excluded** — it has no non-AST counterpart and must not be
/// synced.
///
/// **The runtime registrations too.** `lib/src/d4rt_runtime_registrations.dart`
/// (~200 KB of hand-written interface proxies) is written once, here, and
/// tom_d4rt_flutter's copy is derived from it by [syncRegistrationsAstToSource]:
/// the AST twin's `package:tom_d4rt_ast/...` imports (it reaches into `src/`
/// because `package:tom_d4rt_ast/runtime.dart` does not export what the
/// proxies need) become the one `package:tom_d4rt/d4rt.dart` import, under a
/// banner naming this tool. Nothing else in the file changes, comments
/// included.
///
/// Run from the `tom_d4rt_flutter_ast` project root:
///   dart run tool/sync_shared_user_bridges.dart          # write the non-AST copies
///   dart run tool/sync_shared_user_bridges.dart --check   # verify in sync (CI)
///
/// `--check` exits non-zero if any non-AST copy (the user bridges and the
/// runtime registrations) has drifted from what the AST source would produce.
///
/// **WHAT RUNS IT (SCD108).** Two things, and they are deliberately different
/// in kind:
///
///  * `.githooks/pre-commit` at the REPO ROOT, which runs `--check` and refuses
///    the commit on drift. This is the half that fires without anyone
///    remembering, at the moment drift is authored. It needs one per-machine
///    `git config core.hooksPath .githooks`; it exits immediately unless a
///    staged path is a user bridge or this tool, so a commit elsewhere in the
///    repo pays nothing; and it FAILS OPEN with a visible message when no Dart
///    can be found, because an unprovisioned machine must not be unable to
///    commit.
///  * tom_d4rt_flutter_ast's guards profile (`testkit :test --profile
///    guards`), which runs `test/sync_shared_user_bridges_test.dart`; its
///    SYNC-UB-5 is the `--check`. This is the half a human invokes — on a fresh clone where nobody has run the `git config` yet, it
///    is what a reviewer has.
///
/// Neither is the corpus, and that is the point. This check is pure file I/O —
/// no companion app, no HTTP transport, no `concurrency: 1` — while
/// the `base` and `issue-analysis` profiles are serial-only because they drive
/// one app over one server. Folding a one-second check into
/// a sixteen-minute suite would make the cheap guard hostage to the expensive
/// one and answer at the wrong cadence. Its independence is a feature; its
/// former invisibility was the bug.
///
/// This paragraph previously claimed `--check` was wired into CI. It was not:
/// there is no workflow in this repo, and `text_user_bridge.dart` sat
/// duplicated and unguarded in both twins for months as a result.
library;

import 'dart:io';

/// User-bridge basenames deliberately NOT synced even though they exist in
/// BOTH twins.
///
/// Empty, and that is the expected state. An entry here is a claim that two
/// files with the same name are meant to say different things in the two
/// packages — which defeats the de-dup this tool exists to enforce, so it needs
/// a recorded reason next to the name, not just a line.
///
/// This is NOT where `scene_builder_user_bridge.dart` belongs. That file is
/// AST-only (a VM↔web divergence, `manual_bridge_interventions.md` §4.5), so it
/// is absent from the intersection by construction and needs no exclusion. The
/// distinction matters: "exists in one twin" is a fact the filesystem already
/// knows, while "exists in both but must differ" is a human judgement that has
/// to be written down.
const excludedUserBridgeBasenames = <String>{};

/// Basenames of the user-bridge files shared verbatim (modulo the import line)
/// between the two flutter twins — DERIVED from the filesystem, not declared.
///
/// The set is the intersection of the two `d4rt_user_bridges/` directories,
/// minus [excludedUserBridgeBasenames]. A file duplicated across both twins is
/// therefore guarded the moment it appears, rather than when someone remembers
/// to add it to a list.
///
/// **This used to be a hand-written `const` list and the hand-writing is what
/// failed.** `text_user_bridge.dart` sat in both packages for months, differing
/// by exactly the one import line every synced file differs by, and was simply
/// missing from the list — so `--check` reported "in sync" while the two copies
/// were free to drift apart unwatched. Nothing detected it because a membership
/// list maintained alongside the directory it describes cannot notice its own
/// omissions. Deriving the set removes the class of defect instead of the one
/// instance (SCC37).
List<String> sharedUserBridgeBasenames(String astProjectRoot) {
  final dirs = _resolveDirs(astProjectRoot);
  final nonAstNames = _bridgeBasenamesIn(dirs.nonAstDir).toSet();
  return _bridgeBasenamesIn(dirs.astDir)
      .where(nonAstNames.contains)
      .where((name) => !excludedUserBridgeBasenames.contains(name))
      .toList();
}

/// User-bridge basenames present ONLY in the source-direct twin.
///
/// Always expected to be empty. The AST twin is the source of truth, so a user
/// bridge that exists only in `tom_d4rt_flutter` has no upstream to be derived
/// from — it is either a file that belongs in the AST twin and was added to the
/// wrong side, or a deliberate source-direct divergence nobody recorded. Either
/// way the intersection cannot see it, which is precisely the blind spot that
/// motivated deriving the set, so the tool reports it rather than staying quiet.
List<String> orphanedNonAstBasenames(String astProjectRoot) {
  final dirs = _resolveDirs(astProjectRoot);
  final astNames = _bridgeBasenamesIn(dirs.astDir).toSet();
  return _bridgeBasenamesIn(
    dirs.nonAstDir,
  ).where((name) => !astNames.contains(name)).toList();
}

/// The `*_user_bridge.dart` basenames in [dir], sorted for stable output.
List<String> _bridgeBasenamesIn(Directory dir) {
  if (!dir.existsSync()) return const [];
  return dir
      .listSync()
      .whereType<File>()
      .map((f) => f.uri.pathSegments.last)
      .where((name) => name.endsWith('.dart'))
      .toList()
    ..sort();
}

/// The interpreter-package import prefix used by the AST twin's source.
const _astImportPrefix = 'package:tom_d4rt_ast/';

/// The interpreter-package import prefix used by the source-direct twin.
const _nonAstImportPrefix = 'package:tom_d4rt/';

/// Derive the `tom_d4rt_flutter` (non-AST) copy from the AST twin's
/// [astSource], rewriting only the interpreter-package import prefix.
///
/// The rewrite is intentionally narrow — it targets `package:tom_d4rt_ast/`
/// rather than the bare token `tom_d4rt_ast`, so a doc-comment reference to the
/// *flutter* package (`tom_d4rt_flutter_ast/doc/...`, which does **not** contain
/// the substring `tom_d4rt_ast/`) is left untouched in both twins.
String syncAstSourceToNonAst(String astSource) =>
    astSource.replaceAll(_astImportPrefix, _nonAstImportPrefix);

/// The runtime registrations, relative to each twin's package root.
const registrationsRelPath = 'lib/src/d4rt_runtime_registrations.dart';

/// The one interpreter import of the source-direct twin's registrations.
const _sourceInterpreterImport = "import 'package:tom_d4rt/d4rt.dart';";

/// The banner written above [_sourceInterpreterImport] in the derived file.
const registrationsDerivedBanner =
    '// DERIVED from tom_d4rt_flutter_ast/$registrationsRelPath by\n'
    '// tom_d4rt_flutter_ast/tool/sync_shared_user_bridges.dart. Edit the AST\n'
    '// twin and run the tool; an edit here is refused by its --check.';

/// Derive tom_d4rt_flutter's `d4rt_runtime_registrations.dart` from the AST
/// twin's [astSource].
///
/// The AST twin's `package:tom_d4rt_ast/` import directives (a wrapped `show`
/// clause runs to its `;`) must stand together; the block is replaced by
/// [registrationsDerivedBanner] and [_sourceInterpreterImport]. Every other
/// line is kept as it is. Throws a [StateError] when there is no such block,
/// when it is split, or when `package:tom_d4rt_ast/` occurs anywhere else —
/// the derived file would not compile against `package:tom_d4rt`, and saying
/// so is better than writing it.
String syncRegistrationsAstToSource(String astSource) {
  final lines = astSource.split('\n');
  bool isAstImport(String line) =>
      line.startsWith("import '$_astImportPrefix");
  final first = lines.indexWhere(isAstImport);
  if (first < 0) {
    throw StateError(
      'no `import \'$_astImportPrefix...\'` directive in the AST '
      'registrations: nothing to rewrite',
    );
  }
  var end = first;
  while (end < lines.length && isAstImport(lines[end])) {
    // A directive runs to the line that ends it with `;`.
    while (!lines[end].trimRight().endsWith(';')) {
      end++;
      if (end >= lines.length) {
        throw StateError('an AST import directive is not terminated');
      }
    }
    end++;
  }
  final derived = [
    ...lines.sublist(0, first),
    registrationsDerivedBanner,
    _sourceInterpreterImport,
    ...lines.sublist(end),
  ].join('\n');
  if (derived.contains(_astImportPrefix)) {
    throw StateError(
      '`$_astImportPrefix` occurs outside the one block of AST import '
      'directives; tom_d4rt_flutter cannot resolve it',
    );
  }
  return derived;
}

/// Relative path (under each twin's `lib/`) where the shared bridges live.
const _userBridgesRelDir = 'lib/src/d4rt_user_bridges';

/// Resolve the AST and non-AST `d4rt_user_bridges/` directories from the AST
/// project root [astProjectRoot]. The non-AST twin is the sibling package
/// `tom_d4rt_flutter` next to `tom_d4rt_flutter_ast`.
({Directory astDir, Directory nonAstDir}) _resolveDirs(String astProjectRoot) {
  final astDir = Directory('$astProjectRoot/$_userBridgesRelDir');
  final repoRoot = Directory(astProjectRoot).parent.path;
  final nonAstDir = Directory('$repoRoot/tom_d4rt_flutter/$_userBridgesRelDir');
  return (astDir: astDir, nonAstDir: nonAstDir);
}

/// One derived file: where the AST source is, where the copy goes, and how it
/// is derived.
typedef DerivedFile = ({
  String name,
  File astFile,
  File nonAstFile,
  String Function(String astSource) derive,
});

/// Every file of tom_d4rt_flutter derived from the AST twin: the shared user
/// bridges, then the runtime registrations.
List<DerivedFile> derivedFiles(String astProjectRoot) {
  final dirs = _resolveDirs(astProjectRoot);
  final repoRoot = Directory(astProjectRoot).parent.path;
  return [
    for (final name in sharedUserBridgeBasenames(astProjectRoot))
      (
        name: name,
        astFile: File('${dirs.astDir.path}/$name'),
        nonAstFile: File('${dirs.nonAstDir.path}/$name'),
        derive: syncAstSourceToNonAst,
      ),
    (
      name: registrationsRelPath.split('/').last,
      astFile: File('$astProjectRoot/$registrationsRelPath'),
      nonAstFile: File('$repoRoot/tom_d4rt_flutter/$registrationsRelPath'),
      derive: syncRegistrationsAstToSource,
    ),
  ];
}

/// Compare each non-AST copy against what the AST source would produce.
///
/// Returns the basenames that have drifted (empty list ⇒ fully in sync).
List<String> checkInSync(String astProjectRoot) {
  final drifted = <String>[];
  for (final file in derivedFiles(astProjectRoot)) {
    final expected = file.derive(file.astFile.readAsStringSync());
    final actual = file.nonAstFile.existsSync()
        ? file.nonAstFile.readAsStringSync()
        : '';
    if (expected != actual) drifted.add(file.name);
  }
  return drifted;
}

void main(List<String> args) {
  final checkOnly = args.contains('--check');
  final astProjectRoot = Directory.current.path;
  final dirs = _resolveDirs(astProjectRoot);

  if (!dirs.astDir.existsSync()) {
    stderr.writeln(
      'Error: AST user-bridges dir not found: ${dirs.astDir.path}',
    );
    stderr.writeln('Run from the tom_d4rt_flutter_ast project root.');
    exitCode = 1;
    return;
  }
  if (!dirs.nonAstDir.existsSync()) {
    stderr.writeln(
      'Error: non-AST user-bridges dir not found: ${dirs.nonAstDir.path}',
    );
    exitCode = 1;
    return;
  }

  final shared = sharedUserBridgeBasenames(astProjectRoot);

  // Reported in both modes, and never fatal on its own: an orphan is a question
  // about where a file belongs, not a drift between two copies. Staying silent
  // is what let the missing-membership defect live, so an anomaly the
  // intersection cannot cover gets said out loud.
  final orphans = orphanedNonAstBasenames(astProjectRoot);
  if (orphans.isNotEmpty) {
    stderr.writeln(
      'WARNING: ${orphans.length} user bridge(s) exist only in '
      'tom_d4rt_flutter, so they have no AST source to derive from:',
    );
    for (final name in orphans) {
      stderr.writeln('  - $name');
    }
    stderr.writeln(
      'Move each into tom_d4rt_flutter_ast (the source-of-truth) or record '
      'why it is source-direct only.',
    );
  }

  if (checkOnly) {
    final drifted = checkInSync(astProjectRoot);
    if (drifted.isEmpty) {
      print(
        'In sync: all ${shared.length} shared user bridges and the runtime '
        'registrations match the AST source-of-truth.',
      );
    } else {
      stderr.writeln(
        'DRIFT: ${drifted.length} derived file(s) of tom_d4rt_flutter differ '
        'from the AST source-of-truth:',
      );
      for (final name in drifted) {
        stderr.writeln('  - $name');
      }
      stderr.writeln(
        'Run `dart run tool/sync_shared_user_bridges.dart` to '
        'regenerate them.',
      );
      exitCode = 1;
    }
    return;
  }

  for (final file in derivedFiles(astProjectRoot)) {
    final generated = file.derive(file.astFile.readAsStringSync());
    final unchanged =
        file.nonAstFile.existsSync() &&
        file.nonAstFile.readAsStringSync() == generated;
    file.nonAstFile.writeAsStringSync(generated);
    print('${unchanged ? '  (unchanged) ' : '  wrote       '}${file.name}');
  }
  print(
    'Synced ${shared.length} shared user bridges and the runtime '
    'registrations from the AST source-of-truth into tom_d4rt_flutter.',
  );
}
