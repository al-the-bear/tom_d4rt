// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
//
// The committed `lib/src/bridges/*.b.dart` must match what the generator
// produces from this package's own `buildkit.yaml` - the bridges of
// `package:material_ui`, `package:cupertino_ui` and the other framework
// libraries.
//
// Nothing regenerates them during the tests: the corpus runners do, and only
// when they run, and `D4RT_SKIP_BRIDGE_REGEN=1` turns even that off. Without
// this check a generator upgrade, a Flutter upgrade or a `buildkit.yaml`
// change not followed by a regeneration leaves the guards green and tests
// stale generated code. The check regenerates into a scratch tree under
// `.dart_tool/` and never writes to the package.
//
// When it fails: run `dart run tool/regenerate_bridges.dart` in this package
// and commit what it changes.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  test('BRIDGE-FRESH-01: the committed bridges match the generator '
      '[2026-12-25] (PASS)', () async {
    final freshness = await checkBridgeFreshness(Directory.current.path);
    expect(freshness.errors, isEmpty, reason: 'generation failed');
    expect(
      freshness.checked,
      isNotEmpty,
      reason: 'the generator produced nothing, so nothing was compared',
    );
    expect(
      freshness.stale,
      isEmpty,
      reason:
          'regenerate with `dart run tool/regenerate_bridges.dart` and '
          'commit:\n  ${freshness.stale.join('\n  ')}',
    );
    // A generated file no run writes any more is invisible to the comparison
    // above, which only looks at what a run produces.
    expect(
      freshness.orphanScanSkipped,
      isNull,
      reason: 'the orphan scan did not run, so its result means nothing',
    );
    expect(
      freshness.orphaned,
      isEmpty,
      reason:
          'committed generated files that no run writes; the generator never '
          'deletes them, decide and remove by hand:\n  '
          '${freshness.orphaned.join('\n  ')}',
    );
  }, timeout: const Timeout(Duration(minutes: 15)));
}
