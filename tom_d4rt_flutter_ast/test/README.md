# D4rt Flutter bridge corpus — running the tests

> **Attribution.** The `tom_d4rt` project is an extended clone of the original
> d4rt project by Moustapha Kodjo Amadou, initially published in 2025. The
> complete interpreter is based on his idea.

This folder holds the D4rt Flutter bridge test corpus. The corpus is split into
`flutter_base_NN_test.dart` and `flutter_extended_NN_test.dart` files (~50 tests
each). Each test sends a D4rt script to a **freshly-spawned companion app** over
a **local HTTP server** and asserts on the rendered result; every file launches
and tears down its own app. Helper scripts run the corpus reproducibly:

- `run_issue_analysis_tests.sh` / `.ps1` — the **full** corpus (base + extended)
- `run_base_tests.sh` / `.ps1` — the **base** subset only (fast regression gate)

The `.sh` variants are macOS / Linux (bash); the `.ps1` variants are Windows
(PowerShell / pwsh). Each globs its file list in numeric order, so adding or
regenerating split files needs no script edit.

**Reading a run's framework errors.** A script can raise framework errors and
still pass, so a run folder holds counts nobody sees unless they look. The
TOTALS are in `metrics.txt`: the base and sweep runners close it with a
trailer of lines starting `##` (SCE247) giving the run's framework-error total and
its refused callbacks — `type 'X' is not a subtype of type 'Y' of 'p'`, the
GEN-125 family — broken down by signature. That trailer is the number a
callback-binding fix moves, because a refused callback does not fail its
script and pass / skip / fail cannot see it. The per-script counts are in each
`*.log.txt`:

```bash
dart run tool/framework_error_inventory.dart testlog/<run>
dart run tool/framework_error_inventory.dart testlog/<run> --order run
```

It prints one line per script that raised any, most first (or in run order),
then the error texts grouped by signature with numbers normalised, and a total.
Run order is the accumulation check the cluster-entry template asks for: a
leaking cause grows along the run, independent defects do not. The tool reads only `dart:io`, so it runs on every fleet host, and the source twin invokes this copy by path.

A **harness** runner covers the tests that drive the companion app but are not
corpus files:

- `run_harness_tests.sh` / `.ps1` — globs `test/*_isolation_test.dart`, writes
  to `testlog/harnesslog_<ID>/` like the corpus runners, and is serial for the
  same reason they are: one app, one local HTTP server. The `.ps1` runs on
  Windows: measured on legiondary01 on 2026-09-25, `exit=0 +4` in both twins,
  with the same three output files as the `.sh`. The bridge freshness gate the
  harness runs first needs no `D4RT_SKIP_BRIDGE_REGEN` on Windows: measured on
  legiondary01 on 2026-10-03 at tom_d4rt_generator 1.51.0, all 18 generated
  files fresh.

It is separate from the corpus runners on purpose, and that was SCC48's original
call: `framework_error_isolation_test.dart` is named outside the
`flutter_base_*` / `flutter_extended_*` globs so that adding it could not shift
the metrics tables every verification run is compared against. Right for the
baselines — and it then left the test executed by nothing for six weeks, which is
the gap SCD142 closes. It is also separate from `run_guard_tests.sh`, which is
for transport-FREE checks; a test that needs the app cannot answer in a second.

A third runner is **not** part of the corpus and answers in seconds:

- `run_guard_tests.sh` / `run_guard_tests.ps1` — the fast, transport-free guards (no companion app, no
  HTTP server, no `concurrency: 1`): the AST/non-AST user-bridge de-dup, the
  `doc/`-holds-no-runner-output check, the pooled-registration skip path, and
  SCD133's registry-wide bridged-enum resolution guard.
  The `.ps1` is the Windows flavour (SCE198): same checks, same order, same
  `--pair` mode, verified on legiondary01, and held to the `.sh` by scd142's
  F-SCE197-1.

Each check here is tagged `run` (its subject is this package alone) or `pair`
(its subject includes `tom_d4rt_flutter` too). `tom_d4rt_flutter` has its own
`run_guard_tests.sh` for its per-twin checks, which then calls this one with
`--pair`, so running the guards from either twin covers everything that guards
that twin. A `pair` check lives here once; a second copy would report
identically on every run. `scd142_runner_coverage_test.dart` fails when a check
that reads the source twin is tagged `run`, and when the source twin's runner
stops calling `--pair`.

It is separate on purpose (SCD108). A test matching neither corpus glob is
invoked by nothing, which is how `text_user_bridge.dart` stayed duplicated and
unguarded in both twins for months — but folding a one-second file check into a
sixteen-minute serial suite answers at the wrong cadence and makes the cheap
guard hostage to the expensive one. Enforcement lives in
`.githooks/pre-commit` at the repo root, which refuses a commit that drifts the
twins apart; run `git config core.hooksPath .githooks` once per machine to
enable it. This script is what a human runs on a clone where nobody has.

