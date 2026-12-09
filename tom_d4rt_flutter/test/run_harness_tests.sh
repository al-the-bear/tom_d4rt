#!/usr/bin/env bash
# The HARNESS-level tests — the ones that drive the companion app but are not
# part of the corpus.
#
# WHY A FOURTH RUNNER (SCD142). `run_base_tests.sh` globs
# `test/flutter_base_*_test.dart` and `run_issue_analysis_tests.sh` adds
# `test/flutter_extended_*_test.dart`. SCC48's `framework_error_isolation_test`
# is deliberately named outside both, so that adding it could not shift the
# metrics tables every verification run is compared against. That was the right
# call for the baselines and the wrong outcome for the test: it was executed by
# nothing, and a regression test nobody runs is a comment.
#
# It is the only thing standing between the corpus and a silent return of
# cross-script error attribution — the reading that, on 2026-07-28, nearly had
# twelve independent script defects recorded as one harness bug, and would have
# made every cluster count in `interpreter_issues.md` an upper bound of unknown
# tightness. It is also unusually fragile to SDK drift: its offender probe needs
# Flutter's guard at `list_tile.dart:832` still to admit an opaque `tileColor`.
# F-SCC48-1 detects that and says so loudly — but only if something runs it.
#
# WHY NOT FOLD THESE INTO run_base_tests.sh. Harness tests assert about the
# HARNESS, not about interpreter behaviour. Mixing them into the base metrics
# would reintroduce exactly the baseline instability the naming avoided, and a
# verification entry would then be comparing two different things.
#
# WHY NOT run_guard_tests.sh EITHER. That script is for the fast, transport-free
# checks, and says so: it exists to answer in one second what the corpus answers
# in sixteen minutes. These tests drive one companion app over one local HTTP
# server, so they are serial-only by the same constraint as the corpus.
#
#     ./test/run_harness_tests.sh              # ID = <YYYYMMDD-HHMM>-harness
#     ./test/run_harness_tests.sh my-run-id    # explicit ID
#
# Output lands in `testlog/harnesslog_<ID>/`, matching the corpus runners:
# a `.log.txt`, a `.result.json` and a `metrics.txt` summary per file.
#
# metrics.txt opens with an ATTRIBUTION HEADER (SCD164) — `# `-prefixed
# lines naming the run id, its start time, this package, and every `tom_`
# package this package and its companion app resolved. The locks are
# gitignored, so without it a testlog folder cannot be matched to the
# interpreter that produced it.
#
# Add a test here when it needs the companion app and is not a corpus file.
# `scd142_runner_coverage_test.dart` fails if a test file ends up reachable from
# no runner at all, so a future harness test cannot repeat SCC48's outcome.

set -uo pipefail
# SCRIPT_DIR resolved BEFORE the cd — after it, `dirname "$0"` still names the
# original relative path and appending /test yields test/test.
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$(dirname "$0")/.."
PROJECT="$(basename "$PWD")"

# Matches the corpus runners: a cold companion-app start is slow enough that the
# old 80 s default reported healthy first files as IDLE-KILLED (SCD131).
IDLE_TIMEOUT="${IDLE_TIMEOUT:-300}"

ID="${1:-$(date +%Y%m%d-%H%M)-harness}"
OUT="testlog/harnesslog_${ID}"
mkdir -p "$OUT"

TIMEOUT_BIN=()
if command -v timeout >/dev/null 2>&1; then TIMEOUT_BIN=(timeout 900)
elif command -v gtimeout >/dev/null 2>&1; then TIMEOUT_BIN=(gtimeout 900); fi

