# D4rt Interpreter — Testing Guidelines

This document describes the testing strategy and conventions for the D4rt interpreter (`tom_d4rt`).

---

## Overview

Tests verify that the D4rt interpreter correctly executes Dart code. They cover:
- Language features (expressions, statements, control flow)
- Type system and generics
- Async/await and generators
- Pattern matching
- Bridged class interactions
- Known limitations and expected failures

---

## Test Files Location

All tests are in `tom_d4rt/test/`:

| Test File | Purpose |
| ----------- | --------- |
| `interpreter_test.dart` | Core interpreter functionality |
| `limitations_and_bugs_test.dart` | Pinned gaps, documented limitations, fixed-bug regressions |
| `global_setter_test.dart` | INTER-002: Global setter API |
| `bridged_instance_sort_test.dart` | INTER-005: BridgedInstance unwrapping |
| `future_factory_test.dart` | Bug-92: Future factory constructor |
| `extension_list_getter_test.dart` | Bug-98: Extension getters |
| `stream_handle_error_test.dart` | Bug-99: Stream.handleError callback |
| `async_nested_loops_test.dart` | Async loop behavior |
| `pattern_matching_*.dart` | Pattern matching features |
| `generics_*.dart` | Generic type handling |
| `const_expressions_test.dart` | Const evaluation |

---

## Test ID Convention

Tracked tests (failing or previously-failing) use a structured naming convention in the test code:

```dart
test('I-LIM-3: Isolate.run interpreted closure [2026-02-10 08:00]', () {
  // test code
});
```

### Format

`<ID>: <description> [<creation date>] (<expected result>)`

- **ID**: Prefix `I-` (Interpreter) + category + number
- **Description**: Brief explanation of what the test validates
- **Creation date**: `YYYY-MM-DD HH:MM` format, when test was added
- **Expected result**: always `PASS`. The suffix records what the case is
  expected to do, and under this convention every case in these suites is
  expected to pass — a pinned gap passes by asserting the broken behaviour.
  See "The `(FAIL)` suffix" below; `F-SCC6-6` rejects the other value.

### ID Categories

#### Issue Tracking Categories

| Prefix | Category | Example | Description |
| -------- | ---------- | --------- | ------------- |
| `I-LIM-n` | Known limitations | I-LIM-3 | Fundamental constraints or unsupported features |
| `I-BUG-n` | Bugs | I-BUG-14-A | Known issues that should be fixed |

#### Feature Categories

| Prefix | Category | Example | Description |
| -------- | ---------- | --------- | ------------- |
| `I-EXPR-n` | Expressions | I-EXPR-1 | Arithmetic, logical, bitwise operators |
| `I-STMT-n` | Statements | I-STMT-1 | Control flow, loops, switches |
| `I-ASYNC-n` | Async/await | I-ASYNC-1 | Futures, async/await, Streams |
| `I-GEN-n` | Generators | I-GEN-1 | sync*, async*, yield, yield* |
| `I-PAT-n` | Patterns | I-PAT-1 | Pattern matching, guards, destructuring |
| `I-TYPE-n` | Type system | I-TYPE-1 | Type checks, casts, generics |
| `I-GNRC-n` | Generics | I-GNRC-1 | Type parameters, bounds, variance |
| `I-COLL-n` | Collections | I-COLL-1 | List, Map, Set operations |
| `I-CLASS-n` | Classes | I-CLASS-1 | Inheritance, mixins, constructors |
| `I-ENUM-n` | Enums | I-ENUM-1 | Enum declarations, enhanced enums |
| `I-FUNC-n` | Functions | I-FUNC-1 | Closures, named params, defaults |
| `I-STRING-n` | Strings | I-STRING-1 | Interpolation, multiline, raw |
| `I-RECORD-n` | Records | I-RECORD-1 | Record types and destructuring |
| `I-EXT-n` | Extensions | I-EXT-1 | Extension methods and getters |
| `I-CONST-n` | Constants | I-CONST-1 | Const expressions and evaluation |
| `I-FILE-n` | File/IO | I-FILE-1 | File system operations |
| `I-ISO-n` | Isolates | I-ISO-1 | Isolate spawning and communication |
| `I-NET-n` | Network | I-NET-1 | HTTP, sockets, URIs |
| `I-BRIDGE-n` | Bridged classes | I-BRIDGE-1 | Host-interpreter interop |

### Unique ids