## Usage

```bash
# macOS / Linux — from anywhere; the script cd's to the project root itself.
./test/run_issue_analysis_tests.sh                 # ID = <YYYYMMDD-HHMM>-issue-analysis
./test/run_issue_analysis_tests.sh 20260604-1035-issue-analysis   # explicit ID
```

```powershell
# Windows
./test/run_issue_analysis_tests.ps1
./test/run_issue_analysis_tests.ps1 -Id 20260604-1035-issue-analysis
```

Each run writes, per test file `<base>`, into a folder under `testlog/`:

| Runner | Output folder |
| --- | --- |
| `run_base_tests.{sh,ps1}` | `testlog/basetestlog_<ID>/` |
| `run_issue_analysis_tests.{sh,ps1}` | `testlog/testlog_<ID>/` |

| File | Contents |
| --- | --- |
| `<base>.result.json` | Machine-readable results (`flutter test --file-reporter json`) — includes per-test timing **metrics**. |
| `<base>.log.txt` | Full stdout, including Flutter framework output (overflow errors, assertion banners, transport errors) that does **not** necessarily fail a test. |
| `metrics.txt` | An ATTRIBUTION HEADER, then one line per file: exit code + the `+passed ~skipped -failed` summary, then the framework-error trailer (SCE247). |

### The attribution header

Every runner writes a header of lines starting `#` at the top of `metrics.txt`, after
the companion app is resolved and before the first test file, and **prints the
same header to the console** at that moment — so a sixteen-minute sweep says
which interpreter it measures at its start, not in a gitignored file after it
ends:

```text
# run: 20260915-1200-base
# started: 2026-09-15T12:00:00
# package: tom_d4rt_flutter_ast 0.5.2
# app: test/tom_d4rt_flutter_ast_app
# resolved: tom_d4rt 1.77.0 (hosted)
# resolved: tom_d4rt_ast 0.65.0 (hosted)
# resolved: tom_d4rt_generator 1.26.0 (hosted)
...
# app-resolved: tom_d4rt_ast 0.65.0 (hosted)
# app-resolved: tom_d4rt_flutter_ast 0.5.2 (path)
# tree: tom_d4rt resolved 1.77.0, tree 1.138.0 — TREE AHEAD — this run measures the published copy, not the tree
# tree: tom_ast_model resolved 0.2.2, tree 0.2.2 — in step
```

**Why it exists.** Both twins gitignore `pubspec.lock`, so the interpreter a run
resolved is machine-local and appears in no diff, no review and no commit.
Without the header a `testlog/` folder is a pass/skip/fail triple with no
provenance: two fleet hosts can run the same corpus against different published
interpreters and produce two incomparable result sets that look identical in
shape, and a folder kept across a `pub upgrade` silently changes meaning. The
`Verification runs` table in `doc/interpreter_issues.md` is now a transcription
of a measured value rather than a hand-recalled one.

**Every hosted `tom_` package is recorded, not a chosen three.** Naming just
`tom_d4rt` / `tom_d4rt_ast` / `tom_d4rt_generator` — what the table happens to
carry today — is the failure mode this repo keeps re-finding: the next package
that matters presents as one the record quietly does not mention. The app's
entry for its own twin is recorded too, whatever it is called, because a `path`
source is what says the app is wired to this working tree.

**A lock that is missing or holds nothing is NAMED** (`NONE — ...`), so "asked
and found none" is distinguishable from "never asked". So is a failed
attribution (`# attribution: FAILED — ...`): it never aborts the run, because a
run whose attribution failed is still a run worth having.

**How far behind the tree, not just what was resolved.** The `tree:` lines
compare each hosted `tom_` resolution against the sibling working tree beside
this package. exec guards the same exposure by FAILING — `F-SCC80-3` in
`tom_d4rt_exec/test/conformance_drift_test.dart` refuses a run that would
certify an interpreter nobody is editing. **That does not port, and copying it
here would have been wrong.** The twins resolve from pub.dev *deliberately*, so
their corpora certify what a consumer actually gets; a gate would refuse every
legitimate run and be switched off within a week. What was missing was not a
gate but the number, which the `Verification runs` table previously carried
from memory.

**Equal versions are still compared, byte for byte.** A sibling whose
`pubspec.yaml` says 0.1.7 while the published 0.1.7 holds different bytes is a
package edited without a bump, and it reads as in step to every version-based
check in the repo. That case reports `SAME VERSION, N FILE(S) DIFFER`. Where
the package config does not name the resolved copy the verdict is
`NOT COMPARED` — unknown, which is announced, because unknown is not in step.

