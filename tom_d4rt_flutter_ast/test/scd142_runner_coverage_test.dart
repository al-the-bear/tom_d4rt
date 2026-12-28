// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
// REPO-WIDE GUARD (tom_d4rt_flutter_ast) — every test file in BOTH twins is reachable from some test profile.
//
// Its subject reaches OUTSIDE this package (the sibling twin's test/ and its
// buildkit.yaml), so it runs only when tom_d4rt_flutter_ast's suite runs.
// SCD129 made that arrangement visible rather than incidental: `grep -rn
// 'REPO-WIDE GUARD' */test` lists every one, and
// `tom_d4rt/test/scd129_repo_wide_guard_index_test.dart` fails if a new one
// arrives without this banner.
//
// SCD142 — a test nobody runs is a comment, and this repo keeps writing them.
//
// The twins' runs are the test profiles of their buildkit.yaml (`testkit :test
// --profile <name>`): `base` drives `test/flutter_base_*_test.dart`,
// `issue-analysis` adds `test/flutter_extended_*_test.dart`, `harness` drives
// `test/*_isolation_test.dart`, and `guards` names the fast, transport-free
// checks one by one. Anything named by none of them is run only by a human
// who already knows it exists. That has bitten three times:
//
//   * `sync_shared_user_bridges_test.dart` — the only check on the twins'
//     user-bridge de-dup — was unreachable for as long as it existed (SCD108).
//   * SCC48 deliberately named `framework_error_isolation_test.dart` outside the
//     corpus globs, so that adding it could not shift the metrics tables.
//     Correct for the baselines; it was then executed by nothing (SCD142).
//   * SCD133 found three more in the sibling twin at once, which is what made
//     the pattern visible rather than anecdotal.
//
// So every `*_test.dart` must be reachable from a profile, or carry a recorded
// reason why not.
//
// HOW REACHABILITY IS DECIDED. A file is reachable when a corpus profile's
// `drive:` glob matches it (`corpus`), when its twin's `guards` profile lists
// it under `files:` (`guard`), or when the `harness` profile's `drive:` glob
// matches it (`harness`). Read from buildkit.yaml rather than restated here: a
// guard that keeps its own copy of the profiles' file lists passes when the
// two disagree, which is the failure it exists to prevent.
//
// THE PAIR GUARDS. A check whose subject covers the source twin lives in this
// twin and is listed in THIS twin's guards profile; `testkit :test --profile
// guards` in tom_ai/d4rt runs both twins' guards, so the source twin reaches
// them through the one command (SCE171).
//
// THE EXEMPTIONS ARE PINNED INDIVIDUALLY and F-SCD142-3 fails when one stops
// being needed, so a file that later gains a profile cannot leave a permanent
// permission behind (the scd49 / F-SCD134-3 lesson).

@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'sibling_trees.dart';
import 'test_profiles.dart';

/// Both twins, from this package's root.
const _twins = <String>['.', '../tom_d4rt_flutter'];

/// The profiles that drive the corpus, the harness profile, the guards one.
const _corpusProfiles = ['issue-analysis', 'base'];
const _harnessProfile = 'harness';
const _guardsProfile = 'guards';

/// The profile that builds the web probe app with dart2js (minutes).
const _webBuildProfile = 'web-build';

/// The profile of the browser-only tests, run in Chrome
/// (`testkit :test --profile web-run --test-args="--platform chrome"`).
const _webRunProfile = 'web-run';

const _exempt = <String, String>{
  'interpreter_generator_open_issues_test.dart':
      'EXPECTED TO FAIL. It drives a reproduction script per open A.x/B.x/C.x '
      'entry in doc/interpreter_generator_open_issues.md, so red is its correct '
      'output and a runner that included it would always report failure. It is '
      'read by a human comparing its results against that document; sce159 owns '
      'making that comparison a check.',
  'suspicious_rewrite_test.dart':
      'A CORPUS AUDIT, not a test of behaviour: it re-runs the 116 scripts '
      'flagged in doc/suspicious_tests.md to ask whether each still fails to '
      'exercise the class its filename advertises. It needs the companion app '
      'and takes ~16 minutes, so it belongs beside the corpus sweep rather than '
      'in any of the profiles; it is invoked directly, as the quest '
      'overview records.',
};

/// The test files [twin]'s guards profile lists (file names, `test/` off).
Set<String> guardFiles(String twin) => profileFiles(twin, _guardsProfile);

/// The test files of [twin] the [globs] (`test/<glob>`) match.
Set<String> matching(String twin, List<String> globs) {
  final present = testFilesIn(twin);
  final selected = <String>{};
  for (final glob in globs) {
    if (!glob.startsWith('test/')) continue;
    final pattern = RegExp(
      '^${glob.substring('test/'.length).split('*').map(RegExp.escape).join(r'[^/\\]*')}\$',
    );
    selected.addAll(present.where(pattern.hasMatch));
  }
  return selected;
}