Every id is unique in the package (the workspace rule: `dart/test_tracking.md` § ID Conventions): `issuekit :validate` reports a second use as `Duplicate <id>`, and an issue linked to the id would match every test that carries it. A category's numbers run on across files: a new test takes the next number of its category in the package (`grep -rhoE "I-ENUM-[0-9]+" test | sort -t- -k3 -n | tail -1`), not the next in its file. A group that carries an id takes `<CATEGORY>-G<n>` (`I-ENUM-G1`), never the id of a test inside it or an issue id (`INTER-005` is the issue's own test). `tom_d4rt_exec` holds copies of these tests: a rename is made in both packages alike.

### Benefits

- Test output shows ID, description and date — easy to cross-reference
- Unique IDs enable tracking in baseline CSV files
- Creation date helps understand test history

---

## Running Tests

Use `testkit` commands from the project root (e.g., `tom_d4rt/`):

```bash
# Run all tests and compare against baseline
testkit :test

# Create a new baseline (after confirming test state is acceptable)
testkit :baseline

# Run tests with dart test directly (for targeted debugging)
dart test --reporter compact
dart test test/global_setter_test.dart
dart test --name "Lim-3"
```

### Before measuring exec conformance: upgrade, then record the version

`tom_d4rt_exec` resolves its interpreter (`tom_d4rt_ast`) **from pub.dev, not by
path** (DGUC6), and its `pubspec.lock` is gitignored. So the interpreter a run
measures is per-machine state that appears in no diff and no review.

This is not exec's problem alone — every consumer in the repo has it, and the
rules that follow from it (a caret for libraries, a floor for copy surfaces,
where each resolved version is recorded) are one document:
`tom_ai/d4rt/_agent_guidelines/interpreter_resolution.md`. What is written
here is exec's instance of it.

Any run whose result is going to be quoted — a baseline, a conformance claim, a
"the exec suite is green" statement — must therefore start with:

```bash
dart pub upgrade      # otherwise you measure whatever this machine last locked
dart test
```

`F-SCC80-1` in `test/conformance_drift_test.dart` prints the resolved version
into every run's log:

```text
exec conformance measured against tom_d4rt_ast 0.55.0 (pubspec floor 0.55.0)
```

Quote that line alongside any number you report. Without it, "2598 passed" names
no interpreter, and two machines can produce different totals from the same
commit with nothing in the record to explain it — which is what happened, and
is what SCC80 was filed about.

The constraint is a **caret** (`^0.55.0`), not lower-bound-only, so a lock older
than the certified version cannot silently satisfy it and adopting a new
interpreter publish is a deliberate edit. `F-SCC80-2` fails if that is ever
relaxed back to `>=`. **Do not commit `pubspec.lock` to work around any of
this** — this is a package, not an app; the fix is the constraint plus the
printed version.

---

## Test Results Tracking with Testkit Baselines

Test results are tracked using **testkit baselines** in `testlog/baseline_MMDD_HHMM.csv`. The most recent baseline file is the currently relevant one.

### Baseline CSV Format

The baseline file has these columns:

| Column | Description |
| -------- | ------------- |
| **ID** | Test ID (e.g., `I-LIM-3`) extracted from the test name |
| **Groups** | Test group hierarchy from the test file |
| **Description** | Test description extracted from the test name |
| **Baseline [MM-DD HH:MM]** | Result column(s): `OK/OK` = pass, `X/FAIL` = expected fail |

When test descriptions follow the naming convention (`ID: description [date] (result)`), the columns parse correctly.

### Result Values

Format: `<current>/<baseline>` where `-` = SKIP, `X` = FAIL, `OK` = PASSED

- `OK/OK` — Test passed now and in baseline
- `OK/X` — Test passed now, failed in baseline (fix/improvement)
- `X/OK` — Test failed now, passed in baseline (regression)
- `X/X` — Test failed now and in baseline (expected or ongoing failure)
- `-/OK` — Test skipped now, passed in baseline
- `-/X` — Test skipped now, failed in baseline
- `--/OK` — Test not run (filtered out), passed in baseline
- `--/X` — Test not run (filtered out), failed in baseline

### Testkit Commands

| Command | Purpose |
| --------- | --------- |
| `testkit :test` | Run tests, add a new result column to the most recent baseline |
| `testkit :baseline` | Create a fresh baseline file with current test results |

### Passing Arguments to dart test