# Globbed, not listed: a list is one more thing to forget, which is the defect
# this script exists to fix. `*_isolation_test.dart` is the naming convention for
# a harness-level test; `scd142_runner_coverage_test.dart` is what notices if a
# future one is named outside it.
FILES=()
for f in test/*_isolation_test.dart; do
  [ -e "$f" ] && FILES+=("$(basename "$f")")
done

if [ "${#FILES[@]}" -eq 0 ]; then
  echo "no harness tests matched test/*_isolation_test.dart" >&2
  exit 1
fi

echo "== ${PROJECT} :: harness-test run ${ID} =="
echo "== output: ${OUT} =="
: > "$OUT/metrics.txt"

# Resolve the companion app before the first file, for the same reason the
# corpus runners do: it is a separate package with its own gitignored lock, and
# the harness refuses to launch one out of step with this package.
APP_DIR="test/tom_d4rt_flutter_test_app"
# corpusenv1: a UTF-8 locale and `pod` on PATH for the app's CocoaPods, and a
# stop before the first file when its Pods are out of date and nothing can
# install them (from a non-login shell every file used to fail instead).
# shellcheck source=companion_app_env.sh
. "$SCRIPT_DIR/companion_app_env.sh"
companion_app_env_setup
companion_app_pods_check "$APP_DIR" | tee -a "$OUT/metrics.txt" || exit 1

echo "== resolving ${APP_DIR} =="
if ! pub_out="$(cd "$APP_DIR" && flutter pub get 2>&1)"; then
  echo "$pub_out"
  echo "companion app: flutter pub get failed in ${APP_DIR}" | tee -a "$OUT/metrics.txt"
  exit 1
fi

# Attribution header (SCD164). Both twins gitignore `pubspec.lock`, so the
# interpreter a run resolved appears in no diff and no commit — and a testlog
# folder was therefore a pass/skip/fail triple with no provenance. Written
# AFTER the app is resolved, so it records the versions the run actually used.
# `dart` may be absent on a machine that has only `flutter`; a run whose
# attribution failed is still a run worth having, so this never aborts.
if command -v dart >/dev/null 2>&1; then
  # SCE228: capture, then print AND append — the operator sees which
  # interpreter this run measures at its start, not after it ends. Not a bare
  # `| tee -a`: that reports tee's status, and the FAILED line would stop
  # appearing. stderr is deliberately not captured: it carries the SCE63
  # drift announcement, which is for the console and must stay out of the
  # header.
  if attribution="$(dart run test/run_attribution.dart "." "$APP_DIR" "$ID")"; then
    printf '%s\n' "$attribution" | tee -a "$OUT/metrics.txt"
  else
    echo "# attribution: FAILED — dart run test/run_attribution.dart exited non-zero" | tee -a "$OUT/metrics.txt"
  fi
else
  echo "# attribution: FAILED — no dart on PATH" | tee -a "$OUT/metrics.txt"
fi

status=0
for f in "${FILES[@]}"; do
  base="${f%.dart}"
  echo ""
  echo "---- ${f} ----"
  IDLE_TIMEOUT="$IDLE_TIMEOUT" "$SCRIPT_DIR/idle_timeout.sh" \
    "$IDLE_TIMEOUT" "${OUT}/${base}.log.txt" -- \
    "${TIMEOUT_BIN[@]+"${TIMEOUT_BIN[@]}"}" flutter test "test/${f}" \
    --timeout 65s \
    --file-reporter "json:${OUT}/${base}.result.json"
  rc=$?
  [ "$rc" -ne 0 ] && status=1
  summary="$(grep -oE '\+[0-9]+( ~[0-9]+)?( -[0-9]+)?' "${OUT}/${base}.log.txt" | tail -1)"
  note=""
  # SCE148: 124 means "a cap fired", and there are two — the idle watchdog and
  # `timeout 900`. Only the watchdog writes a marker, so its absence is what
  # identifies a wall-clock kill. Reporting one as IDLE-KILLED describes a run
  # that was producing output the whole time as a silent one, which sends the
  # next reader after the wrong failure.
  if [ "$rc" = "124" ]; then
    if grep -q '^== idle_timeout:' "${OUT}/${base}.log.txt" 2>/dev/null; then
      note=" (IDLE-KILLED after ${IDLE_TIMEOUT}s of no output)"
    else
      note=" (WALL-KILLED after the per-file wall-clock cap)"
    fi
  fi
  echo "${base}: exit=${rc} ${summary:-<no summary>}${note}" | tee -a "$OUT/metrics.txt"
done

echo ""
echo "== done. metrics: ${OUT}/metrics.txt =="
echo ""
echo "== re-run this exact ID (copy-paste; e.g. in the sibling project) =="
echo "./test/run_harness_tests.sh ${ID}"
exit "$status"