/// The bucket a profile reaches [file] by in [twin]: corpus, guard, harness,
/// web-build, web-run, or exempt.
String measuredBucket(String twin, String file) {
  if (matching(twin, [
    for (final p in _corpusProfiles) ...driveGlobs(twin, p),
  ]).contains(file)) {
    return 'corpus';
  }
  if (guardFiles(twin).contains(file)) return 'guard';
  if (matching(twin, driveGlobs(twin, _harnessProfile)).contains(file)) {
    return 'harness';
  }
  if (profileFiles(twin, _webBuildProfile).contains(file)) return 'web-build';
  if (profileFiles(twin, _webRunProfile).contains(file)) return 'web-run';
  return 'exempt';
}

/// The bucket [file] declares on one of its first lines
/// (`// RUNNER BUCKET: <bucket> — ...`).
String? declaredBucket(String twin, String file) {
  final head = File(
    '$twin/test/$file',
  ).readAsLinesSync().take(_bucketWindow).join('\n');
  return RegExp(
    r'^// RUNNER BUCKET: (\S+)',
    multiLine: true,
  ).firstMatch(head)?.group(1);
}

const int _bucketWindow = 4;

/// The `*_test.dart` files directly under [twin]/test.
List<String> testFilesIn(String twin) {
  final dir = Directory('$twin/test');
  if (!dir.existsSync()) return const [];
  return [
    for (final e in dir.listSync())
      if (e is File && e.path.endsWith('_test.dart')) e.uri.pathSegments.last,
  ]..sort();
}

/// Whether the test file at [path] reaches the source twin: a code line names
/// `../tom_d4rt_flutter`, or its REPO-WIDE GUARD banner says both twins.
bool coversSourceTwin(String path) {
  final file = File(path);
  if (!file.existsSync()) return false;
  final lines = file.readAsLinesSync();
  final signal = RegExp(r'\.\./tom_d4rt_flutter(?![_a-z])');
  if (lines.where((l) => !l.trimLeft().startsWith('//')).any(signal.hasMatch)) {
    return true;
  }
  final start = lines.indexWhere((l) => l.contains('REPO-WIDE GUARD'));
  if (start < 0) return false;
  final banner = lines.skip(start).take(12).join(' ');
  return RegExp(
    r"\b([Bb]oth|[Tt]he two|BOTH) twins\b|sibling twin|twins' ",
  ).hasMatch(banner);
}