**Drift is announced on stderr**, so a sweep says out loud which interpreter it
is about to certify. Every runner redirects only the attribution program's
*stdout* into `metrics.txt` — captured, then printed and appended, rather
than piped through `tee`, whose exit status would hide a failed attribution —
so stderr reaches the console of all twelve and the header in the file stays
byte-for-byte what the table is read from. (The `.ps1` runners used to merge
stderr into the header with `2>&1`; SCE228 removed it.)

**The profiling workflow attributes its session too.** `start_test_profiler.sh`
prints the header after resolving the app and before launching it, and writes
it as the first lines of `testlog/profiling/start_<ts>.log`, which is that
session's record. It writes no `metrics.txt`: a manual profiling session is
never cited as a verification run. A run whose resolutions are all in step prints
nothing — a banner that appears every time is one nobody reads by the third.

`test/scd164_run_attribution_test.dart` fails if any runner in either twin
writes `metrics.txt` without attributing it, or attributes it without printing
the header (`F-SCE228-1`), or if the profiler launcher stops attributing its
session (`F-SCE228-2`) — globbed from disk, `.sh` and
`.ps1` alike, since a `.ps1` left behind is exactly how this corpus once ended
up writing to `doc/` on Windows and `testlog/` everywhere else.

### Everything goes to `testlog/`, and `testlog/` is gitignored

There is **no base-vs-sweep split**: all four runners, on both platforms, write
under `testlog/`, which `.gitignore` ignores wholesale. Test artifacts are never
versioned — a committed one is a photograph of one machine's build that nothing
updates, so a later reader cannot tell it from a current one. `doc/` is
hand-authored only; nothing a runner writes belongs there.

**Do not "tidy" a runner back to `doc/`.** That is not hypothetical: the
`doc/` → `testlog/` decision was made on 2026-06-24 and applied in `1a4250154`
to the two `.sh` issue-analysis runners *only*. The two `.ps1` twins and both
`run_base_tests` scripts were missed and kept writing to `doc/` — so the same
command produced a gitignored folder on macOS/Linux and a **tracked** one on
Windows, and a contributor following this README on Windows would find ~41
result-JSON and log files staged for commit. It actually happened, and it was
not caught for a month: **104 machine-generated files across four `doc/` run
folders** in this project and its siblings reached the repository before being
untracked (`git rm --cached`, left on disk — they are still valid local results,
just not versioned).

**There is no `doc/`-shaped ignore rule, and adding one is the wrong instinct.**
Three of them accumulated — `**/doc/basetestlog_*/`, `**/doc/testlog_*/`,
`**/doc/extlog_*/` — one added each time somebody found a run folder already
committed under a name the previous rules did not cover. None of them could
catch the *next* name, which is the only occurrence that matters, and each one
falsified the comment directly above it claiming `doc/` carries no test
artifacts. Worse, ignoring a path does nothing to a file git already tracks, so
for three months the rules kept the violation quiet rather than ending it.

All three are gone. Two shape-based checks replaced them, and between them they
cover the three moments the mistake can be made:

| Check | Fires when | Covers |
| --- | --- | --- |
| `.githooks/pre-commit` | you stage it | the staged paths, before anything is authored |
| `tom_d4rt/test/scd110_doc_holds_no_runner_output_test.dart` | you run the guards | the tracked tree, this machine's disk, the runner scripts, and `.gitignore` itself |

Both match on the *shape* of a path — a `*log_*` run folder, a `.result.json`,
a `.log.txt`, a `.console.log`, a `metrics.txt`, a testkit baseline — so a
fourth folder name is caught on its first appearance. Run them together with
`./test/run_guard_tests.sh`. If one goes red on your machine, move the folder
into `testlog/`; do not add a rule to hide it.

If you write an analysis document about a run, do not leave it in the run
folder. Raw results are machine output and stay uncommitted in `testlog/`; a
document a **person** wrote is the one thing in that folder worth keeping, and
it belongs in `doc/` under a name that survives the run it came from. The
2026-06-24 analysis was preserved that way, as `doc/issue_analysis_20260624.md`;
the raw metrics it was written from are no longer tracked, which is the same
convention every historical entry in `doc/interpreter_issues.md` follows.

**Every test file is reachable from some runner, and that is checked.** Three
times a test has ended up invoked by nothing — the user-bridge de-dup (SCD108),
SCC48's isolation test (SCD142), and three more found at once in the sibling twin
(SCD133). `scd142_runner_coverage_test.dart` asserts it over BOTH twins: a
`*_test.dart` must match a corpus glob, match the harness convention, or be named
by some `run_*.sh` — or carry a recorded exemption, of which there are exactly
two (`interpreter_generator_open_issues_test.dart`, which is EXPECTED to fail, and
`suspicious_rewrite_test.dart`, a ~16-minute corpus audit invoked directly). The
guard fails when an exemption stops being needed, so one cannot quietly outlive
its reason.