Use `--test-args` to pass options to the underlying `dart test` command:

```bash
testkit :test --test-args="--name 'parser' --fail-fast --timeout 60s"
```

**Disallowed options:** `--reporter`, `--file-reporter`, `--pause-after-load`, `--debug` (run will fail if used).

Testkit always uses `--reporter json` internally for parsing results.

### Output Files

- `testlog/baseline_MMDD_HHMM.csv` — Baseline files (most recent is current)
- `last_testrun.json` — Raw test output from last run (overwritten each time)

### Workflow

1. **Before making changes**: Run `testkit :test` to verify current state
2. **After fixing bugs**: Run `testkit :test` to see improved results
3. **When baseline is stale**: Run `testkit :baseline` to create new reference point

---

## Recording a known gap — one convention

A suite that carries a sanctioned red cannot gate regressions: the real
regression looks exactly like the expected failure, and telling them apart means
diffing a baseline by hand. So **a known gap is recorded by pinning the broken
behaviour, not by asserting the correct behaviour and leaving the case red.**

### The rule

1. Assert what the interpreter actually does today, so the case **passes**.
2. Put a marker in the comment **directly above the `test(`** naming who removes
   it:

   ```dart
   // KNOWN-GAP(scb7_agñd-short-description): `is Map` is false for bridged map
   // subtypes; closing it makes the pin below red.
   test('F-SC3-21: ... [2026-07-27] (PASS)', () { ... });
   ```

   Use `WONT-FIX: <reason>` instead when nothing will ever close it — an absent
   owner must be a decision, not an oversight.
3. When the gap closes, the pin goes **red**. Delete it — **in every tree**.
   This suite is mirrored verbatim into `tom_d4rt_exec`, so a pin always exists
   at least twice.

### What enforces it

`F-SCC6-5` in `tom_d4rt_exec/test/conformance_drift_test.dart` fails when a
`KNOWN-GAP()` names no owner, and when a marker exists in one tree's copy of a
file but not the other's. The parity half takes no exemption from
`_divergentBaseline` — a divergent file is precisely where a one-sided deletion
hides.

### Naming groups

Name a group after the **contract** its cases hold to, never after a status.
`Pinned Gaps (SHOULD PASS)`, `Fixed Bugs (SHOULD PASS)`,
`Documented Limitations (SHOULD PASS)` all survive a bug closing;
`Open Bugs - Pending (SHOULD FAIL)` did not — it held twenty-one passing cases
for months.

### The `(FAIL)` suffix

`(FAIL)` in a test name means the case is *expected* to fail. Under this
convention that combination should not arise in these suites, since a pinned gap
passes. Treat a `(FAIL)` suffix on a passing test as a stale label to correct,
not as a result to preserve.

**`F-SCC6-6` in `conformance_drift_test.dart` now rejects the suffix outright**,
in both trees, so the rule is checked rather than remembered. It was not
remembered: measured 2026-09-12, 204 names still carried it across four packages
while every one of those suites was green — 46 in `tom_d4rt_exec`, 120 in
`tom_d4rt_generator`, 38 in `tom_ast_generator`, and 0 in the two the guards
already covered. Not one of the 204 was failing.

The suffix is not cosmetic. Testkit parses it into `testlog/baseline_*.csv`, so
a stale label makes a healthy case read as a sanctioned failure to anyone
reading the baseline rather than running the suite.

If a case really does pin broken behaviour, say so where it cannot rot: a
`KNOWN-GAP(<todo-id>)` or `WONT-FIX` marker in the comment above it, which
`F-SCC6-5` then holds to both trees. A label in the name says the opposite of
what such a case does — it passes.

---

## Scanning the test tree — two exclusions, both load-bearing

A guard that asks **"is this name mentioned anywhere in the tests?"** has a
silent failure mode, and it fails in the safe-looking direction: more things
look covered.

**A generated artifact that enumerates names is indistinguishable, to a text
scan, from a test that uses them.** `tom_d4rt_ast`'s `stdlib_member_baseline
.dart` lists every registered bridge in `auditedClasses`, so the first
coverage scan over that tree reported **0 uncovered out of 205** — perfectly
green and perfectly meaningless. Excluding that one file, it was 23. The guard
and the file that would have silenced it were written hours apart.

**A guard that PINS a list of names is itself a file full of those names**, so
it satisfies its own scan. The same run reported every pinned bridge as newly
covered, because its own baseline mentioned all of them. A list *about* a gap
is not coverage *of* it.

### The rule

1. A generated file under `test/` **carries `GENERATED` within its first three
   lines**. Every one already opens `// GENERATED — regenerate with:`. Three
   lines is not a style preference — it is what the detector reads, which is
   also why prose explaining this rule further down a file is safe. This
   section is below line 3 of a file that is not generated, and nothing
   mistakes it for one.