void main() {
  requirePackage(
    'tom_d4rt_flutter_ast',
    subject: 'every test file in BOTH twins is reachable from some profile',
  );

  group('SCD142: every test file is reachable from a test profile', () {
    test('F-SCD142-1: both twins were scanned [2026-09-15]', () {
      for (final twin in _twins) {
        expect(
          testFilesIn(twin).length,
          greaterThanOrEqualTo(40),
          reason:
              'only ${testFilesIn(twin).length} test files found under '
              '$twin/test. Both twins carried 47+ on 2026-09-15 (41 corpus '
              'drivers plus the rest); finding almost none means the layout '
              'moved and this file is guarding nothing.',
        );
      }
    });

    test('F-SCD142-2: no test file is run by no profile [2026-12-27]', () {
      final orphans = <String>[];
      for (final twin in _twins) {
        for (final file in testFilesIn(twin)) {
          if (_exempt.containsKey(file)) continue;
          if (measuredBucket(twin, file) == 'exempt') {
            orphans.add('$twin/test/$file');
          }
        }
      }
      expect(
        orphans,
        isEmpty,
        reason:
            'These test files are run by no test profile, so nothing runs them '
            'unless somebody already knows they exist — which is how SCC48\'s '
            'isolation test sat idle for six weeks. Add each to the profile '
            'whose cost it matches in its twin\'s buildkit.yaml (`guards` for a '
            'fast transport-free check, the `harness` glob if it drives the '
            'companion app, a corpus driver name if it is a corpus file), or '
            'record an exemption with its reason:\n  ${orphans.join('\n  ')}',
      );
    });

    test('F-SCD142-4 (control): every profile the buckets are read from '
        'exists and selects files [2026-12-27]', () {
      for (final twin in _twins) {
        for (final p in [..._corpusProfiles, _harnessProfile]) {
          expect(
            matching(twin, driveGlobs(twin, p)),
            isNotEmpty,
            reason: '$twin/buildkit.yaml: the `$p` profile drives no file',
          );
        }
        expect(
          guardFiles(twin).length,
          greaterThanOrEqualTo(10),
          reason: '$twin/buildkit.yaml: the `guards` profile lists almost no '
              'file',
        );
        final missing = guardFiles(
          twin,
        ).where((f) => !testFilesIn(twin).contains(f)).toList();
        expect(
          missing,
          isEmpty,
          reason: '$twin/buildkit.yaml: the guards profile lists files that '
              'do not exist: $missing',
        );
      }
    });

    test('F-SCE152-1: every non-corpus test declares the bucket that actually '
        'reaches it [2026-09-22]', () {
      final wrong = <String>[];
      for (final twin in _twins) {
        for (final file in testFilesIn(twin)) {
          final measured = measuredBucket(twin, file);
          if (measured == 'corpus') continue; // its name is the bucket
          final declared = declaredBucket(twin, file);
          if (declared == null) {
            wrong.add(
              '$twin/test/$file: no `// RUNNER BUCKET:` line in its first '
              '$_bucketWindow lines (it is `$measured`)',
            );
          } else if (declared != measured) {
            wrong.add(
              '$twin/test/$file: declares `$declared`, the profiles say '
              '`$measured`',
            );
          }
        }
      }
      expect(
        wrong,
        isEmpty,
        reason:
            'A non-corpus test file says which profile runs it, on one of its '
            'first $_bucketWindow lines:\n\n'
            '    // RUNNER BUCKET: guard — the guards profile (buildkit.yaml)\n'
            '    // RUNNER BUCKET: web-build — the web-build profile '
            '(buildkit.yaml)\n'
            '    // RUNNER BUCKET: web-run — the web-run profile, in Chrome '
            '(buildkit.yaml)\n'
            '    // RUNNER BUCKET: harness — the harness profile, by its '
            '*_isolation_test.dart glob\n'
            '    // RUNNER BUCKET: exempt — <why nothing runs it>\n\n'
            'A corpus driver needs none: `flutter_base_07_test.dart` says it '
            'in its name. Fix the line, or fix the profile — the mismatch says '
            'which:\n  ${wrong.join('\n  ')}',
      );
    });

    test('F-SCD142-3: no exemption outlives its reason [2026-09-15]', () {
      final stale = <String>[];
      for (final file in _exempt.keys) {
        for (final twin in _twins) {
          if (!testFilesIn(twin).contains(file)) continue;
          if (measuredBucket(twin, file) != 'exempt') {
            stale.add('$twin/test/$file — exempt, but a profile now runs it');
          }
        }
      }
      final absent = _exempt.keys
          .where((f) => !_twins.any((t) => testFilesIn(t).contains(f)))
          .map((f) => '$f — exempt, but no twin has it any more')
          .toList();
      expect(
        [...stale, ...absent],
        isEmpty,
        reason:
            'Delete these exemptions; each names a situation that no longer '
            'holds:\n  ${[...stale, ...absent].join('\n  ')}',
      );
    });
  });

  group('SCE171: the AST twin\'s guards profile lists every pair guard', () {
    test('F-SCE171-1: the guards profile was read, pair guards among its '
        'files [2026-12-27]', () {
      final guards = guardFiles('.');
      expect(guards.length, greaterThanOrEqualTo(30));
      expect(
        guards.where((f) => coversSourceTwin('test/$f')).length,
        greaterThanOrEqualTo(12),
      );
    });

    test('F-SCE171-2: a test file of this twin whose subject covers the '
        'source twin is in this twin\'s guards profile [2026-12-27]', () {
      final guards = guardFiles('.');
      final hidden = [
        for (final file in testFilesIn('.'))
          if (!_exempt.containsKey(file) &&
              measuredBucket('.', file) == 'exempt' &&
              coversSourceTwin('test/$file'))
            file,
        for (final file in testFilesIn('.'))
          if (measuredBucket('.', file) == 'guard' &&
              !guards.contains(file) &&
              coversSourceTwin('test/$file'))
            file,
      ];
      expect(
        hidden,
        isEmpty,
        reason:
            'These checks cover the source twin (tom_d4rt_flutter) but are in '
            'no guards profile, so `testkit :test --profile guards` never runs '
            'them. List them under `guards: files:` in this twin\'s '
            'buildkit.yaml:\n  ${hidden.join('\n  ')}',
      );
    });

    test('F-SCE171-3: both twins have a guards profile, so one command runs '
        'both [2026-12-27]', () {
      for (final twin in _twins) {
        expect(
          testProfilesOf(twin).containsKey(_guardsProfile),
          isTrue,
          reason: '$twin/buildkit.yaml has no `guards` test profile: '
              '`testkit :test --profile guards` in tom_ai/d4rt would skip it',
        );
      }
    });
  });
}