## The two twins execute ONE script corpus, owned by the AST twin

`tom_d4rt_flutter` has **no script corpus of its own.** Its
`test/send_test_runner.dart` sets

```dart
static const String scriptsPath =
    '../tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts';
```

so both suites execute the same **2 085** scripts, out of the AST twin's tree.
Measured 2026-09-15. The fact was recorded only in that constant's doc comment,
where you find it after you already know to look.

Two consequences worth having before you need them:

- **A script fix lands on both twins from one edit.** Do not mirror it. SCC47
  nearly hand-copied a script change into
  `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app/test/send_via_http_scripts/`
  — a path that does not exist — and found out only because
  `git diff --no-index` failed on it.
- **Byte-identical RESULT LINES between the twins are the EXPECTED outcome**,
  not evidence that one run was accidentally reused. Same scripts, and the
  per-file `exit=` / `+N ~M -K` summary carries no timings. SCC46 saw it and had
  to reason it out from scratch. What legitimately differs is the interpreter,
  so a *divergent* line is the interesting one.

  The two files are no longer byte-identical as a whole, and that is the point:
  since SCD164 each opens with an **attribution header** naming the package and
  the versions it resolved, which differ by construction. Compare the result
  lines; read the headers to know whether the comparison is meaningful at all.

### What IS duplicated, measured rather than assumed

"Only the driver files need mirroring" is the natural guess and it is wrong.
Measured 2026-09-15, after normalising the `tom_d4rt_ast`→`tom_d4rt` /
`runtime.dart`→`d4rt.dart` rewrite:

| | AST twin | source twin | in both | differ |
| --- | ---: | ---: | ---: | ---: |
| `test/` | 2 307 | 249 | 59 | **45** |
| `lib/` | 27 | 27 | 24 | **20** |

Of the 45 differing files under `test/`, **31 are `flutter_*_test.dart` drivers
and 14 are not**: both `README.md`s, every runner script (`run_base_tests`,
`run_issue_analysis_tests`, `run_guard_tests`, the profilers, `idle_timeout`),
`send_test_runner.dart`, and the in-process guards `registration_skip_test.dart`,
`scd133_registry_enum_resolution_test.dart`, `suspicious_rewrite_test.dart`.

Under `lib/`, 18 of the 20 are generated `*.b.dart` bridges — regenerated per
twin, never hand-edited. The other two are hand-written and the important ones:
`src/d4rt_runtime_registrations.dart` (~198 KB of interface proxies) and the
user bridges. Both are written once, in `tom_d4rt_flutter_ast`, and
`tom_d4rt_flutter`'s copies are derived from them and guarded
(`tool/sync_shared_user_bridges.dart` with `--check`, a test, both twins'
`run_guard_tests.sh` and a pre-commit hook).

So the rule of thumb: **scripts are shared, bridges are generated per twin, the
registrations and user bridges are derived from the AST twin, everything else
is duplicated by hand.**

## ⚠️ Read all three numbers — a rising skip count is a regression

A runner prints `+45 ~1 -2`: **pass, skip, fail**. Only `-N` is habitually read
as bad, and that is the hole SCD140 closes.

On 2026-07-28 `flutter_extended_23` went from `+44 ~1 -1` to `+44 ~2`. It was
recorded beside genuine recoveries, annotated "not a pass", and left. The pass
count had not moved: a visible FAILURE had become an invisible SKIP. That is a
regression in measurement, not a repair, and it sat unexamined for six weeks in
a file whose test group is named "Tests with workarounds reverted retest".

**`+44 ~2` and `+44 ~1 -1` describe the same amount of working software. Only
one of them tells you so.** So compare a run against its baseline on all three:

| change | reading |
| --- | --- |
| fail rises | regression — the usual one |
| **skip rises, pass unchanged** | **regression. A test stopped being measured.** Record it under a `**Rising skip:**` field in the verification entry, naming the file |
| skip rises, pass rises by the same amount | a test moved between files, or a driver was split. Say which |
| skip falls, pass rises | a skip was audited and became a measured test (SCD139) — worth calling out |
| skip falls, fail rises | a masker was removed and the truth is red. Better than a skip, and it needs a cluster entry |

`SCE168` in `interpreter_issues_doc_test.dart` reads the before/after tables
under `## Verification runs` in `tom_d4rt_flutter_ast/doc/interpreter_issues.md`
and fails when a recorded row breaks that second line without the entry saying
so. The rule had been written down in four places and enforced in none of them.

