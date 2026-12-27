#!/usr/bin/env bash
# The fast, transport-free guards — the ones that need no companion app, no
# HTTP server and no `concurrency: 1`.
#
# WHY A THIRD RUNNER (SCD108). `run_base_tests.sh` globs
# `flutter_base_*_test.dart` and `run_issue_analysis_tests.sh` adds
# `flutter_extended_*`, so a test matching neither is invoked by nothing. That
# was true of `sync_shared_user_bridges_test.dart` — the only check on the
# AST/non-AST user-bridge de-dup — for as long as it existed.
#
# Folding it into `run_base_tests.sh` was the obvious fix and is the wrong one.
# That suite is serial-only because it drives ONE companion app over ONE local
# HTTP server; chaining a millisecond file-I/O check onto it makes the cheap
# guard hostage to the expensive one, and answers in sixteen minutes a question
# that answers in one second. The independence is a feature. The invisibility
# was the bug, and the fix for invisibility is a hook (`.githooks/pre-commit` at
# the repo root), not a longer corpus run.
#
# So this script is the half a HUMAN invokes — it gives the fast checks a name
# and a home. The hook is the half that fires without being remembered. Neither
# replaces the other: a hook can be un-installed on a fresh clone (it needs one
# `git config core.hooksPath .githooks`), and on such a machine this script is
# what a reviewer runs by hand.
#
#     ./test/run_guard_tests.sh
#
# Add a check here when it is fast and needs no transport. Anything that needs
# the companion app belongs in the corpus runners instead. A check may live in
# another package — the second one does; what makes it belong here is its cost,
# not its address.

set -uo pipefail
cd "$(dirname "$0")/.."

status=0

# TWO KINDS OF CHECK. `run` is a check whose subject is THIS package alone.
# `pair` is one whose subject includes the source twin (tom_d4rt_flutter): the
# shared user bridges, both twins' drivers and runners, the duplicated
# registrations and test infrastructure, the repo-wide doc/ and pubspec rules.
#
# The pair checks live here, once, because two copies of a cross-twin check
# report identically on every run. The source twin's own runner calls this
# script with `--pair`, so "run the guards" covers the same pair checks from
# either side, with no second list of them to drift. Before this existed, a
# session working in tom_d4rt_flutter got 4 checks and no sign that 16 more
# covered the files it was editing.
#
# `scd142_runner_coverage_test.dart` (F-SCE171-*) fails when a check whose test
# file names a path into ../tom_d4rt_flutter is tagged `run`, and when the
# source twin's runner stops calling `--pair`.
mode=all
if [ "${1:-}" = "--pair" ]; then
  mode=pair
  echo "pair guards (live in tom_d4rt_flutter_ast; subject includes tom_d4rt_flutter):"
fi