2. A guard that scans test sources **skips generated files, and skips
   itself**. Both, not either: they are the same trap one level apart.
3. **Assert that each skip matched something.** A self-exclusion by filename
   stops applying the moment the file is renamed, and the guard then goes
   green for the wrong reason. `F-SCD58-1` asserts the skip fired, which makes
   a rename loud instead of silent.

### Where this bites next

Only one guard currently scans for mentions, and it handles both cases with
controls proving each. The exposure is the next one — any new "is X named
anywhere" check, in any of the four packages. The generated name-lists that
would silence it are `tom_d4rt_ast/test/stdlib_member_baseline.dart`,
`tom_d4rt/test/stdlib/member_coverage_baseline.dart` and
`tom_d4rt/test/stdlib/hierarchy_baseline.dart`.

Measured 2026-09-22, **five** files under a `test/` tree carry the marker in
their first three lines — those three plus two `version.versioner.dart` stamps
inside `tom_ast_generator`'s fixture projects. The stamps enumerate no bridge
names, so they are exposure to rule 1 rather than to the hazard, and a
conforming scan skips them anyway.

Moving the name-lists out of `test/` would make them skippable by path, and is
the wrong trade: the tests that read them import them as Dart libraries, so
they must stay importable and inside the package. A one-line skip solves it.

---

## Writing New Tests

### Test Structure

```dart
import 'package:test/test.dart';
import 'package:tom_d4rt_exec/tom_d4rt.dart';

void main() {
  late D4rt interpreter;

  setUp(() {
    interpreter = D4rt(sourceLoader: testLoader);
  });

  tearDown(() {
    interpreter.dispose();
  });

  group('Feature Name', () {
    test('specific behavior', () async {
      final result = await interpreter.execute(source: '''
        void main() {
          // test code
        }
      ''');
      expect(result, equals(expected));
    });
  });
}
```

### Test for Bug Fixes

When fixing a bug:
1. Add test that reproduces the bug first (should fail)
2. Fix the bug
3. Verify test passes
4. Run `testkit :test` to verify the fix is captured in baseline

### Name-Resolution Changes Need a Script-Level Test and a Corpus Run

A change to how a name resolves — the bridged-name ambiguity rule, platform
precedence, import / export merging, prefixes, qualifier aliases, shadowing —
needs a test that EXECUTES A SCRIPT with real import directives and asserts which
class the bare name reached; a test that builds an `Environment` by hand only
asks what the registry decides about candidates it supplied. `tom_d4rt`
runs source (`test/bridge/scd5a_script_level_ambiguity_test.dart`);
`tom_d4rt_ast` runs a hand-built bundle through `D4rtRunner`
(`test/runtime/scd5a_script_level_ambiguity_test.dart`). After publishing, run
both Flutter twins' base corpus and record the run. tcca19 broke 17 corpus
scripts with every registration-level test green. The rule and its tests:
`tom_d4rt_generator/_agent_guidelines/same_name_class_resolution.md`.

### Network Tests Stay on Loopback

A test must not reach the live internet, and must not catch errors so that an
unreachable network can pass. Serve what the script needs from a server the
test starts on `127.0.0.1` port 0 — `_LoopbackHttp` in
`test/stdlib/io/socket_test.dart` is the pattern — and assert the one outcome
loopback guarantees. When the server records what it received, assert that too:
a `write` or `add` is then checked from the far end rather than trusted.

Both halves of the old shape did damage. Public hosts made the suite
non-deterministic and unrunnable offline (`I-FILE-179` failed once in a full
`-j1` run and passed on the rerun). The catch-alls written to tolerate that
also swallowed interpreter errors: `break` inside `await for` was broken for
months while `I-FILE-179` printed "Skipping HTTP request test" and passed.
`localhost` resolution (`InternetAddress.lookup('localhost')`) is not the live
internet and needs no tolerance either.

---

## Related Documentation

- `testlog/baseline_*.csv` — Test result baselines (most recent is current)
- `doc/issues.md` — Bug and issue documentation