**Every `skip:` in a driver file must state the MECHANISM that makes the
condition unobservable to the interpreter, and name its evidence** — a commit, a
source location, or a reproduction. "Platform-dependent API" is not a mechanism:
a script can guard a platform-dependent API and still be measured, and two of
the three surviving skips were justified that way until SCD139 re-measured them.
`scd140_skip_hygiene_test.dart` enforces the shape over both twins' drivers, and
it is in `run_guard_tests.sh`.

Why the shape and not the prose: SCC47 found a skip asserting that "the d4rt
bridge wraps the native `UnsupportedError` in a way that the script's `catch (e)`
does not reliably intercept" — a mechanism that does not exist, masking a plain
script defect. SCD139 found another claiming an interpreter capability gap that
was really a permission gate. Both read plausibly. Neither named evidence, and
that is the part a test can check.

## ⚠️ The tests must run strictly serially — never in parallel

The corpus drives **one** companion-app process through **one** local HTTP
server. Running more than one `flutter test` at a time — within this project or
across the sibling project (`tom_d4rt_flutter` ⇄ `tom_d4rt_flutter_ast`) — lets
two test runs hit the shared server and process concurrently and **corrupt each
other's results**.

This is not theoretical. In one measured instance, `essential_classes_test`
went from **108 / 0 / 0** (pass/skip/fail) when run serially to **40 / 2 / 66**
(66 errors) when run concurrently with `important_classes_test`. The runner
scripts therefore:

- run the split files **one at a time**, in sequence, and
- **must not** be launched for both projects simultaneously. Even though the AST
  app and the source-direct app bind **different ports**, running both at once
  overloads the host and the shared-resource contention reintroduces the same
  corruption. Run one project to completion, then the other.

Do **not** add `-j`/concurrency flags, and do **not** background (`&`) multiple
invocations.

## ⚠️ Running from a shell without a login profile

An agent's shell, or `ssh host cmd`, has a minimal `PATH` and no `LANG`. The
runners that build the companion app (`run_base_tests.sh`,
`run_issue_analysis_tests.sh`, `run_harness_tests.sh`,
`start_test_profiler.sh`) therefore source `companion_app_env.sh` before the
first file:

- `companion_app_env_setup` exports `LANG=en_US.UTF-8` (and `LC_ALL` /
  `LC_CTYPE`) when no UTF-8 locale is set, and puts `pod` on `PATH` from
  `/opt/homebrew/bin` or `/usr/local/bin` when it is not found. CocoaPods
  refuses an ASCII locale (`Unicode Normalization not appropriate for
  ASCII-8BIT`).
- `companion_app_pods_check` stops the run at once, naming the remedy, when the
  app's macOS project uses CocoaPods (`macos/Podfile`), its `Pods` are not in
  sync with `Podfile.lock`, and no `pod` can install them:

  ```text
  remedy: cd test/tom_d4rt_flutter_ast_app/macos && LANG=en_US.UTF-8 pod install
  ```

  Without it every file failed after about two minutes with `The sandbox is not
  in sync with the Podfile.lock`.

Neither companion app uses CocoaPods today: they have no plugins, and Flutter
runs `pod install` only for an app with plugins. So the check passes at once.
It matters again only when a plugin brings a `Podfile` back.
The `.ps1` runners are for Windows, where neither applies.

## ⚠️ Why the per-test timeout is 60 s

Every `flutter test` command in the scripts passes `--timeout 60s`. The corpus
tests include a cold-start cost (parser + interpreter + bridge warmup on the
first script after `setUpAll`) and real widget pump/settle cycles. Flutter's
default per-test timeout (~30 s, scaled) is **too tight on a busy host** — under
CI load or a loaded developer machine, an otherwise-passing test can blow the
default timeout purely because the host was busy, producing a spurious failure.

The 60 s ceiling gives enough headroom that a momentarily busy host does not
turn green tests red, while still bounding genuinely wedged tests so the run
cannot hang indefinitely. It is a **per-test** limit; the runners add a separate
~15 min **per-file** wall-clock backstop — `timeout`/`gtimeout` when available on
the `.sh` side, built into `idle_timeout.ps1` on the `.ps1` side since SCE148 —
so a wedged transport cannot stall the entire sequence.

## ⚠️ The idle-output watchdog (fail fast on a wedged run)

Neither the per-test `--timeout 60s` nor the ~15 min per-file backstop helps the
two failure modes seen most often in practice:

1. the companion-app transport **wedges mid-run** and `flutter test` sits in
   silence for the rest of the per-file backstop, and
2. the run **never even reaches the first test** (cold hang) — there is no
   running test for the per-test timeout to bound.