check() {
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

run() {
  [ "$mode" = pair ] && return 0
  check "$@"
}

pair() {
  check "$@"
}

# The derived files of tom_d4rt_flutter: the shared user bridges and the runtime
# registrations, written from this twin's copies. `--check` is the same code path
# the test asserts, and is run directly so this script stays useful even when
# `dart test` cannot start (no pub get, a broken lock).
pair "user-bridge and registration sync (tool --check)" \
  dart run tool/sync_shared_user_bridges.dart --check

# The test that pins the PROPERTY rather than the tool's exit code — SCC37
# replaced a hand-written basename list with the intersection of the two
# directories, and this is what holds that.
# `flutter test`, not `dart test`: this is a Flutter package, and `package:test`
# reaches it only through `flutter_test`. It is still transport-free — the file
# does pure file I/O and needs no companion app.
pair "user-bridge and registration sync (test)" \
  flutter test test/sync_shared_user_bridges_test.dart

# SCD110: `doc/` holds no runner output — tracked tree, this machine's disk, the
# runner scripts, and the `.gitignore` ratchet. It lives in `tom_d4rt` because it
# is a REPO-wide invariant (the same reason `release_hygiene_test.dart` does),
# and it is run from here because this is the repo's only assembled set of fast
# guards. `dart test`, not `flutter test`: `tom_d4rt` is a plain Dart package.
pair "doc/ holds no runner output" \
  sh -c 'cd ../tom_d4rt && dart test test/scd110_doc_holds_no_runner_output_test.dart'

# SCD133: every bridged enum in the live registry resolves to itself. A
# registry-wide property test over the real `FlutterD4rt` environment — it
# needs no companion app because it asks what the registry RESOLVES TO, not
# what a script renders. Two seconds for 213 enums / 857 values; SCC46, the
# defect it pins, cost four corpus files of a sixteen-minute suite to find.
run "bridged enums resolve to themselves" \
  flutter test test/scd133_registry_enum_resolution_test.dart

# SCD195 — the collision check one layer above the stdlib. Registration-level,
# so it needs no companion app and belongs here rather than in the corpus.
run "no bridged name covers two native classes" \
  flutter test test/scd195_registry_collision_test.dart

# SCE210 — SCD175's class-shaped-binding rule over this package's registry
# rather than the stdlib's. Registration-level, like SCD195.
run "no class-shaped name bound to a value" \
  flutter test test/sce210_class_shaped_binding_test.dart

# Import-optimization step #20. In-process, no transport — and, until now,
# invoked by nothing: it matches neither corpus runner's glob. Same SCD108
# shape as the user-bridge check above.
run "bridge registration is pooled (step #20)" \
  flutter test test/registration_skip_test.dart

# ghissues20: the testplans in _agent_guidelines/ are generated by
# tool/testplan_report.dart; a committed plan that differs from its output, or
# a priority row naming a class the bridges do not register, fails here.
run "testplans are generated from the bridges and the corpus" \
  flutter test test/testplan_fresh_test.dart

# SCD142: four more in-process tests that were reachable from no runner. Each
# says in its own header that it does NOT spawn the companion app, which is what
# makes them belong here rather than in the corpus or harness runners.
run "bridges execute in-process" \
  flutter test test/bridge_execution_test.dart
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
run "import-optimization timings hold" \
  flutter test test/import_optimization_perf_test.dart
pair "companion app resolution is checked" \
  flutter test test/companion_app_resolution_test.dart
pair "hosted is the default resolution strategy" \
  flutter test test/scd66_resolution_strategy_test.dart
run "the package's own smoke test" \
  flutter test test/tom_d4rt_flutter_ast_test.dart

# SCD142: every test file is reachable from SOME runner. SCC48 named its
# isolation test outside the corpus globs on purpose and it was then executed by
# nothing for six weeks — this is what notices the next one.
pair "every test file is reachable from a runner" \
  flutter test test/scd142_runner_coverage_test.dart

# SCD141: the two twins execute ONE script corpus, and it lives in this package.
# `tom_d4rt_flutter` has none of its own — its `send_test_runner.dart` points at
# `send_ast_via_http_scripts/` here. A missing path is already loud (the sibling
# suite fails at run time); a SECOND, forked corpus is the silent case, and SCC47
# nearly created one by hand. Pure file I/O.
pair "the twins share one script corpus" \
  flutter test test/scd141_shared_corpus_test.dart

# SCD140: every `skip:` in BOTH twins' corpus drivers states a mechanism and
# names evidence a reader can check. A skip is a claim that the interpreter
# cannot be measured here, and twice that claim has been false — SCC47 found one
# asserting a bridge behaviour that does not exist, SCD139 another claiming a
# capability gap that was really a permission gate. Neither named evidence, and
# that is the part a test can check. Pure file I/O over both `test/` dirs.
pair "corpus skips state a mechanism and cite evidence" \
  flutter test test/scd140_skip_hygiene_test.dart

# SCD164: every runner that writes metrics.txt attributes it. Both twins
# gitignore `pubspec.lock`, so without the header a testlog folder is a
# pass/skip/fail triple that cannot be matched to the interpreter that produced
# it. The census is globbed from disk and covers `.ps1` as well as `.sh` — a
# `.ps1` left behind is how this corpus once wrote to `doc/` on Windows and
# `testlog/` everywhere else. Pure file I/O over both `test/` dirs.
pair "corpus runs record the interpreter they resolved" \
  flutter test test/scd164_run_attribution_test.dart

# The cluster log is a status register, and these keep it honest: the header
# table is DERIVED from the section markers (ISSUES-1/2), no corpus numbers
# live in the header (ISSUES-3), the recorded interpreter pair still describes
# this machine (SCD65), and every open cluster is rated by what the defect can
# REACH rather than by how many consumers currently trip over it
# (ISSUES-4/5/6). Pure file I/O — no companion app.
pair "cluster log is derived, dated and blast-radius rated" \
  flutter test test/interpreter_issues_doc_test.dart

# SCE158: the generator issues log carries a state per entry and its header
# register is derived from them. Same failure the cluster log had before its
# header was derived, at twelve times the size — 36 written-out analyses and no
# way to tell which were still outstanding. Pure file I/O, no transport.
run "generator issues log is a derived register" \
  flutter test test/sce158_generator_issues_doc_test.dart

# SCE159: the open-issues doc rates every open entry by blast radius and derives
# its header register from the entries — including the red set and the
# open-but-green set, which is the one cross-check the cluster log has no
# equivalent of. Pure file I/O; it deliberately does not RUN the reproduction
# suite, whose red is correct by design.
run "open-issues doc is rated and derived" \
  flutter test test/sce159_open_issues_doc_test.dart

# SCE164: the twins' hand-duplicated proxy registries agree, every proxy exposes
# its interpreted instance, and the two bases measured-and-withheld stay
# unregistered. Pure file I/O over both registration files.
pair "proxy registries agree across the twins" \
  flutter test test/sce164_proxy_registry_parity_test.dart

# ghissues44: every copy of idle_timeout.sh (both twins and the demo app) gives
# its command a temp folder of its own and removes it, after a normal exit, an
# idle kill or its own termination - the companion app's `flutter run`, killed
# by the harness, leaves 570-614 MB behind per test file otherwise. Fixture
# commands only; no companion app.
pair "the watchdog removes its command's temp folder" \
  flutter test test/ghissues44_idle_timeout_temp_test.dart

# SCE167: all 41 corpus drivers in BOTH twins ask one helper what a pass is, and
# the gating flip is keyed to the floor that makes it free. Pure file I/O.
pair "one definition of a passing corpus script" \
  flutter test test/sce167_pass_verdict_convention_test.dart

# SCE13: the harness's bridge step stays visible, content-decided and
# uncommitted. Source-shape only, and deliberately so — the property it stands
# for ("a fresh package is left untouched") needs a ~45 s generation to observe,
# which is exactly the cost this runner exists to keep out of the cheap set.
run "bridge step is streamed and content-decided" \
  flutter test test/sce13_bridge_gate_test.dart

# SCE14: both twins kill the app as a process TREE, wait for the build database
# before retrying, and report both attempts. Repo-wide (it reads the sibling's
# runner too) and source-shape only — the behaviour needs a ~3 min cold platform
# build to observe, which is exactly the cost this runner keeps out.
pair "launch retry leaves no orphaned build" \
  flutter test test/sce14_launch_retry_test.dart

# SCE172: the harness's flutter/dart lookup, pinned to the `where` output
# measured on legiondary01. Pure; its Windows branch otherwise runs only there.
run "tool lookup picks a runnable file on Windows" \
  flutter test test/tool_resolution_test.dart

# SCE251: the pre-publish pass starts `flutter` with a shell on Windows, where
# it is flutter.bat and cannot be launched without one. Source-shape only.
run "pre-publish pass can launch flutter on Windows" \
  flutter test test/sce251_windows_launch_test.dart

# SCE173: the framework-error inventory tool parses the harness's output, and
# BOTH twins' harness still prints the format it reads. Pure file I/O.
pair "framework-error inventory reads the harness format" \
  flutter test test/framework_error_inventory_test.dart

# SCE177: private SDK types still reach their STDLIB bridge with the Flutter
# bridges in the nearer scope frame (a suffix match there would take them).
run "stdlib types route to the stdlib under Flutter scope" \
  flutter test test/sce177_stdlib_routing_under_flutter_test.dart

# SCE170: every non-driver file both twins carry in test/ is classified, the
# derivable ones agree as CODE modulo the twin parameters, and none carries the
# other twin's parameter. Repo-wide (it reads the sibling's test/). Pure file I/O.
pair "shared test infrastructure agrees across the twins" \
  flutter test test/sce170_twin_test_infrastructure_test.dart

# SCE191: every test here that reads a sibling tree calls `requirePackage`, so
# a hand-copy into the other twin aborts instead of measuring itself. Reads only
# this package's own test/ — pure file I/O.
run "sibling-tree guards declare where they must run" \
  flutter test test/sce191_structural_guard_anchoring_test.dart

# SCE199: the tool that turns a run header into Verification-runs rows.
run "verification rows derive from the run header" \
  flutter test test/sce199_verification_row_test.dart

# SCE201: the overview's structural bridge counts match both twins' trees.
pair "overview bridge counts match both twins" \
  flutter test test/sce201_overview_structural_counts_test.dart

if [ "$mode" = pair ]; then
  scope="pair guards"
else
  scope="guards"
fi
if [ "$status" -eq 0 ]; then
  echo "all $scope passed"
else
  echo "one or more $scope FAILED" >&2
fi
exit "$status"
