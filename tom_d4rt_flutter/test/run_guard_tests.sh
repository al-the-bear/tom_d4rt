#!/usr/bin/env bash
# The fast, transport-free guards for this twin — the ones that need no
# companion app, no HTTP server and no `concurrency: 1`.
#
# WHY THIS EXISTS (SCD108, applied to the source twin). `run_base_tests.sh`
# globs `flutter_base_*_test.dart` and `run_issue_analysis_tests.sh` adds
# `flutter_extended_*`, so a test matching neither is invoked by nothing. The
# AST twin grew `test/run_guard_tests.sh` when that bit it; this package kept
# the same hole. Three files sat here reachable only by someone naming them:
# `registration_skip_test.dart`, `mapped_iterable_resolution_test.dart`, and
# then SCD133's registry guard.
#
# Folding them into `run_base_tests.sh` is the obvious fix and the wrong one.
# That suite is serial-only because it drives ONE companion app over ONE local
# HTTP server; chaining a two-second in-process check onto it makes the cheap
# guard hostage to the expensive one, and answers in sixteen minutes a question
# that answers in two seconds.
#
#     ./test/run_guard_tests.sh
#
# Add a check here when it is fast and needs no transport. Anything that needs
# the companion app belongs in the corpus runners instead.
#
# NOT here, deliberately: `interpreter_generator_open_issues_test.dart` is
# EXPECTED to fail — it reproduces known-open defects, and a red result there
# is its correct output, not a regression.
#
# The sync check of the files DERIVED from the AST twin (the shared user bridges
# and `lib/src/d4rt_runtime_registrations.dart`) is not listed here: the tool,
# `tool/sync_shared_user_bridges.dart`, lives in the AST twin, and its `--check`
# runs below through that runner's `--pair` mode.

set -uo pipefail
cd "$(dirname "$0")/.."

status=0

run() {
  local label="$1"; shift
  printf '%s ... ' "$label"
  if out=$("$@" 2>&1); then
    echo "ok"
  else
    echo "FAILED"
    printf '%s\n' "$out" | sed 's/^/    /'
    status=1
  fi
}

# SCD133: every bridged enum in the live registry resolves to itself. A
# registry-wide property test over the real `FlutterD4rt` environment —
# it needs no companion app because it asks what the registry RESOLVES TO, not
# what a script renders. Two seconds for 151 enums / 589 values; SCC46, the
# defect it pins, cost four corpus files of a sixteen-minute suite to find.
run "bridged enums resolve to themselves" \
  flutter test test/scd133_registry_enum_resolution_test.dart

# SCD195 — the collision check one layer above the stdlib. Registration-level,
# so it needs no companion app and belongs here rather than in the corpus.
run "no bridged name covers two native classes" \
  flutter test test/scd195_registry_collision_test.dart

# Import-optimization step #19 — the pooled-registration skip path.
run "bridge registration is pooled (step #19)" \
  flutter test test/registration_skip_test.dart

# Precise `nativeNames` match in an enclosing frame must beat a fuzzy
# name-prefix match in a nearer one — the `MappedListIterable` → `Map`
# regression that broke `List.map(...).toList()`.
run "precise bridge match beats fuzzy prefix" \
  flutter test test/mapped_iterable_resolution_test.dart
# ghissues25: script DiagnosticableTree / Diagnosticable classes run their
# inherited members on the hand-written proxies, in-process.
run "script Diagnosticable classes run on their proxy" \
  flutter test test/ghissues25_diagnosticable_proxy_test.dart
# ghissues45: a script override's `super.m()` on a hand-written receiver proxy
# (CustomPainter, SingleChildLayoutDelegate, the Diagnosticable proxies) runs
# the native member once, in-process.
run "super.m() on a hand-written receiver runs once" \
  flutter test test/ghissues35_hand_written_receiver_test.dart
# ghissues38: a proxied override returning a script list hands native code
# the declared List<E>, in-process (skips until the proxies are regenerated
# by tom_d4rt_generator 1.62.0).
run "a proxied override's list reaches native code typed" \
  flutter test test/ghissues38_proxy_list_return_test.dart
# ghfeatures2: a bridged name the script did not import does not resolve
# (material.dart does not offer cupertino classes), in-process.
run "an unimported bridged name stays undefined" \
  flutter test test/ghfeatures2_sub_package_barrel_test.dart
# ghissues42: the hand-written name-keyed dispatch reads `T?` and `T<U>` type
# arguments, in-process (skips below tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0).
run "name-keyed dispatch reads nullable and nested type arguments" \
  flutter test test/ghissues42_type_arg_names_test.dart
# cbtimer1: a bridged void callback leaves no timer pending after the tree is
# disposed, and no committed bridge appends a timer to a void callback.
run "bridged void callbacks leave no timer pending" \
  flutter test test/cbtimer1_bridged_callback_no_pending_timer_test.dart
# addtestext5: the hand-written delegate and clipper proxies unwrap a
# script-built return value (a BridgedInstance under tom_d4rt), in-process.
run "a script delegate's and clipper's values reach native code" \
  flutter test test/addtestext5_proxy_value_unwrap_test.dart
# addtestext32: the hand-written RouterDelegate proxy forwards a script's
# currentConfiguration, setInitialRoutePath and setRestoredRoutePath, in-process.
run "a script RouterDelegate's overrides reach native code" \
  flutter test test/addtestext32_router_delegate_proxy_forwarding_test.dart
# relaxsize1: no generated bridge file above 50 MB (GitHub refuses a push
# with a file above 100 MB). File sizes only.
run "no bridge file above the GitHub size budget" \
  flutter test test/relaxsize1_bridge_file_size_test.dart
# bridges_fresh: the committed bridges are what the generator writes from
# buildkit.yaml (regenerates into a scratch tree; a minute or two).
run "the committed bridges match the generator" \
  flutter test test/bridges_fresh_test.dart

# SCD142: the harness-level tests live behind ./test/run_harness_tests.sh (they
# drive the companion app, so they are serial and belong nowhere near this
# script). The coverage guard that checks every file is reachable from SOME
# runner covers BOTH twins and lives in tom_d4rt_flutter_ast, for the same
# reason the user-bridge de-dup does — one copy reporting on the pair.
#
# SCD164 is in the same position: the guard that every runner writing
# metrics.txt also writes the attribution header inspects THIS twin's scripts
# too, and lives once, as
# tom_d4rt_flutter_ast/test/scd164_run_attribution_test.dart. The helper it
# checks, test/run_attribution.dart, IS duplicated here and must stay
# byte-identical to the AST twin's copy.

# SCE14 is in the same position. The guard that both twins kill the companion
# app as a process TREE — rather than SIGKILLing the `flutter run` wrapper and
# leaving the xcodebuild it spawned holding the build database — reads THIS
# twin's send_test_runner.dart too, and lives once as
# tom_d4rt_flutter_ast/test/sce14_launch_retry_test.dart. The code it checks is
# duplicated here by hand, like the rest of the harness.
# The PAIR guards: the checks whose subject includes this package — its
# user-bridge copies, its drivers and runners, its derived registrations and
# test infrastructure — but which live once, in the AST twin, because a second
# copy would report identically on every run. Calling that runner's `--pair`
# mode means this script covers them too, and reads its list from the one place
# it is maintained. SCE171: before this, "run the guards" here meant four checks
# and no sign that the rest existed.
echo
if ! ../tom_d4rt_flutter_ast/test/run_guard_tests.sh --pair; then
  status=1
fi

if [ "$status" -eq 0 ]; then
  echo "all guards passed"
else
  echo "one or more guards FAILED" >&2
fi
exit "$status"