Both waste up to ~15 minutes per file before the backstop fires. To fail fast,
each `flutter test` invocation is wrapped by `idle_timeout.sh` (bash) /
`idle_timeout.ps1` (PowerShell): if the run produces **no output at all for
`IDLE_TIMEOUT` seconds (default 300)** the wrapper kills the entire process group
— `flutter test` and any child it spawned — and returns exit code **124**. The
metrics line for that file is annotated `(IDLE-KILLED after <n>s of no output)`.

**The wrapper also owns the run's temp folder (ghissues44).** The command runs
with `TMPDIR` (`TEMP` / `TMP` in the `.ps1`) pointing at a folder of its own,
`d4rtflutter.*` under the outer one, which the wrapper removes when the command
is gone - after a normal exit, an idle or wall-clock kill, or when the wrapper
itself is interrupted (it takes the command's process group down first). The
reason: the companion app's `flutter run`, which the harness starts and kills
for every test file, leaves its `flutter_tools.*` folder (two ~300 MB `.dill`
files) behind, and on 2026-11-11 791 of them filled mbp's disk. A
`flutter_tools.*` folder at the top of `$TMPDIR` therefore comes from a run
outside the wrapper. Guard: `tom_d4rt_flutter_ast/test/ghissues44_idle_timeout_temp_test.dart`.

**The default was 80 (70 in the `.ps1` twins) and that was too short — SCD131.**
The watchdog was shorter than the thing it watches: `SendTestRunner.setUp` waits
up to **120 s** for the companion app to start, so on a cold build cache the
first file produced no output for longer than the watchdog allowed and was
killed with `exit=124 +0` before the harness could report anything. That reads
as a hang and is not one, and the state it happens in is not unusual — it is
what a `flutter pub upgrade` leaves behind, i.e. exactly the state the corpus
protocol requires a sweep to run in. Every run between 2026-08-12 and the fix
passed `IDLE_TIMEOUT=300` by hand.

So the floor is not "the per-test maximum plus margin" but **the companion
app's own start timeout plus margin**. Any future change to
`SendTestRunner.setUp`'s 120 s has to move this default with it.

A genuine stall is still caught on BOTH platforms: the `.sh` runners wrap each
file in `timeout 900`, and since SCE148 `idle_timeout.ps1` applies its own
equivalent (override with `$env:WALL_TIMEOUT`; `0` disables it). PowerShell has
no `timeout` binary, so the cap is built into the watchdog rather than composed
around it in each runner — one implementation, the same `taskkill /T /F` tree
kill, and no three hand-rolled copies to drift apart.

**The idle watchdog cannot catch a run that keeps printing while getting
nowhere**, which is what the wall clock is for. It matters more on Windows than
it reads: SCD131 raised the idle default to 300 for good reasons, and until
SCE148 that left a wedged `.ps1` file surviving 300 s where a `.sh` one died at
900 regardless of what it printed.

**Both caps exit 124, and the LOG says which fired.** A wall-clock kill appends
`== wall_timeout:` and an idle kill `== idle_timeout:`; the runners read the
marker and annotate the metrics line `(WALL-KILLED ...)` or
`(IDLE-KILLED after <n>s of no output)`. Before SCE148 every runner called any
124 an idle kill, which describes a run that was producing output the whole time
as a silent one — and on Windows neither marker ever reached the log at all,
because `cmd /c "... > LOG 2>&1"` owns the file while it runs. The markers are
now appended after the process tree is gone.

Verified on legiondary01 (2026-09-22), `IDLE_POLL=2`:

| probe | rc | elapsed | wall marker | idle marker | surviving children |
| --- | --- | --- | --- | --- | --- |
| noisy run, idle 60 / wall 15 | 124 | 17 s | yes | no | 0 |
| silent run, idle 10 / wall 300 | 124 | 11 s | no | yes | 0 |
| quick run, idle 60 / wall 60 | 0 | 1 s | no | no | 0 |

Keep any probe's limits above `IDLE_POLL` (5 s by default) or the first poll
already exceeds them.

Override with the `IDLE_TIMEOUT` env var (and `IDLE_POLL` for the check cadence,
which defaults to 5 s — an `IDLE_TIMEOUT` below that is meaningless because the
first poll already exceeds it):

```bash
IDLE_TIMEOUT=600 ./test/run_issue_analysis_tests.sh   # more headroom still
```

```powershell
$env:IDLE_TIMEOUT = 600; ./test/run_issue_analysis_tests.ps1
```

## The bridge gate: `setUpAll` decides by content, not by mtime

Before the first test of a file, `SendTestRunner.setUp` makes sure this
package's committed `*.b.dart` bridges still match what `tom_d4rt_generator`
produces. Three steps, in increasing cost, and only the first runs on a normal
day:

1. **An mtime comparison** — `buildkit.yaml`, `tool/regenerate_bridges.dart`
   and the resolved generator, against the oldest bridge. It is a handful of
   `stat` calls and it is used only as a NEGATIVE filter: mtimes can show that
   nothing changed, never that something did.
2. **A stamp** in `.dart_tool/d4rt_bridge_freshness.stamp`, holding the input
   fingerprint a content check last blessed. Every `flutter_base_NN_test.dart`
   is its own process, so without this all seventeen files in a base run would
   each pay for step 3.
3. **A content check** — `tool/bridge_freshness_gate.dart`, which runs
   `checkBridgeFreshness`: it regenerates into a scratch tree, compares each
   file ignoring the `// Generated:` line, and **never writes to the
   package**. It rewrites the bridges only when something other than the
   timestamp differs. Measured at 43–55 s here, streamed line by line with a
   heartbeat every 10 s.

**Why it is not just step 1 (SCE13).** It used to be, and the regeneration ran
through `Process.run`, which buffers. A `flutter pub upgrade` moves
`tom_d4rt_generator` into a different pub-cache directory with fresh mtimes, so
every lock change read as stale. Measured 2026-09-18 in this package: the
regeneration took **116 s**, printed 240 lines nobody saw, and rewrote all 18
bridges with **no difference beyond the `// Generated:` line**. It cost two
things, and neither named its cause — 116 s of silence inside `setUpAll`, which
the idle watchdog above killed as a wedged transport (`exit=124`, the one
result the protocol says to re-run rather than read); and a dirty
`lib/src/bridges`, which forced a cold rebuild of the companion app.

Note what that means for the watchdog's budget: the bridge step and the
companion app's 120 s start are both inside ONE idle window. Widening the
window (SCD131) made the symptom rarer; it is the streaming that removes it.

Two environment variables, both read by `SendTestRunner`:

```bash
D4RT_SKIP_BRIDGE_REGEN=1 flutter test test/flutter_base_01_test.dart  # skip entirely
D4RT_FORCE_BRIDGE_REGEN=1 ./test/run_base_tests.sh                    # rewrite unconditionally
```

`D4RT_FORCE_BRIDGE_REGEN` deliberately bypasses the gate rather than running
through it: it is the escape hatch for the day the content check is itself
wrong, so it must not depend on the thing it overrides. Use
`D4RT_SKIP_BRIDGE_REGEN` when hand-editing a `.b.dart` to debug — otherwise the
gate reverts the edit, which is the documented reason that variable exists.

**The sibling twin has none of this.** `tom_d4rt_flutter`'s `send_test_runner.dart`
never regenerates; its bridges move only when somebody runs
`tool/regenerate_bridges.dart` by hand. Same asymmetry as the rest of the
harness — see the table above.

## ⚠️ The corpus certifies the PUBLISHED interpreter, not the working tree

This package resolves ``tom_d4rt_ast`` **from pub.dev**, and so does its companion
app. Neither is path-resolved, and that is a deliberate policy rather than an
oversight: the corpus is meant to measure what a consumer of the published
package actually gets.

The cost is accepted knowingly, and it is easy to be caught by:

- **Bridge and generator changes are exercised.** The `*.b.dart` files, the
  user bridges and `tom_d4rt_generator` all live in this tree, so a corpus run
  is the right gate for them.
- **Interpreter changes are NOT exercised until they are published.** A change
  to ``tom_d4rt_ast`` that is only in the working tree is not in the package this
  corpus loads. An hour of green results after such a change is evidence about
  the PREVIOUS release, and reading it as proof of the change is the failure
  this section exists to prevent — it is silent in both directions: the fix
  looks verified without having run, and a regression it would have caused is
  not caught.

So for an interpreter change the primary gate is the `tom_d4rt` and
`tom_d4rt_ast` suites. Publish first, raise the constraint, `flutter pub
upgrade` here AND in the companion app, and only then does a corpus run say
anything about it. **Do not route around this with a `pubspec_overrides.yaml`**
— the workspace rule against path overrides exists for exactly this shape.

**Name-resolution changes always get a corpus run after publishing**, before
the work is called done, and the run is recorded under `## Verification runs`
in `tom_d4rt_flutter_ast/doc/interpreter_issues.md` with the interpreter pair
it measured. That entry is the ONLY durable record of which interpreter a run
used: `pubspec.lock` is gitignored in both twins and in both companion apps, so
the resolved version is machine-local and invisible in any diff or review, and
two fleet hosts can run the same corpus against different interpreters with
nothing in the repository saying which.

`interpreter_issues_doc_test.dart` in the AST twin guards that record: it fails
when the newest `## Verification runs` entry names a pair that differs from
what the companion apps resolve on this machine, so a recorded run that is no
longer comparable to a run made here is reported rather than assumed.

### The opt-in pre-publish pass

A publish cannot be undone, and the rule above means a corpus regression from
an interpreter change is found only AFTER the release that carries it. So
there is a supported way to run the corpus against the working tree first:

```bash
cd tom_d4rt_flutter_ast
dart run tool/prepublish_overrides.dart            # status: what resolves what
dart run tool/prepublish_overrides.dart --set      # path-resolve + pub get
# ... run the corpus, serially, as usual ...
dart run tool/prepublish_overrides.dart --restore  # back to hosted
```

`--set` covers both twins, both companion apps and `tom_d4rt_exec` — the apps
are separate packages with their own lockfiles and reach the interpreter
through their twin, so overriding the twin alone leaves the run measuring the
published interpreter.

**Results from a pre-publish pass must never be recorded under
`## Verification runs`.** That section records which PUBLISHED pair a run
measured; an entry naming a version nobody can install is worse than no entry.
Use the pass to decide whether to publish, then publish, then run and record
normally.

The mechanism is a gitignored `pubspec_overrides.yaml`, never an edit to a
`pubspec.yaml`, and `scd66_resolution_strategy_test.dart` fails if a
`dependency_overrides:` block appears in a tracked pubspec or if the gitignore
entry goes away. The workspace rule against path overrides is about making a
package WORK against an unpublished API and shipping it; this is a measurement
that is thrown away, and it is enforced to stay that way rather than promised.

## The companion app is resolved and checked before any test runs

The corpus scripts run inside `test/tom_d4rt_flutter_ast_app/`, a separate package with its own
gitignored `pubspec.lock`. Nothing re-resolves it when this package moves, so
without a check it can keep an older interpreter than the package itself:
either the corpus silently certifies that older interpreter, or the app fails
to build and the file ends in "test app failed to start" with nothing naming
the lock. Two things now prevent that:

- **The runner scripts resolve the app** (`flutter pub get` in its directory)
  once, before the first file. If that fails, pub's message is printed, a
  `companion app: flutter pub get failed` line goes to `metrics.txt`, and the
  run stops.
- **The harness checks the app before launching it**
  (`test/companion_app_resolution.dart`, called from `SendTestRunner.setUp`).
  Every hosted `tom_*` package the app resolves must be the version this
  package resolves, and the app's lock must record this package at its current
  version. Otherwise `setUpAll` fails in seconds, naming each package with both
  versions and the remedy. This covers files run by hand, outside the scripts.

If the app still does not come up, the failure says whether it exited (with its
exit code) or never answered `/health`, lists what the app resolves beside this
package, and shows the last lines of the app's output — for a build failure,
the compiler error. The wait also ends as soon as the app process exits, rather
than running out the launch timeout.

## The split corpus files (run order)

The corpus is packed into ordered, ~50-test files. The runners glob them in
numeric order: all `flutter_base_*` first, then all `flutter_extended_*`.

- `flutter_base_01_test.dart` … `flutter_base_17_test.dart` — the essential +
  important + secondary tiers (groups kept verbatim, duplicates removed).
- `flutter_extended_01_test.dart` … `flutter_extended_23_test.dart` — the
  hardly-relevant / timeout / blocking / generator tiers.
- `flutter_extended_24_test.dart` — the **interactive** suite (its custom
  `setUpAll` and `/interact` behaviour are preserved verbatim in its own file).
- `flutter_extended_25_test.dart` — the classes Flutter 3.47 added over the
  3.41.3 SDK the other files were written against; each test also checks
  lines its script prints.

Each file opens with a `Test App Health` group (`app is running`) that is **not**
counted toward the ~50-test target; it is a per-file smoke check.

`flutter_base_*` and `flutter_extended_01` … `_24` were split once from the
legacy tier corpus (brace-aware parse → dedup → group-slice → pack); the
splitter is not kept, so the files are edited by hand like
`flutter_extended_25`.

Other `*_test.dart` files in this folder (e.g. `bridge_execution_test.dart`,
`interpreter_generator_open_issues_test.dart`, `sync_shared_user_bridges_test.dart`,
`interpreter_issues_doc_test.dart`) are standalone suites with their own purpose
and are **not** part of the base/extended corpus run.

`interpreter_issues_doc_test.dart` is a documentation guard: it pins the
"What is still open" table in `doc/interpreter_issues.md` to the cluster
sections it summarises, and fails if a corpus pass/skip/fail triple reappears
in that document's header (results belong in `## Verification runs`, which
records the interpreter pair, and in `testlog/`). Pure file I/O — no companion
app, no port — so it is safe to run at any time, including alongside nothing
else.
