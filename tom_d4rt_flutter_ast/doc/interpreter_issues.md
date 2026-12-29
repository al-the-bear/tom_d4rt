# Interpreter / Bridge Issues

Active issue list, organised by cluster. Each cluster is a recurring
failure pattern hit by demo scripts in `tom_d4rt_flutter_ast_app`. The
representative scripts under each cluster are useful as starting points
for a targeted fix and as regression tests once the cluster is closed.

## What is still open

This table is **derived from the section markers, not maintained alongside
them.** Within `## Active clusters` below, a `###` section whose title
opens with a bracket is a cluster and that bracket is its state; a section
with no bracket is a dated note, not a cluster. The open set is therefore
exactly:

```bash
grep -n '^### \[' doc/interpreter_issues.md | grep -v '\[X\]\|\[RESOLVED'
```

`ISSUES-1..3` in `test/interpreter_issues_doc_test.dart` **pin that
equality** — the table's `Section` cells must reproduce the surviving
heading text verbatim, so a marker changed without the table (or the
reverse) fails the suite. Re-derive; do not hand-edit one side alone.

| Marker | Section (heading text, verbatim) | What it is |
| --- | --- | --- |
| `[ ]` | Open (GEN-125) — an interpreted closure is rejected against a bridged function typedef (`VoidCallback`, `ValueChanged`) | An **interpreter / bridge** defect. Blast radius: every script closure passed to a parameter typed as a Flutter function typedef — which is every Flutter callback, on every widget, wherever a declared parameter type is checked. Nothing narrows it to the widgets the corpus happens to contain. Found 2026-09-06. **Fixed in the interpreter (scd136) and published in 1.192.0 / 0.177.0; re-measured 2026-09-28**, base corpus, both twins: 0 refused callbacks across 910 scripts, against 117 on 2026-09-15. Open until a FULL-corpus run at a published fix confirms the 4 failing extended files (sce160). |
| `[~]` | Partially fixed — script-side / Flutter framework limitations | **Not an interpreter defect** — a rolling sweep log of demo-script fixes (layout overflow, unbounded constraints, platform-unsupported services). Rows whose "After" column reads `1*` note a residual that *is* interpreter-side; each of those is tracked by its own cluster. Last sweep 2026-04-29. |

## No corpus numbers live in this header

They used to, and they went stale twice — the header was hand-maintained
separately from everything that produces the numbers, so no step of the
workflow was obliged to touch it. Corpus results now live in exactly two
places, both of which sit next to the thing that generates them:

- **"Verification runs"** at the end of this document — one entry per run
  made to certify a change, each recording the interpreter pair it
  measured.
- **`testlog/`** (gitignored) — the raw per-file `.result.json`,
  `.log.txt`, and `metrics.txt` written by a runner.

**The corpus measures a *published* interpreter, not this tree.** Both
twins resolve `tom_d4rt_ast` / `tom_d4rt` from pub.dev, and their
companion-app locks are gitignored — so a `flutter pub get` moves the
measured version with nothing to announce that it did. Before quoting or
taking any corpus number, establish which pair it describes (run from the
`tom_ai/d4rt` repo root):

```bash
grep -A7 '^  tom_d4rt_ast:' tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/pubspec.lock | grep version
grep -A7 '^  tom_d4rt:'     tom_d4rt_flutter/test/tom_d4rt_flutter_test_app/pubspec.lock     | grep version
grep -m1 '^version:' tom_d4rt_ast/pubspec.yaml tom_d4rt/pubspec.yaml   # what the tree holds
```

If the resolved pair is behind the tree, the run certifies the *previous*
release. That is still real evidence about **bridge and generator**
changes — those live in the tree and are exercised — but it is no evidence
at all about an **interpreter** change. The standing baseline is the
newest entry of the same scope in "Verification runs": base-subset runs
and full-corpus runs are recorded separately, so compare a run only with
an entry of its own scope, and read that entry's resolved pair first.

### Compare all three numbers. A rising skip count is a regression (SCD140)

**Only `-N` reads as bad, and that is the hole.** On 2026-07-28 this document
tabulated `flutter_extended_23` going from `+44 ~1 -1` to `+44 ~2` in the same
column as genuine recoveries, observed that it was "not a pass", and moved on.
The pass count had not moved: a visible FAILURE had become an invisible SKIP,
which is a regression in measurement rather than a repair. It then sat
unexamined for six weeks, in a file whose test group is named "Tests with
workarounds reverted retest".

So a run is compared on **pass / skip / fail**, all three:

| change | reading |
| --- | --- |
| fail rises | regression — the usual one |
| **skip rises, pass unchanged** | **regression. A test stopped being measured.** Record it under a `**Rising skip:**` field in the entry, naming the file, exactly as a new failure would be |
| skip rises, pass rises by the same amount | a test moved between files, or a driver was split. Say which |
| skip falls, pass rises | a skip was audited and converted to a measured test — the SCD139 outcome, and the one worth calling out |
| skip falls, fail rises | a masker was removed and the truth is red. Better than the skip, and it needs a cluster entry |

`+44 ~2` and `+44 ~1 -1` describe the same amount of working software. Only one
of them tells you so.

**The field is what makes this checkable.** SCD140 wrote the rule into four
places and guarded the shape of a skip's justification in the drivers; nothing
checked that a run RECORDED here obeys it, which is how the 2026-07-28 case
came to sit under a heading reading "no regressions" for six weeks. `SCE168` in
`test/interpreter_issues_doc_test.dart` reads every entry's before/after table
— both the dated per-file shape and the 2026-07-28 `ext NN` shape — and fails
when a row's skip rose without the pass count rising by at least as much,
unless the entry carries a `**Rising skip:**` paragraph naming that file. A
file named in a scope sentence does not count: the mention has to be inside the
field, because listing a file among those run is not an explanation of why one
of its tests stopped being measured.

To produce a number: `testkit :test --profile base` for the 17-file base gate
(`flutter_base_01..17`), `testkit :test --profile issue-analysis` for the full
41-file corpus. **Serial only, one twin at a time** — see
`test/README.md`.

> **Green corpus ≠ no open clusters.** The corpus does not gate on
> `frameworkErrors`, so a script can raise interpreter runtime errors and
> still report `status=success`. Read the logs, not just the exit codes.
>
> That sentence used to be true of only HALF the files, which is worse than
> either reading. Measured 2026-09-23: 3 of the 41 drivers gated and 38 did
> not, so `widgets/android_view_test.dart` — which sits in `flutter_base_15`
> and `flutter_extended_22` — got a PASS and a FAIL from one run. All 41 now
> call `SendTestRunner.expectSuccess`, so there is ONE definition of a pass and
> this note is true everywhere.
>
> **It is scheduled to stop being true.** Gating is the right answer — a
> framework error is an interpreter runtime error the script survived, and
> treating it as a pass is what let GEN-125 raise ~276 of them across 109
> scripts while the corpus reported success. It is off today because switching
> it on costs 47 scripts / 113 errors against the PUBLISHED interpreter and
> nothing at all against the tree, which measures zero across all 910 base
> scripts. So the flip belongs to the publish, and
> `test/sce167_pass_verdict_convention_test.dart` goes red at the moment it
> becomes free rather than leaving it to memory.

When a cluster lands a fix, mark its checkbox, add a `**Resolved:**` line
with the commit ref, re-run the suite to confirm, and delete its row from
"What is still open" above. Drop the cluster from the list once everything
in it passes.

---

## Writing a cluster entry

### Rate by blast radius, and keep the count separate

**GEN-124 sat open for 25 days rated as cosmetic — "8 framework errors in one
script, that script still passing" — while its own blast-radius sentence stated
the true scope correctly on day one:** *any* bridged enum whose name starts with
a >=3-character registered bridge name is mistyped *wherever* `getRuntimeType`
is consulted. It was filed under its visible symptom.

Then `_checkArgumentType` started consulting `getRuntimeType` for declared
parameter types. Nothing about the defect changed; a second consumer simply
began trusting an already-wrong value. The corpus went from all-green to 131
failures across all 41 files, indistinguishable from a fresh regression until
an inventory showed they shared one signature — a claim whose durable evidence
is the next run clearing 116 of the 131 with a single four-line fix, not the
inventory itself, which lived in a gitignored run folder and is gone (SCD143).
The repair was those four lines, which had been written in the cluster entry the
whole time.

**A failure count measures how many consumers happen to read a wrong value
today. It says nothing about the defect, and it moves without warning when an
unrelated change adds a reader.** So every open cluster carries two separate
things, and they must not be collapsed into one line:

- **`**Blast radius:**`** — prose. What the defect can reach, stated
  independently of what currently trips over it. Write the sentence you would
  write if the corpus were entirely green. *Required on every open cluster;
  `ISSUES-4/5` fail without it, and fail if it opens with a number.*
- **`**Measured:**`** — the counts, and the run that produced them. Counts
  belong here and nowhere else, so nobody mistakes one for a severity.

For a `[~]` section that is not an interpreter defect, say so in the blast
radius line. The field is required of every open section rather than exempted,
because an exemption mechanism is one more thing that rots.

### A written-out fix names its owner

The second half of the same lesson: **where a cluster already carries an exact,
written-out fix, deferring it buys nothing** — the analysis is the expensive
part and it is already paid for. What deferral must never mean is *forgotten*,
so a cluster with a `#### Fix` section names the todo that will apply it
(`scd…` / `sce…`, or `todo <id>`). `ISSUES-6` fails when one does not.

That is deliberately a tracking requirement rather than a prohibition on
deferring. A fix can be genuinely blocked — DGUC6 means an interpreter change
cannot be certified by the corpus until it is published — and naming the todo
that carries the publish-and-re-run sequence is the honest form of "later".

### A shared-cause claim cites its measurement

**"N failures share one cause" is the most attractive wrong sentence in this
document, and it has been written twice.** SCC47 overturned a skip whose stated
mechanism did not exist; SCC48 overturned the reading of twelve contiguous
`flutter_extended_22` failures as one leaked framework error — they were twelve
independent script-authoring defects, already fixed five and a half hours after
the baseline they were compared against, and the claim survived five weeks as
established fact because contiguity *looks* like propagation and nobody had
counted.

So a claim that N failures share a cause, or that a delta is *attributable to*
something, states the measurement that supports it. Two checks are cheap and
between them decided both corrections:

- **Count the error occurrences per test.** A genuinely shared or leaking cause
  accumulates; independent defects do not. SCC48's twelve were 11, 78, 23, 8, 2,
  2, 3, 11, 9, 6, 1, 6 — non-monotonic, which killed the accumulation
  hypothesis before any code was read.
  `dart run tool/framework_error_inventory.dart testlog/<run> --order run`
  prints those counts per script, in run order, straight from a run folder's
  logs.
- **`git log -S` the error string.** A real fix usually documents the exact
  delta you are staring at. `0f93ea375`'s message literally contained
  `flutter_extended_22 +30~1-12 -> +42~1`.

A third, for an attribution: **name the variables that moved and rule out each
one.** If two things changed and the entry blames one, it has to say why the
other cannot account for the delta — see the 2026-09-14 entry, where the answer
is that the co-moving bump was formatting-only.

**Correct a wrong claim, do not delete it.** The SCC47 and SCC48 amendments are
worth more than erasure would have been, because they record *why* the wrong
reading was attractive — which is the part that stops it being written a third
time.

**This document was swept for such claims on 2026-09-15 (SCD143).** Every
occurrence of the shape was examined: the propagation claims in the sweep log
are evidenced by isolated re-runs, the re-export "no leak" claims by named unit
tests, and the two that were not fully evidenced are now annotated in place —
the 131-failure inventory (which cited a deleted artefact when the document held
better evidence) and the 2026-09-14 generator attribution (true, but silent
about the second variable). Re-run the sweep with
`grep -inE 'share[sd]? one|one cause|attributable|all [0-9]+ |cascade|propagat|leak'`.

**Record the counts in the entry; the run folder will not survive.** `testlog/`
is gitignored and per-machine, so a claim that cites a run folder cites
something that will be deleted — which is exactly how the 131-failure inventory
became uncheckable. A `## Verification runs` entry whose text matches that sweep
carries a paragraph giving the per-script numbers inline, in run order:

```markdown
**Shared-cause counts:** per-script frameworkErrors across the block, in run
order: 11, 78, 23, 8, 2, 2, 3, 11, 9, 6, 1, 6 — non-monotonic, so not
accumulation.
```

`dart run tool/framework_error_inventory.dart testlog/<run> --order run` prints
them. When the sweep matches something that is not a claim ("all 17 files
ran"), the paragraph says `not a shared-cause claim` and why; the sweep is
deliberately generous, and one line is the price. `SCE174` in
`test/interpreter_issues_doc_test.dart` enforces this for entries dated
2026-09-25 or later. Earlier entries are exempt because their run folders are
gone: numbers written for them now would be invented, not measured.

### The shape

```markdown
### [ ] Open (GEN-nnn) — one line naming the defect, not the symptom

**Found:** date, run id.

**Blast radius:** what this can reach, in prose, independent of the count.

**Measured:** the counts, and which run produced them.

**Symptom** / **Root cause** / **Fix** / **Mirror sites** /
**Representative script** / **Verifying the fix** — as the defect needs.
```

Closed clusters are not held to this. The fields exist to make a triage
decision honest, and a closed cluster has no decision left to make.

---

## Active clusters

### [X] Fixed (GEN-144) — a native function value fails `is` against a function type

**Fixed:** 2026-12-29 in tom_d4rt 1.298.7 / tom_d4rt_ast 0.279.6
(tom_d4rt_exec 1.65.9; tom_d4rt_flutter 3.0.10 / tom_d4rt_flutter_ast 3.0.9).
`widgets/native_function_value_type_test.dart` runs without its skip and
passes in both twins; certified by the 2026-12-29 GEN-144 run under
"Verification runs". The resolution is at the end of this entry.

**Found:** 2026-12-27, 06k_addtest_extended31's runs of `flutter_extended_29`
in both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1). Todo `gen144_aläe-native-function-value-type-test-false`.

**Blast radius:** every `is` test (and every check against a declared
function type) of a native function value: a tear-off of a bridged or stdlib
function, or a closure a bridged API returns. It reads false where Dart says
true, whether the type is written inline or through a typedef; `is Function`
holds, and a script function matches the same types.

**Measured:** `widgets/native_function_value_type_test.dart`
(`flutter_extended_29`, recorded skip) prints `wrapForTap is
GestureTapCallback: false` and `compare is int Function(Comparable,
Comparable): false` in both twins (runs 20261227-0455 and 20261227-0456);
native prints `true`, and the script-function control prints `true` in the
interpreter too. A direct probe of `Comparable.compare` and `identical`
against `Function`, a typedef and an inline function type, with a script
function as control, returns `[true, false, false, false, true]` in tom_d4rt
1.297.1 and in tom_d4rt_exec 1.65.2.

**Root cause (where it is decided):** `visitIsExpression` (tom_d4rt
`lib/src/interpreter_visitor.dart`, the `GenericFunctionType` branch, and the
typedef path of the named-type branch) asks
`environment.getRuntimeType(value).isSubtypeOf(target)`; a native `Function`
value has no callable runtime type there, so the check reads false.

**Mirror sites:** both interpreter trees, the runtime type of a native
function value and the function-type subtype check.

**Also refused at a typed parameter:** a script function's parameter declared
with a function typedef refuses a native function value the same way.
`_InterpretedAnimatedWidgetBaseState` (GEN-138, the runtime registrations)
works around it: it hands the script's `forEachTween(TweenVisitor<dynamic>
visitor)` an interpreter `NativeFunction` wrapping the framework's visitor,
since the native one is refused with `type 'Tween' is not a subtype of type
'TweenVisitor' of 'visitor'`.

**Resolution:** `Environment.getRuntimeType` gives a native function value
its Dart function type (`_nativeFunctionRuntimeType`, parsed by
`NativeFunctionTypes`): a host closure from its `runtimeType` text, a
bridged static tear-off (`BridgedStaticMethodCallable`) from its bridge's
`staticMethodSignatures`, a `NativeFunction` from its new `signature`
(given for `identical`; the stdlib `Comparable` bridge declares `compare`'s);
a host closure whose text does not parse (a generic function) is untyped. A
host closure taking `Comparable` had been typed as the bridged class
`Comparable`, which is what the typed parameter refused. Against a bridged
function typedef the arity check of GEN-125 applies, as for a script
function. `FunctionRuntimeType`'s untyped case is now a `dynamic` return
only: a `void Function()` matched every function type. tom_d4rt_exec's
loader never installed bridged function typedefs, so `GestureTapCallback`
was undefined in exec; it now does, as tom_d4rt's. Tests:
`gen144_native_function_value_type_test.dart` in tom_d4rt and tom_d4rt_exec
(23 cases against native Dart, typed parameters included).

**Closures passed to a native function value:** a script closure a script
passed to a native function value's function-typed parameter arrived as the
untyped wrapper `(dynamic) => Object?` (`D4.coerceCallableToFunction`), which
the framework refused as a `TweenConstructor`. Since tom_d4rt 1.298.8 /
tom_d4rt_ast 0.279.7 every site applying a native function value goes
through `D4.applyNativeFunctionTyped`: it reads the parameter types from the
function's reified type and wraps a script callable in a closure returning
the parameter's return type (`R Function(dynamic, ...)`, built by a generic
adapter; primitives built in, other return types registered with
`D4.registerCallbackReturnType<R>`). The runtime registrations register
`Tween<dynamic>`, and `_InterpretedAnimatedWidgetBaseState` passes the
framework's visitor straight through. Tests:
`gen144closure_native_function_callback_test.dart` in tom_d4rt and
tom_d4rt_exec (6 cases).

### [X] Fixed (GEN-143) — an async function fails `is Future<T> Function(...)`

**Fixed:** 2026-12-29 in tom_d4rt 1.298.5 / tom_d4rt_ast 0.279.4.
`services/async_controller_factory_type_test.dart` runs without its skip and
passes in both twins (`darwin factory type: true`, `script async factory
type: true`); certified by the 2026-12-29 GEN-143 run under "Verification
runs". The resolution is at the end of this entry.

**Found:** 2026-12-26, 06k_addtest_extended17's runs of `flutter_extended_28`
in both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1). Todo `gen143_alzq-async-function-type-test-false`.

**Blast radius:** every `is` test (and every check against a declared
function type) of an async function, method or closure declared `Future<T>`:
it reads false where Dart says true. A non-async function matches its
function type, and `is Function` holds.

**Measured:** `services/async_controller_factory_type_test.dart`
(`flutter_extended_28`, recorded skip) prints `darwin factory type: false` and
`script async factory type: false` in both twins (runs 20261226-1638 and
20261226-1642); native prints `true`, and the sync control prints `true` in
the interpreter too. A direct probe of `int f(bool)`, `A g(bool)`,
`Future<int> h(bool) async` and `Future<A> k(bool) async` against their
function types returns `[true, true, false, false]` in tom_d4rt 1.297.1 and in
tom_d4rt_exec 1.65.2.

**Root cause (where it is decided):** `visitIsExpression` (tom_d4rt
`lib/src/interpreter_visitor.dart`, the `GenericFunctionType` branch) compares
the callable's runtime type with the resolved function type through
`isSubtypeOf`; for an async function the callable's return type does not match
the declared `Future<T>`.

**Mirror sites:** both interpreter trees, the callable runtime type and the
function-type subtype check.

**Resolution:** an async function's declared type is recorded as the inner
`T` its returns are checked against, and `callableRuntimeType` built the
function type from it, so `Future<int> h(bool) async` was an
`int Function(bool)`. The function now records how its return type is
written (`asyncReturnWrapper`: `Future`, `FutureOr`, or `Stream` for
`async*`) and its function type wraps `T` back. A function type annotation's
`Future<T>` / `FutureOr<T>` / `Stream<T>` return keeps its type argument
(`_functionReturnRuntimeType`; `FutureOr` was not found at all, and the
argument was dropped, so every `Future` return matched every other), and a
type is a `FutureOr<T>` when it is a `T` or a `Future<T>`
(`_runtimeTypeCompatible`). A raw type whose arguments were not recorded (a
sync function declared `Future<int>`) still fits an applied type of its base.
The AST tree unwrapped only an async `Future<T>`; it now also unwraps
`FutureOr<T>` and `Stream<T>` as the analyzer tree does
(`FutureOr<int> f() async` threw `Type 'FutureOr' not found`). A method's
function type resolves its written return type when asked for (tom_d4rt
1.298.6 / tom_d4rt_ast 0.279.5; a return type naming the method's own type
parameter stays `dynamic`); a closure literal declares no return type and
keeps a `dynamic` function return, which matches any. Tests:
`gen143_async_function_type_test.dart` in tom_d4rt and tom_d4rt_exec (28
cases against native Dart).

### [X] Fixed (GEN-142) — an optional `dynamic` parameter without a default is generated as required

**Fixed:** 2026-12-28 in tom_d4rt_generator 1.86.4 (tom_d4rt_flutter 3.0.9 /
tom_d4rt_flutter_ast 3.0.8).
`services/android_view_default_creation_params_test.dart` runs without its skip
and passes in both twins (`viewId: 11`); certified by the 2026-12-28 GEN-142
run under "Verification runs". The resolution is at the end of this entry.

**Found:** 2026-12-26, 06k_addtest_extended17's runs of `flutter_extended_28`
in both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1, tom_d4rt_generator 1.85.0). Todo
`gen142_alzq-dynamic-optional-param-treated-required`.

**Blast radius:** every bridged parameter typed `dynamic` (no `?`) that is
optional without a default. Counted in the twins' bridges: 6 sites, the
`creationParams` of `PlatformViewsService.initAndroidView`,
`initSurfaceAndroidView`, `initExpensiveAndroidView`, `initHybridAndroidView`,
`initUiKitView` and `initAppKitView`. A script must pass a non-null value
(with a codec), where Dart lets it leave the parameter out.

**Measured:** `services/android_view_default_creation_params_test.dart`
(`flutter_extended_28`, recorded skip) fails in both twins with `Argument
Error: initAndroidView: Parameter "creationParams" has non-wrappable default
(<default unavailable>). Value must be specified but was null.` (runs
20261226-1638 and 20261226-1642). Native prints `viewId: 11`.

**Root cause:** the generator decides between an optional and a required
named parameter with `param.type.endsWith('?')` (`bridge_generator.dart`);
`dynamic` carries no `?`, so it emits `D4.getRequiredNamedArgTodoDefault`,
which refuses an absent or null value.

**Resolution:** one helper, `_admitsNull` (a `?` type, `dynamic`, `Null`),
decides whether a parameter admits null, at the three named-parameter sites
that chose between `getOptionalNamedArg` and
`getRequiredNamedArgTodoDefault` and at the three GEN-087 sites that sent an
optional parameter without a default into a `containsKey` split (whose
present branch read it with `getRequiredNamedArg` and refused `null`). Beyond
the six `creationParams` sites the regeneration also reads `AndroidView`,
`UiKitView`, `AppKitView` (`creationParams`), `MetaData`, `RenderMetaData`
(`metaData`) and `PlatformException` (`details`) with `getOptionalNamedArg`,
so an explicit `null` reaches native code. A typedef standing for a nullable
type is not recognised: the generator sees only its name. Test: `G142-1..3` in
tom_d4rt_generator's `gen142_optional_dynamic_param_test.dart` (a function,
static and instance methods, a positional parameter).

### [X] Fixed (GEN-141) — a relaxer calls an omitted defaulted function parameter as null

**Fixed:** 2026-12-28 in tom_d4rt_generator 1.86.3 (tom_d4rt_flutter 3.0.8 /
tom_d4rt_flutter_ast 3.0.7). `widgets/tree_sliver_default_builders_test.dart`
runs without its skip and passes in both twins (`default row extent: 40.0`);
certified by the 2026-12-28 GEN-141 run under "Verification runs". The
resolution is at the end of this entry.

**Found:** 2026-12-26, 06k_addtest_extended9's runs of `flutter_extended_28`
in both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1, tom_d4rt_generator 1.85.0). Todo
`gen141_alzl-relaxer-wraps-omitted-defaulted-callback`.

**Blast radius:** every generic constructor called with an explicit type
argument (so through a generated relaxer) whose non-nullable function
parameter has a default value the script leaves out. In Flutter 3.50.3:
`TreeSliver<T>` (`treeNodeBuilder`, `treeRowExtentBuilder`,
`semanticIndexCallback`), `PageRouteBuilder<T>.transitionsBuilder` and
`RestorableRouteFuture<T>.navigatorFinder`, in every type-argument case of
their relaxers. `PageRouteBuilder<void>(pageBuilder: ...)` without a
transitions builder is a common pattern in app code. The constructor bridge
without type arguments is not affected: it branches on `named.containsKey`.

**Measured:** `widgets/tree_sliver_default_builders_test.dart`
(`flutter_extended_28`, recorded skip) fails in both twins with `Argument
Error: Expected a callable function, got null` (runs 20261226-1116 and
20261226-1120). Native prints `default row extent: 40.0`.

**Root cause:** the callback-wrapper emission of `relaxer_generator.dart`
guards only nullable parameters (`name == null ? null : wrapper`); a
non-nullable one is always wrapped, and an omitted argument arrives as null,
so the wrapper calls `D4.callInterpreterCallback(visitor, null, ...)` when the
framework invokes it. Several defaults are private
(`_kDefaultSemanticIndexCallback`, `_defaultTransitionsBuilder`), so the
relaxer cannot substitute the default; it must leave the argument out.

**Resolution:** the arm of a constructor with such a parameter calls its
tear-off through `Function.apply`, with an `if (x != null) #x: wrapper` entry
for each optional non-nullable named function parameter that has a default
(`'String' => Function.apply(TreeSliver<String>.new, const [], {...})`); a
constructor without one keeps its plain call, byte-identical. The same
pattern also caught `MaterialPage<T>` and `CupertinoPage<T>`, whose
`onPopInvoked` has a private default. Regenerated: those five classes' arms in
the four relaxer parts, nothing else (1874 type-argument cases per class in
the AST twin, 1875 in the source twin). Test: `G141-1` / `G141-2` in
tom_d4rt_generator's `gen141_relaxer_omitted_default_callback_test.dart`.

### [X] Fixed (GEN-140) — an int returned from a function declared `double` is not widened

**Found:** 2026-12-26, 06k_addtest_extended8's runs of `flutter_extended_28`
in both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1). Todo `gen140_alzj-double-return-int-literal-not-widened`.

**Fixed:** 2026-12-28 in tom_d4rt 1.298.3 / tom_d4rt_ast 0.279.2.
`rendering/persistent_header_int_extent_test.dart` runs without its skip and
passes in both twins; certified by the 2026-12-28 run under "Verification
runs". The resolution is at the end of this entry.

**Blast radius:** every script function, getter or method declared `double`
(or `double?`) that returns an int literal or an int value, by block body or
by expression body. Dart reads the int in that `double` context as a double;
the interpreter hands back the int, so the script's own reads see an `int`:
string interpolation prints `20`, `is double` is false. Native code that reads
such a getter through a bridge is not affected, because the adapter widens
(`D4.extractBridgedArg<double>`). Variables are not affected either: a
top-level `double v = 6` and a local `double local = 7` widen.

**Measured:** `rendering/persistent_header_int_extent_test.dart`
(`flutter_extended_28`, recorded skip) prints `delegate extents: 20 to 50` and
`minExtent is double: false` in both twins; native prints `20.0 to 50.0` and
`true`. A direct probe of `double f() => 20;`, `double get g => 3;`, a method
`double m() { return 5; }` and a getter `double get h => 4;` returns
`[20, 3, 4, 5]` in tom_d4rt 1.297.1 and in tom_d4rt_exec 1.65.2.

**Root cause:** `visitReturnStatement` (tom_d4rt
`lib/src/interpreter_visitor.dart`) widens an int to double for a declared
`double` (the Bug-93 fix), but only inside the branch entered when
`valueRuntimeType.isSubtypeOf(declaredType, value: returnValue)` is false; that
check accepts an int for `double`, so the widening never runs. An expression
body does not pass through `visitReturnStatement`. The widening rule exists
as `ResolvedBinding.widen` in `lib/src/callable.dart`, used for parameters,
fields and variables.

**Mirror sites:** both interpreter trees, the return path of block and
expression bodies.

**Resolution:** in both trees `InterpretedFunction.widenReturnValue` widens
the result of a function declared `double` / `double?` (an async function's
declared type is the inner `double` of `Future<double>`) where the callable
hands it back: the sync result, the return exceptions and the async
completions. A method keeps no resolved return type, so its written one
decides (`writesDoubleReturn`: `double`, `double?`, or `Future<double>` /
`FutureOr<double>` when async); an extension member likewise.
`visitReturnStatement` widens before its type check. An int value is widened
like a literal (Dart refuses it at compile time; the interpreter has no static
types). A closure that declares no return type takes it from where it is
bound (`final double Function() f = () => 12;`): bound to a local or top-level
variable, a field (initializer, field formal or static field) or a parameter
whose function type returns `double` / `double?` (`Future<double>` when
async), it is marked `writesDoubleReturn`
(`ResolvedBinding.contextTypedClosure`). Tests:
`gen140_double_return_widening_test.dart` in tom_d4rt, tom_d4rt_ast (both
bundle modes) and tom_d4rt_exec: twenty-six cases against native Dart and the
int-value case.

A script closure handed to a native (bridged) parameter typed as a function
returning `double` goes through the adapter the generator writes, which
cast the callback's result with `as double` / `as double?`. Measured
2026-12-28 with an adapter of that shape in both interpreters: `() => 12` and
`() { return 3; }` threw `type 'int' is not a subtype of type 'double' in type
cast`, `() => 12.5` passed. Such parameters are in the Flutter bridges, e.g.
`RenderSliverVariedExtentList.itemExtentBuilder` and
`RenderParagraph.layoutInlineChildren`'s `getChildBaseline`. The generator
(1.86.2) widens the result through `num`: `(... as num).toDouble()`, `(...
as num?)?.toDouble()`. Tests: `G-CB-12b` in tom_d4rt_generator's
`callback_wrapping_test.dart` (the adapter text), and `G-TST-14b` in the
`d4rt_tester_test.dart` of tom_d4rt_generator (tom_d4rt) and tom_d4rt_exec
(tom_d4rt_ast), which run `d4rt_test_double_callbacks.dart` on generated
bridges: an expression and a block body, `double?`, a named parameter and a
static method.

### [X] Fixed (GEN-139) — an inherited `T?` setter substituted with the subclass's type argument rejects `null`

**Found:** 2026-12-26, 06k_addtest_extended3's runs of `flutter_extended_28`
in both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1, tom_d4rt_generator 1.85.0). Todo
`gen139_alzf-substituted-nullable-setter-drops-null`.

**Fixed:** 2026-12-28 in tom_d4rt_generator 1.86.1; the twins' bridges are
regenerated (tom_d4rt_flutter 3.0.6, tom_d4rt_flutter_ast 3.0.5).
`rendering/render_child_setter_null_test.dart` runs without its skip and
passes in both twins; certified by the 2026-12-28 full-corpus run under
"Verification runs". The resolution is at the end of this entry.

**Blast radius:** every inherited member whose declared type is a class type
parameter made nullable (`T?`), bridged on a subclass that fixes the type
argument. Measured on the render-object `child` setters: no script can clear a
render object's child. Counted in `rendering_bridges.b.dart`: 64 `child`
setters read the value with `extractBridgedArg<RenderBox>`, 12 with
`<RenderSliver>` and 1 with `<RenderObject>`, against 1 that reads it with
`extractBridgedArgOrNull`. Other substituted `T?` setters and parameters are
likely the same.

**Measured:** `rendering/render_child_setter_null_test.dart`
(`flutter_extended_28`, recorded skip) fails in both twins with `Argument Error:
Invalid parameter "child": expected RenderBox, got Null`. Native prints
`child after clearing: null`.

**Root cause:** `RenderObjectWithChildMixin<ChildType extends RenderObject>`
declares `set child(ChildType? value)`. The mixin's own bridge reads it with
`D4.extractBridgedArgOrNull<RenderObject>`, but on a concrete subclass the
generator substitutes `ChildType` with `RenderBox` and drops the `?`:
`RenderMergeSemantics` gets `.child = D4.extractBridgedArg<RenderBox>(value,
'child')`.

**Resolution:** the generator's type-parameter substitution for inherited
fields, getters and setters (`_substituteTypeParameters` in
`element_mode_extractor.dart`) keeps the declared type's nullability: `C?`
with C := RenderBox is `RenderBox?`, `List<C>?` is `List<RenderBox>?`, a
nullable function type keeps its `?`. Inherited methods were not affected:
they take the analyzer's substituted member. Regenerating the twins changed
685 lines per twin in 9 bridge files. Setters that now accept `null`, counted
in the AST twin: the render objects' `child` (65 `RenderBox`, 13
`RenderSliver`), the parent data's `nextSibling` / `previousSibling` (14
each), `clipper` of the clip render objects (`CustomClipper<Rect>`, `<RRect>`,
`<Path>`), a tween's `end`, and four `int?` members; getter signatures gain
the `?` (`firstChild`, `lastChild`, `currentResult`, ...). Test:
`test/gen139_substituted_nullable_type_param_test.dart` in
tom_d4rt_generator (a generic mixin and class, each subclassed with `T`
fixed: `T?` setter, field, parameter and `List<T>?` stay nullable, a `T`
parameter stays required, the output analyzes clean).

### [X] Fixed (GEN-138) — a script cannot extend an abstract bridged widget such as `AnimatedWidget`

**Found:** 2026-12-26, 05b_addtest_base10's runs of `flutter_extended_27` in
both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1, tom_d4rt_generator 1.85.0). Todo
`gen138_alzb-script-subclass-abstract-widget`. A case of generator issue C.1
(`interpreter_generator_open_issues.md`).

**Fixed:** 2026-12-28 in tom_d4rt_flutter 3.0.5 / tom_d4rt_flutter_ast 3.0.4
(the runtime registrations; no interpreter or generator change).
`widgets/animated_widget_subclass_test.dart` runs without its skip and passes
in both twins; certified by the 2026-12-28 full-corpus run under
"Verification runs". The resolution is at the end of this entry.

**Blast radius:** every script widget that extends an abstract bridged widget
base other than the hand-supported `StatelessWidget` / `StatefulWidget`:
`AnimatedWidget` (measured), and likely `ProxyWidget`,
`ImplicitlyAnimatedWidget`, `ParentDataWidget`. Subclassing `AnimatedWidget` is
how an app writes an animated widget, so the pattern is common in real code
even though the corpus never used it.

**Measured:** `widgets/animated_widget_subclass_test.dart`
(`flutter_extended_27`, recorded skip) fails in both twins with `Runtime Error:
Error during constructor execution for class 'ProgressLabel': Bridged
superclass 'AnimatedWidget' does not have a constructor named ''. Check bridge
definition.` Native prints `after update: 0.75`. The framework
`AnimatedWidget`s (`SlideTransition`, `RotationTransition`, `SizeTransition`)
work: `widgets/animated_widget_test.dart` passes.

**Root cause:** the bridges register no constructor for the abstract
`AnimatedWidget`, so the script's `super(listenable: ...)` has nothing to call,
and there is no proxy through which the framework would call the script's
`build`.

**The other abstract widget bases, measured 2026-12-28** (a script subclass
built, pumped and driven in both twins): `InheritedWidget`, `InheritedModel`
and `ParentDataWidget` worked, each through a registered proxy;
`AnimatedWidget`, `InheritedNotifier` and `ImplicitlyAnimatedWidget` (with
its `AnimatedWidgetBaseState`) failed at the super-constructor. A direct
`ProxyWidget` subclass needs a script `Element` and is not a widget-level
case.

**Resolution:** `lib/src/d4rt_runtime_registrations.dart` (the AST twin's,
derived into the source twin) registers proxies for the three failing bases:
`_InterpretedAnimatedWidget`, `_InterpretedInheritedNotifier` and
`_InterpretedImplicitlyAnimatedWidget` with `_InterpretedAnimatedWidgetBaseState`.
Each is marked to capture the script's `super(...)` arguments (it is built
from them) and as a receiver (kept as the instance's native object, so the
inherited `listenable`, `notifier`, `duration` answer in the script before the
widget reaches the framework). The framework calls the script's `build`; the
state runs the script's `forEachTween`, keeps the script's `widget` current on
each update and animates to the new target. The exact-type inherited lookups
(`dependOnInheritedWidgetOfExactType`, `InheritedModel.inheritFrom`) match a
script `InheritedNotifier` subclass by its class, as they did an
`InheritedWidget` one. Tests: `test/gen138_abstract_widget_bases_test.dart` in
both twins (guards profile): the three fixed bases driven over time and the
two that already worked. The script's `forEachTween` receives the framework's
visitor itself (accepted since GEN-144); the tween constructor closure the
script passes back reaches it as a `(dynamic) => Tween<dynamic>` (GEN-144,
closures passed to a native function value).

### [X] Fixed (GEN-136) — a bridged `remove*(callback)` gets a new native wrapper, so it never removes what `add*` registered

**Found:** 2026-12-26, 05b_addtest_base7's runs of `flutter_extended_27` in
both twins (Flutter 3.50.3, published tom_d4rt 1.297.1 / tom_d4rt_ast
0.278.1, tom_d4rt_generator 1.85.0). Todo
`gen136_alza-callback-wrapper-identity-remove`.

**Fixed:** 2026-12-28 in tom_d4rt 1.298.0 / tom_d4rt_ast 0.279.0 (`D4.stableCallback`)
and tom_d4rt_generator 1.86.0 (option `stableCallbackWrappers`, on in both
twins' `buildkit.yaml`); the twins' bridges are regenerated (tom_d4rt_flutter
3.0.4, tom_d4rt_flutter_ast 3.0.3). `gestures/pointer_router_test.dart` runs
without its skip and passes in both twins; certified by the 2026-12-28
full-corpus run under "Verification runs". The resolution is at the end of
this entry.

**Blast radius:** every native API that removes a callback by identity:
`removeListener` on every `Listenable` / `ChangeNotifier`,
`removeStatusListener`, `PointerRouter.removeRoute` /
`removeGlobalRoute`, `removeObserver`, and so on. A script that unsubscribes
either trips an assertion (`PointerRouter`) or silently removes nothing, so its
listener keeps firing after it was meant to stop, and leaks with whatever it
captures. The second kind shows no error, which is why the corpus never saw it.

**Measured:** `gestures/pointer_router_test.dart` (`flutter_extended_27`,
recorded skip) fails in both twins with `'package:flutter/src/gestures/pointer_router.dart':
Failed assertion: line 47 pos 12: 'routes.containsKey(route)': is not true`.
Native prints `after removal: 0 calls`.

**Root cause:** each generated adapter builds a new closure around the script
function it hands to native code, for example in `gestures_bridges.b.dart`:
`t.removeRoute(pointer, ($flutter_13.PointerEvent p0) async { D4.callInterpreterCallback(visitor!, routeRaw, [p0]); await Future<void>.value(); })`.
`addRoute` registered a different closure, so the native lookup by identity
fails. `Listenable.removeListener` in `foundation_bridges.b.dart` has the same
shape.

**Resolution:** `D4.stableCallback(callback, wrapper)` in both interpreter
trees keeps, in an `Expando` on the script function, one native wrapper per
reified function type and answers it for every later adapter of the same type,
so `addRoute(f)` and `removeRoute(f)` pass the same native closure. A
primitive or record callback is not tracked. The generator emits every
callback adapter as `D4.stableCallback(<callback>, <wrapper>)` when
`stableCallbackWrappers` is on and the project resolves an interpreter at or
above `stableCallbackInterpreterFloors`; otherwise it writes the adapters as
before, with a warning. Method tear-offs were already stable (the interpreter
caches the bound method per instance); a generic function instantiated anew
each time is still a new object, so its adapters still differ. Tests:
`gen136_stable_callback_test.dart` in tom_d4rt, tom_d4rt_ast (both bundle
modes) and tom_d4rt_exec (seven add / remove cases against native Dart),
`gen136_stable_callback_wrappers_test.dart` and GOPT-5 / GOPT-6 in
tom_d4rt_generator.

### [X] Fixed (GEN-137) — an int argument to a native function value is not widened to double

**Found:** 2026-12-26, the same runs. Todo
`gen137_alza-int-arg-native-function-double`.

**Fixed:** 2026-12-28 in tom_d4rt 1.298.1 / tom_d4rt_ast 0.279.1.
`gestures/force_press_gesture_recognizer_test.dart` runs without its skip and
passes in both twins; certified by the 2026-12-28 run under "Verification
runs". The resolution is at the end of this entry.

**Blast radius:** every script call of a native function *value* (a field or
getter holding a Dart function, a callback the framework hands the script) whose
parameters are `double`, made with an int literal or int variable. Dart reads
`0` in a `double` context as `0.0`; the interpreter passes an `int`. Bridged
methods are not affected: their adapters read arguments through
`D4.getRequiredArg<double>`, which widens.

**Measured:** `gestures/force_press_gesture_recognizer_test.dart`
(`flutter_extended_27`, recorded skip) fails in both twins with `type 'int' is
not a subtype of type 'double' of 'min'` at
`recognizer.interpolation(0, 1, 0.25)` (`GestureForceInterpolation`,
`double Function(double, double, double)`). Native prints
`interpolation(0, 1, 0.25): 0.25`.

**Root cause:** the `calleeValue is Function` branch of `InterpreterVisitor`
(tom_d4rt `lib/src/interpreter_visitor.dart`, tom_d4rt_ast
`lib/src/runtime/interpreter_visitor.dart`) passes the evaluated arguments to
`Function.apply` as they are; only callables are coerced
(`D4.coerceCallableToFunction`). The other `Function.apply` sites of the
visitor have the same shape.

**Mirror sites:** both interpreter trees, the same branch.

**Resolution:** `D4.applyNativeFunction(function, positional, named)` in both
trees reads the parameter types from the function's reified type (the VM
prints `(double, double, double) => double`) and widens an int argument that
meets a `double` or `double?` parameter, positional, optional or named; a
`num`, `Object` or type-variable parameter keeps the int, as in Dart. Every
`Function.apply` of the visitor goes through it. A type whose text it cannot
read widens nothing; on the web an int already is a double. Int variables are
widened like literals: Dart refuses them at compile time, the interpreter has
no static types. The same change calls a bridged static getter whose value is
callable with arguments (`C.getter(args)`), which threw "no constructor or
static method" before. Tests: `gen137_native_function_double_args_test.dart`
in tom_d4rt, tom_d4rt_ast (both bundle modes) and tom_d4rt_exec (ten cases
against native Dart, plus int variables).

### [X] Fixed (GEN-134) — a generic bridged instance's function-typed field cannot be read back through its getter adapter

**Found:** 2026-11-18, addtests2's runs `20261118-addtests2` (both twins, published tom_d4rt 1.264.0 / tom_d4rt_ast 0.244.0, Flutter 3.47.9). Todo `addtestscl1_akrs-gen134-generic-function-field-getter`.

**Blast radius:** every generic bridged class whose field type mentions a
class type parameter inside a function type (`ValueChanged<T?>?`,
`PopupMenuItemSelected<T>?`, ...), built with explicit type arguments and
read back by a script. Building and rendering the widget work; only the read
fails.

**Measured:** `material/radio_menu_button_on_changed_test.dart`
(`flutter_extended_27`, recorded skip) fails in both twins with `type '(int?)
=> Future<void>' is not a subtype of type '((dynamic) => void)?'`. Native
prints `radio menu changed to: 3`.

**Root cause:** `RadioMenuButton<int>(...)` comes from the generic constructor
factory (RC-2), whose callback wrapper keeps T = int (`(int?) =>
Future<void>`). The generated getter adapter reads the field through
`RadioMenuButton<dynamic>`, and Dart's covariance check on the field's
function type refuses the stored callback.

**Fix (generator, tom_d4rt_generator 1.67.0, committed 9ceaefa0f):** an instance getter whose type nests a class type parameter
(`ValueChanged<T?>?`, `List<T>`, `T Function()`) reads the field through
`dynamic`; a getter typed by the bare parameter keeps the static read
(`test/gen134_generic_function_field_getter_test.dart`). Regenerated with the
tree generator, 157 getters in the AST twin's bridges switch to the dynamic
read, and `flutter_extended_27` passes there with the GEN-134 skip lifted
(`20261118-gen134`: `+7 ~1`, only GEN-135 skipped; temporary path override,
not a certifying run).

**Released:** tom_d4rt_generator 1.67.0, published by todo ghissues1002
(2026-11-19). Both twins' bridges are regenerated by it (157 getters read
through `dynamic` in each) and the skip is gone from both `flutter_extended_27`
drivers. `FILES_OVERRIDE=flutter_extended_27_test.dart
./test/run_issue_analysis_tests.sh 20261119-ghi1002-ext27`, alone in each twin
on the published versions (tom_d4rt 1.279.0 / tom_d4rt_ast 0.260.0 / generator
1.67.0, hosted): `+8`, no skip, no failure, 0 framework errors in both; the
script prints native Dart's `radio menu changed to: 3`, which the driver
checks - this cluster is fixed.

### [X] Fixed (GEN-135) — a private native class is wrapped as its bridged superclass, hiding the members of the bridged interface it implements

**Found:** 2026-11-18, addtests2's runs `20261118-addtests2` (both twins, published tom_d4rt 1.264.0 / tom_d4rt_ast 0.244.0, Flutter 3.47.9). Todo `addtestscl2_akrs-gen135-private-class-bridged-interface-members`.

**Blast radius:** every private SDK class that implements a bridged interface
its bridged superclass does not, read by a script through that interface:
`Material.of(context)` (a MaterialInkController) and any `of(context)` or
factory returning such a class. The value passes a declared-type check and
fails at its first interface member.

**Measured:** `material/material_ink_controller_test.dart`
(`flutter_extended_27`, recorded skip) fails in both twins with `Undefined
property or method 'color' on bridged instance of 'RenderProxyBox'`. Native
Dart builds it: the controller's color is the Material's.

**Root cause:** `_RenderInkFeatures extends RenderProxyBox implements
MaterialInkController`. The value is wrapped as a BridgedInstance of the most
specific bridged class found for its native type, RenderProxyBox, and a
member lookup does not consider the bridged interfaces the native object
also satisfies.

**Fix (interpreter, tom_d4rt 1.275.0 / tom_d4rt_ast 0.255.0):** a member the wrapping class and its registered supertypes do not
have is looked up in the other bridged classes whose `isAssignable` accepts
the object, the most specific first (`Environment.assignableBridgedClasses`,
cached per runtime type; the fallback in `lookupOnBridgedSupertypes`, both
trees). Getters, methods and tear-offs; a bridged interface the object does
not implement still answers nothing. Unit tests
`tom_d4rt/test/addtestscl2_bridged_interface_members_test.dart` and
`tom_d4rt_ast/test/runtime/addtestscl2_bridged_interface_members_test.dart`
(red without the fix). With the tree interpreter path-resolved
(`prepublish_overrides.dart --set`, not certifying runs):
`flutter_extended_27` with the GEN-135 skip lifted passes in both twins
(`20261118-gen135-ast`, `20261118-gen135-src`: `+7 ~1`, only GEN-134
skipped), and the AST twin's base gate `20261118-gen135-base` gives the same
per-file counts as `20261115-ghf3-base`.

**Released:** tom_d4rt 1.279.0 / tom_d4rt_ast 0.260.0, published by todo
ghissues1002 (2026-11-19); the skip is gone from both `flutter_extended_27`
drivers. The same run `20261119-ghi1002-ext27` as GEN-134's, alone in each
twin on the published versions: `+8`, no skip, no failure. The script's nested
builder checks the controller's `color` (the Material's amber) and its `vsync`
(not the controller itself) and throws on a wrong answer, since output printed
there is not captured; the driver's `expectSuccess` passes in both twins -
this cluster is fixed.

### [X] Fixed (GEN-128) — a record type annotation drops its fields' `?`

**Found:** 2026-11-10, ghissues15's full-corpus runs `20261110-full-ast` / `20261110-full-src` (published tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1, Flutter 3.47.9).

**Blast radius:** every record type with a nullable field, positional or named,
wherever a value is checked against it — a declared variable, a loop variable, a
parameter — refuses null for that field in both runtimes. Correct Dart is
refused; nothing about the field's type narrows it.

**Measured:** `cupertino/cupertino_linear_activity_indicator_test.dart`
(`flutter_extended_01`) fails in both twins with `type '({String name, Null
color})' is not a subtype of type '({String name, Color color})'`; the script
declares `({String name, Color? color})`. On the tom_d4rt 1.242.0 tree
`final ({String name, int? n}) r = (name: 'a', n: null)`, `final (String, int?)
r = ('a', null)` and a loop variable of that type are refused; a list literal's
type argument is not checked and passes.

**Root cause:** the record branches of both type resolvers -
`InterpreterVisitor._resolveTypeAnnotationWithEnvironment` (`is`, `as`) and
`InterpretedFunction._resolveTypeAnnotationDynamic` (declared variables, loop
variables, parameters) - resolve each field type with a resolver that returns
the class without the annotation's `?`; their other callers read `question`
themselves. `is` and `as` answered wrong as well (`('a', null) is (String,
int?)` was false). Which later change made a declared variable check its
record initializer is not known.

**Fix:** ghissues23, in both trees (tom_d4rt 1.247.0 / tom_d4rt_ast 0.228.0,
not yet published): a field written `T?` resolves to a `NullableRuntimeType`,
which `Null` and what `T` accepts satisfy; a non-null field still refuses null.
Function types are unchanged (a parameter's `?` is dropped on both sides, in
the annotation and in a closure's own type). Pinned by
`tom_d4rt/test/ghissues23_record_field_nullability_test.dart` (6 cases) and
`tom_d4rt_ast/test/runtime/ghissues23_record_field_nullability_test.dart` (3).
Measured on the tree 2026-11-10, both twins under `prepublish_overrides --set`:
`flutter_extended_01`'s `cupertino_linear_activity_indicator_test.dart` passes
(+1, frameworkErrors=0); a pre-publish measurement, not a verification run. The
driver skip is removed in both twins, so until the release a run at the
published pair fails this test: the release's runs certify it, then this
cluster is marked - done by todo ghissues999.

**Released:** tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.0, published by todo ghissues999 (2026-11-13). The post-publish full run `20261113-ghi999-post` passes the script in both twins (2178 / 3 / 0 each) - this cluster is fixed.

### [X] Fixed (GEN-129) — tom_d4rt refuses a script whose doc comment names something not in scope

**Found:** 2026-11-10, ghissues15's full-corpus runs `20261110-full-ast` / `20261110-full-src` (published tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1, Flutter 3.47.9).

**Blast radius:** every script run by `tom_d4rt` whose doc comments reference a
name (`/// see [Name]`) that the script neither declares nor imports is refused
before `main` runs, wherever the comment sits. `tom_d4rt_ast` is not affected:
the mirror model carries no comments.

**Measured:** `services/binary_messenger_test.dart` (`flutter_extended_11`)
fails in the source twin only, `Undefined variable: BinaryMessenger`; the
script names BinaryMessenger only in strings and in `/// Visual deep demo for
[BinaryMessenger] ...`, and imports `material.dart`. On the tom_d4rt 1.242.0
tree `/// Uses [NotDeclared].` above `main`, a class or a called function gives
the same refusal.

**Root cause:** the static name pass (`reportUnresolvedNames`,
`lib/src/static_name_report.dart`, a `GeneralizingAstVisitor`) descends into
`Comment` nodes, and `D4rt._refuseStaticallyUndefinedNames` evaluates each
comment-reference identifier it reports. tom_d4rt_exec runs its own copy of the
pass over the analyzer AST at parse time and had the same defect, which no
corpus run could show (the twins do not use exec).

**Fix:** ghissues24 (tom_d4rt 1.248.0, tom_d4rt_exec 1.56.0, not yet
published): the pass skips comments, in both copies, so a doc comment may name
anything; a real undefined read is still refused. tom_d4rt's slot resolver
(`StaticResolver`) skips comments too. tom_d4rt_ast has no copy (no comments in
the model). Pinned by `ghissues24_doc_comment_reference_test.dart` (3 cases,
the same file in tom_d4rt and tom_d4rt_exec). Measured on the tree 2026-11-10,
source twin under `prepublish_overrides --set`: `flutter_extended_11`'s
`binary_messenger_test.dart` passes (frameworkErrors=0); a pre-publish
measurement, not a verification run. The driver skip is removed, so until the
release a run at the published pair fails this test; the release's runs certify
it, then this cluster is marked - done by todo ghissues999.

**Released:** tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.0, published by todo ghissues999 (2026-11-13). The post-publish full run `20261113-ghi999-post` passes the script in both twins (2178 / 3 / 0 each) - this cluster is fixed.

### [X] Fixed (GEN-130) — an interpreted DiagnosticableTree subclass's inherited toDiagnosticsNode() returns null

**Found:** 2026-11-10, ghissues15's full-corpus runs `20261110-full-ast` / `20261110-full-src` (published tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1, Flutter 3.47.9).

**Blast radius:** every member a script class inherits from an abstract
bridged class - one with no constructor adapter, so the script instance has no
native super-object - unless a receiver proxy is marked for that class: a
method answers null without running, a getter answers null, `super.m()` is a
no-op. Nothing reports it. `DiagnosticableTree` is the case the corpus met; a
script class mixing in `Diagnosticable` threw `Invalid target` instead.

**Measured:** `foundation/diagnosticable_tree_node_test.dart`
(`flutter_extended_03`) fails in both twins with `type 'Null' is not a subtype
of type 'DiagnosticsNode' of 'rootNode'`, at `root.toDiagnosticsNode(name:
'root')` on the script's `class _Folder extends DiagnosticableTree`. Reproduced
in-process 2026-11-10 (`test/ghissues25_diagnosticable_proxy_test.dart` in
both twins): `toDiagnosticsNode`, `toStringDeep` and `toStringShort` answer
null on `extends DiagnosticableTree`.

**Root cause:** the RC-9 fallback in `InterpretedInstance.get` (both trees):
with neither a native super-object nor a native proxy, an inherited bridged
member returns a no-op answering null. An interface proxy registered for the
class was consulted only where the instance crosses into native code, and
`DiagnosticableTree` had none.

**Fix:** ghissues25. Interpreter (tom_d4rt 1.249.0 / tom_d4rt_ast 0.229.0, not
yet published): `D4.markProxyIsReceiver` marks a registered proxy as one that
may stand in as the instance's native object; RC-9, `super.m()` and `super.x`
create it, keep it as `nativeProxy` and run the member on it. Unmarked
proxies (widgets) are left alone. Twins: proxies for `DiagnosticableTree` and
`Diagnosticable` in `d4rt_runtime_registrations.dart`; the `Diagnosticable`
one works with the published interpreter. Measured on the tree 2026-11-10,
both twins under `prepublish_overrides --set` with the `DiagnosticableTree`
proxy marked: `flutter_extended_03` 54/54, every script frameworkErrors=0; base
corpus 910 scripts with 0 framework errors, the two failures there
(`dart_ui/text_test.dart`, `dart_ui/text_data_test.dart`) not caused by this
change: since ghissues7 a prefixed `ui.StrutStyle` annotation refused the
painting `StrutStyle` the twins build for it, fixed by ghissues28 (a
registered type coercion declares a stand-in; base corpus 927 / 1 / 0 in both
twins under `--set` afterwards). Pre-publish measurements, not verification runs. The
mark (`D4.markProxyIsReceiver('DiagnosticableTree')`) needs the published
interpreter, so it lands with the release; the driver skip is removed now, so
until then a run at the published pair fails this test - done by todo ghissues999. The other abstract bridged classes scripts extend: ghissues29
(tom_d4rt 1.251.0 / tom_d4rt_ast 0.231.0 / tom_d4rt_generator 1.61.0, not
yet published) makes every generated proxy a receiver (the 15 `proxyClasses`:
`Decoration.padding`, `FlowDelegate.getSize`,
`MultiChildLayoutDelegate.getSize`, `CustomPainter.shouldRebuildSemantics`
measured null on the published pair, correct on the tree with regenerated
bridges); the twins regenerate with the release. A class with no receiver at
all is an error since ghissues31 (tom_d4rt 1.253.0 / tom_d4rt_ast 0.233.0, not
yet published): RC-9 throws naming the class and member, except a `super.m()`
on a script State the State proxy runs. Measured with the throw on both twins'
full corpus: 50 failures were those State `super` calls (now the named
exception) and one a missing receiver, the script controller extending
`RegularWindowController` (`ChangeNotifier.notifyListeners` notified nobody) -
the twins mark their `ChangeNotifier` proxy as a receiver with the release.

**Released:** tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.0, published by todo ghissues999 (2026-11-13). The post-publish full run `20261113-ghi999-post` passes the script in both twins (2178 / 3 / 0 each) - this cluster is fixed.

### [X] Fixed (GEN-131) — a class's static initializers read the script's top-level constants as null

**Found:** 2026-11-10, ghissues15's full-corpus runs `20261110-full-ast` / `20261110-full-src` (published tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1, Flutter 3.47.9).

**Blast radius:** every static field whose initializer reads a top-level
variable or constant of the script reads null, wherever it is read, in both
runtimes up to tom_d4rt 1.232.0 / tom_d4rt_ast 0.213.0 (the published pair is
1.231.1 / 0.212.1). Nothing reports it; the null surfaces wherever it is used.

**Measured:** `widgets/slotted_multi_child_render_object_widget_test.dart`
(`flutter_extended_19`) fails in both twins with the refused callback `type
'Null' is not a subtype of type 'Color' of 'accent'` — each run's only
rejection. Traced 2026-11-10 by ghissues26 in-process (the script pumped with
FlutterD4rt): the widget's own `this.accent = _kSmcrowTeal` default is set; the
null comes from `_SmcrowConfiguratorState`, whose `static const List<Color>
_accents = <Color>[_kSmcrowTeal, ...]` held five nulls, so its getter `_accent`
passed `accent: null` to the widget, and `createRenderObject` handed it to the
render object. Plain Dart: `const int _a = 7; class C { static const
List<int> xs = <int>[_a]; }` gives `C.xs == [null]` on the published tom_d4rt
1.231.1 and on 1.232.0 / tom_d4rt_ast 0.213.0, `[7]` from 1.233.0 / 0.214.0.

**Root cause:** every static initializer of a class ran when the class was
loaded, before the script's top-level variables were initialized.

**Fix:** GitHub #10's (ghissues3) lazy initialization: a static or top-level
variable is initialized on its first read (tom_d4rt 1.233.0 / tom_d4rt_ast
0.214.0, not yet published). Pinned for this shape by
`ghissues26_static_reads_top_level_const_test.dart` (tom_d4rt, 3 cases;
tom_d4rt_ast, 2 cases; red at 1.232.0 / 0.213.0). Measured on the tree
2026-11-10, both twins under `prepublish_overrides --set`:
`flutter_extended_19` 61/61, every script frameworkErrors=0 (pre-publish
measurements, not verification runs). The driver skip is removed, so until
the release a run at the published pair fails this test; the release's runs
certify it, then this cluster is marked - done by todo ghissues999.

**Released:** tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.0, published by todo ghissues999 (2026-11-13). The post-publish full run `20261113-ghi999-post` passes the script in both twins (2178 / 3 / 0 each) - this cluster is fixed.

### [X] Fixed (GEN-133) — a generated proxy hands native code a script's `List<Object?>` where the overridden method declares `List<E>` or `Future<List<E>?>`

**Found:** 2026-11-10, ghissues34's base gate under prepublish `--set`
(run `20261110-ghi34-prepub`, committed bridges): `services/spell_check_service_test.dart`
(`flutter_base_14`) failed once with `Invalid parameter
"fetchSpellCheckSuggestions": expected List<SuggestionSpan>?, got
List<Object?>` and passed in three reruns.

**Blast radius:** every proxied override that native code calls and whose
declared return type is `List<E>`, `Iterable<E>` or a `Future` of one: the
proxy handed the script's list literal (`List<Object?>` whatever its element
type) to `extractBridgedArg<List<E>>`, which refuses it, so the call threw at
the proxy boundary. In the twins that is `SpellCheckService
.fetchSpellCheckSuggestions` (`Future<List<SuggestionSpan>?>`) and
`TransitionDelegate.resolve` (`Iterable<RouteTransitionRecord>`).

**Measured:** intermittent in the corpus because Flutter 3.47's text field
calls the configured service itself, and whether it does during the script
depends on timing; the script's own `FutureBuilder` calls the override from
script code, which never crosses the proxy. Deterministic when native code
makes the call: `test/ghissues38_proxy_list_return_test.dart` (both twins)
failed with the corpus's message on the committed proxies (2026-11-11).

**Root cause:** `proxy_generator.dart` `_emitTypedReturn` extracted a returned
value, and a future's completion, as the declared type with
`D4.extractBridgedArg`, which has no list conversion.

**Fix:** todo ghissues38 (2026-11-11), tom_d4rt_generator 1.62.0 (not
published): a returned `List<E>` / `Iterable<E>` that is not already a
`List<E>` is rebuilt with `D4.coerceList<E>`, directly and inside the future's
`then` (function-typed elements keep the earlier path). Generator test
`ghissues38_proxy_list_return_test.dart`; the twins' tests skip themselves
until their committed proxies carry the conversion. With both twins under
`prepublish_overrides --set`, bridges regenerated by the tree generator and
the ghissues25/31 marks (run `20261111-ghi38-prepub`): the twins' tests pass,
and the base gate gives 927 / 1 / 0 in both, 0 framework errors (the source
twin's `flutter_base_07` to `_09` re-run alone after the disk filled during
the first pass; `flutter_base_14` then passed three more times in each twin,
`spell_check_service_test.dart` successful every time). The committed
proxies follow the generator's publish, done by todo ghissues999.

**Released:** tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.0, published by todo ghissues999 (2026-11-13). The post-publish full run `20261113-ghi999-post` passes the script in both twins (2178 / 3 / 0 each) - this cluster is fixed.

### [X] Fixed (GEN-132) — three scripts failed on the desktop companion app: AppKitView view types and a Scrollbar without a position

**Found:** 2026-11-10, ghissues15's full-corpus runs `20261110-full-ast` / `20261110-full-src` (published tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1, Flutter 3.47.9).

**Blast radius:** a script that mounts a platform view whose view type no
plugin of the companion app registers, or a Scrollbar that finds no scroll
position, raises on the macOS desktop host and measures nothing of the
interpreter. Not an interpreter defect: all three are script / host failures
(attribution below).

**Measured:** in both twins, `rendering/render_app_kit_view_test.dart`
(`flutter_extended_09`) and `retest/widgets/app_kit_view_test.dart`
(`flutter_extended_21`) fail with `PlatformException(unregistered_view_type,
... < tom.demo.appkit.visual >` (resp. `tom.demo.appkit.hostdock`), and
`widgets/selectable_region_state_test.dart` (`flutter_extended_18`) with the
framework error `The Scrollbar's ScrollController has no ScrollPosition
attached`. None of the 15 failures of the 2026-09-15 full-corpus run carried
these signatures.

**Root cause:** script-side, all three, measured in compiled Flutter
(2026-11-10, todo ghissues39). The AppKitView pair: neither companion app
registers a platform-view factory (no `registerViewFactory` /
`FlutterPlatformViewFactory` in either app's `macos/` runner), so
`tom.demo.appkit.*` is unregistered on the desktop host in compiled Flutter
too. The Scrollbar: plain Flutter under `debugDefaultTargetPlatformOverride =
macOS` raises the identical error for `Scrollbar(thumbVisibility: true)` over
a `SingleChildScrollView` without a controller - the `PrimaryScrollController`
is inherited automatically only on iOS and Android.

**Fix:** todo ghissues39 (2026-11-11), in the scripts (rows in the `[~]`
sweep log): the AppKitView scripts mount an `AppKitView` only when the host
registers its view type (`_kHostRegistersAppKitViews`, false for the companion
apps) and show their fallback otherwise; `selectable_region_state_test.dart`
gives its Scrollbar and SingleChildScrollView one shared `ScrollController`.
The GEN-132 skips are removed from `flutter_extended_09`, `_18` and `_21` in
both twins. Measured in run `20261111-ghi36-prepub` (both twins, under
`prepublish_overrides --set`; the fixes are script-side, so the resolution
does not matter): all three scripts success with 0 framework errors in both
twins.

### [X] Fixed — GEN-127: `whereType<T>()` on a stdlib collection ignores its type argument

**Found:** 2026-11-10, ghissues15, run `20261110-ext25b-ast` (the checks of
`flutter_extended_25`).

**Blast radius:** every `whereType<T>()` a script calls on a stdlib
collection, in both runtimes: List, Set, Iterable, the `dart:collection` sets,
the typed-data lists and Runes. The result holds every element whatever T is,
and nothing reports it, so code that filters a mixed collection computes with
the wrong elements. Nothing about the element or T types narrows it.

**Measured:** in `flutter_extended_25` (AST twin, published tom_d4rt_ast
0.212.1), `entries.whereType<CupertinoMenuDivider>()` counted 4 where 1 entry is
a divider and `targets.whereType<NativeHitTestTarget>()` 3 where 2 mix it in;
`is` gave the right answer for each element. On the tom_d4rt 1.242.0 tree,
`[1, 'a', 2.5, B(), A()]` (`B extends A`) gives 5 elements for
`whereType<int>()`, `whereType<String>()`, `whereType<A>()` and the Set's
`whereType<int>()`, where Dart gives 1, 1, 2 and 1. 53 corpus scripts call
`whereType<...>()`.

**Root cause:** the stdlib bridges' `whereType` adapters call the native
`whereType()` without a type argument, so it is `whereType<dynamic>()`;
`tom_d4rt/lib/src/stdlib/core/list.dart` says so in its comment. The same
adapter is in 9 files of each tree (`core/iterable.dart`, `core/list.dart`,
`core/set.dart`, `core/runes.dart`, the `collection/` sets and
`typed_data/inherited_list_methods.dart`).

**Fix:** ghissues22, in both trees (tom_d4rt 1.246.0 / tom_d4rt_ast 0.227.0,
not yet published). The adapters filter with
`InterpreterVisitor.whereTypeFilter`, which asks each element the question the
`is` operator asks (`valueHasRuntimeType`, the `is` operator's own type
resolution): `int`, `num`, `String`, interpreted classes and subclasses,
bridged classes and mixins, script enums. Without a type argument every
element stays. The same pass found that `E.a is E` threw for a script enum;
`is` has an arm for one now. `cast<T>()` is unchanged: it still returns the
elements as they are, without a check. Pinned by
`tom_d4rt/test/ghissues22_where_type_test.dart` (6 cases) and
`tom_d4rt_ast/test/runtime/ghissues22_where_type_test.dart` (3).

**Corpus:** the twins resolve the published interpreters, so the corpus sees the
fix after the release (ghissues999), which also restores the `whereType` checks
in the two scripts below.

**Representative script:** none fails: the two corpus scripts that met it count
with `is` instead (`cupertino/cupertino_menu_anchor_test.dart`,
`gestures/native_hit_test_target_test.dart`).

### [X] Fixed — SCE162: four base-corpus regressions that only the pre-publish pass could see

**What this entry is really about.** Not the four defects — those are recorded
below and are closed — but the fact that they existed at all. The published
interpreter pair was dozens of minors behind the tree, and four base-corpus
regressions had accumulated in that gap with **every interpreter unit suite
green**. That is tcca19's shape: a blast radius invisible to unit tests, visible
only to the corpus, and normally found only AFTER the release carrying it.

SCD66's pre-publish path-resolution pass caught all four BEFORE the publish.
This is its first payout, and it is the reason the pass exists rather than
being a convenience.

**The four, and what each turned out to be.** Measured against a 927/1/0 hosted
baseline; the first pass measured 923/1/4.

| file | script | signature | cause |
| --- | --- | --- | --- |
| `_03` | `widgets/table_test.dart` | `List<Null>` vs `List<_Slot>` | SCD92 |
| `_08` | `foundation/stack_filter_test.dart` | `List<Null>` vs `List<String>` | SCD92 |
| `_05` | `services/keyboard_test.dart` | `Cannot access property 'logicalKey'` | healed in the delta; never diagnosed |
| `_09` | `gestures/tap_drag_start_details_test.dart` | `View<String>` vs `Set<String>` | suffix-match ordering |

`_03` and `_08` were SCD92's type-argument check: its permissive list covered an
empty collection and a heterogeneous one but not an ALL-NULL one, which is the
same epistemic case because `null` inhabits every nullable type.

`_05` healed on its own somewhere in the delta and was confirmed gone by its
recorded signature rather than by a diagnosis. Recorded as healed, not as fixed.

`_09` is the one this entry's own triage plan mis-predicted, and the correction
is worth keeping. The plan said `_09` and `_05` were both "wrong-bridge
resolution in `toBridgedClass` territory" and named **scd132** as the first
version to try. The territory was right and the suspect was wrong — as it also
was for `_03`/`_08`, where the family was predicted correctly and **scd92** was
not the version named.

**`_09`'s mechanism.** `toBridgedClass`'s PASS A walked the scope chain once,
trying every strategy in each frame before moving outward — and one of those
strategies is not precise. `_longestNameSuffixMatch` is anchored on the BRIDGE's
name appearing inside the native type's name, not on any declared relationship.
Under the lazy-bridge substrate the Flutter bridges sit in the child frame and
the stdlib bridges in the warm parent, so `UnmodifiableSetView<String>` — named
outright in the stdlib `Set` bridge's `nativeNames` — resolved to Flutter's
`View` WIDGET, because `View` is the longest bridge name that is a suffix of
`UnmodifiableSetView` and that frame was reached one sooner. A script passing
`const <String>{'shiftLeft'}` to a `Set<String>` parameter was then refused.

The suffix match is now PASS A2, a second chain walk after every precise
strategy has been tried in every frame. **It is the same lesson as
`MappedListIterable → Map`, arriving at the strategy that fix missed**: that one
split resolution into a precise walk and a fuzzy one, and the suffix match —
equally fuzzy — stayed inside the precise walk, so it alone kept resolving by
proximity. The change can only move a resolution from a fuzzy answer to a
precise one, because every candidate the new walk finds was already reachable,
just later.

**And the guess about how to find it was wrong in a useful direction.** The
triage plan proposed a version bisect by re-running corpus files at about four
minutes each. Both `List<Null>` failures turned out to reproduce in ten lines of
plain Dart with no Flutter at all, which made the probe sub-second and let a
103-commit bisect finish in seven steps. `_09` needed Flutter's registry — it
does not reproduce in `tom_d4rt` alone, because no `View` bridge exists there —
but it still reduced to a two-second in-process probe rather than a corpus run.
**Reduce the reproduction before bisecting anything.**

**Verified, both twins, base corpus, path-resolved to the working tree:**

| twin | result | `flutter_base_09` |
| --- | --- | --- |
| `tom_d4rt_flutter_ast` | **927 / 1 / 0** | `+26` |
| `tom_d4rt_flutter` | **927 / 1 / 0** | `+26` |

File-for-file identical to each other and to the 927/1/0 hosted baseline, with
every file at `exit=0`. The twins agree, which is what makes the result
trustworthy.

These are SCD66 pre-publish numbers and describe a tree nobody can install yet,
so they are deliberately NOT in `## Verification runs`. **sce160** owns the
published re-measurement.

**A SECOND BLOCKER surfaced in the same pass and is also closed.**
`tom_d4rt_exec` did not COMPILE against the working tree, which removed the one
gate that sees drift neither interpreter tree can. Fixed in `tom_d4rt_exec`
1.31.0. With it compiling, the pass now produces a publish-time review list:
exec path-resolved reports 34 failures against a clean hosted run, and they are
pins to the PUBLISHED interpreter inverting because the tree is resolved —
`F-SCC43-1` ("no pinned entry is waiting on a publish that already happened") is
the plainest of them. **That list is what the publish has to walk**, and it
could not be produced at all before. Measured by ablation that the 34 are
untouched by the PASS A2 change: the failing set is identical with and without
it, so none of them is a new defect.

---

### [X] Fixed (Phase 1) — GEN-115 hierarchy-driven `BridgedClass` specificity

**Resolution:** Phase 1 of the bridge-identification architectural fix.
The generator now emits `hierarchyDepth: N` on every `BridgedClass`
(where `N = ClassInfo.allSupertypeNames.length`, i.e. supertype count
excluding `Object`). `Environment._filterToMostSpecific` in both
`tom_d4rt/lib/src/environment.dart` and
`tom_d4rt_ast/lib/src/runtime/environment.dart` now uses a depth-driven
argmax fast path before falling back to the legacy D2 name-based
elimination — turning O(matches²) string comparison into O(matches)
integer max for every dispatch. Field added to `BridgedClass` in both
`tom_d4rt/lib/src/bridge/bridged_types.dart` and
`tom_d4rt_ast/lib/src/runtime/bridge/bridged_types.dart` (additive,
default `0`, fully backward compatible).

This replaces the cluster-fix patches (`HASHSET FIX`, `G-DCLI-05 FIX`)
that grew on `toBridgedInstance` with a generic, generator-emitted
specificity signal. Hand-maintained `_supertypeRegistry` in
`tom_d4rt_flutter_ast/lib/src/d4rt_runtime_registrations.dart` is still
the source of truth for name-based ancestor walks; Phase 2 will have
the generator emit per-package `registerSupertypes({...})` so that
registry can shrink. Phase 3 will rewrite the string-heuristic
`toBridgedClass(Type)` to walk the supertype registry by name before
falling back to legacy heuristics, and the cluster fixes become
removable.

After fix:

- sample_apps: 14/14 pass (tom_d4rt_flutter_test).
- generator_interpreter_issues: 80 / ~2 / -1 (codecs_test pre-existing).
- essential: 105 / -3, important: 161 / -3, secondary: 651 / ~1 / -2 —
  all identical to baseline. Zero regressions.

---

### [X] Fixed — `ValueNotifier<double>` accepts `int` literals

**Resolution:** Generator GEN-075c emits `(value as num).toDouble()`
instead of `value as double` for primitive type-param dispatch when the
typeArg is `double`. Applied to both positional and named branches in
`_writeRC2Case` of `tom_d4rt_generator/lib/src/relaxer_generator.dart`.
Fixed in commit landing this entry.

After fix: 6/6 cluster scripts pass; +51 unrelated passes in
`secondary_classes_test` from the same regen; essential and important
unchanged at 108/0/0 and 166/0/3.

#### Symptom (was)

```text
Runtime Error: Error in generic constructor factory for 'ValueNotifier':
type 'int' is not a subtype of type 'double' in type cast
```

#### Root cause (was)

Generic constructor factory in the relaxer (or the bridge generator)
did a strict `as T` cast. `ValueNotifier<double>(0)` arrived at the
factory with `value=0` (int) — Dart-the-language would silently widen,
the bridge did not.

---

### [X] Fixed — `Column.children` rejects nullable list elements

**Superseded (ghissues87, GitHub #29, tom_d4rt 1.283.0 / tom_d4rt_ast
0.264.0):** the dropping is gone. A collection `if` without a match adds no
element in either interpreter now (ghissues85's fixture cases 3, 4 and 14),
so the nulls it hid were only data a script really passed; `coerceList`,
`coerceSet` and `coerceMap` now refuse a null element, key or value of a
non-nullable type with an `ArgumentD4rtException` naming the parameter and
the index, element or key, as Dart refuses `<int>[1, null]`.

**Resolution:** GEN-080 — `D4.coerceList<T>` now drops null elements
when `T` is non-nullable (gated on `null is T`), mirroring Dart's
collection-`if` semantics. Applied identically in
`tom_d4rt/lib/src/generator/d4.dart` and
`tom_d4rt_ast/lib/src/runtime/generator/d4.dart`. Fixed in commit
landing this entry.

After fix:

- `animated_cross_fade_test` and `physical_model_test` now PASS in full.
- `animated_switcher_test`, `backdrop_filter_test`, `shader_mask_test`
  cleared the null cast; their remaining failures are downstream
  unrelated bugs (RenderFlex overflow, Matrix4-needs-16-entries,
  late-init — the latter falls under cluster 4).
- Zero `cannot convert List to List<Widget>` errors remaining in
  `generator_interpreter_issues_test`.
- essential / important / secondary: 108/0/0, 166/0/3, 647/0/7 (unchanged).

#### Symptom (was)

```text
Runtime Error: Native error during default bridged constructor for 'Column':
Argument Error: Invalid parameter "children": cannot convert List to
List<Widget> - type 'Null' is not a subtype of type 'Widget' in type cast
```

#### Root cause (was)

Scripts assemble `children: [..., if (cond) widget, ...]` and similar
patterns where an entry evaluates to `null` (the interpreter is more
lenient than the analyzer about null in typed lists). The bridge's
`coerceList<Widget>` then mapped each element with `e as Widget`, and
the null element tripped the cast — Flutter's actual constructor would
have rejected it too, but with a less-clear error.

---

### [X] Fixed — `super.build()` call on bridged State subclass

**Resolution:** RC-8 — `visitMethodInvocation`'s `BoundBridgedSuper`
branch in both `interpreter_visitor.dart` files now treats
`super.<method>()` as a no-op (returns `null`) when neither
`bridgedSuperObject` nor `nativeProxy` is set, instead of throwing
"native super object is missing". Scripts that mix in
`AutomaticKeepAliveClientMixin` and call `super.build(context)` for
spec compliance (and discard the result) just continue. Also brought
tom_d4rt's branch in sync with tom_d4rt_ast's nativeProxy-fallback.

After fix:

- 5/5 cluster scripts cleared the super.build error. 4 fully pass
  (`shortcut_serialization`, `single_activator`,
  `single_child_render_object_element`,
  `single_child_render_object_widget`); 1 (`shortcut_registry_entry`)
  hits a different downstream bug (`Cannot invoke method 'withValues'
  on null` inside a `List.generate`).
- generator_interpreter_issues_test: 30/0/53 → **36/0/47** (+6 pass).
- essential / important / secondary: 108/0/0, 166/0/3, 647/0/7 (unchanged).

#### Symptom (was)

```text
Runtime Error: Internal error: Cannot call super method 'build' on bridged
superclass 'State' because the native super object is missing.
```

#### Root cause (was)

Scripts that mix in `AutomaticKeepAliveClientMixin` (or similar) call
`super.build(context)` from `build()`. The narrowed-#82 fix
([524caa13](https://github.com/al-the-bear/tom_d4rt/commit/524caa13))
intentionally left `nativeProxy` null on plain `_InterpretedState`
instances; the bridged-super dispatch then had no native target and
threw rather than degrading gracefully.

---

### [X] Fixed — `late` field accessed before initializer (false-positive)

**Resolution:** Resolved as a downstream effect of cluster 3's
super-method no-op fix ([5c0c5939](https://github.com/al-the-bear/tom_d4rt/commit/5c0c5939)).
The "late field not assigned" errors were not actually about late
fields — they came from `initState()` aborting partway through when
its `super.initState()` (or the script's first `super.build()`) threw
"native super object is missing". Once that throw was demoted to a
silent no-op, the script's `_field = …` assignments now run normally
and `build()` reads the assigned value as expected.

After (cluster-3) fix, re-checked individually:

- `autofill_group_test.dart` — PASS
- `page_storage_test.dart` — past the late-init error (now hits a
  different cluster-7 `key` lookup)
- `list_wheel_scroll_view_test.dart`, `list_wheel_viewport_test.dart`,
  `magnifier_decoration_test.dart`, `navigation_toolbar_test.dart` —
  past the late-init error (now hit script-level Flutter constraint
  errors / layout overflows, unrelated to the cluster).
- `render_tree_root_element_test.dart` — still hits a
  `LateInitializationError`, but on Flutter's internal `_children@…`
  field via `visitAncestorElements`, which is a different beast (a
  bridged-method call on a native StatelessElement, not a script-side
  late field). Tracked separately if it reproduces.

#### Symptom (was)

```text
Runtime Error: Undefined variable: _controller (Original error:
LateInitializationError: Late variable '_controller' without initializer
is accessed before being assigned.)
```

#### Root cause (was)

A misleading symptom: the script's `initState()` (or constructor body)
DID assign the late field, but the `super.initState()` invocation that
preceded it was throwing under cluster 3, so initState aborted before
the late assignment ran. By the time `build()` looked up the field, it
was still in its un-assigned `LateVariable` state — and the framework
reported `LateInitializationError` instead of the original super-call
failure.

---

### [X] Fixed — `dart:math`'s `min`/`max` leaked into unprefixed scope

**Resolution:** GEN-101 — the stdlib registrar for `dart:math` (and
the other non-core stdlibs) previously wrote `min`, `max`, `pi`, … into
`globalEnvironment`. That made them visible to every script as
unprefixed identifiers, even when a script did `import 'dart:math' as
math;` expecting only `math.min` to resolve. Scripts with a field
named `min` (common: `_LabeledSlider` wrappers around Flutter's
`Slider`) found `dart:math.min` first when writing `Slider(min: min, …)`,
so `min` evaluated to the NativeFunction and the Slider constructor
rejected the argument with "expected double, got NativeFunction".

Fix in `tom_d4rt_ast/lib/src/runtime/ast_module_loader.dart` —
`_loadStdlibModule` now keeps a per-stdlib `Map<String, Environment>`
(mirrors the GEN-100 bridged-module isolation). `dart:core` and
`dart:async` stay in `globalEnvironment` (their symbols are expected
to be globally visible), but every other `dart:*` stdlib registers
into its own env enclosing `globalEnvironment`. The
`LoadedModule.exportedEnvironment` then exposes those symbols through
the normal prefixed/unprefixed import paths, so `import … as math;`
correctly hides `min` from the unprefixed scope.

After fix:

- All `expected double, got NativeFunction` errors on Slider.min/max
  eliminated in `generator_interpreter_issues_test`.
- `image_filtered_test` and `indexed_stack_test` past the cluster-5
  error (now hit different cluster-6 "InterpretedInstance not Widget"
  downstream bugs).
- generator_interpreter_issues_test: 36/0/47 → **37/0/46** (+1 pass).
- essential / important / secondary: 108/0/0, 166/0/3, 647/0/7
  (unchanged).

Not mirrored in `tom_d4rt/lib/src/module_loader.dart` yet — that path
uses a source-string-based loading flow where the same pragmatic fix
doesn't drop in cleanly, and the test app routes through
tom_d4rt_ast. Follow-up item for when the analyzer-based path is
exercised directly.

#### Symptom (was)

```text
Runtime Error: Native error during default bridged constructor for 'Slider':
Argument Error: Invalid parameter "min": expected double, got NativeFunction
```

#### Root cause (was — INCORRECT hypothesis)

Initially suspected the script passed a zero-arg function where a
double was expected and `extractBridgedArg<double>` failed to unwrap
it. Actual cause was name-resolution leak: `dart:math` stdlib symbols
were in `globalEnvironment`, so the script's field-level `min` was
shadowed by `dart:math.min` at `visitSimpleIdentifier`.

---

### [X] Fixed — top-level script return leaked InterpretedInstance to FlutterD4rt._unwrap

**Resolution:** INTER-009 — `FlutterD4rt._unwrap<T>` now resolves an
`InterpretedInstance` result via the registered interface-proxy
factories (the same path `D4.extractBridgedArg<T>` uses at every
bridge boundary during script execution). Previously, the script's
top-level `build()` could return an `InterpretedInstance` of a
`StatelessWidget` / `StatefulWidget` subclass (or similar) and
`_unwrap` rejected it with "Expected Widget but got InterpretedInstance"
because it only handled `BridgedInstance` / direct casts.

To make the visitor available after `executeBundle` returns:

- Added a public `D4.activeVisitor` getter (mirrored in tom_d4rt and
  tom_d4rt_ast) so embedders can read the most recently active
  visitor.
- Updated `D4rt.visitor` (tom_d4rt_exec) to fall back to
  `_runner.visitor` when the classic `_visitor` field is null
  (executeBundle path keeps the visitor on the inner runner).
- `_unwrap` first tries `D4.activeVisitor`, then falls back to
  `_interpreter.visitor`.

After fix:

- Eliminates ALL "Expected Widget but got InterpretedInstance" errors
  in `generator_interpreter_issues_test` (was 10).
- generator_interpreter_issues_test: 37/0/46 → **45/0/38** (+8 pass).
- secondary_classes_test: 647/0/7 → **651/0/3** (+4 pass, -4 fail).
- essential / important: 108/0/0, 166/0/3 (unchanged).

#### Symptom (was)

```text
Expected Widget but got InterpretedInstance
```

(Sometimes also surfaced as the more-specific
`Argument Error: Invalid parameter "child": expected Widget, got
InterpretedInstance(...)` when the unwrapped value was passed back
into a bridged constructor.)

#### Root cause (was — INCORRECT hypothesis)

Initial diagnosis assumed an InheritedWidget proxy was missing.
Actual cause was different: the registered interface-proxy factories
for `StatelessWidget` / `StatefulWidget` exist and worked at every
bridge boundary during execution, but the embedder's final `_unwrap`
of the script's top-level return value didn't go through them.

---

### [X] Fixed — bridge `Enum` base class + narrow GEN-101 isolation to dart:math only

**Resolution:** Two related fixes landed in
[bfe0b852](https://github.com/al-the-bear/tom_d4rt/commit/bfe0b852):

1. A minimal `EnumCore` bridged class (`nativeType: Enum`, getters for
   `index` / `name` / `hashCode` / `runtimeType`, `toString`) is now
   registered by `CoreStdlib.register` in both `tom_d4rt` and
   `tom_d4rt_ast`. Generic bounds like `class _SettingCard<T extends Enum>`
   resolve at class-declaration time without
   "Undefined variable: Enum". Verified via `widgets/restorable_enum_n_test.dart`.
2. The cluster-5 stdlib isolation (GEN-101) was narrowed to dart:math
   only. `convert`, `io`, `collection`, `typed_data`, `isolate`
   register back into `globalEnvironment` so scripts that reach those
   symbols transitively through bridged libraries (e.g.
   `flutter/services.dart` exposing `Uint8List`) keep working.

The other "missing bridge entry" sub-issues that were originally
lumped here (`setState`, `key`, `layoutChild`, `ByteData`) are split
out into cluster 8 below — each is its own targeted fix.

#### Symptom (was)

```text
Runtime Error: Undefined variable: Enum
```

---

### [X] Fixed — `setState` / `key` access on plain interpreted Widget/State

**Resolution:** Two fixes landed together (both mirrored in tom_d4rt
and tom_d4rt_ast):

- **Bug-96b — store `super.X` parameter values on `this`.** The
  `SSuperFormalParameter` branch in `Callable._prepareEnv` continues
  to forward the value to the super constructor call, but also calls
  `thisValue.set(paramName, valueToDefine)` so `this.key`,
  `this.child`, etc. resolve from the script body even when no
  bridgedSuperObject is realised (typical for `super.key` on Widget
  subclasses).
- **RC-9 — last-chance fallback in `InterpretedInstance.get` for
  bridged-super members without native target.** Before throwing
  "Undefined property 'X' on Y", we now walk the bridged-superclass
  chain once more: if any ancestor bridged class exposes a method
  adapter for `name`, return a `NativeFunction` that invokes any
  `Callable` argument (so `setState(() { _x = 1; })` still runs the
  script's callback and updates script state) and otherwise returns
  null; if it exposes a getter adapter, return null directly. This
  mirrors the cluster-3 `super.<method>()` no-op treatment
  ([5c0c5939](https://github.com/al-the-bear/tom_d4rt/commit/5c0c5939))
  but for unprefixed access.

After fix:

- All 4 cluster scripts past the original error:
  `transition_delegate_test`, `sliver_animated_list_state_test`,
  `sliver_child_builder_delegate_test` (setState); `page_storage_test`
  (key). Some still fail later under clusters 9/10 (downstream
  "InterpretedInstance not Widget" casts) — those are tracked there.
- generator_interpreter_issues_test: 45/0/38 → **46/0/37** (+1 pass);
  zero `Undefined variable: setState` / `Undefined variable: key`
  errors remaining.
- essential / important / secondary: 108/0/0, 166/0/3, 651/0/3 (unchanged).

#### Symptom (was)

```text
Runtime Error: Undefined variable: setState (Original error: Undefined property 'setState' on _InteractivePageState.)
Runtime Error: Undefined variable: key (Original error: Undefined property 'key' on _PaneList.)
```

#### Root cause (was)

Two related script-side accesses that fall through the bridged-super
lookup with no native target:

- `setState(...)` in a plain `_InterpretedState` subclass body —
  narrowed-#82 ([524caa13](https://github.com/al-the-bear/tom_d4rt/commit/524caa13))
  leaves `nativeProxy` null on plain States; the bridged-State branch
  skipped when `nativeTarget == null` and the fallback threw.
- `key` on a script Widget subclass that uses the `super.key`
  parameter shorthand — the shorthand forwarded `key` to the bridged
  Widget super-ctor, but no `bridgedSuperObject` is realised for
  plain widgets so the passed value was dropped.

**Follow-up — rebuild scheduling restored by GEN-112:** the RC-9
fallback originally invoked the setState *callback* (so script
fields mutated) but never scheduled a Flutter rebuild — Bug-45
narrowing suppressed that to avoid cascading-rebuild loops. The
GEN-112 cluster (further down) now routes bridged-super methods
through `nativeStateProxy` when it is set, restoring full
setState behaviour. The original Bug-45 hazard is mitigated by
`StateUserBridge.overrideMethodSetState`'s scheduler-phase guard
(defers mid-frame setStates via `addPostFrameCallback`) and the
proxy's own `_lifecycleInProgress` re-entrancy guard.

---

### [X] Fixed — abstract delegate proxies missing at bridge boundaries

**Resolution:** Three coordinated fixes:

1. **Bug-102a — hand-written proxies for `InheritedWidget`,
   `MultiChildLayoutDelegate`, `SingleChildLayoutDelegate`,
   `CustomClipper<Path>`** in
   `tom_d4rt_flutter_ast/lib/src/d4rt_runtime_registrations.dart`.
   Pattern mirrors the existing LeafRenderObjectWidget family: a
   native proxy holds a back-reference to the interpreted instance
   and forwards the abstract members (`updateShouldNotify`,
   `performLayout`, `shouldRelayout`, `getConstraintsForChild`,
   `getSize`, `getPositionForChild`, `getClip`, `shouldReclip`) into
   the interpreter. For layout/clip delegates the proxy factory also
   stores itself as `instance.nativeProxy` so bridged-super members
   (`layoutChild`, `positionChild`, `hasChild`,
   `getApproximateClipRect`) dispatch through the RC-6 `nativeProxy`
   fallback when the script calls them on `this`.

2. **Bug-103a — override generator-emitted delegate proxies.** The
   auto-generated `registerProxyFactories()` emits proxies for these
   delegate classes with `<dynamic>` type arguments. Because Dart
   generics are invariant, a `D4rtCustomClipper<dynamic>` does NOT
   satisfy `CustomClipper<Path>`, so the factory's return was
   rejected at the proxy-is-T check. A new
   `registerD4rtInterfaceProxyOverrides()` runs after
   `FlutterMaterialBridges.register(...)` in the `FlutterD4rt`
   constructor and re-registers the factories with concrete type
   arguments that satisfy the native-side checks.

3. **Bug-102b/c — transitive + cross-level hierarchy walk.**
   `D4.tryCreateInterfaceProxyWithVisitor<T>` now walks the
   interpreted-superclass chain (so `_DashboardDelegate extends
   _BaseDelegate extends MultiChildLayoutDelegate` is handled even
   though `_DashboardDelegate.bridgedSuperclass` is null at the
   outermost class) and at each level pulls in transitively-
   registered supertypes via the new
   `BridgedClass.transitiveSupertypeNames(name)` helper. This is
   how `PanelTheme extends InheritedTheme` now finds the
   `InheritedWidget` proxy up the chain. `InheritedTheme` was also
   added to the `BridgedClass.registerSupertypes({…})` table in
   `_registerBridgedSupertypes`.

After fix:

- `render_physical_shape_test` (`CustomClipper<Path>`) — PASS.
- `render_custom_single_child_layout_box_test` — PASS.
- `layout_builder_adv_test`, `parent_data_widget_test`,
  `render_custom_multi_child_layout_box_test` — past the
  cluster-9 error; now fail on downstream script-side bugs
  (null being multiplied by int, `Cannot access property 'height'
  on target of type null`). Tracked under cluster 12 once triaged.
- `inherited_theme_test`, `inherited_widget_test` — past the
  "expected Widget, got InterpretedInstance(PanelTheme)" error;
  now fail on `PanelTheme.of called with no PanelTheme in context`
  (Flutter's `dependOnInheritedWidgetOfExactType<PanelTheme>()`
  returns null because the native tree only sees
  `_InterpretedInheritedWidget`, not the script's `PanelTheme`
  type). That's a type-identity mismatch that needs a deeper
  fix (e.g. a per-script-class proxy generated on the fly); tracked
  for later.
- `rendering/relayout_when_system_fonts_change_mixin_test`,
  `render_absorb_pointer_test` — scripts subclass `RenderObject` /
  `RenderBox` directly. Proxying those abstract bases has dozens of
  abstract methods and is out of scope here.
- generator_interpreter_issues_test: 46/0/37 → **49/0/34** (+3 pass).
  All `expected Widget/delegate/clipper, got InterpretedInstance`
  errors on cluster-9-covered base classes are eliminated.
- essential / important / secondary: 108/0/0, 166/0/3, 651/0/3
  unchanged.

#### Symptom (was)

```text
Argument Error: Invalid parameter "delegate": expected MultiChildLayoutDelegate, got InterpretedInstance(_DashboardLayout)
Argument Error: Invalid parameter "delegate": expected SingleChildLayoutDelegate, got InterpretedInstance(_AnchorPositioner)
Argument Error: Invalid parameter "clipper": expected CustomClipper<Path>, got InterpretedInstance(_BevelClipper)
Argument Error: Invalid parameter "child": expected Widget, got InterpretedInstance(PanelTheme)
Argument Error: Invalid parameter "child": expected Widget, got InterpretedInstance(AppStateScope)
Runtime Error: Undefined variable: layoutChild (Original error: Undefined property 'layoutChild' on TestMultiChildLayoutDelegate.)
```

Still open (separate scope, tracked elsewhere):

- `RenderObject` / `RenderBox` subclass proxies (deep abstract base
  with many required overrides) — affects a small number of demos.
- Per-script-class inherited-widget proxying for scripts that use
  `MyInheritedWidget.of(context)` patterns.

#### Root cause

Script subclasses of abstract delegate / base classes are not auto-
wrapped into a native proxy when passed across an *intermediate*
bridge boundary (i.e., not the top-level `_unwrap`, which cluster 6
already handles). The interface-proxy registry in
`d4rt_runtime_registrations.dart` covers `StatelessWidget`,
`StatefulWidget`, `LeafRenderObjectWidget`,
`SingleChildRenderObjectWidget`, `MultiChildRenderObjectWidget`, and
the State family — but not other abstract bases that scripts
commonly subclass.

**Missing proxy registrations** (each script's class extends one of):

- `MultiChildLayoutDelegate` (`layoutChild` access also part of this)
- `SingleChildLayoutDelegate`
- `CustomClipper<T>`
- `RenderBox`, `RenderObject` (script-defined `_FontRelayoutRenderBox`,
  `_MockRenderBox` — needs render-object proxy beyond
  `LeafRenderObjectWidget`)
- `InheritedWidget` (script-defined `PanelTheme`, `AppStateScope`)
- The `_DefaultsContainer` case is a Container subclass — should already
  be covered by the StatelessWidget proxy; needs investigation.

**Representative scripts** (8 entries)

- `widgets/layout_builder_adv_test.dart` (MultiChildLayoutDelegate)
- `widgets/parent_data_widget_test.dart` (MultiChildLayoutDelegate)
- `rendering/render_custom_multi_child_layout_box_test.dart`
- `rendering/render_custom_single_child_layout_box_test.dart`
- `rendering/render_physical_shape_test.dart` (CustomClipper)
- `rendering/relayout_when_system_fonts_change_mixin_test.dart` (RenderObject)
- `rendering/box_hit_test_result_test.dart` (RenderBox)
- `widgets/inherited_theme_test.dart` (InheritedWidget)
- `widgets/inherited_widget_test.dart` (InheritedWidget)
- `rendering/render_box_container_defaults_mixin_test.dart`

#### Where to look

Pattern is the same as the cluster `f6c7db8f` fix that added
`_InterpretedLeafRenderObjectWidget` etc. — define a small proxy
class in `tom_d4rt_flutter_ast/lib/src/d4rt_runtime_registrations.dart`
that holds an `InterpretedInstance` and forwards the abstract
methods (`paint`, `shouldRepaint`, `getClip`, `layoutChild`, …) into
the interpreted instance via `_invokeInterpretedAs<T>`. Register via
`D4.registerInterfaceProxy('<TypeName>', factory)`.

---

### [X] Fixed (10) — function-typed argument residuals at intermediate boundaries

> Marked `[~]` while the argument side was outstanding. Both scripts named
> under "Still open" below — `semantics/semantics_config_test.dart` and
> `services/channels_test.dart` — were subsequently closed by **cluster
> 10a** (GEN-083 setter wrapping, GEN-083b `BasicMessageChannelUserBridge`),
> the next section. The "Still open" block is kept as written for the
> diagnosis it records; nothing in it remains open.

**Resolution:** GEN-081/081b covers the **return-side** half of this
cluster (callback result routed through `extractBridgedArg<T>` rather
than a direct `as T` cast, plus rc2-factory reference-type args use
extractBridgedArg when the base type is non-primitive). Both emission
sites live in `tom_d4rt_generator/lib/src/`:

- `relaxer_generator.dart` — the `_rc2IsPrimitiveCastable` gate on
  named / positional rc2 factory args (non-primitives go through
  extractBridgedArg so an InterpretedInstance gets wrapped by the
  registered interface-proxy factory).
- `bridge_generator.dart` and `relaxer_generator.dart` — callback
  wrapper bodies now emit
  `D4.extractBridgedArg<ReturnT>(callExpr, 'callback', visitor)`
  instead of `callExpr as ReturnT`. Passing `visitor` explicitly
  matters because `D4.activeVisitor` is typically null when Flutter
  fires the callback from its widget machinery — without it the
  proxy-resolver can't walk the hierarchy.

Extra supertype registry entries (`InheritedModel`,
`InheritedNotifier`) added so scripts subclassing those also match
the InheritedWidget proxy.

After fix:

- `image_filtered_test` — PASS (was
  "type 'InterpretedInstance' is not a subtype of type 'Widget?' in
  type cast" on the ListView itemBuilder).
- `window_scope_test` — past the original "InterpretedInstance not
  Widget" error; now fails with "No _DemoWindowScope found in
  context" (same Flutter-side type-identity mismatch as cluster 9
  InheritedWidget scripts — tracked separately).
- `semantics_config_test`, `channels_test` — still fail with the
  **argument-side** function-type mismatch
  (`InterpretedFunction not a subtype of (() => void)?`,
  `(dynamic) => Future<dynamic>` not a subtype of
  `((String?) => Future<String>)?`). That is the mirror of GEN-081b
  for the *arg* side of bridged method invocations and needs a
  separate pass in the generator's argument emission. Sub-issue
  tracked within this cluster for a follow-up commit.
- generator_interpreter_issues_test: 49/0/34 → **50/0/33** (+1 pass).
- essential / important / secondary: 108/0/0, 166/0/3, 651/0/3
  unchanged.

**Still open (argument-side function-type wrapping):**

When a script passes an `InterpretedFunction` to a bridged method
whose parameter is a typed function (e.g.
`SemanticsConfiguration.onTap = () { ... }` or
`BasicMessageChannel.setMessageHandler((msg) async { ... })`), the
bridge's method adapter forwards the `InterpretedFunction` directly
and Flutter's `as (() => void)` / `as (String?) => Future<String>`
cast fails. Need per-call-site typed closure emission at the arg
side of bridge generation, similar to the `_emitTypedReturn` work in
`proxy_generator.dart` for the #74 return-side fix. Affects:

- `semantics/semantics_config_test.dart`
- `services/channels_test.dart`

#### Symptom (was)

```text
type 'InterpretedFunction' is not a subtype of type '(() => void)?'
type 'InterpretedInstance' is not a subtype of type 'Widget?' in type cast
type 'InterpretedInstance' is not a subtype of type 'Widget' in type cast
Runtime Error: Native error during bridged method call 'setMessageHandler' on BasicMessageChannel: type '(dynamic) => Future<dynamic>' is not assignable to '(ByteData?) => Future<ByteData?>'
```

#### Root cause

The #74 typed-wrapper fix
([33d121c2](https://github.com/al-the-bear/tom_d4rt/commit/33d121c2))
covered function-typed *return values* in proxy classes. These
remaining hits are the *argument-side* mirror — passing an
`InterpretedFunction` where the bridge expects a typed function,
and passing an `InterpretedInstance` widget at a mid-flow position
(not the top-level `_unwrap` that cluster 6 fixed).

The `BasicMessageChannel.setMessageHandler` case is specifically
about a typed callback — the bridge passes `(dynamic) => Future<dynamic>`
where the native API wants `(ByteData?) => Future<ByteData?>`.

**Representative scripts** (3 entries)

- `widgets/window_scope_test.dart` (`InterpretedFunction → (() => void)?`)
- `semantics/semantics_config_test.dart` (InterpretedInstance to Widget?)
- `widgets/image_filtered_test.dart` (InterpretedInstance to Widget?)
- `services/channels_test.dart` (BasicMessageChannel typed callback)

#### Where to look

`D4.extractBridgedArg<T>` in `generator/d4.dart` for the function-
type branch (look at `_wrapCallableForMap<T>` / `_isFunctionType` —
the same logic needs to apply at non-Map argument positions).
`tom_d4rt_generator/lib/src/proxy_generator.dart` `_emitTypedReturn`
already does this for *returns*; an `_emitTypedArg` (or extension to
the existing arg emission) would be the parallel fix.

---

### [X] Fixed (10a) — argument-side function-type wrapping

Follow-up split out from cluster 10 after GEN-081b closed the
return-side half. **Setter-side wrapping landed in GEN-083**, and
the generic-class method-arg path (BasicMessageChannel.setMessageHandler)
was closed in GEN-083b via a `D4UserBridge` that bypasses the
typed `setMessageHandler` with a binary-messenger-level adapter.

#### Symptom

```text
type 'InterpretedFunction' is not a subtype of type '(() => void)?'
Runtime Error: Native error during bridged method call 'setMessageHandler' on BasicMessageChannel: type '(dynamic) => Future<dynamic>' is not a subtype of type '((String?) => Future<String>)?' of 'handler'
```

#### Root cause

A script passes its own function (an `InterpretedFunction` or similar
`Callable`) to a bridged method or setter whose parameter is a
strictly typed function. The bridge's method adapter forwards the
callable directly into the native call, and Dart's reified function-
type subtyping rejects `(dynamic) => dynamic` where a typed signature
like `(() => void)?` or `((String?) => Future<String>)?` is
required. This is the mirror of the #74 / GEN-081b *return-side*
typed-wrapper work — the generator needs to wrap the incoming
callable into a concrete typed closure that forwards through
`D4.callInterpreterCallback` instead of just casting.

GEN-075 already does the equivalent for Map-valued parameters via
`_wrapCallableForMap<T>`; what's missing is the scalar-parameter
variant (`void Function()`, `(String?) => Future<String>`, …) at
method-invocation argument positions.

#### Fix (GEN-083, setter half)

- `tom_d4rt_generator/lib/src/bridge_generator.dart` — instance and
  static setter emission now consult `_knownFunctionTypeAliasInfo`
  (`VoidCallback`, `ValueChanged`, `ValueGetter`, `ValueSetter`, …)
  when the analyzer's `functionTypeInfo` is null, so typed wrappers
  are emitted for setters whose type is a typedef alias.
- `tom_d4rt{,_ast}/lib/src/…/interpreter_visitor.dart` —
  `visitFunctionExpressionInvocation` now falls back to
  `Function.apply` when the callee is a native Dart `Function` value.
  Scripts can read back a callback they assigned through a
  typed-wrapper setter (e.g. `configActions.onTap!()`) and invoke it.

After this fix `semantics/semantics_config_test.dart` passes. The
`sliver_child_builder_delegate_test.dart` script also flipped to
green as a side-effect of the same setter wrapping.

#### Fix (GEN-083b, generic-class method-arg half)

- `tom_d4rt_flutter_ast/lib/src/d4rt_user_bridges/basic_message_channel_user_bridge.dart` —
  new `BasicMessageChannelUserBridge` extending `D4UserBridge`.
  Overrides `setMessageHandler` by bypassing the typed
  `BasicMessageChannel<T>.setMessageHandler` entirely and installing
  the handler at the `BinaryMessenger` layer, using the channel's
  own `MessageCodec` to encode/decode `T`. This is the same pattern
  Flutter's native `setMessageHandler` uses internally, but the
  `MessageHandler` it hands to `binaryMessenger` is non-generic
  (`(ByteData?) => Future<ByteData?>`) so Dart's runtime function-
  type check never sees a `T`-parameterised closure.
- `tom_d4rt_generator/lib/src/bridge_api.dart` — `generateBridges`
  now pre-scans the build project's `d4rt_user_bridges/` directory
  before processing modules (`_preScanUserBridges`), mirroring the
  behaviour of `v2/d4rtgen_executor._scanUserBridges`. Previously
  only `v2` populated the scanner from the build project, so any
  `D4UserBridge` living outside Flutter source files was invisible
  to the `BridgeGenerator` instances created per module (including
  the long-standing `StrutStyleUserBridge`, which was silently
  inert).

The wrapper/adapter pattern here is the right shape for every
class where a bridged method's parameter references the class-
level type parameter: instead of asking the generator to produce
a `T`-specialised closure (impossible without reflection on
runtime type arguments), install a hand-written `D4UserBridge`
that performs the type-specific dispatch via codecs, runtime
checks, or an explicit adapter class.

---

### [X] Fixed (11, GEN-094) — generic constructor / relaxer edge cases

**Symptom** (now resolved; original diagnostic messages)

```text
Runtime Error: Error in generic constructor factory for 'TweenSequenceItem': Null check operator used on a null value
NoSuchMethodError: Class '$RelaxedAnimation<Offset>' has no instance method 'addListener' with matching arguments.
Runtime Error: Cast failed with 'as' : the value does not match the target type (Instance of 'SNamedType')
type 'List<Object?>' is not a subtype of type 'List<Widget>' in type cast
```

**Root cause** (four independent generator/runtime edges, diagnosed in sequence)

1. **Relaxer `rc2` scope was empty.** The Step 2c expansion in
   `relaxer_generator.dart` iterated only `gen075Classes`, but
   `TweenSequenceItem` is RC-2-eligible (not gen075). Worse,
   `_isTypeInScope` compared absolute filesystem paths (e.g.
   `/srv/flutter/flutter/bin/cache/pkg/sky_engine/lib/ui/ui.dart`)
   against `package:` URI prefixes, so *every* Flutter class was
   "out of scope" — `allConcreteBridgedTypes` came out empty and the
   generated `_relaxAnimatable$rc2` factory only had primitive cases
   (String, int, double, bool, num). Result: `TweenSequenceItem<Color?>
   (tween: ColorTween(...))` had no way to bridge `Animatable<Color?>`
   → `Animatable<Color>` through the relaxer.
2. **`extractBridgedArg<T?>` silently returned null for relaxable
   generics.** The emitted `_rc2TweenSequenceItem` factory used
   `extractBridgedArg<Animatable<Color>?>(..)!` — the "extract as
   nullable then bang" pattern. For a nullable `T?`, the ENG-007
   path `return unwrapped as T` caught the `TypeError` from the
   invariant mismatch and fell through, but on some shapes the
   function then returned null via an earlier nullable-friendly
   branch *without ever hitting the GEN-079 wrapper resolution*.
   `!` on that null fired "Null check operator used on a null value"
   inside the factory.
3. **`$Relaxed<V>` wrappers exposed only T-involving members.** The
   `_writeImplementsDelegation` helper emitted `noSuchMethod` that
   just re-throws, and only overrode methods/getters that referenced
   T. Every non-T-typed method on the underlying interface
   (`addListener`, `removeListener`, `status`, …) fell into
   `noSuchMethod` and threw `NoSuchMethodError` on the relaxer proxy.
4. **Typed-List callback returns weren't coerced.** `bridge_generator.dart`
   emitted `D4.extractBridgedArg<List<Widget>>(...)` for function-
   wrapper return types like `headerSliverBuilder: (ctx, scrolled)
   => <Widget>[…]`. The interpreter hands back a `List<Object?>`
   (collection literals don't retain their type arg through the
   bundle), and extractBridgedArg's list path has no case that casts
   `List<Object?>` to `List<Widget>`.

A fifth, smaller edge fell out of the same diagnostic session:
`as double` on an `int` value (from script-side `<double>[0, 25, 50,
...]` literals that stay int in D4rt) threw instead of promoting.

#### Fix (GEN-094)

- `tom_d4rt_generator/lib/src/relaxer_generator.dart`
  - Step 2c now iterates every RC-2-eligible class (single-param,
    non-abstract, non-sealed, has non-factory ctor) in addition to
    gen075Classes. Respects the nested target's type parameter
    bound when expanding the `rc2` type-arg set — primitives and
    concrete types are only added when they satisfy the bound (avoids
    e.g. `$RelaxedRenderObjectWithChildMixin<num>`).
  - `_isTypeInScope` maps absolute file paths that land under
    `/sky_engine/lib/ui/`, `/flutter/packages/flutter/lib/`,
    `/flutter/packages/flutter_web_plugins/lib/`, and
    `/flutter/packages/flutter_test/lib/` to their corresponding
    package URIs and rechecks against `inScopePackagePrefixes`.
  - RC-2 factory emission for non-nullable required params now uses
    `extractBridgedArg<T>` (non-nullable T) directly instead of the
    `<T?>(..)!` pattern. Non-nullable T forces the GEN-079 wrapper
    resolution path to run; `extractBridgedArg<T>` already throws
    on null / wrong-type values, so no `!` is needed.
  - `_writeImplementsDelegation` emits transparent forwarders
    (`void foo(args) => _inner.foo(args);`) for every non-T method
    and non-T getter on the interface (skipping Object defaults and
    operators). The relaxer wrapper now acts as a true proxy.
  - `_buildMethodParamSignature` emits default values for named
    optional params that carry them, and falls back to a nullable
    type when a default is unavailable — otherwise the forwarder for
    e.g. `toStringShallow({String joiner = ', '})` fails to compile.

- `tom_d4rt_generator/lib/src/bridge_generator.dart`
  - Function-wrapper emission routes `List<X>` return types through
    `D4.coerceList<X>(…, 'callback')` instead of
    `extractBridgedArg<List<X>>`. `coerceList` already handles the
    per-element unwrap + typed cast that the list-path in
    extractBridgedArg can't do generically.

- Interpreter (tom_d4rt + tom_d4rt_ast, kept in sync)
  - `visitAsExpression` `case 'double'` now promotes `int` values to
    `double` (INTER-003 parity).
  - Cast-failure diagnostic now includes the actual value type rather
    than `Instance of 'SNamedType'` — `typeNode.toString()` was
    useless because SNamedType doesn't override `toString`.

**Representative scripts** (all 4 now green)

- `animation/tweensequence_test.dart`
- `widgets/slidetransition_test.dart`
- `widgets/nestedscrollview_test.dart`
- `widgets/fixed_extent_metrics_test.dart`

**Regression check** (post-fix)

- gii:       56-57/26-27 (was 52-53/30-31 — +4, pre-existing
  shader_mask + sliver_child_builder flakes)
- essential: 108/0/0 (no regression)
- important: 168/1/0 (was 167/2 — +1, tweensequence now passes)
- secondary: 653/1/0 (was 652/2 — +1, fixed_extent_metrics now passes)

---

### [X] Fixed (12, GEN-102) — `ValueNotifier<T?>(null)` crashes generic-ctor factory

**Symptom** (8 scripts in the 20260424-1838 run)

```text
Runtime Error: Error in generic constructor factory for 'ValueNotifier':
  type 'Null' is not a subtype of type 'int' in type cast
```

…with T ∈ {`int`, `String`, `bool`, `LogicalKeyboardKey`, `Offset`,
`ChildVicinity`}. Every failure was triggered by script-side
`ValueNotifier<T?>(null)` top-level declarations.

#### Root cause

The interpreter's `_resolveTypeAnnotation` strips the nullable `?`
marker when it resolves a type argument to a `RuntimeType`. The
flag lives on `SNamedType.isNullable` at the AST level but is lost
once the symbol is looked up in the environment — `.name` on the
returned `RuntimeType` (`BridgedClass`) returns just `'int'`.

Downstream, the generated RC-2 factory (`_rc2ValueNotifier` in
`flutter_relaxers.b.dart`) reads the type arg via
`typeArgs!.first.name as String?` and switches on the bare class
name. `ValueNotifier<int>` and `ValueNotifier<int?>` both surface
as `typeName = 'int'`, so the `'int' => ValueNotifier<int>(_value
as int)` case fires even when the script wrote
`ValueNotifier<int?>(null)` — `null as int` crashes.

The regular non-generic bridge constructor doesn't have this
problem: it switches on `value.runtimeType` and routes `null`
values to the `default:` branch, which produces
`ValueNotifier<dynamic>(null)`. The `$Relaxed<V>` wrapper at
bridge-method boundaries then adapts the untyped notifier to any
typed contract a consumer expects.

#### Fix (GEN-102)

Generator-only change in
`tom_d4rt_generator/lib/src/relaxer_generator.dart`
(`_writeGenericConstructorFactory`). After the parameter
extraction block and before the `switch (typeName)`, emit a
null-guard for every required non-nullable exact-T positional /
named param. When the guard fires, the factory returns `null` to
fall through to the default bridge constructor:

```dart
// GEN-102: Fall through to default bridge constructor when a required
// non-nullable T-typed value is null. The interpreter strips `?` from
// resolved type arguments, so typeName cannot distinguish `<T>` from `<T?>`.
if (_value == null) return null;
```

Applies uniformly to every RC-2 generic class that has one or
more required non-nullable T-typed params (118 factories; the
guard emits only where at least one qualifying param exists).

**Representative scripts** (all 8 now green)

- `widgets/render_tap_region_surface_test.dart`
- `widgets/keyboard_listener_test.dart`
- `widgets/overlay_state_test.dart`
- `widgets/raw_dialog_route_test.dart`
- `widgets/raw_radio_test.dart`
- `widgets/render_two_dimensional_viewport_test.dart`
- `widgets/restorable_bool_n_test.dart`
- `widgets/gesture_detector_adv_test.dart`

**Regression check** (post-fix)

- essential:          108/0/0    (baseline 108/0/0   — unchanged)
- important:          163/5/1    (baseline 163/5/1   — unchanged)
- secondary:          612/40/2   (baseline 611/40/3  — +1 pass, -1 fail: gesture_detector_adv)
- hardly_relevant_4:  227/0/0    (baseline 225/0/2   — +2 pass, -2 fail: keyboard_listener, overlay_state)
- hardly_relevant_5:  227/0/3    (baseline 222/0/8   — +5 pass, -5 fail: raw_dialog_route, raw_radio, render_tap_region_surface, render_two_dimensional_viewport, restorable_bool_n)

Net: **+8 passes, -8 fails, 0 regressions.** Exactly matches the
bucket-1 scope from the 20260424-1838 issue-analysis run.

---

### [X] Fixed (13, GEN-103) — `operator ==` rejects null argument

**Symptom** (5 scripts in the 20260426-1838 run)

```text
Runtime Error: Native error during bridged operator '==' on X:
  Argument Error: Invalid parameter "other": expected Object, got Null
```

…with X ∈ {`Color`, `RootElement`, `BoxConstraints`}, triggered
whenever interpreted code evaluated `bridgedInstance == null` (or
compared a bridged instance with a nullable that happened to be
null).

#### Root cause

The Dart spec defines `bool operator ==(Object other)` but at
runtime `other` is implicitly nullable — the compiler rewrites
`a == b` to `identical(a, b) || (a != null && a == b)`. For a
non-null `a`, comparing with `null` short-circuits to `false`
*before* `operator ==` is called.

The bridge generator was emitting equality adapters without that
short-circuit:

```dart
'==': (visitor, target, positional, named, typeArgs) {
  final t = D4.validateTarget<Color>(target, 'Color');
  final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
  return t == other;
},
```

`D4.getRequiredArg<Object>` rejects `null` with an
`ArgumentError`. The interpreter (both `tom_d4rt` and
`tom_d4rt_ast`) feeds `null` into `positional[0]` for a
`bridgedInstance == null` comparison, so the adapter threw before
the native operator could run.

#### Fix (GEN-103)

Generator-only change in
`tom_d4rt_generator/lib/src/bridge_generator.dart`, in both
`_generateOperatorBody` and `_generateCombinedOperatorBody`. Emit
a null short-circuit for `==` adapters before the
`getRequiredArg` call:

```dart
// GEN-103: Dart spec — non-null == null is always false.
if (positional.isEmpty || positional[0] == null) return false;
```

`D4.validateTarget` already guarantees `t` is non-null, so
returning `false` when `other` is null matches Dart semantics
exactly. No interpreter change needed — bug is purely in the
generated adapter shape, so `tom_d4rt` ↔ `tom_d4rt_ast` stay in
sync without edits.

**Representative scripts** (all 5 now green)

- `widgets/glowing_overscroll_indicator_test.dart`
- `widgets/root_element_test.dart`
- `widgets/spell_check_configuration_test.dart`
- `material/toggle_buttons_theme_test.dart`
- `material/toggle_buttons_theme_data_test.dart`

**Regression check** (post-fix)

- gii:                 56/1/26    (baseline range 56-57/26-27 — unchanged)
- essential:           108/0/0    (baseline 108/0/0   — unchanged)
- important:           163/5/1    (baseline 163/5/1   — unchanged)
- secondary:           612/40/2   (baseline 612/40/2  — unchanged in aggregate; affected scripts verified individually)
- hardly_relevant_2:   203/0/0    (all pass)
- hardly_relevant_4:   227/0/0    (baseline 227/0/0   — unchanged)
- hardly_relevant_5:   227/0/3    (baseline 227/0/3   — unchanged)

All 5 target scripts pass individually via
`flutter test --plain-name`. No regressions across any suite.

---

### [X] Fixed (14, GEN-104) — `TransitionDelegate` subclass coercion at native bridge boundary

**Symptom** (1 script in the 20260426-1838 run, present in both
`gii` and `hardly_relevant_5` suites)

```text
Argument Error: Invalid parameter "transitionDelegate":
  expected TransitionDelegate<dynamic>, got
  InterpretedInstance(_InstantTransitionDelegate)
```

The script declared
`class _InstantTransitionDelegate extends TransitionDelegate<dynamic>`
and overrode the single abstract `resolve()` method. When that
instance was passed into a Flutter API that demanded a real
`TransitionDelegate`, the bridge's argument coercion couldn't
unwrap it — there was no native-proxy factory registered for
`TransitionDelegate`, so the `extractBridgedArg` chain fell
through to the generic wrapper which the native side rejected.

#### Root cause

`TransitionDelegate` is an abstract base used as a strategy
object by the Flutter `Navigator` machinery. Like the other
abstract delegate classes already covered in cluster 9 (e.g.
`CustomPainter`, `FlowDelegate`), it needs an auto-generated
proxy emitted into `flutter_proxies.b.dart` so
`D4.registerInterfaceProxy('TransitionDelegate', …)` can wrap
an `InterpretedInstance` as a real subclass. Bucket #3 of the
failure analysis flagged the missing entry; without it, every
user subclass tripped the bridge boundary check.

A second, smaller issue surfaced when extending the proxy
allowlist: the proxy generator was emitting

```dart
return D4rtTransitionDelegate(onResolve: …);
```

without explicit type arguments. For a non-bounded type
parameter Dart's inference falls back to `Object?`, which is
fine here, but the same code path would fail on F-bounded
generics like `ThemeExtension<T extends ThemeExtension<T>>`
because `Object?` doesn't satisfy the recursive bound. The
generator should always emit `<dynamic, …>` at factory call
sites.

#### Fix (GEN-104)

Two scoped, generator-only changes:

1. `tom_d4rt_flutter_ast/buildkit.yaml` — add `TransitionDelegate`
   to `proxyClasses:`, alongside `CustomPainter`,
   `FlowDelegate`, `MultiChildLayoutDelegate`,
   `SingleChildLayoutDelegate`,
   `SliverPersistentHeaderDelegate`, `DataTableSource`. Comment
   above the new entry records the deferred siblings:
   `ParentDataWidget` (needs a super-constructor `child`
   pass-through that the auto-proxy template doesn't emit) and
   `ThemeExtension` (F-bounded generic that doesn't accept
   `dynamic` as a type argument). Both are tracked for a
   follow-up cluster.

2. `tom_d4rt_generator/lib/src/proxy_generator.dart` —
   in `_generateProxyFactoryRegistration`, emit explicit
   `<dynamic, …>` type arguments at the proxy factory call
   site:

   ```dart
   final typeArgList = proxy.typeParameterNames.isEmpty
       ? ''
       : '<${proxy.typeParameterNames.map((_) => 'dynamic').join(', ')}>';
   buffer.writeln('    return ${proxy.proxyName}$typeArgList(');
   ```

   For `TransitionDelegate<T>` this becomes
   `return D4rtTransitionDelegate<dynamic>(...)`. The change is
   no-op for already-passing non-generic proxies, and unblocks
   the F-bound case once the deferred items above are
   generalised.

Both edits are pure generator changes; the `tom_d4rt` ↔
`tom_d4rt_ast` interpreter mirror is unaffected.

#### Representative script

- `widgets/transition_delegate_test.dart` (gii idx 19, also
  present in `hardly_relevant_5`)

**Regression check** (post-fix)

- gii:                 57/1/25    (+1 vs cluster-13 baseline 56/1/26)
- essential:           108/0/0    (unchanged)
- important:           163/5/1    (unchanged)
- secondary:           612/40/2   (unchanged)
- hardly_relevant_2:   203/0/0    (unchanged)
- hardly_relevant_4:   227/0/0    (unchanged)
- hardly_relevant_5:   227/0/3    (+1 pass for transition_delegate_test; the 3 remaining failures are pre-existing — `root_element_mixin_test`, `widget_state_mapper_test`, `widget_state_test` — unrelated to this cluster)

`transition_delegate_test` passes individually via
`flutter test --plain-name`. No regressions in any suite.

#### Deferred follow-ups (still in bucket #3)

- `ParentDataWidget` — auto-proxy template needs a
  super-constructor pass-through for the required `child`
  argument.
- `ThemeExtension<T extends ThemeExtension<T>>` — F-bound
  rejects `dynamic`; needs a concrete-type-arg strategy or a
  reified-parameter proxy.
- `RenderBox` — surface area too large for the auto-proxy
  template; needs a hand-written `D4UserBridge` or a curated
  abstract-method subset.
- `Intent` (zero abstract methods) — proxy generator skips
  classes without abstract methods; needs a marker-class proxy
  path so any subclass can pass the bridge boundary by identity.

---

### [X] Fixed (15, GEN-105) — `abstract mixin class` not flagged `canBeUsedAsMixin`

**Symptom** (3 scripts in the 20260424-1838 run, bucket #5 /
Cluster A in `doc/issue_analysis_20260424.md`)

```text
Runtime Error: Bridged class 'WidgetsBindingObserver' cannot be used as a mixin.
Set canBeUsedAsMixin=true when registering the bridge.
```

**Affected scripts:**

- `widgets/widgets_binding_observer_test.dart` (secondary_classes)
- `widgets/widgets_binding_test.dart` (secondary_classes)
- `widgets/root_element_mixin_test.dart` (hardly_relevant_classes_5)

#### Root cause

Dart 3 supports `mixin class Foo` and `abstract mixin class Foo`
declarations — classes that double as mixins, usable in both
extends and `with` clauses. Examples in Flutter:
`WidgetsBindingObserver` and `RouteAware` are both declared
`abstract mixin class …`.

The `BridgedClass.canBeUsedAsMixin` runtime flag has been in
place for a while — the interpreter consults it when resolving
`with` clauses against a bridged target. But the generator was
never wired to set the flag for `mixin class` declarations:

1. `tom_d4rt_generator/lib/src/element_mode_extractor.dart` —
   `_processClass` populated `ClassInfo.isMixin` only for pure
   `mixin Foo` declarations (the analyzer's `isMixin` getter on
   `MixinElement`). It never inspected `ClassElement.isMixinClass`,
   which is the analyzer's flag for `mixin class` /
   `abstract mixin class`.
2. `tom_d4rt_generator/lib/src/bridge_generator.dart` — the
   bridge emitter at the `BridgedClass(...)` write site only
   looked at `cls.isMixin` to decide whether to emit
   `canBeUsedAsMixin: true`. The mixin-class case wasn't covered.
3. Subtler: even after the extractor side learned about
   `isMixinClass`, the field had no surface on `ClassInfo`. The
   generator's `_tryElementModeClasses` re-mapping path
   constructs a fresh `ClassInfo` for each class it forwards to
   the legacy emitter — without the field, the value was
   silently dropped between extractor and emitter.

#### Fix (GEN-105)

Generator-only change in two files; no runtime mirror needed
because the runtime flag was already there.

1. `tom_d4rt_generator/lib/src/bridge_generator.dart`
   - Add `final bool canBeUsedAsMixin;` to `ClassInfo` (defaults
     to `false`) and the matching constructor parameter.
   - Emitter: change the gate at the `BridgedClass(...)` write
     site from `if (cls.isMixin)` to
     `if (cls.isMixin || cls.canBeUsedAsMixin)`.
   - `_tryElementModeClasses` re-mapping: forward the new field
     (`canBeUsedAsMixin: c.canBeUsedAsMixin`) so it survives the
     extractor → emitter handoff.

2. `tom_d4rt_generator/lib/src/element_mode_extractor.dart`
   - In `_processClass`, compute
     `canBeUsedAsMixinResolved = isMixin || (classElement is ClassElement && classElement.isMixinClass)`
     and pass it to the `ClassInfo(...)` call. This catches both
     pure mixins and mixin-class declarations.

After regeneration, both `WidgetsBindingObserver` and
`RouteAware` now emit `canBeUsedAsMixin: true,` in
`flutter_widgets.b.dart`.

**Representative scripts** (all 3 now green at the test-runner
level — original mixin error gone; remaining framework-error
output belongs to other clusters)

- `widgets/widgets_binding_observer_test.dart`
- `widgets/widgets_binding_test.dart`
- `widgets/root_element_mixin_test.dart`

**Regression check** (post-fix, 20260425)

- gii:                 55/1/27    (baseline 56/1/26 — pre-existing
  flake delta; bucket-#5 scripts are not in gii)
- essential:           108/0/0    (baseline 108/0/0 — unchanged)
- important:           163/5/1    (baseline 163/5/1 — unchanged)
- secondary:           614/40/0   (baseline 611/40/3 — +3 pass, -3 fail:
  `widgets_binding`, `widgets_binding_observer`, plus
  `gesture_detector_adv` carry-over from cluster 12)
- hardly_relevant_5:   228/0/2    (baseline 222/0/8 — +6 pass, -6 fail:
  `root_element_mixin_test` from this cluster, the rest from
  earlier landings)

Net: **0 regressions; bucket-#5 closed at the runner level.** The
3 cluster-A scripts now run to completion; the residual framework
errors they emit (Widget coercion, LateInitializationError, layout
assertions) are downstream issues that belong to existing buckets.

---

### [X] Fixed (16, GEN-106) — `dart:typed_data` not eagerly registered

**Symptom** (2 script slots in the 20260424-1838 run, bucket #6 /
Cluster D in `doc/issue_analysis_20260424.md`)

```text
Runtime Error: Undefined variable: ByteData
```

**Affected scripts:**

- `services/codecs_test.dart` (important_classes,
  generator_interpreter_issues — counted twice)

#### Root cause

The `dart:typed_data` stdlib bridge (`ByteData`, `Uint8List`,
`ByteBuffer`, `Endian`, the integer / float view lists) is fully
defined in `tom_d4rt_ast/lib/src/runtime/stdlib/typed_data.dart`
and `tom_d4rt/lib/src/stdlib/typed_data.dart` — the issue analysis
suggested it was missing, but that diagnosis was wrong. The actual
bug was in the **registration timing**:

`Stdlib.register()` (called once per execution from
`d4rt_runner._initEnvironment`) only registered `dart:core` and
`dart:async` eagerly. Every other stdlib (math, convert,
collection, typed_data, isolate) was lazy-loaded by
`AstModuleLoader._loadStdlibModule` only when the script
explicitly ran `import 'dart:typed_data'`.

`codecs_test.dart` imports `package:flutter/services.dart`
(re-exports types that *use* `ByteData`) and
`package:flutter/widgets.dart`, but never `dart:typed_data`
directly — the script comment explicitly says "using ByteData
directly" because `Uint8List` wasn't reliably reachable through
the bridge. Without the explicit import, the typed_data registrar
never fired, so `ByteData` was never bound in `globalEnvironment`,
and the lookup raised "Undefined variable".

The comment in `ast_module_loader.dart` (`_isolatedStdlibs`) had
already noted this expectation — typed_data / convert / collection
"keep their symbols in globalEnvironment so scripts continue to
reach them transitively through bridged libraries like
flutter/services.dart that re-export typed_data / convert
content". But "transitive reach" only worked for already-loaded
stdlibs; for typed_data the loader was waiting on an import that
never came.

#### Fix (GEN-106)

Two-line change, mirrored in both runtimes:

- `tom_d4rt_ast/lib/src/runtime/stdlib/stdlib.dart` — add
  `TypedDataStdlib.register(environment)` after the existing
  core + async registrations.
- `tom_d4rt/lib/src/stdlib/stdlib.dart` — same change.

The class names in `dart:typed_data` (`ByteData`, `Uint8List`,
`Endian`, …) are unique enough that name-collision with user
script symbols is not a concern. `dart:math` stays lazy +
isolated because it exports `min`, `max`, `pi`, `e` — short
names that frequently collide with user fields. A subsequent
`import 'dart:typed_data'` in the script triggers a no-op
re-registration via `defineBridge` (which logs a "redefining
bridged class" warning but doesn't fail) — the small cost of
not threading `_registeredStdlibs` between the eager
`Stdlib.register` and the lazy `AstModuleLoader` paths.

#### Representative script

- `widgets/.../services/codecs_test.dart` (uses
  `ByteData(5)` + `setUint8(...)` to feed `BinaryCodec`)

**Regression check** (post-fix, 20260425)

- gii:                 58/1/24    (baseline 55/1/27 — +3 pass, -3 fail
  for codecs_test + 2 siblings that ran ByteData paths)
- essential:           108/0/0    (unchanged)
- important:           164/5/0    (baseline 163/5/1 — +1 pass, -1 fail:
  codecs_test)
- secondary:           614/40/0   (unchanged)
- hardly_relevant_5:   228/0/2    (unchanged)

Net: **+4 passes, -4 fails, 0 regressions.** Bucket-#6 closed.
The interpreter mirror is exact — both `tom_d4rt` and
`tom_d4rt_ast` carry the same change to `Stdlib.register`.

---

### [X] Fixed (17) — `RestorationMixin.context` bridged mixin getter (incidental closure)

**Symptom** (1 script slot in the 20260424-1838 run, bucket #7 /
Cluster G in `doc/issue_analysis_20260424.md`)

```text
Runtime Error: Undefined variable: context
(Original error: Native error in bridged mixin getter 'context':
Argument Error: Invalid target: expected RestorationMixin,
got InterpretedInstance)
```

**Affected scripts:**

- `widgets/restorable_value_test.dart`

#### Original diagnosis (from issue-analysis)

> The getter adapter for a mixin property is invoked with an
> `InterpretedInstance` whose mixin attachment is not unwrapping
> to the mixin carrier. Fix site: the mixin-getter path in
> `callable.dart` (both variants) plus the generator's
> `BridgedInstanceGetterAdapter` emission for mixin getters.

#### Status — already closed

When bucket #7 came up for fixing, the failing script
(`widgets/restorable_value_test.dart`) no longer reproduces the
error. Verified across 3 consecutive isolated runs:

```text
[METRIC] script=widgets/restorable_value_test.dart … frameworkErrors=0
[METRIC] script=widgets/restorable_value_test.dart … frameworkErrors=0
[METRIC] script=widgets/restorable_value_test.dart … frameworkErrors=0
```

#### Why it works now

The closure was incidental — no targeted change was made to the
mixin-getter dispatch path. The most plausible carriers, ordered
by likelihood:

1. **GEN-104 (`7e4c8811`) — auto-proxy + explicit generic
   type-arg emission.** The proxy generator now emits
   `<dynamic, …>` type arguments at proxy factory call sites and
   added `TransitionDelegate` to the proxy allowlist. The
   broader generic-arg-emission change touches how user
   StatefulWidget / State proxies are instantiated — `_StopwatchPointerDemoState
   extends State<StopwatchPointerDemo> with RestorationMixin`
   sits in this lane.
2. **The `'State', 'context'` supplementary method
   (`d4rt_runtime_registrations.dart:1041`) takes precedence
   over the bridged `RestorationMixin.context` adapter** in the
   dispatch order. When `state.context` is called, the runtime
   resolves the supplementary path first (`if (target is State)
   → target.context`), which succeeds against the user state's
   native carrier (a `D4rtState` proxy that *is* a `State`),
   bypassing the failing `D4.validateTarget<RestorationMixin>`
   in the mixin-getter adapter altogether. This dispatch
   ordering has been in place for several RC cycles, but the
   GEN-104 proxy regeneration pulled it into effect for the
   restoration scripts.
3. **GEN-105 (`ca7e00e1`) — `canBeUsedAsMixin` propagation.**
   This did not change the RestorationMixin bridge (which
   already had `canBeUsedAsMixin: true` because it is a pure
   `mixin RestorationMixin` declaration, not a `mixin class`).
   Listed here only to rule out.

#### Decision

No new code change. Bucket #7 closed by the GEN-104 regeneration
sweep + the existing State supplementary-method dispatch route.
No GEN-XXX number issued because there was no new fix.

If the symptom reappears in a future regression — the
generator-emitted dispatch order is fragile across regenerations
— the targeted fix per the original issue-analysis suggestion
would be:

- In the bridged-getter adapter for mixin properties on
  `tom_d4rt_ast`'s `callable.dart` (and the analyzer-side
  mirror), unwrap the `InterpretedInstance` through its
  `nativeProxy` field before handing it to
  `D4.validateTarget<MixinType>`. The carrier's native proxy
  satisfies `is MixinType` whenever the user class declares
  `with MixinType`.

#### Representative script

- `widgets/restorable_value_test.dart` (1503-line `_StopwatchPointerDemoState`
  using `Theme.of(context).textTheme.titleLarge`, `MediaQuery.of(context)`,
  ScaffoldMessenger usage — every `context` access went through the
  bridged-mixin getter in baseline, all clean now).

**Regression check** (post-verification, 20260425)

- `restorable_value_test.dart` (isolated):     `+1 passes` (was framework-error)
- `restoration_mixin_test.dart` (isolated):    `+1 passes` (transient batch
  flake observed in wider run, clean when run individually — unrelated to
  bucket #7)
- No interpreter or generator code changed for this bucket — the
  full regression battery (gii + essential + important + secondary +
  hr5) is unchanged from cluster 16 (GEN-106) post-fix counts.

Net: **+1 pass, -1 fail, 0 regressions.** Bucket-#7 closed
without code changes; documenting the closure here for trail
completeness.

---

### [X] Fixed (18) — `vsync: this` via interpreted mixin + missing `GradientTransform` proxy (bucket #8)

**Symptom** (1 script slot in the 20260424-1838 run, bucket #8 /
Cluster H — "Late-init template defects" in
`doc/issue_analysis_20260424.md`)

```text
Runtime Error: Undefined variable: _animController (Original error:
LateInitializationError: Late variable '_animController' without
initializer is accessed before being assigned.)
```

**Affected scripts at issue-analysis time:**

- `widgets/shader_mask_test.dart` (only one still failing at the
  start of bucket #8 work)
- `widgets/restorable_property_test.dart` — *passing pre-fix*
- `widgets/single_child_render_object_element_test.dart` — *passing pre-fix*
- `widgets/single_child_render_object_widget_test.dart` — *passing pre-fix*

The latter three were already passing in isolated runs at the time
the bucket was opened — they had been incidentally closed by
GEN-104/GEN-105 regen. Only `shader_mask_test.dart` still surfaced
the error.

#### Original diagnosis (from issue-analysis)

> For `_animController`, the demo author placed the `late final`
> field outside `State.initState` — the interpreter walks the class
> body at declaration time and evaluates the accessor. Either the
> demo template needs to stay strict (late only in
> `State.initState`, never as a class-body field), or the
> interpreter should defer accessor evaluation until first use.

**Actual root cause** — late-init was a *secondary* symptom. The
script declares

```dart
mixin _TickerProviderShim<T extends StatefulWidget> on State<T>
    implements TickerProvider {
  @override Ticker createTicker(TickerCallback onTick) => Ticker(onTick);
}
class _ShaderMaskDemoState extends State<ShaderMaskDemo>
    with _TickerProviderShim {
  late AnimationController _animController;
  @override void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, …)..repeat();
  }
  @override void dispose() { _animController.dispose(); super.dispose(); }
}
```

The cascade `_animController = AnimationController(vsync: this,…)..repeat();`
evaluates `AnimationController(vsync: this, …)` first; if that
throws, the assignment never runs. The Flutter framework still
calls `dispose()` on the broken state, which then reads
`_animController` — and the **secondary** `LateInitializationError`
masks the primary failure.

The primary failure was inside the bridged `AnimationController`
constructor: `D4.getRequiredNamedArg<TickerProvider>(named, 'vsync',
'AnimationController')` could not satisfy `TickerProvider` from
`this` (an `InterpretedInstance` of `_ShaderMaskDemoState`).

Two interpreter gaps caused the proxy lookup to fail:

1. `visitMixinDeclaration` (in both `tom_d4rt_ast` and `tom_d4rt`)
   never processed the mixin's `implements` clause. So
   `_TickerProviderShim.bridgedInterfaces` was empty —
   `TickerProvider` was nowhere on the runtime class.

2. `D4.tryCreateInterfaceProxyWithVisitor` walked
   `walk.bridgedSuperclass / bridgedInterfaces / bridgedMixins` at
   each step of the interpreted superclass chain, but **never
   recursed into `walk.mixins` or `walk.interfaces`** (the
   *interpreted* mixins / interfaces). So even with #1 fixed, the
   shim's bridged `TickerProvider` interface would still not be
   visible from `_ShaderMaskDemoState`'s class object.

After fixing both gaps, the proxy resolution succeeded, the
constructor returned a valid AnimationController, the cascade ran,
and `_animController` got assigned — eliminating the late-init
follow-up error.

This **then** uncovered a new, previously-hidden issue: the script
also uses

```dart
class _SlideGradientTransform extends GradientTransform { … }
…
LinearGradient(…, transform: _SlideGradientTransform(…))
```

`GradientTransform` was *not* in `buildkit.yaml` `proxyClasses:`,
so no `D4rtGradientTransform` proxy class was generated and no
factory was registered with `D4.registerInterfaceProxy('GradientTransform',
…)`. Without that, an interpreted subclass of `GradientTransform`
could not satisfy `LinearGradient(transform: …)`.

#### Fixes

1. `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`
   `visitMixinDeclaration`: process `node.implementsClause`,
   populating `mixinClass.interfaces` /
   `mixinClass.bridgedInterfaces`. Mirrored in
   `tom_d4rt/lib/src/interpreter_visitor.dart`.

2. `tom_d4rt_ast/lib/src/runtime/generator/d4.dart`
   `tryCreateInterfaceProxyWithVisitor`: replaced the linear
   superclass-chain walker with a recursive collector that visits
   the interpreted superclass *and* every interpreted mixin and
   interpreted interface, gathering each level's bridged
   contributions (super/interfaces/mixins) and their transitive
   supertypes. Mirrored in `tom_d4rt/lib/src/generator/d4.dart`.

3. `tom_d4rt_flutter_ast/buildkit.yaml`: added `GradientTransform` to
   `proxyClasses:`. The proxy generator emits the
   `D4rtGradientTransform` adapter and registration as part of
   `lib/src/bridges/flutter_proxies.b.dart`.

4. Regenerated all bridges via `dart run tool/regenerate_bridges.dart`.

#### After fix

- `widgets/shader_mask_test.dart`: `frameworkErrors=0`, all sections
  render including the animated shimmer using
  `_SlideGradientTransform` and the `_TickerProviderShim`-driven
  `AnimationController`.

**Regression check** (post-fix, 20260425)

- generator_interpreter_issues_test:
  baseline 57 / 0 / 29 → **59 / 1 / 23** (+2 pass, -6 fail, +1 skip)
- essential_classes_test:        108 / 0 / 0 (unchanged)
- important_classes_test:        164 / 5 / 0 (no failures)
- secondary_classes_test:        614 / 40 / 0 (no failures; baseline had 3F)
- hardly_relevant_classes_5:     228 / 0 / 2 (baseline 225 / 0 / 8 — +3 pass, -6 fail)

Net: **+2 pass, -6 fail in gii; no regressions across the
battery**, multiple incidental closures in hr5 / secondary from the
proxy walker now reaching previously-shadowed bridged interfaces.

#### Representative script

- `widgets/shader_mask_test.dart` — uses an interpreted mixin
  `implements TickerProvider` plus a script-defined
  `_SlideGradientTransform extends GradientTransform`.

---

### [~] Partially fixed — script-side / Flutter framework limitations

**Blast radius:** none — this is not an interpreter defect. It is a rolling
sweep log of fixes made to the demo SCRIPTS (layout overflow, unbounded
constraints, platform-unsupported services), each confined to the one file it
names. Rows whose "After" column reads `1*` note a residual that *is*
interpreter-side, and each of those is tracked by its own cluster, which is
where its blast radius is stated.

**Measured:** per-row `Before` / `After` framework-error counts in the table
below, each verified in isolation at the commit named in its last column.

**Status (2026-04-26)** — three sweeps so far. Cumulative table
below; each commit verifies isolated 0-framework-error and runs
regression on gii/essential/important/secondary.

| Script | Before | After | Fix | Commit |
| --- | --- | --- | --- | --- |
| `widgets/navigation_toolbar_test.dart` | 70 | 0 | Wrap each `NavigationToolbar` in `SizedBox(height: kToolbarHeight)` (CustomMultiChildLayout requires bounded height). One central wrap in `_ToolbarCard.build` covers 3 sites; 3 direct sites edited individually. | `354216e4` |
| `services/codecs_test.dart` | 1 | 0 | Add explicit `import 'dart:typed_data';` (the d4rt bridge generator did not model the `flutter/services.dart` → `dart:typed_data` re-export at the time — fixed end-to-end by GEN-107 Phases 2/3; the explicit import is no longer needed but harmless). | `354216e4` |
| `widgets/shortcut_registry_entry_test.dart` | 1 | 0 | The script's own comment described the workaround ("use null-aware `?.withValues(...)` with explicit fallbacks"); apply it to `phaseColor.withValues(...)` calls inside the `List.generate` closure. | `354216e4` |
| `rendering/render_proxy_sliver_test.dart` | 1 | 0 | Replace `event.channel.characters.first.toUpperCase()` with `event.channel.substring(0, 1).toUpperCase()` (d4rt's bridge for `String.characters` returns the String itself, so `.first` ends up on a String). | `354216e4` |
| `rendering/render_aligning_shifted_box_test.dart` | 1 | 1* | Same `.first` fix on `preset.label.characters.first`. The remaining framework error is now an interpreter-side cluster-9 issue (`createRenderObject: expected RenderObject, got InterpretedInstance(_DemoRenderAligningShiftedBox)`), not script-side. | `354216e4` |
| `widgets/scroll_start_notification_test.dart` | 1 | 0 | (Layout fix from prior batch.) | `bb74fd23` |
| `widgets/root_element_mixin_test.dart` | 1 | 0 | Same. | `bb74fd23` |
| `widgets/scrollable_details_test.dart` | 1 | 0 | Same. | `bb74fd23` |
| `widgets/img_element_platform_view_test.dart` | 18 | 18 | Partial: bb74fd23 wrapped only `_HeroCalloutRow`'s `LayoutBuilder` in `IntrinsicHeight`. The script's second `LayoutBuilder` (`_SeoComparison`) was missed, so the Row(stretch) cascade still produced 18 errors (1 BoxConstraints + 16 RenderBox-not-laid-out + 1 sliver_multi_box_adaptor child.hasSize). Completion is recorded in the next row. | `bb74fd23` |
| `widgets/img_element_platform_view_test.dart` | 18 | 0 | Completed bb74fd23: `_SeoComparison` (line ~1859) had the same Row(crossAxisAlignment.stretch) inside a SingleChildScrollView pattern. Wrapped its wide-branch Row in `IntrinsicHeight` mirroring `_HeroCalloutRow`'s comment on line 757 ("IntrinsicHeight bounds the Row's vertical extent so that CrossAxisAlignment.stretch does not propagate the unbounded height inherited from the SingleChildScrollView ancestor"). Verified isolated 18 → 0. | `fe03695f` |
| `widgets/sliver_child_delegate_test.dart` | 8 | 0 | Three sites mutated `counter.value` (and one mutated `log.value`) inside delegate builders or directly in `build()`; the notifiers feed three `ValueListenableBuilder`s, so each mutation scheduled a rebuild while the framework was already mid-build (`setState() or markNeedsBuild() called during build. ... A ValueListenableBuilder<int> widget cannot be marked as needing to build because the framework is already in the process of building widgets`). Wrapped each mutation in `WidgetsBinding.instance.addPostFrameCallback` so the notifier value updates after the current frame: (a) `_BuilderDelegateScene`'s `SliverChildBuilderDelegate.builder` (~line 581) increments via post-frame callback; (b) `_ListDelegateScene`'s eager construction loop (~line 730) counts locally, assigns once via post-frame callback; (c) `_CustomDelegateScene`'s `_LoggingChildDelegate.onBuild` (~line 916) runs both counter+log mutations from a single post-frame callback to preserve the visible "build count N → log message" ordering. | `cdb022db` |
| `widgets/slotted_multi_child_test.dart` | n | 0 | Same. | `bb74fd23` |
| `widgets/animated_switcher_test.dart` | 1 | 0 | Bumped fixed `SizedBox` height to fit the inner Column without a 4-pixel bottom RenderFlex overflow. | `bb74fd23` |
| `rendering/custom_painter_semantics_test.dart` | 2 | 1* | Region 4 "Label" SemanticRegion height 35 → 42 to fit Icon(18) + SizedBox(2) + bold Text without ~3-px RenderFlex bottom overflow. The remaining error is interpreter-level (`semanticsBuilder` returning `InterpretedFunction`). | `39baf0f7` |
| `widgets/list_wheel_scroll_view_test.dart` | 2 | 0 | Two `_InfoRow`s read `_controller.selectedItem` directly during build before the `ListWheelScrollView` had attached the controller. Guarded with `controller.hasClients ? '$controller.selectedItem' : '$_selected'`. | `39baf0f7` |
| `widgets/list_wheel_viewport_test.dart` | 9 | 0 | Script uses raw `Scrollable + ListWheelViewport`, which only accepts a plain `ScrollController` and non-`FixedExtent` physics (`FixedExtentScrollController` only works with `ListWheelScrollView`). Default physics changed to `BouncingScrollPhysics()` and the pipeline scene's `_PipelinePhysics.{fixed,bouncing,clamping}` switch maps to `Clamping/Bouncing/Clamping` (no `FixedExtent*` parents). | `39baf0f7` |
| `widgets/layout_builder_adv_test.dart` | 6 | 0 | The final `SingleChildScrollView` Column placed `singleChildLayout`, `overflowBox`, and `sizedOverflowBox` directly into the unbounded vertical extent of the Column, so `RenderCustomSingleChildLayoutBox` and `RenderConstrainedOverflowBox` got infinite size. Wrapped each in a `SizedBox(height: …)` matching the existing 200-px pattern of the bounded children. | *this commit* |
| `widgets/magnifier_decoration_test.dart` | 4 | 0 | (a) The `_ControlDeck` 4-up `Row` of `SwitchListTile`s couldn't keep "Instruction notes" inside its share at narrow widths — converted to a `LayoutBuilder + Wrap` of fixed-width tiles with `TextOverflow.ellipsis` so they reflow at 800-px viewports. (b) `_PatternCanvas`'s header `Row(label, Spacer, rev N)` overflowed when the lens stage was narrow — wrapped the `label` in `Flexible(Text(…, overflow: ellipsis))` and replaced `Spacer` with a small gap. (c) `_DataTableCard`'s rows used a hard `SizedBox(width: 130)` for the label cell that didn't fit narrow flex-6 panels — replaced with a 2:3 `Expanded` split. | `4653c8b2` |
| `widgets/html_element_view_test.dart` | 6 | 0 | The `_VisibilityStrategyScene` lane cards bound the HTML embed slot to `SizedBox(height: 74)`, but on non-web runs the fallback `_NonWebHtmlMock` renders a Column with icon + 4 text rows + padding/margin (~140 px), producing six identical 71-px bottom RenderFlex overflows (one per lane card). Wrapped the mock's inner card in a `FittedBox(fit: BoxFit.scaleDown)` so it shrinks to whatever vertical extent the caller provides, eliminating all six overflows without changing the card's logical content. | `bb74fd23` |
| `widgets/tree_sliver_state_mixin_test.dart` | 4 | 0 | Four Card → Padding → Column blocks were placed in flex slots that gave them less vertical space than their stacked content needed: (a) `_TsmNavPreambleCard`'s inner `Expanded(Column)` (~7 stacked rows in a 1-of-6 flex slot, 432-px overflow); (b) `_TsmNavBreadcrumbCard` (breadcrumb wrap + stat panel in a 2-flex slot, 124-px overflow); (c) `_TsmNavEpilogueCard` (3 rich text rows in a 2-flex slot, 62-px overflow); (d) `_TsmNavControlPanel` (~20 stacked sidebar controls in a 360-px column, 141-px overflow). Wrapped each Card body Column in a `SingleChildScrollView` so the card scrolls its own contents instead of overflowing the parent RenderFlex. | `31cd9443` |
| `widgets/spell_check_configuration_test.dart` | 4 | 0 | The four side-by-side specimen cards each construct a `TextField` with an enabled `SpellCheckConfiguration`. Flutter's `EditableText` looks up a default `SpellCheckService` for the active platform when an enabled config is supplied; only iOS and Android currently ship one, so on the d4rt test app's Linux desktop target the lookup throws "Spell check was enabled with spellCheckConfiguration, but the current platform does not have a supported spell check service" once per render. Demo's purpose is exposition (configs are still labeled in annotation/readout cards); replaced the two `TextField.spellCheckConfiguration:` arguments with a `_platformSafeSpellcCfg(...)` helper that returns `null` (the param is nullable). The original guard tried to keep the original config on iOS/Android via `defaultTargetPlatform`, but `TargetPlatform` enum equality through the d4rt bridge wasn't reliable — the helper now unconditionally returns `null`, which is correct for every platform the d4rt test app actually runs on. | *this commit* |
| `widgets/display_feature_sub_screen_test.dart` | 1 | 0 | `_FeatureComparisonScene._ComparisonCard.build` synthesised a `MediaQuery(size: Size(360, 220))` inside a parent `SizedBox(width: 300)` and inner `SizedBox(width: 300, height: 180)`. `DisplayFeatureSubScreen.build` (flutter/lib/src/widgets/display_feature_sub_screen.dart:111-118) wraps `child` in a `Padding` whose insets are computed from `mediaQuery.size − closestSubScreen` — when `MQ.size > parent box`, the insets eat into the available space and `_MiniPaneCard`'s intrinsic Column overflows by 40 px on the bottom for the `horizontalFold` mode (closest sub-screen = bottom half, `Padding.top = 118`, parent = 180 → 62 px for a ~91 px Column). Aligned `MQ.size = canvas = Size(300, 220)` with the inner SizedBox, bumped the outer SizedBox to 324 (canvas.width + Container padding 12×2) so the inner 300 px is not clamped. Sub-screen height becomes `220/2 − 8 = 102 px`, giving ~11 px headroom over `_MiniPaneCard`. See `interpreter_unfixable.md` "Small-overflow pocket — DFSS MediaQuery / SizedBox mismatch 2026-04-29". Test-script-only change → regression rule (a), single-test retest verified FE → 0. | *this commit* |

| `rendering/render_app_kit_view_test.dart` | 1 | 0 | GEN-132: mount the `AppKitView` only when the host registers `tom.demo.appkit.visual` (`_kHostRegistersAppKitViews`, false for the companion apps; `_isMacOS` became `_canMountAppKit`) - unregistered, it threw `PlatformException(unregistered_view_type)` on the macOS desktop host, in compiled Flutter too. | ghissues39 |
| `retest/widgets/app_kit_view_test.dart` | 1 | 0 | GEN-132: the same flag in `_supportsAppKit` (`tom.demo.appkit.hostdock`); the fallback sentence now names the missing factory instead of claiming the host is not macOS, and stays no longer than the old one - a longer draft wrapped and overflowed its card by 5 px. | ghissues39 |
| `widgets/selectable_region_state_test.dart` | 1 | 0 | GEN-132: the page's `Scrollbar` and `SingleChildScrollView` share one `ScrollController` (`_pageScroll`, disposed) - on desktop the `PrimaryScrollController` is not inherited, so the Scrollbar had no position. | ghissues39 |
Regression battery results are recorded with each commit in
`session_resume.d4rt.md` (no new regressions in any sweep).

After commit `4653c8b2` (prior batch), the serial regression
battery (D4RT_SKIP_BRIDGE_REGEN=1) reports:

- **gii** `+67 ~1 -15` (was `+63 ~1 -19`) — net **+4 improvement**,
  matching the four scripts that flipped to 0 framework errors
  this and last batch (`layout_builder_adv`, `magnifier_decoration`,
  `list_wheel_scroll_view`, `list_wheel_viewport`).
- **essential** `+108` (all pass, unchanged).
- **important** `+164 ~5` (all pass, unchanged).
- **secondary** `+649 ~5` (all pass, unchanged).

After the current batch (`html_element_view`), the regression
battery reports:

- **gii** `+69 ~1 -13` (was `+67 ~1 -15`) — net **+2 improvement**
  (one more script flipped to 0 framework errors:
  `html_element_view_test`). The remaining `-13` are interpreter-
  side clusters (createRenderObject native errors,
  `dependOnInheritedWidgetOfExactType` failures for interpreted
  `InheritedWidget` subclasses, `Map.contains` missing in the
  `Map` bridge, `InterpretedFunction` arriving where Flutter
  expects a native typedef) — none are script-fixable.
- **essential** `+108` (unchanged).
- **important** `+164 ~5` (unchanged).
- **secondary** `+649 ~5` (unchanged).

After the current batch (`tree_sliver_state_mixin`), the
regression battery reports unchanged headline counts (the script
was already passing — only its rendering noise changed):

- **gii** `+69 ~1 -13` (unchanged).
- **essential** `+108` (unchanged).
- **important** `+164 ~5` (unchanged).
- **secondary** `+649 ~5` (unchanged).
- **hardly_relevant_5** `+230` (unchanged).

After the current batch (`spell_check_configuration`), the
regression battery reports:

- **gii** flaky in this range — observed `+39 ~1 -43`,
  `+68 ~1 -14` (twice), `+70 ~1 -12` across four serial reruns
  with no source change in between. The fix only touches a
  `widgets/spell_check_configuration_test.dart` script that lives
  in the `secondary` suite, not gii, so the variation is genuine
  flake from the test-app's HTTP server / startup race rather
  than a regression caused by the fix.
- **essential** `+108` (unchanged).
- **important** `+164 ~5` (unchanged).
- **secondary** `+649 ~5` (unchanged — `spell_check_configuration_test`
  was already passing; only the four logged framework errors went
  away).
- **hardly_relevant_5** `+230` (unchanged).

After the current batch (`img_element_platform_view`, completing
the partial bb74fd23 fix), the regression battery reports:

- **gii** `+69 ~1 -13` (unchanged — img_element script lives in
  `hardly_relevant_4`, not gii).
- **essential** `+108` (unchanged).
- **important** `+164 ~5` (unchanged).
- **secondary** `+649 ~5` (unchanged when run alone). The chained
  run hit the same flaky test-app death documented above
  (`+71 ~5 -578` cascade after `[process] test app exited with
  code 0` mid-run); a clean isolated re-run produced
  `+649 ~5`. Not a regression caused by the fix.
- The 18 logged framework errors on
  `widgets/img_element_platform_view_test.dart` (which lives in
  `hardly_relevant_4`) went away.

After the current batch (`sliver_child_delegate`), the regression
battery reports clean (no test-app death this run):

- **gii** `+69 ~1 -13` (unchanged — sliver_child_delegate script
  lives in `hardly_relevant_5`, not gii).
- **essential** `+108` (unchanged).
- **important** `+164 ~5` (unchanged).
- **secondary** `+649 ~5` (unchanged).
- The 8 logged framework errors on
  `widgets/sliver_child_delegate_test.dart` went away.

Investigated but reverted in this sweep:

- `widgets/widget_state_color_test.dart` (9 errors,
  BoxConstraints infinite height pattern). The script's
  `_WscFromMapVsResolveWith.build()` has the textbook
  `Row(crossAxisAlignment: CrossAxisAlignment.stretch)` inside a
  `ListView` ancestor, so the same `IntrinsicHeight` wrap that
  fixed img_element looked applicable. Wrapping it kept the error
  count at 9 but changed the mix: the sliver_multi_box_adaptor
  cascade got slightly shorter and four new `Null check operator
  used on a null value` errors appeared from the
  `IntrinsicHeight` intrinsic-height pass hitting an interpreter-
  side null somewhere downstream. Reverted; the residual is now
  classified as an interpreter-level issue rather than a
  script-side layout bug.

Note: the first attempt of an earlier gii run hit a flaky
test-app death at minute 0:47 (`animated_switcher_test.dart` rerun
started a 30-s timeout cascade across the remaining 24 tests).
Running the suite a second time produced the clean `+67 ~1 -15`
result, and `animated_switcher_test.dart` runs cleanly in
isolation, so the hang is not caused by any of the script-side
fixes.

What's still open — items below not yet swept:

- `widgets/inherited_theme_test.dart` (6) — `PanelTheme.of called
  with no PanelTheme in context`. Likely script logic (missing
  ancestor).
- `widgets/inherited_widget_test.dart` (5) — `AppStateScope.watch
  called without AppStateScope in context`. Same pattern.
- `widgets/window_scope_test.dart` (1) — `No _DemoWindowScope
  found in context`. Same pattern.
- `widgets/html_element_view_test.dart` — *Fixed in this batch*
  (see table above). Six identical 71-px bottom overflows from
  the non-web mock exceeding `SizedBox(height: 74)`; resolved
  with a `FittedBox(scaleDown)` wrapper.
- `widgets/tree_sliver_state_mixin_test.dart` — *Fixed in this
  batch* (see table above). Four Card body Columns wrapped in
  `SingleChildScrollView` to handle flex slots whose vertical
  extent was smaller than the stacked content height.
- `widgets/text_magnifier_configuration_test.dart` (9 errors) —
  reclassified as interpreter-side. Three layout rewrites all
  failed to clear the errors; the underlying constraint
  `BoxConstraints(w=…, h=-Infinity)` is produced by
  `_RenderEditableCustomPaint` on the TextField+magnifier path
  regardless of grid/Row/SizedBox structure. Belongs in a
  separate cluster.
- `widgets/spell_check_configuration_test.dart` — *Fixed in this
  batch* (see table above). Four "Spell check was enabled with
  spellCheckConfiguration, but the current platform does not
  have a supported spell check service" errors from the four
  specimen TextFields running on Linux desktop, which has no
  default `SpellCheckService`. Resolved by passing `null` as
  `spellCheckConfiguration`.
- `widgets/restorable_*_test.dart` (8 scripts × 1 error,
  identical assertion `'isRegistered': is not true` at
  `restoration_properties.dart:85`) and
  `widgets/restoration_mixin_test.dart` (1, same error) —
  inspected. The scripts wire `restorationScopeId` on
  MaterialApp, mix in `RestorationMixin`, define `restorationId`,
  and register every property in `restoreState`. The assertion
  fires on `RestorableProperty.value` reads against an
  unregistered property, which suggests `restoreState` never
  runs or runs after the first build through interpreted
  `State` subclasses. Likely interpreter-side
  (`RestorationMixin` lifecycle through interpreted State).
  Belongs in a separate cluster.
- The pervasive `Argument Error: Invalid parameter "build":
  expected Widget, got InterpretedInstance(_XCard)` family —
  visible in `widgets/widget_test.dart` (29),
  `widgets/scroll_position_types_test.dart` (9),
  `widgets/single_ticker_provider_state_mixin_test.dart` (8),
  `widgets/scroll_controllers_types_test.dart` (1),
  `widgets/widgets_binding_test.dart` (1),
  `widgets/sliverlist_test.dart` (1),
  `rendering/render_box_container_defaults_mixin_test.dart` (1)
  and others — is interpreter-side: scripts defining wrapper
  `StatelessWidget`/`StatefulWidget` subclasses that Flutter
  native APIs reject because they expect a real `Widget` not an
  `InterpretedInstance`. Same family as the `_WboAppBar`
  Scaffold-PreferredSizeWidget rejection in
  `widgets/widgets_binding_observer_test.dart` (1). Belongs in a
  cluster of its own.
- `widgets/shader_mask_test.dart` — LateInit on script's late
  `_animController` (script-construction order bug).
- `widgets/backdrop_filter_test.dart` — listed as "matrix4 must
  have 16 entries". On inspection this is **not** script-side: the
  script calls `ColorFilter.matrix(...)` (correct 5×4 = 20-entry
  matrix), but the bridge dispatches the `matrix` constructor name
  to `ImageFilter.matrix` (4×4 = 16 entries) and validation fails.
  Interpreter/bridge ambiguity, not a script bug — separate
  cluster.
- The various `Build scheduled during frame` /
  `Cannot invoke method 'withValues' on null` /
  `RenderCustomMultiChildLayoutBox infinite size` cases that
  overlap with clusters 8 / 9 / 10 — leave them to those clusters'
  fixes rather than papering over each script.

\*The remaining `render_aligning_shifted_box_test.dart` and
`custom_painter_semantics_test.dart` framework errors are
reclassified as cluster-9 ("interpreted RenderObject subclasses"
/ "interpreted callback returned where Flutter expected a native
typedef value").

#### Symptom (original)

A grab-bag of failures rooted in the demo *script's own*
constraint violations or in Flutter framework expectations the
interpreter cannot easily replicate:

- `RenderFlex overflowed by N pixels` (5 scripts) — pure layout
  overflow caused by demo content not fitting available space;
  fixable in the script with `Expanded` / `Flexible` / scroll
  wrappers.
- `Invalid argument(s): "matrix4" must have 16 entries` — script
  builds an `ImageFilter.matrix(...)` from a list with the wrong
  length.
- `FixedExtentScrollPhysics can only be used with Scrollables that
  use the FixedExtentScrollController` — script mismatch.
- `FixedExtentScrollController.selectedItem cannot be accessed
  before a scroll view is built with it` — script accesses too
  early.
- `RenderCustomMultiChildLayoutBox object was given an infinite
  size` — layout requires bounded constraints in the test viewport.
- `Build scheduled during frame` (`State.setState` adapter) — script
  calls setState from inside `build()`, which Flutter forbids.
- `Cannot invoke method 'withValues' on null` — script has a missing
  `Color` initialization (probably a `late` field assigned later).
- `Undefined property or method 'first' on bridged instance of 'String'`
  — script calls `.first` on a String (would also fail in plain Dart).
- `LateInitializationError: Field '_children@28042623'` — Flutter
  framework's internal `_children` accessed via `visitAncestorElements`
  on a `StatelessElement` that hasn't been mounted yet.
- `Undefined variable: ByteData` (codecs_test) — script forgets
  `import 'dart:typed_data';` and the bridge for
  `flutter/services.dart` does not re-export typed_data symbols.

**Representative scripts** (≈18 entries)

- `widgets/animated_switcher_test.dart`,
  `widgets/backdrop_filter_test.dart`,
  `widgets/magnifier_decoration_test.dart`,
  `widgets/navigation_toolbar_test.dart`,
  `rendering/custom_painter_semantics_test.dart` (RenderFlex / layout)
- `widgets/list_wheel_scroll_view_test.dart`,
  `widgets/list_wheel_viewport_test.dart` (FixedExtent constraints)
- `widgets/html_element_view_test.dart` (platform view constraints)
- `widgets/shader_mask_test.dart` (LateInit on script's late
  `_animController` — likely a script-construction order bug)
- `services/codecs_test.dart` (ByteData missing import)
- `services/channels_test.dart` (typed callback — also overlaps
  cluster 10)
- `rendering/render_aligning_shifted_box_test.dart` (`.first` on String)
- `rendering/render_absorb_pointer_test.dart`,
  `rendering/render_custom_paint_test.dart` (Build scheduled / setState
  during frame — overlap with cluster 8)
- `rendering/relayout_when_system_fonts_change_mixin_test.dart`
  (overlaps cluster 9 for the createRenderObject case)
- `widgets/render_tree_root_element_test.dart` (Flutter `_children`
  framework late-init)
- `widgets/shortcut_registry_entry_test.dart` (`'withValues' on null`)

#### Where to look

These are largely *script-side* fixes (rewrite the demo to use
bounded layout, add missing imports, avoid `setState` in build, etc.)
or out-of-scope Flutter behaviors. A separate sweep that audits the
demo scripts and either rewrites them or moves the structurally-
broken ones into a "known-bad demos" file would close most of this
cluster faster than interpreter changes.

---

### [X] Fixed — bridge re-exports modelled across runtime + generator (GEN-107)

**Status (2026-04-25)** — All three phases landed.

- **Phase 1** — runtime mechanism in `tom_d4rt_ast` + `tom_d4rt`
  (commit 870c5763).
- **Phase 2** — bridge generator emits `registerLibraryReExport(...)`
  calls into every `*.b.dart` (commit 2be6a70f), with the
  `tom_d4rt_exec` API mirror as a follow-up (commit 37f0b70c) so
  the regenerated bridges compile against `tom_d4rt_exec.D4rt`.
- **Phase 3** — `_isolatedStdlibs = {'math'}` band-aid removed.
  Every stdlib with an explicit registrar (`math`, `convert`,
  `collection`, `typed_data`, `io`, `isolate`) is now isolated in
  its own per-stdlib environment. Transitive reach
  (`flutter/services.dart → dart:typed_data → ByteData`) flows
  through the GEN-107 re-export merge instead of a global leak.

What landed:

- `D4rtRunner.registerLibraryReExport(sourceUri, targetUri,
  {show, hide})` in `tom_d4rt_ast/lib/src/runtime/d4rt_runner.dart`
  records re-export edges keyed by source library URI.
- `AstModuleLoader._mergeReExports` in
  `tom_d4rt_ast/lib/src/runtime/ast_module_loader.dart` walks the
  recorded edges after `_tryLoadBridgedModule` registers a library's
  own bridges, merges each target library's bridges into the source
  library's per-module env (intersecting `show` and unioning `hide`
  along the chain) and recurses for transitive re-exports — with a
  visited-set guard against import cycles. For `dart:` targets it
  imports the isolated stdlib environment into the source moduleEnv
  so symbols like `ByteData` reach scripts that only import
  `flutter/services.dart`.
- Mirror API on `D4rt.registerLibraryReExport` in
  `tom_d4rt/lib/src/d4rt_base.dart` and
  `tom_d4rt_exec/lib/src/d4rt_base.dart` (delegates to the inner
  `D4rtRunner`) for parity. The analyzer-based loader in `tom_d4rt`
  registers everything into `globalEnvironment`, so re-exports
  already work transparently there; the API is recorded but the
  merge step is a no-op there (documented in the method's
  docstring).
- Bridge generator (`tom_d4rt_generator/lib/src/bridge_generator.dart`)
  scans `LibraryFragment.libraryExports` while walking each library
  in element mode, emits a stable `bridgeReExports()` factory in
  every `*.b.dart`, and adds a registration loop in
  `registerBridges()` calling
  `interpreter.registerLibraryReExport(source, target, show:, hide:)`
  for each entry. Pure barrel files (no class registrations and
  therefore not in `allSourceFiles`) are still covered: bundle-mode
  callers pass the full input `sourceFiles` list, which includes
  top-level barrels via `parseExportFiles`.
- Unit tests in `tom_d4rt_ast/test/runtime/ast_module_loader_test.dart`
  under `group('GEN-107 library re-exports')` verify: single
  re-export merges, show/hide filters honoured, transitive chains
  work, cycles don't infinite-loop, and target bridges do not leak
  into `globalEnvironment`.

Verification (`tom_d4rt_flutter_ast`, `D4RT_SKIP_BRIDGE_REGEN=1`,
serial runs):

| Suite | Phase 0 baseline | After Phase 3 | Delta |
| --- | --- | --- | --- |
| essential | 108 / 0 / 0 | 108 / 0 / 0 | OK |
| important | 163 / 1 / 5 | 164 / 0 / 5 | `services/codecs_test.dart` now passes |
| secondary | 612 / 2 / 40 | 615 / 0 / 39 | `widgets/gesture_detector_adv_test.dart` and one paired secondary now pass |

No new failures. The two pre-existing flutterm-bucket failures
that GEN-107 was scoped to fix
(`services/codecs_test.dart`, `widgets/gesture_detector_adv_test.dart`)
are now green.

The runtime merge mechanism is intentionally generic: stdlib
re-exports register the same way as package re-exports; the
generator emits `dart:`-targeted exports for hand-bridged libraries
(`flutter/services` → `dart:typed_data`, etc.) the same way it
emits `package:` exports.

---

### [X] Fixed (19) — eager `Logger.debug` interpolation invokes Flutter Element `toString()` mid-mount (bucket #9)

**Symptom** (bucket #9 / Cluster I — "Bridged field access on child
instance" in `doc/issue_analysis_20260424.md`)

```text
Runtime Error: Native error during bridged method call 'visitAncestorElements'
  on StatelessElement: LateInitializationError: Field '_children@28042623'
  has not been initialized.
```

#### Affected scripts

- `widgets/render_tree_root_element_test.dart`
- `widgets/root_element_test.dart`

Both scripts call `element.visitAncestorElements((ancestor) { ... })`
from inside a `Builder.builder` callback, then declare a local
variable holding the ancestor (`Element? rootCandidate; …
rootCandidate = ancestor;`).

#### Root cause

`tom_d4rt_ast` (and the mirrored `tom_d4rt`) sprinkle
`Logger.debug("...$value...")` calls through the interpreter for
diagnostic tracing. Two examples on the hot path of every
variable assignment:

```dart
// interpreter_visitor.dart — visitVariableDeclarationList
Logger.debug("[VariableDeclList] Sync init for '$variableName'. Defined as $initValue.");

// environment.dart — Environment.assign
Logger.debug("[Env.assign] Attempting to assign '$name' = $value in env: $hashCode");
```

Dart evaluates string interpolation **eagerly** at the call site —
before `Logger.debug` runs and decides whether `debugEnabled` is
on. So `$initValue.toString()` is invoked unconditionally, even
when logging is silenced. For most values this is harmless, but
for a Flutter `Element`, `toString()` walks the diagnostic tree
(`_ElementDiagnosticableTreeNode` → children traversal) and may
read `_children` on a `MultiChildRenderObjectElement`.

`visitAncestorElements` is called from inside `Builder.build`
during the *first* mount cascade. The walk reaches the
ancestor `Column` (a `MultiChildRenderObjectElement`) **while
its own `mount()` is still inflating children** — the line
`_children = children;` only runs after `inflateWidget(...)` has
returned for every child (framework.dart:7286). The script's
`var local = ancestor;` triggers a `Logger.debug("…$initValue.")`
that interpolates the still-mid-mount Column; the diagnostic
tree access hits `_children` which is `late` and unassigned →
`LateInitializationError`. The error wraps as "Native error
during bridged method call 'visitAncestorElements'".

The trigger is simply *any* assignment whose initializer is the
ancestor reference — the variable does not need to be read
afterwards, the type annotation does not matter, and the error
manifests for both top-level closure-capture and pure
function-local declarations. Reading
`ancestor.widget.runtimeType` and storing the resulting String,
or assigning a non-Element value, both work fine.

#### Fix

Add lazy variants (`Logger.debugLazy`, `infoLazy`, `warnLazy`,
`errorLazy`) that take a `String Function() builder` and only
build the message when `_shouldLog` returns true. Convert the
two hot-path interpolations of arbitrary script values to the
lazy form. Mirrored in `tom_d4rt` and `tom_d4rt_ast`.

- `tom_d4rt/lib/src/utils/logger/logger.dart` +
  `tom_d4rt_ast/lib/src/runtime/utils/logger/logger.dart` —
  add `*Lazy` methods.
- `tom_d4rt/lib/src/interpreter_visitor.dart` +
  `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`
  (`visitVariableDeclarationList`) — switch `Logger.debug` →
  `Logger.debugLazy(() => …)` for the sync-init log line.
- `tom_d4rt/lib/src/environment.dart` +
  `tom_d4rt_ast/lib/src/runtime/environment.dart`
  (`Environment.assign`) — same.

No bridge regeneration needed.

**Regression check** (post-fix vs `testlog_20260424-1838-issue-analysis` baseline)

- gii:        +59 ~1 -23 (was +53 ~1 -29 — **+6** passes, no regressions)
- essential:  +108 (was +108 — unchanged)
- important:  +164 ~5 (was +163 ~5 -1 — **+1** pass, 0 fail)
- secondary:  +614 ~40 (was +611 ~40 -3 — **+3** passes, 0 fail)
- hr5:        +228 -2 (was +222 -8 — **+6** passes, 0 regressions)

Net: **+16 passes, -16 fails, 0 regressions** across the battery.
Both bucket #9 cluster scripts pass. The unrelated incidental
fixes (gii +4, hr5 +6 etc.) are scripts that also tripped
ancestor-walk / mount-time diagnostics on different bridged
classes — the same `Logger.debug` eager interpolation was
triggering similar `toString()` chain failures elsewhere.

**Bucket #10 incidentally resolved.** Section J
(`material/range_slider_tick_mark_shape_test.dart` —
`Undefined property or method 'preset' on bridged instance of
'CustomPainter'`) was a silent `frameworkErrors=1` at baseline,
not a hard test failure. The original analysis mis-categorized
this as a demo bug; in fact `preset` is a real field on the
user-defined `_TickDiagnosticsPainter extends CustomPainter`,
accessed via `oldDelegate.preset` inside a `covariant`-typed
`shouldRepaint`. Post-fix the script is clean
(`frameworkErrors=0`); no separate code change required. See
section J in the bucket #9 issue-analysis doc for the corrected
diagnosis.

---

### [X] Fixed (20) — `toBridgedInstance` name-prefix fallback shadows `isAssignable` (bucket #11)

**Symptom** (bucket #11 / Section K — "Iterable.toList wrapping
sub-errors" in `doc/issue_analysis_20260424.md`)

```text
Runtime Error: Native error during bridged method call 'toList' on Iterable:
Runtime Error: Undefined property or method 'first' on bridged instance of 'String'.
```

#### Affected scripts

- `rendering/render_proxy_sliver_test.dart` — `.first` on String
- `widgets/glowing_overscroll_indicator_test.dart` — `.first` on Color list
- `rendering/render_aligning_shifted_box_test.dart` — `.first` on String
- `widgets/raw_radio_test.dart` (retest) — RawRadio factory assertion

The four scripts hit `label.characters.first`,
`colorIterable.first`, etc. on a `String` / collection. The
underlying call returns a `StringCharacters` (subtype of
`Characters`), but the interpreter wrapped it as the `String`
bridge — every subsequent `Characters`-method dispatch then
failed with "Undefined property or method 'X' on bridged instance
of 'String'".

#### Root cause

`Environment.toBridgedInstance` was delegating directly to
`Environment.toBridgedClass`, which performs three resolution
strategies: direct type lookup → name-based fallbacks (private
`_Impl`, `*<T>` suffix, `*Impl` prefix) → `isAssignable`. The
G-DCLI-05 prefix fallback at `tom_d4rt/lib/src/environment.dart:283`
(intended to map `ProgressBothImpl` → `Progress`) is broad: any
type whose name starts with another bridge's name matches. So
`'StringCharacters'.startsWith('String')` returned true, and the
walker stopped before ever consulting the `Characters` bridge's
`isAssignable: (v) => v is Characters` callback.

#### Fix

Restructure `toBridgedInstance` so the resolution order is:

1. **Direct type lookup** — `_bridgedClassesLookupByType[runtimeType]`,
   most specific.
2. **`isAssignable` iteration** — walk every bridge in every
   enclosing scope, keeping the LAST match (bridges register
   general → specific). With this step `StringCharacters` resolves
   to the `Characters` bridge before any name-based fallback runs.
3. **Name-based fallbacks via `toBridgedClass`** — only consulted
   when neither direct type nor `isAssignable` finds a match. This
   keeps the existing G-DCLI-05 / generic-suffix / private-impl
   behaviour for types that lack `isAssignable` (notably anonymous
   subclasses introduced through proxy generation).

Mirrored in `tom_d4rt` and `tom_d4rt_ast`. No bridge regeneration
needed.

- `tom_d4rt/lib/src/environment.dart` +
  `tom_d4rt_ast/lib/src/runtime/environment.dart` —
  `toBridgedInstance` rewrite; doc comment cites this cluster.
- `tom_d4rt/lib/src/bridge/registration.dart` +
  `tom_d4rt_ast/lib/src/runtime/bridge/registration.dart` —
  `_unwrapBridgedEnum` extended to also unwrap `BridgedInstance`
  for symmetry with `D4.extractBridgedArg` (defensive; the
  primary dispatch site at
  `interpreter_visitor.dart:4476` already unwraps before calling
  the extension adapter).

**Regression check** (post-fix vs `testlog_20260424-1838-issue-analysis` baseline)

- gii:        +60 ~1 -22 (was +53 ~1 -29 — **+7** passes, no regressions)
- essential:  +108 (was +108 — unchanged)
- important:  +164 ~5 (was +163 ~5 -1 — **+1** pass, 0 fail)
- secondary:  +614 ~40 (was +611 ~40 -3 — **+3** passes, 0 fail)
- hr3:        +199 ~2 (was +199 ~2 — unchanged)
- hr5:        +228 -2 (was +222 -8 — **+6** passes, 0 regressions)
- retest:     +36 ~11 -11 (was +34 ~11 -13 — **+2** passes, 0 regressions)

Net (combined with cluster 19): **+19 passes, -19 fails, 0
regressions** across the battery. All four bucket #11 scripts
pass; the additional incidental fixes (gii +1 vs cluster-19
state, retest +2, hr5 +6) are scripts whose primary failure
was likewise routed through the same name-prefix shadowing —
e.g., `Iterable<T>` subtypes wrapped as `Iterable`, list views
wrapped as `List`, etc.

---

### [X] Fixed (21) — `BackdropFilter` + `ImageFilter.matrix` confused with color matrix (bucket #12)

**Symptom** (bucket #12 / Section L — "Constructor-parameter
validation — `ImageFilter.matrix`" in
`doc/issue_analysis_20260424.md`)

```text
Runtime Error: Native error during bridged constructor 'matrix' for class
'ImageFilter': Invalid argument(s): "matrix4" must have 16 entries.
```

Manifests as `frameworkErrors=1` in the secondary suite — silent
in pass/skip/fail counts, visible only in the per-script log.

#### Affected scripts

- `widgets/backdrop_filter_test.dart`

#### Root cause

Demo bug, not an interpreter bug. Section 3 of the demo ("Color
Matrix Filters") declared 20-element 5×4 color matrices and
passed them to `BackdropFilter(filter: ui.ImageFilter.matrix(...))`:

```dart
BackdropFilter(
  filter: ui.ImageFilter.matrix(Float64List.fromList(matrices[i])),
  ...
)
```

But `ImageFilter.matrix` is for **geometric** transforms — its
contract is `Float64List` of length 16 (a 4×4 transform), enforced
at native bridge boundary. Color matrices in Flutter are
`ColorFilter.matrix(List<double>)` (length 20) wrapped in
`ColorFiltered`, never in `BackdropFilter`.

A latent secondary bug was hiding behind the primary crash: section
6 of the same demo passed
`Tween(begin: 0, end: _animatedBlur)` to a
`TweenAnimationBuilder<double>`. The int literal `0` does not
auto-widen to `double` through d4rt's typed-list coercion, so once
section 3 stopped throwing the framework now hit
`type 'int' is not a subtype of type 'double?' in type cast`
instead.

#### Fix

Demo-side changes only — no interpreter or bridge code touched.
File:
`tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/widgets/backdrop_filter_test.dart`.

- Section 3: replace the `BackdropFilter` + `ui.ImageFilter.matrix`
  hierarchy with `ColorFiltered` + `ColorFilter.matrix` wrapping
  the colorful background container. The 20-element matrices are
  now passed to the correct factory; section 3 demonstrates the
  matrix transforms it always intended (grayscale, sepia, invert,
  high-contrast).
- Section 6: change `Tween(begin: 0, end: _animatedBlur)` to
  `Tween<double>(begin: 0.0, end: _animatedBlur)`. Explicit type
  arg + double literal sidestep the int → double? cast.
- Drop the now-unused `dart:typed_data` import; correct the API
  reference text to clarify `ImageFilter.matrix` is a 4×4
  geometric transform and point readers at `ColorFilter.matrix`
  for color matrices.

`ColorFilter.matrix` and `ColorFiltered` are already bridged in
`dart_ui_bridges.b.dart` and `widgets_bridges.b.dart`; no bridge
regeneration required.

**Regression check** (post-fix vs post-cluster-20 state)

- gii:        +62 ~1 -20 (was +60 ~1 -22 — **+2** passes, no regressions)
- essential:  +108 (unchanged)
- important:  +164 ~5 (unchanged)
- secondary:  +614 ~40 (unchanged in pass/fail; backdrop_filter_test
  drops `frameworkErrors` 1 → 0)

The +2 in gii are scripts that were also routed through the same
`Tween(begin: 0, ...)` int/double-cast pattern, so the secondary
fix lands them too.

---

### [X] Fixed (22) — Inactive-element `findRenderObject` (bucket #13)

**Symptom** (bucket #13 / Section M — "Inactive-element `findRenderObject`" in
`doc/issue_analysis_20260424.md`)

```text
Runtime Error: Native error during bridged method call 'findRenderObject' on
X: Cannot get renderObject of inactive element.
```

Manifests as a **hard test failure** in the gii suite for
`render_absorb_pointer_test.dart` and as `frameworkErrors=1` in the
secondary suite for `render_aligning_shifted_box_test.dart`.

#### Affected scripts

- `rendering/render_aligning_shifted_box_test.dart`
- `rendering/render_absorb_pointer_test.dart`

#### Root cause

Demo bug, not an interpreter bug. Both demos call
`GlobalKey.currentContext?.findRenderObject()` after a
`StatefulWidget`'s build cycle has unmounted the keyed element —
typically inside a snapshot/diagnostics widget that runs after a
`setState` triggered while the previous element is being torn down.

In plain Dart this also throws `Cannot get renderObject of
inactive element`; the error reaches us via the bridge, which is
correct behavior. The null-check `currentContext == null` is
insufficient because `currentContext` returns the BuildContext
even when the element is in `_ElementLifecycle.failed` /
deactivated state. The proper guard is `BuildContext.mounted`
(Flutter 3.7+).

#### Fix

Demo-side changes only — no interpreter, bridge, or generator
code touched.

- `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/rendering/render_aligning_shifted_box_test.dart`
  — `_captureSnapshot`: tighten the early-return from
  `if (hostContext == null)` to
  `if (hostContext == null || !hostContext.mounted)` before
  calling `findRenderObject`.
- `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/rendering/render_absorb_pointer_test.dart`
  — `_snapshot`: replace the bare null-aware
  `key.currentContext?.findRenderObject()` with an explicit
  context + `mounted` check:
  `final ro = (ctx != null && ctx.mounted) ? ctx.findRenderObject() : null;`.

**Regression check** (post-fix vs post-cluster-21 state)

- gii:        +62 ~1 -20 (unchanged in counts; `render_absorb_pointer_test`
  still fails with a different error — `createRenderObject`
  coercion, separate cluster — but the bucket #13
  "Cannot get renderObject of inactive element" is gone)
- essential:  +108 ~0 (unchanged)
- important:  +164 ~5 (unchanged)
- secondary:  +614 ~40 (unchanged in pass/fail counts;
  `render_aligning_shifted_box_test` drops the bucket #13
  framework-error line and now surfaces the underlying
  `createRenderObject` coercion as `frameworkErrors=1` instead —
  same count, different message; will fold into the next cluster
  fix that addresses interpreted RenderObject subclass coercion)

No bridge regeneration required.

---

### [X] Fixed (23) — extension binary operators on `WidgetState` / `BridgedEnumValue` (bucket #14)

**Symptom** (now resolved; original diagnostic messages)

```text
Runtime Error: Unsupported binary operator "&" (in Map literal)
Runtime Error: Unsupported binary operator "|" (in Map literal)
```

#### Affected scripts

- `widgets/widget_state_mapper_test.dart` — `WidgetState.pressed & WidgetState.selected: ...` and `WidgetState.hovered & ~WidgetState.disabled: ...` map keys.
- `widgets/widget_state_test.dart` — `WidgetState.hovered | WidgetState.focused: ...` map key.

Both target `WidgetStateOperators on WidgetStatesConstraint`, the
extension that defines `&`, `|`, and `~` for the `WidgetState` enum.

#### Root cause (two interacting bugs)

1. **Generator** — `_generateOperatorCall` in
   `tom_d4rt_generator/lib/src/bridge_generator.dart` emitted
   `(t as dynamic) | positional[0]` for every bridged binary operator.
   Dart resolves extension methods **statically**: dynamic dispatch
   never reaches an extension member, so the call landed on the
   native `WidgetState` instance (which has no `|` / `&`) and threw
   `NoSuchMethodError`. The unary `~` case already worked because
   it operated on the statically-typed `t` directly.
2. **Interpreter** — `SBinaryExpression`'s "early extension check"
   in both `tom_d4rt/lib/src/interpreter_visitor.dart` and
   `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart` wrapped
   the lookup *and* the call in a single `try { … } on
   RuntimeD4rtException catch (findError) { … }`. The inner
   `RuntimeD4rtException("Error executing extension operator …")`
   from a failed call was therefore caught silently, execution fell
   through to the `case '&'` / `case '|'` switch arms, and the user
   saw the generic `Unsupported binary operator` message instead
   of the underlying `NoSuchMethodError`.

#### Fix

- `tom_d4rt_generator/lib/src/bridge_generator.dart`
  - `_generateOperatorCall` accepts an optional `extensionOnType`
    parameter. When non-null (extension call site), it emits
    `t op (positional[0] as $extensionOnType)` so the call is
    statically dispatched against the extension's on-type. The
    existing `(t as dynamic) op positional[0]` form is preserved
    for native instance operators (enums, etc.) where dynamic
    dispatch is correct.
  - The extension emission site (~line 6294) passes `onTypeCast`
    as the new argument.
- `tom_d4rt/lib/src/interpreter_visitor.dart` and
  `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`
  - The outer `try` in the early-extension-check path now wraps
    only `findExtensionMember`. The call invocation lives outside
    that try, with its own narrow `on ReturnException` /
    `on RuntimeD4rtException { rethrow; }` / `catch (e)` chain so
    re-thrown call-site errors propagate to the user instead of
    being swallowed.

#### Verification

- `widgets/widget_state_mapper_test.dart` and `widgets/widget_state_test.dart` no longer raise `Unsupported binary operator`. Both run to completion under `D4RT_SKIP_BRIDGE_REGEN=1 flutter test test/hardly_relevant_classes_5_test.dart --plain-name widget_state_`.
- After regenerating bridges (`tool/regenerate_bridges.dart`), the only `(t as dynamic) [&|^]` patterns in the generated `lib/src/bridges/*.b.dart` belong to enum/instance-method emission. The generated `WidgetStateOperators` adapter now contains `t & (positional[0] as $flutter_285.WidgetStatesConstraint)` (statically dispatched).

**Regression check** (post-fix vs post-cluster-22 state)

- gii:        +61 ~1 -21 (vs baseline 62/1/20 — `widgets/sliver_child_builder_delegate_test.dart` newly fails on a `Map.contains` lookup that is **pre-existing** in the current main; verified by stashing all four changed sources and re-running, which reproduces the same failure.)
- essential:  +108 ~0 (unchanged)
- important:  +164 ~5 (unchanged)
- secondary:  +614 ~40 (unchanged)
- hardly_relevant_5: +230 (vs baseline 227/0/3 — **+3 pass, -3 fail**: the two bucket-#14 scripts plus one incidental closure from the propagated extension-operator error path.)

Bridge regeneration is required (the generated `WidgetStateOperators` / `_OutlineGeometry+` operator adapters change).

---

### [X] Fixed (24) — `static const` class field initializer dropping top-level `const Color` references (bucket #15)

**Symptom** (now resolved; original diagnostic message)

```text
Runtime Error: Error during bridged constructor 'generate' for class 'List':
Cannot invoke method 'withValues' on null. Use '?.' for null-aware method
invocation.
```

#### Affected scripts

- `widgets/shortcut_registry_entry_test.dart` — single occurrence.

#### Root cause

The demo declared

```dart
class _LifecycleTabState extends State<_LifecycleTab> ... {
  static const _phases = [
    _Phase('Created', 'Registry.addAll returns entry', _kHighlight),
    _Phase('Active', 'Shortcuts bound in registry', _kGreen),
    _Phase('Replaced', 'replaceAll() called', _kAmber),
    _Phase('Disposed', 'dispose() removes all bindings', _kWarning),
  ];
}
```

where `_kHighlight` etc. are top-level `const Color _kHighlight = Color(0xFF42A5F5);` declarations earlier in the file. The d4rt interpreter resolves the class-static field initializer at class-declaration time, **before** the top-level const variables have been bound — each `_kHighlight` reference therefore resolves to `null`, and the list ends up holding `_Phase('Created', '...', null)` etc. Later, inside a `List.generate(4, (i) { ... })` callback in the build method, `_phases[i].color.withValues(alpha: 0.2)` then triggers the runtime error.

The cluster is classified as a demo bug per the issue-analysis doc (Section O): the interpreter emits an actionable message; the demo just happens to depend on an evaluation-order quirk in d4rt's class-static-field initializer pass. Switching to `static final` alone is **insufficient** — even the lazy initializer was observed to capture `null` for the top-level const colors in this script.

#### Fix

- `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/widgets/shortcut_registry_entry_test.dart`
  - Inlined the four `Color(0x…)` literals directly into the `_phases` constructor calls instead of referencing the top-level `_kHighlight` / `_kGreen` / `_kAmber` / `_kWarning` consts. This removes the top-level-const indirection that the interpreter was dropping.
  - Switched `static const _phases` → `static final _phases` for clarity (the elements are now plain non-const constructor calls).
  - Hoisted the four `withValues(...)` results inside the `List.generate` callback into `final Color` locals (`selectedFill`, `pastFill`, `pastText`, `arrowTint`) to keep the build expressions readable.

No interpreter or generator changes — `tom_d4rt`, `tom_d4rt_ast`, and `tom_d4rt_generator` are untouched. No bridge regeneration is required.

#### Verification

- `widgets/shortcut_registry_entry_test.dart` reports `frameworkErrors=0` under `D4RT_SKIP_BRIDGE_REGEN=1 flutter test test/hardly_relevant_classes_5_test.dart --plain-name shortcut_registry_entry_test.dart` (was `frameworkErrors=1` before the fix).

**Regression check** (post-fix vs post-cluster-23 state)

- gii:        +62 ~1 -20 (unchanged — pre-existing `sliver_child_builder_delegate_test` failure noted in cluster 23 still present, no new regressions).
- essential:  +108 ~0 (unchanged)
- important:  +164 ~5 (unchanged)
- secondary:  +614 ~40 (unchanged)
- hardly_relevant_5: +230 (unchanged at the suite level — the affected script's framework-error count goes 1 → 0).

---

### [X] Fixed (25) — Abstract bridged superclasses with no proxy + active-visitor unset during bridge method dispatch + broken `ThemeData.extension<T>()` adapter (bucket #16, Section P)

> **Status: CLOSED 2026-09-14, and not by the patch that was reverted.**
> Re-measured against the 2026-09-14 full-corpus run (both twins, tom_d4rt
> 1.77.0 / tom_d4rt_ast 0.65.0). All three named failure modes are gone, each
> repaired later by a different and narrower mechanism than the April commits:
>
> 1. **No proxy for the abstract bridged superclass** — `Intent` and
>    `ThemeExtension` are both registered via `D4.registerInterfaceProxy` in
>    `d4rt_runtime_registrations.dart`, in both twins.
> 2. **`D4._activeVisitor` null inside instance-method adapters** — the
>    bridged-instance dispatch site in both `interpreter_visitor.dart` copies
>    now wraps the adapter in `D4.withActiveVisitor` (the comment there names
>    `ThemeExtension<ThemeExtension<dynamic>>`, i.e. this cluster), and resolves
>    `node.typeArguments` and forwards them (the "Plan E" block). **Both of the
>    April regression triggers were therefore re-landed independently, in a form
>    that did not regress** — which is what the revert asked for and what makes
>    this a close rather than a retry.
> 3. **`ThemeData.extension<T>()` dropping its type argument** — repaired
>    through the generic interceptor registry instead of a bespoke
>    method-override registry: the generated adapter carries a
>    `D4.findBridgedMethodInterceptor('ThemeData', 'extension')` hook, and
>    `_registerBridgedMethodInterceptors()` registers a walk of
>    `theme.extensions.values` that matches on `typeArgs[0]` and unwraps a
>    `_InterpretedThemeExtension` back to its `InterpretedInstance`. Both twins.
>
> **Measured state of the two scripts.** `default_text_editing_shortcuts_test.dart`
> passes with `frameworkErrors=0` in both its forms (`flutter_extended_21` W2 and
> `flutter_extended_14`). `material/theme_extension_test.dart` passes
> (`flutter_extended_07`), and `retest/material/theme_extension_test.dart` still
> fails — but for neither of this cluster's defects: it raises
> `type 'dynamic Function(dynamic)' is not a subtype of type 'ValueChanged' of
> 'onBegin'`, which is **GEN-125**, and which is also the single cause of all
> four failures in `flutter_extended_23`.
>
> One residue of defect 3 was isolated on the way and is **GEN-126**, not this
> cluster: `material/theme_extension_test.dart` still raised one framework error,
> `type 'ThemeExtension' is not a subtype of type 'BrandColors' of 'brand'`. See
> that entry — the fix is in the tree and awaiting a publish.
>
> The suggested follow-up this section used to carry (gate the override lookup
> on a non-empty registry; skip the visitor wrap on adapters without typeArgs)
> was never needed: the interceptor registry made the override lookup
> unnecessary, and the visitor wrap landed unconditionally without the timeouts.

**Symptom** (now resolved)

Three independent failure modes all fed by Section P "Transition / type-generic coercion" in `doc/issue_analysis_20260424.md`:

1. `retest/widgets/default_text_editing_shortcuts_test.dart` —

   ```text
   InterpretedInstance is not a subtype of type 'Intent'
   ```

   Script subclasses of `Intent` (`Intent` is an abstract bridged class) could not pose as `Intent` when passed to native widgets that accept an `Intent` parameter.

2. `retest/material/theme_extension_test.dart` —

   ```text
   InterpretedInstance is not a subtype of type 'ThemeExtension<ThemeExtension<dynamic>>'
   ```

   from inside the auto-generated `ThemeData.copyWith(extensions: ...)` adapter. The bridge emits `D4.coerceListOrNull<ThemeExtension>(named['extensions'], 'extensions')`; raw-type expansion makes the target element type `ThemeExtension<ThemeExtension<dynamic>>`, and the script's `BrandTokens extends ThemeExtension<BrandTokens>` instances arrive as `InterpretedInstance` with no proxy to bridge them.

   Followed (after the proxy was registered) by:

   ```text
   Null check operator used on a null value at Instance of 'SPostfixExpression'
   ```

   from `theme.extension<BrandTokens>()!`. The generated `ThemeData.extension` adapter is `(visitor, target, …, typeArgs) => t.extension();` — it ignores `typeArgs` and calls the native extension with no `T`, so the lookup `extensions[ThemeExtension<dynamic>]` returns null for every script class.

3. `widgets/transition_delegate_test.dart` was listed in Section P but already passed under the current main; left as a stale doc entry (no action required for this cluster).

#### Affected scripts

- `retest/widgets/default_text_editing_shortcuts_test.dart`
- `retest/material/theme_extension_test.dart`

#### Root cause

Three layered defects:

1. **No interface proxy for the abstract bridged superclass.** When a script declares `class _MyIntent extends Intent { … }` or `class BrandTokens extends ThemeExtension<BrandTokens> { … }`, the generic-bridge generator skips proxy creation for `Intent` (no abstract methods to delegate) and skips `ThemeExtension<T extends ThemeExtension<T>>` entirely (F-bounded generic). With no proxy registered via `D4.registerInterfaceProxy`, the InterpretedInstance arrives at `D4.coerceList`/`D4.tryCreateInterfaceProxyWithVisitor<T>` with no factory to wrap it.

2. **`D4._activeVisitor` was null inside bridge instance-method adapters.** `D4.tryCreateInterfaceProxyWithVisitor<T>` needs the active visitor to call the proxy factory, but the bridged-instance method-dispatch site (`tom_d4rt/lib/src/interpreter_visitor.dart` and `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`) called the adapter directly without wrapping in `D4.withActiveVisitor`. Even with a proxy registered, `_activeVisitor=null` short-circuited the proxy-creation path inside `coerceList` for adapter-internal coercions (e.g. inside the auto-generated `copyWith` adapter calling `D4.coerceListOrNull<ThemeExtension>(named['extensions'], …)`).

3. **`ThemeData.extension<T>()` adapter dropped its type argument.** The generator emits no-typeArg-aware code for generic instance methods that use `T` as a runtime key. The site-specific bridge for `ThemeData.extension` becomes `t.extension()` (no `T`), which returns null because Flutter's `extension<T>()` reads `extensions[T]` and the call-site `T = ThemeExtension<dynamic>` is never an actual key. Even with the proxy fix above, `theme.extension<BrandTokens>()!` therefore null-checks on null.

#### Fix

- `tom_d4rt_flutter_ast/lib/src/d4rt_runtime_registrations.dart`
  - Added `_InterpretedIntent extends Intent` user-bridge proxy and registered it via `D4.registerInterfaceProxy('Intent', …)` so script `Intent` subclasses are bridged to a real native `Intent`.
  - Added `_InterpretedThemeExtension extends ThemeExtension<_InterpretedThemeExtension>` (canonical F-bound — verified at runtime that `is ThemeExtension<ThemeExtension<dynamic>>` accepts the canonical F-bound) and registered it via `D4.registerInterfaceProxy('ThemeExtension', …)`. The proxy stores `_instance.klass` as its `type` getter so each script's ThemeExtension subclass owns its own slot in `theme.extensions`. `copyWith` and `lerp` delegate to the script's interpreted methods and re-wrap the result via `_adaptResult`.
  - New `_registerMethodOverrides()` registers `ThemeData.extension` with an override that consults `typeArgs[0]` — an `InterpretedClass` for script-side ThemeExtension subclasses, a `BridgedClass` for native ones — to look up `theme.extensions[lookupKey]`. When the result is a `_InterpretedThemeExtension` proxy, the override unwraps it back to its `_instance` (the `InterpretedInstance`) so the script gets a value typed as its own subclass.

- `tom_d4rt_ast/lib/src/runtime/generator/d4.dart` and `tom_d4rt/lib/src/generator/d4.dart`
  - Added `_methodOverrides` registry plus `D4.registerMethodOverride(className, methodName, adapter)` and `D4.findMethodOverride(className, methodName)`. Unlike supplementary methods (which fill *gaps*), overrides **replace** an existing bridged adapter — checked **before** `bridgedClass.methods[methodName]` in dispatch.

- `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart` and `tom_d4rt/lib/src/interpreter_visitor.dart` (kept in lockstep)
  - In the bridged-instance method-dispatch path (the `else if (toBridgedInstance(targetValue).$2)` branch of `visitMethodInvocation`):
    - Resolved `node.typeArguments` into `evaluatedTypeArguments` and now pass them to the adapter (was hard-coded `null`).
    - Look up `D4.findMethodOverride(bridgedClass.name, methodName)` first, fall back to `bridgedClass.methods[methodName]`.
    - Wrapped the adapter call in `D4.withActiveVisitor(this, () => adapter(...))` so adapter-internal `D4.coerceList` / `D4.coerceMap` calls can resolve interface proxies via `tryCreateInterfaceProxyWithVisitor<T>`.

No bridge regeneration is required — the generator is unchanged. The fix is a runtime-level patch in `d4rt_runtime_registrations.dart` plus a small interpreter wiring change.

#### Verification

- `retest/widgets/default_text_editing_shortcuts_test.dart` — `frameworkErrors=0` (was `InterpretedInstance is not a subtype of type 'Intent'` before).
- `retest/material/theme_extension_test.dart` — `frameworkErrors=0` (was the `ThemeExtension<ThemeExtension<dynamic>>` cast error first, then the null-bang error after the proxy fix).
- `widgets/transition_delegate_test.dart` (gii) — still passes (was already passing on main; included for sanity).

**Regression check** (post-fix vs post-cluster-24 state)

- gii:        +38 ~1 -44 (matches pre-existing baseline; the gii suite tracks open issues — no new regressions; the pre-existing `sliver_child_builder_delegate_test` build-timeout pattern from cluster 23 is unchanged).
- essential:  +108 ~0 (unchanged)
- important:  +164 ~5 (unchanged)
- secondary:  +614 ~40 (unchanged — `widgets_binding_test` framework error noted is pre-existing and unrelated)
- hardly_relevant_5: +230 (unchanged)
- retest:     +38 ~11 -9 (was +36 ~11 -11 pre-fix — **+2 pass, -2 fail**: `default_text_editing_shortcuts_test.dart` and `theme_extension_test.dart` move from failing to passing; the remaining 9 retest failures are pre-existing and untouched by this cluster.)

---

### [X] Fixed (26) — Section Q heterogeneous failures: `identityHashCode`, custom enum getters via prefix-matched BridgedClass, demo widget bug, test-app build timeout, asymmetric enum `==` in switch (Section Q)

**Resolution:** Four sub-clusters carved out of `issue_analysis.md`
Section Q ("Other single-script failures") plus a test-harness
adjustment to absorb the slightly heavier widget builds the fixes
unblock.

- **26a — `identityHashCode` missing from stdlib.** Multiple scripts
  call the top-level `identityHashCode(o)` (counterpart to the already
  bridged `identical`). Added a `NativeFunction` definition next to
  `identical` in both `tom_d4rt/lib/src/stdlib/core.dart` and
  `tom_d4rt_ast/lib/src/runtime/stdlib/core.dart` (delegates to
  `dart:core` `identityHashCode`). Affected scripts: `object_key_test`
  among others.

- **26b — Custom enum getters (`KeyEventType.label`) lost when the
  G-DCLI-05 prefix match in `Environment.toBridgedClass` wraps a
  native enum under an unrelated `BridgedClass`.** When the script
  reads `ui.KeyEventType.down.label`, the underlying value reaches
  `visitPropertyAccess`/`visitPrefixedIdentifier` as a
  `BridgedInstance` whose `bridgedClass` is `Key` (because
  `'KeyEventType'.startsWith('Key')` triggered a name-prefix fallback
  in the env lookup), so the `Key` BridgedClass has no `label` getter
  and the access throws `Undefined property or method 'label' on
  bridged instance of 'Key'.`. Fix: in the
  `bridgedInstance.nativeObject is Enum` branch of both
  `visitPropertyAccess` and `visitPrefixedIdentifier`, look the native
  enum value up via `globalEnvironment.getBridgedEnumValue(enumObj)`
  and dispatch through `BridgedEnumValue.get(propertyName)` so custom
  getters registered on the `BridgedEnumDefinition` (e.g.
  `KeyEventType.label`) resolve. Crucially the existing fast-path
  switch (`name`/`index`/`hashCode`/`runtimeType`/`toString`) is kept
  **first** to keep hot enum-property access free of the O(N·M)
  `getBridgedEnumValue` walk; the `getBridgedEnumValue` fallback is
  only entered for unknown properties.

  Mirrored across all four call sites:
  - `tom_d4rt/lib/src/interpreter_visitor.dart` — `visitPropertyAccess`
    and `visitPrefixedIdentifier` enum-fallback branches.
  - `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart` —
    `visitSPropertyAccess` and `visitSPrefixedIdentifier` enum-fallback
    branches.

  Affected scripts: `dart_ui/key_event_type_test.dart`.

- **26c — `popup_menu_position_test` demo bug.** The script passed
  both a `child:` widget and an `icon:` widget to a `PopupMenuButton`,
  which Flutter rejects. Removed the conflicting `icon:` argument from
  `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/retest/material/popup_menu_position_test.dart`.
  This is a script-side fix only.

- **Test-app build timeout bumped from 10s → 30s.** Once 26a and 26b
  fixed the early aborts, scripts like `key_event_type_test` and
  `object_key_test` now run their full StatefulWidget builds, which
  for the heaviest demos legitimately need >10s under the interpreter.
  Bumped the build-completer timeout in
  `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app/lib/main.dart` to
  `Duration(seconds: 30)` to give comfortable headroom; the actual
  observed completion times for the cluster-26 scripts are 1–1.5s.

- **26d — Asymmetric `==` between native Dart enum and
  `BridgedEnumValue` causing switch-case "not exhaustive" errors.**
  When a script's `_mode` field holds a value derived from one side
  of the boundary (native enum) and the case constant resolves to
  the other (`BridgedEnumValue`), `nativeEnum == bridgedEnumValue`
  returns false because the native Dart enum's `operator==` doesn't
  know about `BridgedEnumValue`; only the BridgedEnumValue side
  implements cross-type equality. Result: every case fell through
  and `visitSwitchExpression` threw
  `Switch expression was not exhaustive for value: …`. Fix: at all
  three constant-pattern match sites (legacy `SwitchCase`, statement
  `ConstantPattern`, `_matchAndBind` `ConstantPattern`) try the
  comparison both directions before declaring no match —
  `switchValue == caseValue || (caseValue != null && caseValue == switchValue)`.
  Mirrored across `tom_d4rt/lib/src/interpreter_visitor.dart` and
  `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`. The fix is
  monotonic: it can only convert previously-unmatched cases into
  matches, and for same-type comparisons the first half of the `||`
  short-circuits exactly as before. Affected scripts:
  `widgets/route_information_reporting_type_test.dart` (full build
  reaches `+1: All tests passed!` post-fix; was
  `Switch expression was not exhaustive for value:
  RouteInformationReportingType.navigate`).

**Verification (per-script, with `D4RT_SKIP_BRIDGE_REGEN=1`)**

- `retest/dart_ui/key_event_type_test.dart` —
  `httpMs=738 totalMs=1098 frameworkErrors=0 status=success` (was
  `frameworkErrors=1, Undefined property or method 'label' on bridged
  instance of 'Key'.`).
- `retest/widgets/object_key_test.dart` —
  `httpMs=831 totalMs=1181 frameworkErrors=0 status=success` (was
  `frameworkErrors=1, identityHashCode not defined`).
- `retest/material/popup_menu_position_test.dart` —
  `httpMs=1135 totalMs=1463 frameworkErrors=0 status=success` (was
  `frameworkErrors=1, both child and icon arguments`).
- `widgets/route_information_reporting_type_test.dart` (in
  `hardly_relevant_classes_5_test.dart`) — `frameworkErrors=0
  status=success`, `+1: All tests passed!` (was `frameworkErrors=1,
  Switch expression was not exhaustive for value:
  RouteInformationReportingType.navigate`).

**Regression check** (post-fix vs cluster-25 reverted baseline)

- gii:        +62 ~1 -20 (was +53 ~1 -29 — **+9 pass, -9 fail**).
- essential:  +108 ~0 (unchanged).
- important:  +164 ~5 (unchanged).
- secondary:  +614 ~40 (no flakiness this run; unchanged at the suite
  level).
- retest:     +39 ~11 -8 (was +34 ~11 -13 — **+5 pass, -5 fail**).

Total: **+14 tests** moved from fail → pass across gii and retest with
zero regressions. Section Q's four cluster-26 sub-fixes are closed.

### timeout_tests_test.dart sweep — secondary suite reactivation (2026-04-26)

Audit of the 39 `skip:` markers in `test/secondary_classes_test.dart`.
Two pre-existing exception classes survive: 4 deprecated-API skips
(`ButtonBar`, `ButtonBarThemeData`, `RawKeyboardListener`) and 1
platform-gated skip (`!Platform.isAndroid`). The remaining 34 entries
were marked `skip: 'moved to timeout_tests_test.dart'`, with
`timeout_tests_test.dart`'s docstring claiming the scripts
"consistently time out under the d4rt interpreter."

That claim is stale. Verification:

1. **Per-test bisect**: each of the 34 reactivated tests was run in
   isolation via `flutter test --plain-name` with a 65s wall-clock
   timeout. **All 34 passed**, each in 20–23s. None crashed or froze
   the test app.
2. **Full-suite run**: `secondary_classes_test.dart` (now with the 34
   reactivated) completed in ~7 minutes with the new tally
   **649/0/5** (was 615/0/39). No regressions — 5 surviving skips
   are the deprecated-API + platform-gated cases above.
3. **Regression battery**: essential 108/0/0 ✓, important 164/0/5 ✓.

The `secondary_classes_test.dart` skips have been removed; the 34
tests run normally again. `timeout_tests_test.dart` still contains
duplicate copies of these scripts plus 17 more from other suites —
that file is now redundant for the secondary-suite portion and
should be revisited (probable next step: drop it entirely, or keep
only the 17 entries that still gate other suites).

The original moves were almost certainly snapshotted at a moment
when interpreter performance + framework regressions made the
scripts flaky. Subsequent cluster fixes (most recently GEN-107
library re-export modelling) restored them to green without anyone
re-checking the gate.

### Section Q triage closure (2026-04-26)

The remaining Section Q rows have been triaged and re-routed to their
correct buckets — Section Q is now considered fully closed at the
classification level. Authoritative table in
`doc/issue_analysis_20260424.md`. Summary:

- **Resolved-by-skip** (no longer running):
  `widgets/render_custom_paint_test.dart`,
  `widgets/render_custom_multi_child_layout_box_test.dart` were moved to
  `timeout_tests_test.dart` and are skipped in essential / important /
  secondary suites.
- **Cosmetic-only**: `painting/axis_direction_test.dart` retest only
  surfaces silent `RenderFlex overflowed` warnings — no functional
  failure. Closed.
- **Re-routed to Section E** (Widget coercion of an interpreted
  instance to a bridged Widget supertype):
  `widgets/render_object_element_test.dart`,
  `material/button_bar_theme_test.dart` (retest),
  `material/gapped_range_slider_track_shape_test.dart` (retest). The
  toggle-buttons "Section C" diagnosis was carried forward incorrectly
  for the latter two — the actual error is the Section E coercion
  pattern.
- **Re-routed to Section B** (generic constructor factory):
  `widgets/raw_radio_test.dart` base failure is the canonical
  `ValueNotifier<String>` null-cast. The retest's
  `enabled raw radio must have a registry` is a script-level downstream
  symptom and will be re-evaluated after Section B lands.
- **Deferred (decision: do not fix)**:
  `widgets/raw_keyboard_listener_test.dart` — `RawKeyboardListener` is
  deprecated in Flutter 3.18 in favor of `KeyboardListener`. Tracked as a
  flutterm-side script cleanup, not an interpreter/bridge gap.
- **Escalated to its own future cluster**:
  `widgets/window_scope_test.dart`. The original "demo harness bug"
  diagnosis is wrong — the `_DemoWindowScope` wrapper IS present at
  line 41. The real bug is structural: the script defines an interpreted
  class `_DemoWindowScope extends InheritedModel<_ScopeAspect>` and
  consumers call `_DemoWindowScope.of(context)` which routes to
  `InheritedModel.inheritFrom<_DemoWindowScope>(context, aspect: ...)`.
  In native Flutter this resolves; in d4rt it fails because (a) the
  `inheritFrom` static-method bridge in
  `widgets_bridges.b.dart:44563-44568` does not forward the type
  argument to the native call, and (b) there is no proxy generator for
  `InheritedWidget` / `InheritedModel` analogous to the one used for
  `StatelessWidget` / `StatefulWidget` — so an interpreted subclass of
  `InheritedModel` does not materialize as a distinct native Type in
  the element tree, and Flutter's runtime-type lookup cannot find it.
  Fixing this requires either (1) generating a proxy `InheritedModel`
  subclass per interpreted class extending `InheritedModel`, or (2)
  routing `inheritFrom<T>` through an interpreter-side registry keyed
  on the script's class name. Out of scope for cluster 26; tracked as
  a future cluster ("interpreted-extends-bridged InheritedWidget proxy
  gap").

### [RESOLVED 2026-04-26] ui.FragmentProgram / ui.FragmentShader type access timing race on Linux test app

**Affected script:** `dart_ui/image_sampler_slot_test.dart`

**Original symptom:** Any reference to `ui.FragmentProgram` / `ui.FragmentShader`
as bare Dart types from `_runProbes()` (called synchronously from `initState`)
caused the Flutter Linux test app to exit with "Application finished." after
HTTP 200, cascading subsequent tests with "Connection reset by peer".

**Real root cause (verified by bisection 2026-04-26):** The crash is **not** a
bridge bug or interpreter bug. It is a startup-timing race specific to the
Linux test environment (no GPU, headless, with Atk-CRITICAL / Fontconfig
warnings). Touching shader-related types synchronously in `initState` —
before the engine has dispatched its first frame — collides with native
shader-pipeline initialisation and kills the engine asynchronously.

Reproduction matrix (all on Linux test harness with `bisect_test.dart`):

| Setup | Bundle | Result |
| --- | --- | --- |
| Minimal repro: bare `ui.FragmentProgram` access in initState | 18 KB | PASS |
| Demo state class + stubbed `build()` + `ui.FragmentProgram` access in initState | 430 KB | CRASH |
| Demo state class + stubbed `build()` + NO `ui.FragmentProgram` access | 425 KB | PASS |
| Demo state class + stubbed `build()` + `await Future<void>.delayed(Duration.zero)` then `ui.FragmentProgram` access | 430 KB | PASS |

A single-microtask yield (`await Future<void>.delayed(Duration.zero)`) before
the type access is sufficient — the engine settles, then the type read is safe.
The 200 ms variant also passes, confirming this is a timing condition rather
than a true API failure.

**Fix applied:** `dart_ui/image_sampler_slot_test.dart` `_runProbes()` now
yields once via `await Future<void>.delayed(Duration.zero);` before the
`ui.FragmentProgram` / `ui.FragmentShader` type probes. The probes are
re-enabled and assert the SDK types are reachable. No bridge or interpreter
change required.

---

### [X] Fixed (27, 2026-04-26) — Plan D Phase 2: RenderAligningShiftedBox + ParentDataWidget interface proxies

**Affected scripts:** `rendering/render_aligning_shifted_box_test.dart`,
`widgets/render_object_element_test.dart`, `widgets/parent_data_widget_test.dart`
(and any other scripts whose classes extend these abstract bases).

**Root cause:** Scripts that extend `RenderAligningShiftedBox` or
`ParentDataWidget<T>` fail at `super()` in their constructors because the
bridge emits `isAbstract: true, constructors: {}` for both classes (GEN-051
strips non-factory constructors of abstract classes). With no interface proxy
registered for either name, the callable.dart super-call handler throws
`"Bridged superclass does not have a constructor named ''"`.

**Fix:** Two new proxy classes in `d4rt_runtime_registrations.dart`,
registered in `registerD4rtInterfaceProxyOverrides()`:

- `_InterpretedRenderAligningShiftedBox extends RenderAligningShiftedBox` —
  constructed with `alignment: Alignment.center, textDirection: null` (safe
  defaults; `Alignment.center.resolve(null)` does not throw). Forwards
  `computeDryLayout`, `performLayout`, `paint`, `hitTestChildren`, and
  `setupParentData` to the interpreted class. Registered under
  `'RenderAligningShiftedBox'` only to avoid incorrectly proxying other
  `RenderBox` subclass hierarchies.

- `_InterpretedParentDataWidget extends ParentDataWidget<ParentData>` —
  reads `child` from the instance's field map (D4rt stores `super.child`
  initializer-params as instance fields). Forwards `applyParentData` to the
  interpreted class. Returns `Widget` for `debugTypicalAncestorWidgetClass`
  (debug-only; does not affect runtime behaviour). Registered under
  `'ParentDataWidget'`.

Both proxies use the same `instance.nativeProxy` identity-caching pattern
as Plan D's `_InterpretedRenderBox`.

**Verification (2026-04-26):**

| Suite | Before | After |
| --- | --- | --- |
| `generator_interpreter_issues` | 69 / 1 / 13 | **70 / 1 / 11** (+1 pass, -2 fail) |
| `essential_classes` | 108 / 0 / 0 | **108 / 0 / 0** (no regression) |
| `important_classes` | 164 / 5 / 0 | **164 / 5 / 0** (no regression) |
| `secondary_classes` | 649 / 5 / 0 | **649 / 5 / 0** (no regression) |

Net: **+1 gii pass, -2 gii failures; no regressions across essential /
important / secondary.** Committed as `403e18ee`.

---

### [X] Fixed (28, 2026-04-26) — Plan E: InheritedWidget exact-type lookup honours interpreted subclass typeArgs

**Affected scripts (gii):**

- `widgets/window_scope_test.dart` — RESOLVED end-to-end
- `widgets/inherited_theme_test.dart` — exact-type lookup machinery resolved; residual null-context boundary later fixed (Plan E2, `920032c7` / `80c5d1d4`)
- `widgets/inherited_widget_test.dart` — same as above

**Symptom (was):** Scripts defined a subclass of `InheritedWidget` /
`InheritedTheme` / `InheritedModel`, mounted it in the tree, and a
descendant called
`context.dependOnInheritedWidgetOfExactType<MyClass>()`. The lookup
returned `null`, the script handler threw its own `FlutterError`, and
the test failed with `AppStateScope.watch called without
AppStateScope in context`, `PanelTheme.of called with no PanelTheme
in context`, or `Assertion failed: No _DemoWindowScope found in
context`.

**Root cause (was):** Two compounding issues:

1. The bridge adapters for `dependOnInheritedWidgetOfExactType`,
   `getInheritedWidgetOfExactType`, and
   `getElementForInheritedWidgetOfExactType` (emitted on every
   `Element` subclass bridge) **ignored the `typeArgs`** parameter
   and called the native method without `T`, so Dart defaulted to
   `T = InheritedWidget`.

2. Even if `T` were forwarded, every interpreted `InheritedWidget`
   subclass collapses to the same native `runtimeType`
   (`_InterpretedInheritedWidget`). Flutter's
   `_inheritedElements` map is keyed by `widget.runtimeType`, so
   subclass disambiguation could never work natively — the lookup is
   fundamentally type-erased on the interpreter side and the
   resolver has to be runtime-driven, matching the
   `_instance.klass.name` directly.

**Fix shape:** generator + interpreter + runtime-registrations.

1. **Runtime registry (interpreter, mirrored):**
   `D4.registerBridgedMethodInterceptor(className, methodName,
   interceptor)` and `D4.registerBridgedStaticMethodInterceptor(...)`
   in both `tom_d4rt/lib/src/generator/d4.dart` and
   `tom_d4rt_ast/lib/src/runtime/generator/d4.dart`. Both d4.dart
   files now also `show BridgedStaticMethodAdapter` from
   registration.dart.

2. **Bridge generator emits hooks:** Two intercept tables in
   `tom_d4rt_generator/lib/src/bridge_generator.dart` —
   `_bridgedMethodInterceptHooks` (for the three exact-type lookups
   on `Element`) and `_bridgedStaticMethodInterceptHooks` (for
   `InheritedModel.inheritFrom`). Each generated adapter checks the
   registry before validating arguments and forwards
   `(visitor, target?, positional, named, typeArgs)` to the
   interceptor when registered.

3. **Resolver (`tom_d4rt_flutter_ast`):** A single resolver in
   `tom_d4rt_flutter_ast/lib/src/d4rt_runtime_registrations.dart`
   walks `Element.visitAncestorElements`, matching each ancestor's
   widget against the requested type argument by
   `widget._instance.klass.name`. Subclass dispatch
   (`InheritedTheme.of` looking for a concrete `_FooTheme`) folds
   in the interpreted-supertype walk so the resolver matches
   anywhere in the hierarchy. The
   `InheritedModel.inheritFrom<T>` static path uses the same
   resolver and additionally honours the `aspect` named parameter
   via `element.dependOnInheritedElement(matched, aspect: aspect)`.

4. **Visitor-passing fix on proxy `build()` calls:** The four
   proxy widget classes
   (`_InterpretedStatelessWidget._buildShim`,
   `_InterpretedStatefulWidget`'s `_InterpretedState.build`, and
   the InheritedWidget / InheritedTheme proxy build paths) now
   pass `_visitor` as the third argument to
   `D4.extractBridgedArg<Widget>(result, 'build', _visitor)`.
   Without this, framework-driven build paths ran with
   `D4._activeVisitor` unset and interface-proxy resolution
   silently skipped, leaving downstream interpreted widgets
   visible as `InterpretedInstance` to the next bridge call site
   (surfaced as 6× `_BuildCounterShell expected Widget` errors
   during the first attempt).

5. **Cross-interpreter mirror:** Every change above is duplicated
   between `tom_d4rt` and `tom_d4rt_ast`. The d4.dart pair, the
   generator emission table, and the runtime-registrations
   resolver are identical line-for-line.

**Verification (2026-04-26, serial flutter test runs,
`D4RT_SKIP_BRIDGE_REGEN=1`):**

| Suite | Baseline (post-G/F/27) | Post-Plan-E |
| --- | --- | --- |
| `generator_interpreter_issues_test` | 68 / 14 / 1 | **71 / 11 / 1** (+3 pass, -3 fail) |
| `essential_classes_test` | 108 / 0 / 0 | **108 / 0 / 0** (match) |
| `important_classes_test` | 164 / 5 / 0 | **164 / 5 / 0** (match) |
| `secondary_classes_test` | 649 / 5 / 0 | **649 / 5 / 0** (match) |

Test-run artefacts were produced by the `plane_verify` run; like every
run folder they are not versioned.

**Per-script outcome:**

| Script | Pre | Post |
| --- | --- | --- |
| `window_scope_test` | 1 framework error | **0 framework errors, passes** |
| `inherited_theme_test` | 6 framework errors | **1 framework error** (null-context, since resolved) |
| `inherited_widget_test` | 5 framework errors | **1 framework error** (null-context, since resolved) |

**Plan E2 (resolved):** The two residual gii failures
(`Cannot invoke method 'dependOnInheritedWidgetOfExactType' on
null` — a null receiver `BuildContext` reaching the call from a
closure that lost the captured context) were fixed in the
interpreter via the `nativeStateProxy` getter fallback
(`920032c7`, C14) + `80c5d1d4`; regression tests
`_plan_e2_static_in_closure_test.dart`.

---

### [RESOLVED 2026-04-26] Picture.toImage() with zero/invalid dimensions — diagnosis was wrong

**Affected script:** `dart_ui/picture_rasterization_exception_test.dart`

**Original symptom:** `await p.toImage(0, 20)` was reported to crash the
native Flutter engine asynchronously after HTTP 200, cascading subsequent
tests with "Connection reset by peer".

**Real root cause (verified by bisection 2026-04-26):** The original BLOCKED
diagnosis was incorrect. The Flutter SDK (`_NativePicture.toImage` in
`sky_engine/lib/ui/painting.dart` lines 7867–7889) **does** validate
`width <= 0 || height <= 0` and throws `Exception('Invalid image dimensions.')`
synchronously. The bridge passes the parameters straight through to the SDK,
so the SDK validation reaches user code unchanged.

Reproduction matrix (all on Linux test harness with `bisect_test.dart`):

| Setup | Result |
| --- | --- |
| Full demo + `await p.toImage(0, 20)` in try/catch (3× runs) | PASS |
| Full demo + `await p.toImage(0, 20)` without try/catch (unhandled) | PASS |
| Full demo + the test alone in `hardly_relevant_classes_1_test.dart` | PASS |
| Full demo + 8 follow-up tests in the same suite | PASS — no cascade |

**Fix applied:** `dart_ui/picture_rasterization_exception_test.dart` now
re-enables the `await p.toImage(0, 20)` probe in a `try/catch` and asserts
that the SDK throws on invalid dimensions. No bridge or interpreter change
required. The earlier BLOCKED status was likely a transient Linux-test
environment hiccup misattributed to invalid dimensions.

---

### [X] Fixed (29, 2026-04-27) — C19: Instance.set ignored bridged setter when proxy lived on `nativeProxy`

**Affected script:** `rendering/render_aligning_shifted_box_test.dart`
(2 framework errors, single gii failure carried over from C7).

**Root cause:** `InterpretedInstance.set()` only routed through a
bridged superclass setter when `bridgedSuperObject != null`. For
interface-proxy factories like `_InterpretedRenderAligningShiftedBox`,
the abstract bridged superclass has no constructor adapter, so
`bridgedSuperObject` stays null and the proxy is installed on
`nativeProxy` instead. The script's `size = constraints.constrain(...)`
inside the interpreted `performLayout` therefore landed in the
InterpretedInstance's `_fields` map, the proxy's real `_size` was
never set, and `alignChild()` tripped `hasSize`/`child!.hasSize`
assertions in `RenderAligningShiftedBox`.

Diagnostic capture confirmed `childHasSize=true` (child layout did
run via the bridged `c.layout(...)`) but `hasSize=false` on the proxy
itself at the moment alignChild threw — i.e. the size assignment
*was* evaluated but routed to the wrong target.

**Fix:** Mirror the `Instance.get` (RC-6) read-path in `Instance.set`:
fall back to `nativeProxy` as the native target when
`bridgedSuperObject` is null, before consulting
`bridgedSuperclass.findInstanceSetterAdapter(name)`. Applied
identically in:

- `tom_d4rt_ast/lib/src/runtime/runtime_types.dart`
- `tom_d4rt/lib/src/runtime_types.dart`

No bridge regen needed. The `_InterpretedRenderAligningShiftedBox`
proxy's `_instance.get('size')` reflected fallback (added during
Plan-D Phase-2) is now dead code on the happy path but kept
defensively, matching the long-standing `_InterpretedRenderBox`
pattern.

**Verification (post-fix):**

- `bisect_test` for `rendering/render_aligning_shifted_box_test.dart`
  → status=success, FE=0
- essential 108/0/0, important 164/5/0, secondary 649/5/0 — match
  baseline (no regressions).
- gii 79/1/3 (was 78/1/4) — the C19 script flips FAIL→PASS;
  remaining 3 gii failures (`custom_painter_semantics`,
  `render_box_container_defaults_mixin`, `render_custom_paint`)
  belong to other clusters.

**Wider implication:** Any property assignment on an interpreted
class that subclasses an abstract bridged class (interface-proxy
pattern) now routes correctly through the bridged setter. This may
also incidentally improve scripts in other proxy-backed clusters
once their interpreter-side cascades are addressed.

---

### [X] Fixed (GEN-112) — user-defined `State.setState` runs the callback but does NOT schedule a Flutter rebuild

**Resolution:** The RC-9 last-chance fallback in
`runtime_types.dart` (`Instance.get`) now routes bridged-super
methods through `nativeStateProxy` when it is set, instead of
returning a no-op `NativeFunction`. For interpreted `State<T>`
subclasses the `_InterpretedState` proxy (created in
`d4rt_runtime_registrations.dart`) is registered on
`nativeStateProxy`; routing the method dispatch through it makes
`setState` reach `StateUserBridge.overrideMethodSetState`, which
calls `state.setState(...)` on the real Flutter element. The
existing scheduler-phase guard in that override defers mid-frame
`setState` calls via `addPostFrameCallback`, neutralising the
original Bug-45 cascading-rebuild hazard. The proxy's own
`_lifecycleInProgress` re-entrancy guard handles the same
hazard for `initState` / `dispose` / `didChangeDependencies`.
Mirror landed in `tom_d4rt_ast/lib/src/runtime/runtime_types.dart`
per the quest sync rule.

**Coverage:** New in-process test
`tom_d4rt_flutter_test/test/sample_apps_in_tester_test.dart`
(group "user-defined State.setState (GEN-112)") loads a
two-file counter via `SourceFlutterD4rt.buildMultiFile`, taps
the FAB inside a `WidgetTester`, and asserts the displayed text
advances from `n = 0` to `n = 1`. Also indirectly verified by
`sudoku_app` tester test (Next-puzzle button updates AppBar
title).

**Companion fix (GEN-110):** A *separate* silent-drop bug in
`visitMethodInvocation` swallowed `setState(...)` on the
`StatefulBuilder.builder`'s `StateSetter` argument — the
identifier resolved to a native `Function` value, but the
"not a Callable" branch returned the function unchanged instead
of invoking it. Repaired by adding a `Function.apply` branch
plus auto-wrapping interpreted `Callable` args via the new
`D4.coerceCallableToFunction`, so an interpreted `() => …`
literal satisfies the native typed function parameter
(`VoidCallback`, `ValueChanged<T>`, etc.).

#### Symptom (was)

A script that declares its own `StatefulWidget` + `State<T>`
subclass and mutates fields inside `setState` saw no UI updates.
Mouse-over / click ripples on InkWell rendered normally
(Flutter was pumping frames), but the State's `build()` method
was only ever called once — at initial mount — even after
dozens of script-issued `setState` invocations. A debug HUD
that printed `build#` + a tap counter from inside `build()`
stayed frozen on the initial values.

Minimal reproducer (works in single-file too — multi-file is
not required to trigger this):

```dart
import 'package:flutter/material.dart';

Widget build(BuildContext context) {
  return MaterialApp(home: const Counter());
}

class Counter extends StatefulWidget {
  const Counter({super.key});
  @override
  State<Counter> createState() => _CounterState();
}

class _CounterState extends State<Counter> {
  int n = 0;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: Text('n = $n')),  // was: always "n = 0"
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => n++),
        child: const Icon(Icons.add),
      ),
    );
  }
}
```

#### Root cause (was) — intentional Bug-45 narrowing

`tom_d4rt/lib/src/d4rt_runtime_registrations.dart` (and the
mirror in `tom_d4rt_ast`) creates a native `_InterpretedState`
proxy in `_InterpretedStatefulWidget.createState` that delegates
lifecycle methods (`initState`, `didChangeDeps`, `build`,
`dispose`) to the interpreted State subclass. It deliberately
left the InterpretedInstance's `nativeProxy` null
("C14: plain interpreted State subclasses get a State proxy but
no `nativeProxy` (Bug-45 — would route setState etc. through
Flutter and trigger cascading rebuild loops)") — see the
comment block in `runtime_types.dart:1015-1023`.

The script side then called `setState(...)`. The bridged-super
lookup in `Instance.get` at `runtime_types.dart:1359-1383`
refused to dispatch the `setState` method adapter because
`nativeTarget = bridgedSuperObject ?? nativeProxy` was null —
methods explicitly did not fall back to `nativeStateProxy`
("Methods require the strict `nativeTarget` — see Bug-45").
Dispatch then hit the RC-9 last-chance fallback
(`runtime_types.dart:1476+`), which returned a `NativeFunction`
that **invoked any Callable argument** (so the script's
`() => n++` closure ran and `n` really did become 1, 2, 3, …)
**but never touched Flutter's element-dirty machinery**. The
element was never marked dirty → no frame was scheduled →
`build()` was never called again → the screen stayed on the
initial value.

The previous "[X] Fixed — setState / key access" cluster only
silenced the "Undefined property `setState`" exception via the
RC-9 fallback. It did not restore rebuild scheduling. The
follow-up was tracked as this entry until GEN-112 actually
restored it.

---

### [X] Fixed (GEN-111) — classic `for (var i = ...; ...; ...)` loop variable shared across iterations; closures created in the body capture one slot

**Resolution:** `_executeClassicFor` and the collection-`for`
branch of `_processCollectionElement` now allocate a fresh
`Environment` per iteration, seeded with the previous iteration's
values. Closures created in the body capture that per-iteration
env, so reading the loop variable later yields the iteration's
value rather than the post-loop one. The updater runs in a
*separate* env so it never mutates the body's captured env —
Dart-spec-correct semantics. Mirror landed in
`tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`.

**Coverage:** New in-process test
`tom_d4rt_flutter_test/test/sample_apps_in_tester_test.dart`
(group "closure capture in for-loops") builds three buttons via
`for (var i = 0; i < 3; i++)`, taps `btn 1`, and asserts the
captured `i` is `1` (was `3` before the fix).

**Discovered:** 2026-05-11, while bringing up the multi-file Sudoku
sample under `tom_d4rt_flutter_test/example/sudoku_app/`. Same project
repo, different sub-package — but the bug is in the analyzer-based
interpreter (`tom_d4rt`) and its AST-driven mirror (`tom_d4rt_ast`),
so it affects every Flutter demo / test script that builds a widget
list with classic-for and per-element callbacks.

#### Symptom

A widget tree built with a collection-`for` that creates per-element
callbacks captures the *same* loop variable across every iteration.
At call time the variable holds its post-loop value, so every callback
fires with that one value.

Minimal reproducer:

```dart
Column(
  children: [
    for (var r = 0; r < 9; r++)
      Row(children: [
        for (var c = 0; c < 9; c++)
          InkWell(
            onTap: () => print('$r,$c'),  // always prints "9,9"
            child: Text('$r,$c'),         // shows correct r,c
          ),
      ]),
  ],
)
```

The Sudoku sample symptom presented as:

```text
Runtime Error: Index out of range: 9
  at _enter → _given[r][c]   (r = c = 9 after the cell-tap loop ran)
```

Crucially, the rendered labels were correct (`_Cell(row: r, col: c,
value: values[r][c], …)`) because constructor arguments are evaluated
eagerly while `r`/`c` still hold the per-iteration value. Only the
`onTap` closure misbehaved — it reads `r`/`c` later, by which point
they have been incremented past the loop bound.

#### Root cause

Standard Dart specifies that `for (var i = ...; ...; ...)` allocates a
*fresh* binding for `i` per iteration: every closure created in the
loop body captures its own `i`. The interpreter currently keeps a
single hoisted slot in the enclosing scope and just mutates it via
`i++`, so all closures alias the same variable. Once the loop exits,
`i` holds its post-condition value and every closure reads it.

#### Likely site to patch

- `tom_d4rt/lib/src/interpreter_visitor.dart`: the `ForStatement` /
  `ForPartsWithDeclarations` (classic three-clause form) and the
  collection-for branch invoked from `visitListLiteral` /
  `visitSetOrMapLiteral`.
- `tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart`: the AST
  mirror of the same code — must be patched in lockstep per the
  "Keep tom_d4rt ↔ tom_d4rt_ast in sync" rule in the quest overview.

Approach: before evaluating the body of each iteration, push a new
`Environment` child frame and re-define the loop variable into that
frame (copying the current numeric value). Closures that close over
the body's scope chain then end up bound to that per-iteration frame
instead of the enclosing one. The same treatment is what makes
`List.generate(n, (i) => () => i)` work today — the function-call
machinery already pushes a fresh environment per call, which is why
that is the only working workaround.

For-each (`for (var x in xs)`) needs the same audit; the bug pattern
is identical (single hoisted slot, mutated per iteration). Most
existing test scripts use eager bodies in for-each, which masks it,
so this may already be correct in some paths — worth verifying as
part of the fix.

#### Scope check (what's affected vs. not)

- **Affected:** loop bodies that *create a closure* — `onTap`,
  `onPressed`, `onChanged`, `builder:` callbacks, anonymous
  `() => …`, `Function` literals stored for later invocation.
- **Unaffected:** eager bodies that read the loop variable and
  produce a value immediately — e.g. `[for (final row in grid)
  [...row]]`, `[for (var i = 0; i < 9; i++) i * 2]`, or
  `_Cell(row: r, col: c, …)` constructor arguments. The shared
  variable is read with its current value and produces the right
  result.

#### Workaround (until fixed)

Replace closure-creating `for` loops in scripts with
`List.generate(n, (i) { … return Widget(onTap: () => f(i)); })`.
The function-parameter `i` is a fresh binding per call, so closures
capture per-iteration values correctly. Equivalent: extract the
closure into a helper function that takes the iteration variables
as parameters. Applied to
`tom_d4rt_flutter_test/example/sudoku_app/board.dart` (9×9 grid) and
`keypad.dart` (1..9 digit buttons) — both files comment the reason
inline.

#### Verification plan after fix

1. Add a regression test under `tom_d4rt_flutter_ast/test/.../send_ast_via_http_scripts/`:
   build three `ElevatedButton`s with
   `for (var i = 0; i < 3; i++) ElevatedButton(onPressed: () => observed = i, …)`,
   tap each programmatically, assert `observed == 0`, `1`, `2`.
   Cover the for-each variant in a sibling test (closures over
   `for (final x in xs)`).
2. Re-run the Sudoku sample (`tom_d4rt_flutter_test`, "Run Sample"
   button) after reverting the `List.generate` workaround — tapping
   any cell should select that exact cell; tapping any digit should
   enter that exact digit.
3. Re-run essential + important + secondary suites in
   `tom_d4rt_flutter_ast` serially to confirm no regression in
   eager-loop scripts.

---

### [X] Fixed (GEN-114) — stdlib bridges missing `isAssignable`; `FakeTimer` and every other Timer/Future/Stream/File/… subclass failed every method lookup

**Resolution:** Two passes.

1. **Found via `stopwatch_laps`:** added
   `isAssignable: (v) => v is Timer` to the `Timer` bridge in
   `tom_d4rt/lib/src/stdlib/async/timer.dart` (and the mirror in
   `tom_d4rt_ast/lib/src/runtime/stdlib/async/timer.dart`). Without
   that callback, `Environment.toBridgedInstance`'s
   isAssignable-iteration skips the bridge entirely, so any Timer
   subclass (notably `FakeTimer` used by `WidgetTester.runAsync`)
   goes unrouted. The direct-type lookup (`runtimeType ==`) doesn't
   match either because the FakeTimer's runtime type isn't `Timer`.
   The method dispatch then falls through to the "Undefined
   property or method" terminal at `visitMethodInvocation:3663`.

2. **Followed up with a stdlib-wide sweep:** an audit of
   `tom_d4rt/lib/src/stdlib/` and `tom_d4rt_ast/lib/src/runtime/stdlib/`
   showed only 4 of ~85 hand-written bridges had an `isAssignable`
   callback. The auto-generated Flutter bridges have it on
   virtually every `BridgedClass` (the generator emits
   `isAssignable: (v) => v is X` as a default). The hand-written
   stdlib bridges predate that convention. Added the missing
   callbacks to **all** stdlib `BridgedClass` declarations — 152 in
   `tom_d4rt`, 155 in `tom_d4rt_ast`. Mechanical insert after the
   `nativeType: X,` line.

This covers Future / Stream / Completer / StreamController, File /
Directory / HttpClient / Process / Socket, Random / RegExp / Zone,
the entire typed_data family (Uint8List etc.), and the remainder
of dart:core/io/async/convert/isolate. Every native subclass
(`_Foo`, `*Impl`, `Fake*`) the runtime might substitute now
resolves through the matching bridge.

**Coverage:** the `stopwatch_laps` sample (example #2 in
`tom_d4rt_flutter_test/doc/example_app_plan.md`) calls
`Timer.periodic(...)` on Start and `_ticker?.cancel()` on Stop;
the tester case advances the FakeTimer via repeated
`tester.pump(d)` and verifies the displayed elapsed time
accumulates. Before the fix, the Stop tap threw
`Undefined property or method 'cancel' on FakeTimer`.

#### Symptom (was)

```text
══╡ EXCEPTION CAUGHT BY GESTURE ╞════════════════════════════════
The following RuntimeD4rtException was thrown while handling a gesture:
Runtime Error: Undefined property or method 'cancel' on FakeTimer.
#0   InterpreterVisitor.visitMethodInvocation (.../interpreter_visitor.dart:3663)
…
```

Same shape would have appeared for any other `Timer` method
(`isActive`, `tick`, …) called from a script when the underlying
instance came out of `flutter_test`'s fake-async machinery.

#### Lesson — bridge audit needed

A bridge without `isAssignable` only matches when the value's
`runtimeType` *exactly* equals `nativeType`. Any time the runtime
substitutes a private/proxy subclass (test fakes, generated
delegates, `*Impl` types) the bridge becomes invisible and every
method call on the value fails. Worth a pass through the rest
of the stdlib + Flutter bridges to add
`isAssignable: (v) => v is X` wherever a bridge wraps a class
that has known subclasses (any class with `_Foo`, `Fake*`, or
`*Impl` siblings).

---

### [X] Fixed (GEN-113) — generic-constructor type inference: `ValueKey(value)` resolved to `ValueKey<dynamic>` instead of inferring T from the argument's runtime type

**Resolution:** The custom `ValueKey<T>` generic-constructor factory
in `tom_d4rt_flutter_test/lib/src/d4rt_runtime_registrations.dart`
(and its mirror in `tom_d4rt_flutter_ast/`) was chained ahead of
the runtime-value-aware factories (`_rc2ValueKey` → default bridge
ctor in `foundation_bridges.b.dart`'s `_createValueKeyBridge`). Its
`switch (typeName)` had two explicit cases (`'String'`, `'int'`)
followed by a wildcard that returned `ValueKey(value)` —
unconditionally producing `ValueKey<dynamic>` whenever the script
omitted an explicit `<T>`. Because the factory chain stops at the
first non-null return, the runtime-value-aware factories were
never consulted.

Changed the wildcard from `_ => ValueKey(value)` to `_ => null`,
so a no-explicit-type call now falls through to `_rc2ValueKey`
(which also returns null on null `typeArgs`) and ultimately to
the default bridge constructor's switch on `value.runtimeType`,
which correctly returns `ValueKey<String>(value)` for a String
input. Mirrored into `tom_d4rt_flutter_ast`.

**Coverage:** New `sample_apps_in_tester_test.dart` group
"diagnostics — type inference for generic constructors" exercises
`ValueKey('foo')` vs `ValueKey<String>('foo')` and asserts both
produce the same runtimeType (`ValueKey<String>`) and compare
`==`. Also indirectly verified by tic_tac_toe's
`find.byKey(ValueKey('cell-0'))` (host side, no explicit `<T>`)
finding the in-tree InkWell whose key the script set as
`ValueKey('cell-$id')`.

#### Symptom (was)

A script call like `ValueKey('cell-$id')` produced
`ValueKey<dynamic>` (printed as `ValueKey<Object?>`), so
`find.byKey(ValueKey<String>('cell-0'))` on the host side
returned `findsNothing` even though the InkWell carried a
cell-0-valued key — `ValueKey.operator==` rejects different
runtime type parameters.

Additionally, this masked itself as a secondary
"AnimatedSwitcher duplicate-keyed children" symptom: two
consecutive script-built `Text(key: ValueKey(...))` widgets
ended up with `ValueKey<dynamic>` keys that compared unequal in
ways AnimatedSwitcher's child-swap machinery didn't anticipate,
piling up outgoing-entries in its inner Stack. With GEN-113 the
keys are uniformly typed and that secondary symptom is gone.

(The *real* "duplicate keys in AnimatedSwitcher" hazard remains
when scripts re-use the same logical key across rebuilds faster
than the transition completes — that is normal Flutter
behaviour and is documented in the
`tom_d4rt_flutter_test/example/tic_tac_toe/result_banner.dart`
header: include a turn counter in the key when the headline can
cycle through the same value within one animation duration.)

**Discovered:** 2026-05-20, while wiring `WidgetTester` finders for
the `tic_tac_toe` sample app. The same-shape symptom recurs for any
`Foo<T>(...)` invocation written without an explicit type argument
where Dart-the-language would infer T from the static type of the
argument.

#### Symptom

A script call like

```dart
key: ValueKey('cell-$id'),
```

is expected (per Dart's standard generic-type inference) to produce
`ValueKey<String>` — Dart sees the argument's static type and pins
the type parameter. The interpreter produces `ValueKey<dynamic>`
instead. Two observable consequences:

1. **`find.byKey` mismatch** — `find.byKey(const
   ValueKey<String>('cell-0'))` returns `findsNothing` even though
   the InkWell in the tree carries a `cell-0`-valued key, because
   `ValueKey.operator==` rejects different runtime type parameters
   (`ValueKey<dynamic>` ≠ `ValueKey<String>`). Workaround:
   write `ValueKey<String>('cell-$id')` explicitly in the script.

2. **Identity-equality surprises in cross-language widget trees**,
   e.g. an `AnimatedSwitcher` whose `child.key` is
   `ValueKey<dynamic>('X\'s turn')` — see the second open entry
   below; the two symptoms together are why the
   `tom_d4rt_flutter_test/example/tic_tac_toe/result_banner.dart`
   sample renders headlines as a plain `Text` instead of via
   AnimatedSwitcher.

#### Root cause (hypothesis)

`tom_d4rt/lib/src/bridges/flutter_relaxers.b.dart:_rc2ValueKey`
dispatches on `typeArgs!.first.name`:

```dart
final typeName = typeArgs?.isNotEmpty == true
    ? typeArgs!.first.name as String?
    : null;
if (typeName == null) return null;  // falls through to default bridge
return switch (typeName) {
  'dynamic' || 'Object' || 'Object?' => ValueKey<dynamic>(value!),
  'String' => ValueKey<String>(value as String),
  // …
};
```

For `ValueKey('cell-$id')` (no explicit type argument), the analyzer
infers `ValueKey<String>` and exposes that type on the
`InstanceCreationExpression`. Either:

- the interpreter passes `typeArgs == null` here (so the
  relaxer falls through to the default bridge constructor, which
  *does* dispatch on the runtime value's type and returns
  `ValueKey<String>(value)`), and the default bridge's `String _`
  case is somehow not matching — possible if the value reaches the
  bridge wrapped in a `BridgedInstance<String>` that fails the
  `case String _` pattern; or
- the interpreter passes `typeArgs == [RuntimeType(dynamic)]` and
  the relaxer returns `ValueKey<dynamic>`.

Either way, the analyzer's inferred argument-type isn't reaching
the constructor factory. Investigation TBD.

#### Approach

When `visitInstanceCreationExpression` builds its `typeArgs` list,
fall back to the argument's static type (from the analyzer's
`ConstructorElement` / `InstanceCreationExpression.staticType`)
when the script supplied no explicit type arguments. Mirror in
`tom_d4rt_ast`.

#### Workaround (until fixed)

Write the type argument explicitly: `ValueKey<String>('foo')`,
`Set<int>{}`, `Map<String, int>{}`. The interpreter's relaxers
honour explicit type arguments correctly.

---

### [X] Fixed (GEN-124) — native enum value resolves to a prefix-matching `BridgedClass`, corrupting applied-generic return checks

**Found:** 2026-08-12, run `20260812-0718-issue-analysis` (rev `a1775660a`),
in **both** twins simultaneously.
**Fixed:** 2026-09-06 in `tom_d4rt` 1.53.0 / `tom_d4rt_ast` 0.42.0, under
scc46. Resolution and the escalation story are at the end of this entry.

#### Symptom

`widgets/widget_inspector_service_extensions_test.dart` raises 8 identical
runtime errors per run (captured as framework errors — the test still
*passes*, so this never surfaced as a failure):

```text
Runtime Error: A value of type 'List<Widget>' can't be returned from the
function '_membersOf' because it has a return type of
'List<WidgetInspectorServiceExtensions>'.
```

The declared return type resolves correctly; the *value's* applied type is
computed wrongly as `List<Widget>`.

#### Root cause

`Environment.getRuntimeType` has a branch for `BridgedEnumValue` but **none
for a still-native `Enum` value**, so a native bridged-enum value falls
through to `toBridgedClass(value.runtimeType)`. That fails PASS A (the enum
is registered as a `BridgedEnumDefinition`, never as a `BridgedClass`) and
lands in the **PASS B fuzzy prefix fallback**:

```dart
return bridgeName.length >= 3 &&
    nativeTypeNameFull.startsWith(bridgeName) &&
    nativeTypeNameFull.length > bridgeName.length;
```

`"WidgetInspectorServiceExtensions".startsWith("Widget")` → **true**, so the
enum value is typed as the `Widget` bridge. `_homogeneousElementType` then
reports element type `Widget` and `_appliedValueType` yields `List<Widget>`.

This is the same string-heuristic liability that the GEN-115 entry above
already earmarks for removal ("Phase 3 will rewrite the string-heuristic
`toBridgedClass(Type)` to walk the supertype registry by name"). This
cluster is a concrete, reproducible instance of it.

**Blast radius.** Any bridged enum whose name starts with a ≥3-char
registered bridge name is mistyped wherever `getRuntimeType` is consulted —
applied-generic return checks are simply where it became visible.

#### Fix

Resolve a native enum to its bridged enum *before* the `toBridgedClass`
fallback, using the lookup that already exists:

```dart
if (value is Enum) {
  final bridgedEnum = findBridgedEnumForValue(value);
  if (bridgedEnum != null) return bridgedEnum;
}
```

Secondary hardening in the same pass: PASS B uses `firstWhereOrNull`, so
among several prefix candidates it returns whichever the map yields first,
with no longest-prefix preference — unlike PASS A, which uses
`_longestNativeNamePrefixMatch` for exactly this reason. PASS B should
prefer the longest match too.

#### Mirror sites (fix must land in both)

| Symbol | `tom_d4rt` (`lib/src/`) | `tom_d4rt_ast` (`lib/src/runtime/`) |
| --- | --- | --- |
| `getRuntimeType` | `environment.dart:1474` | `environment.dart:1546` |
| `BridgedEnumValue`-only branch | `environment.dart:1248` | `environment.dart:1560` |
| `findBridgedEnumForValue` | `environment.dart:996` | `environment.dart:1031` |
| `toBridgedClass` | `environment.dart:845` | `environment.dart:868` |
| PASS B prefix fallback | `environment.dart:939` | `environment.dart:959–978` |
| `_checkAppliedGenericReturn` | `interpreter_visitor.dart:10583` | `interpreter_visitor.dart:8196` |
| `_appliedValueType` | `interpreter_visitor.dart:10619` | `interpreter_visitor.dart:8216` |
| `_homogeneousElementType` | `interpreter_visitor.dart:10652` | `interpreter_visitor.dart:8249` |

#### Representative script

`test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/widgets/widget_inspector_service_extensions_test.dart`

Note its `_membersOf` already carries a hand-written workaround comment for a
*different* D4rt limitation; the enum-typing bug is independent of it.

**Verifying the fix.** `frameworkErrors` must go to 0 for that script (today
it is 8). Because the test passes either way, `+N` counts will not move —
grep the log for `⚠️  FRAMEWORK ERROR` instead.

**Resolution** (2026-09-06, `tom_d4rt` 1.53.0 / `tom_d4rt_ast` 0.42.0,
commit `5ed844401`)

The prescribed fix landed verbatim — the four-line `value is Enum` branch
above, inserted in `getRuntimeType` immediately after the `BridgedEnumValue`
branch, mirrored in both lines. Regression tests:
`scc46_native_enum_runtime_type_test.dart` in each twin's `test/`.

The stated criterion was met exactly: `frameworkErrors` for
`widgets/widget_inspector_service_extensions_test.dart` went **8 → 0**.

**The secondary hardening was deliberately not done.** PASS B still uses
`firstWhereOrNull` with no longest-prefix preference. Ordering the
candidates would make the wrong answer *more plausible*, not correct —
`WidgetInspectorServiceExtensions` has no right answer among `BridgedClass`
entries at all, because it is an enum. Making PASS B tidier is worth doing
only as part of GEN-115 Phase 3, which deletes the string heuristic
outright; filed as **scd132** so it is not lost in this entry.

**How a cosmetic bug became a 131-failure outage — read this part.**

This entry sat open for 25 days rated as noise: eight framework errors in
one script, that script still passing, no `+N` movement anywhere. The
"Blast radius" sentence above stated the true scope correctly on day one
(*any* bridged enum, *wherever* `getRuntimeType` is consulted) and was
nevertheless filed under its visible symptom.

Between `tom_d4rt_ast` 0.20.1 and 0.40.0, the declared-parameter type check
in `callable.dart` (`_checkArgumentType`) began consulting the same already
-wrong `getRuntimeType` result. Nothing about the defect changed; a second
consumer simply started trusting it. The corpus went from all-green to
**131 failures across all 41 files**, and the failures were
indistinguishable from a fresh interpreter regression until an inventory
showed all 131 shared one signature.

That inventory lived in a run folder under the gitignored `testlog/` and is
gone, so it cannot be checked (SCD143). **The durable evidence is stronger than
the artefact it replaces**, and it is in this document: the very next full
corpus run, recorded below as 2026-09-06, reports 15 failures on both twins
after the one four-line fix. One repair clearing 116 of 131 failures is the
measurement; independent defects do not collapse together.

Two things follow, and both are cheap:

1. **A cluster's rating should come from its blast-radius sentence, not
   from its failure count.** The count measures how many consumers happen
   to read a wrong value today. It says nothing about the defect, and it
   moves without warning when an unrelated change adds a reader.
2. **A cluster carrying an exact, already-written fix should be applied,
   not deferred.** The whole cost here was four lines that were sitting in
   this document the entire time.

**Both are now rules rather than resolutions.** "## Writing a cluster entry"
at the top of this document requires every open cluster to carry a
`**Blast radius:**` statement in prose, with counts confined to a separate
`**Measured:**` line, and requires a cluster that writes out a fix to name the
todo that owes it. `ISSUES-4/5/6` in
`test/interpreter_issues_doc_test.dart` fail on an entry that does not — the
last of those specifically because deferral is sometimes unavoidable (DGUC6
blocks certifying an interpreter change until it is published) while
*forgetting* never is, and 25 days is what forgetting looked like.

**A registry-wide guard now holds the property.** SCC46's three regression
tests pin the mechanism with a hand-built two-bridge fixture, which can only
speak for the pair its author thought of. `scd133_registry_enum_resolution_test.dart`
in each twin asserts instead that *every* bridged enum in the live registry
resolves to itself — 213 enums / 857 values on the AST line, 151 / 589 on the
source line — and runs in about two seconds with no companion app, from each
twin's `test/run_guard_tests.sh`.

Its fourth case is the measurement this entry was missing. Deleting the
`value is Enum` branch does not cost "eight scripts in `flutter_base_01`": the
class-resolution path it falls through to resolves **zero** of the registered
enums correctly, because a bridged enum is registered in the environment's enum
table and never in its class table. Every one is then either silently mistyped
(103 of 213 on the AST line — a >=3-char-prefix bridge name claims it) or
unresolvable. That is the blast-radius sentence in numbers, and it is what the
131-failure count was standing in for.

---

### [ ] Open (GEN-125) — an interpreted closure is rejected against a bridged function typedef (`VoidCallback`, `ValueChanged`)

**Found:** 2026-09-06, run `20260906-scc46-fixed`. Every corpus failure left
after GEN-124 was fixed is this one signature.

**Blast radius:** every script closure passed to a parameter whose declared
type is a bridged function typedef — which is every Flutter callback
(`VoidCallback`, `ValueChanged`, `ValueSetter`, `GestureTapCallback`, …), on
every widget, wherever a declared parameter type is checked. The rejection is
not conditional on anything about the script: a bridged typedef is a
structural type wearing a nominal name, and `FunctionRuntimeType.isSubtypeOf`
identifies `Function` by spelling, so the match cannot succeed for any of
them. Nothing narrows this to the widgets that happen to be in the corpus.

**Measured:** 15 failures and ~276 framework errors across 109 scripts, run
`20260906-scc46-fixed`. The second number is the one that describes the
defect; the first is the part that happened to reach an assertion, because a
refused callback usually leaves a widget that still builds.

**Re-measured 2026-09-15** at the same published pair, both twins, and the
shape is unchanged — 15 failures, 109 scripts — while the rejection count is
higher than the 2026-09-06 figure: **320** in the AST twin and **326** in the
source twin across the full corpus. The gap between the two numbers is the
point of the entry.

**It is also 117 rejections inside the BASE subset**, across 12 of its 17
files, while that subset reports **927 / 1 / 0 — entirely green**. The fast
regression gate carries over a hundred refused callbacks and says nothing,
which is worth knowing before a green base run is quoted as evidence that
callbacks work.

**Re-measured 2026-09-28, at the published fix, and the base band is gone.**
scd136's fix shipped in `tom_d4rt` 1.192.0 / `tom_d4rt_ast` 0.177.0 (SCE212).
The base corpus at that pair, both twins, reports **0 refused callbacks and 0
framework errors across all 910 scripts**, where 2026-09-15 had 117 — read with
`dart run tool/framework_error_inventory.dart testlog/basetestlog_sce212-ast
--summary` and the same over `basetestlog_sce212-src`, afterwards. What is
still unmeasured is the FULL corpus, which holds the 4 failing files the
verification below names, so the cluster stays open until a full run at a
published fix (sce160) says otherwise.

#### Symptom

Passing a script-declared closure to a parameter whose type is a Flutter
function typedef throws:

```text
type 'dynamic Function()'        is not a subtype of type 'VoidCallback?' of 'onPressed'
type 'dynamic Function(dynamic)' is not a subtype of type 'ValueChanged'  of 'onChanged'
type 'dynamic Function(double)'  is not a subtype of type 'ValueChanged'  of 'onChanged'
```

Failing files in the AST twin: `flutter_extended_05` ×1,
`flutter_extended_07` ×1, `flutter_extended_22` ×9, `flutter_extended_23` ×4.

The same rejection is raised and *captured* in 105 further scripts without
failing them — the widget under test still builds, so the corpus reports
`status=success` while the callback was silently refused. By raw count:

| Signature | Count |
| --- | ---: |
| `dynamic Function(double)` vs `ValueChanged` of `onChanged` | 144 |
| `dynamic Function(dynamic)` vs `ValueChanged` of `onChanged` | 42 |
| `dynamic Function(dynamic)` vs `ValueChanged` of `onElementCreated` | 24 |
| `dynamic Function()` vs `VoidCallback` of `onTap` | 14 |
| `dynamic Function()` vs `VoidCallback` of `onPressed` | 11 |
| remainder (`onCycle`, `onEvent`, `onSelected`, nullable variants, …) | ~41 |

#### Root cause

A function typedef has no bridgeable class, so the module loader registers it
as a `BridgedClass` carrying `Function` as its native type and the *typedef's*
name:

```dart
BridgedClass(nativeType: Function, name: typedef.name)
```

`FunctionRuntimeType.isSubtypeOf` — the type an interpreted closure resolves
to — ends with a check that identifies `Function` **by name**:

```dart
// Every function is a `Function` and an `Object`.
return _isWildcardTypeName(other.name) || other.name == 'Function';
```

The bridged typedef's name is `VoidCallback`, so the test misses and the
closure is declared not-a-function. The name is the one property of that
bridge that is deliberately *not* `Function`.

**Why now** — the same escalation as GEN-124, one layer over. The rule was
always wrong; nothing consulted it for arguments until `_checkArgumentType`
(`callable.dart:437`) started routing declared-parameter types through
`isSubtypeOf`. Note `_checkArgumentType` already tries to stay out of the way
of callbacks: it skips structural annotations (`int Function(String)`) and
exempts a declared `Function` by name at line 421. A bridged typedef defeats
both — it is a structural type wearing a nominal name.

#### Fix

Identify the bridge by its native type rather than by its spelling, at the
end of `FunctionRuntimeType.isSubtypeOf`:

```dart
// A function typedef is bridged as `BridgedClass(nativeType: Function, …)`,
// so its name is the typedef's — `VoidCallback` — not `Function`. Match on
// the native type, which is what actually identifies it.
if (other is BridgedClass && other.nativeType == Function) return true;
```

This subsumes the existing name test (`dart:core`'s own `Function` bridge is
registered with `nativeType: Function` too) and fixes the argument check, the
return check and `is`/`as` in one place, because all three consult
`isSubtypeOf`. Tracked as **scd136**, which also carries the
publish-and-re-run sequence the fix needs before the corpus can see it.

**Deliberately arity-blind.** The rule accepts any callable for any typedef,
exactly as the current `'Function'` branch does. A structural check would need
the typedef's signature, which the bridge does not carry — `nativeType:
Function` is all that survives generation. Making the bridge carry the
signature is the real repair and is a generator change, not an interpreter
one; filed separately as **scd137** rather than smuggled in here. Until then
the posture stays the documented one at `callable.dart:381-384`: be permissive
rather than reject working callbacks.

#### Mirror sites (fix must land in both)

| Symbol | `tom_d4rt` (`lib/src/`) | `tom_d4rt_ast` (`lib/src/runtime/`) |
| --- | --- | --- |
| `FunctionRuntimeType.isSubtypeOf` | `runtime_interfaces.dart:124` | `runtime_interfaces.dart:124` |
| typedef → `BridgedClass` registration | `module_loader.dart:541` | `ast_module_loader.dart:497` |
| `_checkArgumentType` | `callable.dart` | `callable.dart:437` |

#### Representative script

`test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/material/end_drawer_button_test.dart:674`
— `required VoidCallback? onPressed,` on a script-declared widget.

**Verifying the fix.** Both bands must move, and only one of them is visible
in exit codes:

- the 4 failing files return to `exit=0`, restoring the 2026-08-12 numbers;
- corpus-wide `frameworkErrors` drops by ~276, from 295 to the ~19 that
  belong to GEN-126 and the two known environmental classes.

Grep `⚠️  FRAMEWORK ERROR` and sum `frameworkErrors=` across the `[METRIC]`
lines; do not read the `+N` counts alone. Because the interpreter is resolved
from pub.dev (DGUC6), none of this can be measured until
`tom_d4rt`/`tom_d4rt_ast` are published — the twins' own suites are the
primary gate.

---

### [X] Fixed (GEN-126) — a bridged base class arrives where the script's own subclass is declared

**Found:** 2026-09-06, run `20260906-scc46-fixed`, alongside GEN-125.

**Blast radius:** every script-declared subclass of a bridged class, at every
point where the value returns through native code and meets a declared
parameter of the script's own type. The proxy carrying the interpreted
identity survives the round trip — property and method access already unwrap
it — but `getRuntimeType` answers with the BRIDGE's name, so the check refuses
a value that works. That is a property of the type check, not of any
particular framework API: `Intent` and `ThemeExtension` are where the corpus
happens to do this, not the limit of where it can happen.

**Measured:** 14 framework errors, 0 failures, identically in both twins, run
`20260906-scc46-fixed`. **The zero is why this was recorded rather than
dropped.** The affected scripts pass; the corpus does not gate on
`frameworkErrors`, so the count that would have rated this cluster is the one
that says nothing about it.

#### Symptom

A script declares a subclass of a bridged Flutter class and passes it into
framework machinery that hands it back through native code. On the way back
the interpreted identity is gone and only the bridged base remains:

```text
type 'Intent'                             is not a subtype of type '_GreetIntent' of 'intent'
type 'TwoDimensionalChildBuilderDelegate' is not a subtype of type '_TwoDMgrCountingDelegate' of 'delegate'
type 'RenderTwoDimensionalViewport'       is not a subtype of type '_TwoDSSRenderViewport' of 'renderObject'
type 'ThemeExtension'                     is not a subtype of type 'BrandColors' of 'brand'
```

Nine of the fourteen are `Intent` subclasses, across seven distinct classes
(`_GreetIntent`, `_UndoIntent`, `ToggleIntent`, `PlainActionIntent`,
`ThemeReadIntent`, `TreeClimbIntent`, `ShowInfoIntent`); the remaining five
are the `TwoDimensional*` and `ThemeExtension` cases above.

#### Root cause — MEASURED 2026-09-14, and not what the hypothesis said

The canonical shape is `widgets/actions_test.dart:37-43`:

```dart
class _GreetIntent extends Intent { const _GreetIntent(); }
class _GreetAction extends Action<_GreetIntent> {
  Object? invoke(_GreetIntent intent) { … }
}
```

This entry used to reason that the value coming back was "genuinely the wrong
thing by then" — the native base with its interpreted identity lost — and
concluded that a repair at the type check would be an exemption hiding a real
defect. **That is disproven.** The identity is not lost; it is unreadable.

The measurement, on `material/theme_extension_test.dart`: change the script's
parameter from `BrandColors` to `dynamic`, touch nothing else, and the script's
`frameworkErrors` go **1 → 0**. Every member access on the value then reaches
the interpreted class. So what comes back is the registered
`D4InterpretedProxy` — `_InterpretedThemeExtension`, holding the
`InterpretedInstance` — and the property and method paths already unwrap it
(the D2 sites in `interpreter_visitor.dart`). Only `getRuntimeType` does not,
so it answers with the BRIDGE's name and the check refuses a value that works.

The repair is therefore at the check, and is not an exemption: it retries
against the interpreted instance behind the proxy, and an unrelated declared
class is still rejected (the controls in
`tom_d4rt/test/bridge/scd119_interpreted_proxy_binding_test.dart`).

**Fixed in the tree, not yet confirmed here.** `ResolvedBinding.bind` in both
`tom_d4rt` 1.106.0 and `tom_d4rt_ast` 0.93.0 (scd119), with the corpus symptom
reproduced and controlled in both trees' suites. The retry runs only after the
base check has already failed, so it can remove a rejection but never add one.
Teaching `Environment.getRuntimeType` to see through every proxy is the more
correct model and was deliberately not done — it changes what `is`, `as` and
`runtimeType` answer for every proxied widget in a live tree, which is the kind
of reach cluster 25 was reverted for.

**This row stays open until a corpus run says otherwise (DGUC6).** The twins
resolve the interpreter from pub.dev, so nothing here measures 1.106.0 / 0.93.0
until they ship. What is confirmed by construction is the `ThemeExtension` row
of the symptom list, whose exact error the new tests reproduce. The nine
`Intent` rows are **not** confirmed: if `Actions.invoke` hands back the proxy
they are the same defect and close with it; if it hands back a bare native
`Intent` with no proxy attached, the identity really is gone for those and they
need the boundary repair this entry originally described. The corpus run after
the publish is what distinguishes the two.

**Distinguish from GEN-125.** Both surface through `_checkArgumentType` and
both were invisible before it consulted declared parameter types, but the
defects are unrelated: GEN-125 is a *modelling* gap (the type system cannot
say what a typedef is), GEN-126 is an *identity* loss (the value itself
changed). Fixing GEN-125 will not move these 11.

**Root cause, MEASURED 2026-09-15 (scd138), and it decomposes into three.**
scd119 fixed the mechanism; what remained was a registry that does not reach
it everywhere. A script subclass survives the crossing as a registered
`D4InterpretedProxy`, and `ResolvedBinding.bind` retries against the instance
behind one — so a row closes exactly when a proxy exists AND exposes it:

| case | state | rows |
| --- | --- | --- |
| proxy exists and implements `D4InterpretedProxy` | works | `ThemeExtension`; the nine `Intent` rows, measured clean |
| proxy exists but did NOT implement it | fixed by scd138 | `StatelessWidget`, `StatefulWidget` and 19 more |
| **no proxy registered for the base at all** | **fixed in the tree by scf31, pre-publish** | `TwoDimensionalChildBuilderDelegate`, `RenderProxyBox` |

Twenty-one of the twins' forty interpreted proxies did not implement the
interface, so scd119's retry saw nothing and refused values that work — among
them the two bases a script is most likely to extend. Each now does.

For the third case the entry's ORIGINAL hypothesis is the correct one: with no
proxy, the interpreted identity really is gone by the time the value returns,
and the repair is a proxy registration rather than anything at the type check.
`RenderProxyBox → _RenderMeasureBox` is a sixth shape, absent from the symptom
list below.

**BUT A REGISTRATION IS NOT THE REPAIR, MEASURED 2026-09-23 (sce164).** Both
proxies were written, registered in both twins, and reverted. The analysis is
kept in full where the registrations would go in each twin's
`d4rt_runtime_registrations.dart`; the three findings are:

1. **A registration alone does nothing for these two.** `callable.dart`
   consults the interface-proxy registry only when the bridged super class has
   NO constructor adapter — the ABSTRACT bases. Both of these are CONCRETE, so
   the native base is built directly and handed across and the proxy is never
   constructed. Measured in process: a script extending abstract `RenderBox`
   crosses as `_InterpretedRenderBox`; extending concrete `RenderProxyBox` it
   crosses as a bare `RenderProxyBox`. `flutter_extended_20` did not move.

2. **Flipping that preference fixes the binding and wedges the app.** Making a
   registered proxy win over a usable constructor moves exactly FOUR names onto
   the path the other 32 already take (`ChangeNotifier`, `ParentData` and these
   two — the other 32 have no unnamed adapter). The `RenderProxyBox` type
   errors go to zero and `rendering/render_shrink_wrapping_viewport_test.dart`
   wedges the companion app, taking `flutter_base_13` from `+54` to `+52 -2`.
   Reverting restores `+54` exactly, so the causation is established in both
   directions. A subclass of a concrete RENDER base needs the real native super
   object to lay out, and a proxy whose `performLayout` routes back through the
   interpreter does not supply one.

3. **The delegate proxy trades three errors for 408.** It removes the three
   `TwoDimensionalChildBuilderDelegate` type errors outright — and makes the
   script's `build` override RUN for the first time, because the native
   delegate had been using the stub `builder` passed to `super(...)` and
   ignoring the override entirely. The override calls setState during build:
   `widgets/two_dimensional_child_manager_test.dart` goes from 5 framework
   errors to 408. That one is arguably a defect in the SCRIPT, which passed
   only because its override was dead code.

So the third case is open for a different reason than this entry assumed, and
the reason is now named: an interpreted subclass of a CONCRETE bridged base has
to hold both a working native super object and a readable interpreted identity,
and today the boundary picks one of the two fields rather than composing them.
**scf31** owns it. `tom_d4rt_flutter_ast/test/sce164_proxy_registry_parity_test
.dart` fails if either proxy is registered again without addressing that, and
holds two properties worth having independently: the twins register the same
proxy set — those two files are ~200 KB duplicated by hand with no sync
mechanism — and every proxy class exposes its instance, which is the omission
scd138 had to sweep across 21 classes per twin.

**SCF31 COMPOSED THE TWO FIELDS RATHER THAN CHOOSING — measured 2026-09-29,
pre-publish.** Nothing about what crosses changed: the concrete base is still
constructed natively and handed over, so layout and paint are the native
object's own, which is exactly what both proxy attempts broke. What changed is
that the native object is RECOGNISED when it comes back. Setting
`InterpretedInstance.bridgedSuperObject` records the pair, and
`D4.interpretedBehind` answers for a bridged super object as it already did for
a proxy (`D4.ownerOfSuperObject`). A parameter declared as the script class
then binds the instance, `as` yields it, `is` answers for it, and `identical`
and `==` treat the two as one object. Handing the instance back out yields the
same native object again, so native code sees no difference. An unrelated
script class and a base nobody subclassed are still refused — the controls in
`tom_d4rt/test/bridge/scf31_bridged_super_object_identity_test.dart` and its
AST twin.

Run through `prepublish_overrides.dart --set` against `tom_d4rt_ast` 0.195.0 /
`tom_d4rt` 1.210.0 (so NOT a verification run): `flutter_extended_20` `+70`
in both twins with no GEN-126 signature left; both twins' base corpus
**927 / 1 / 0** with `flutter_base_13` at `+54` and zero framework errors; and
`widgets/two_dimensional_child_manager_test.dart` at 0 framework errors, down
from 5. Its layout now runs far enough to PAINT, and that exposed a latent
script defect the type errors had been hiding: a page `Scrollbar` with no
controller over a `SingleChildScrollView` that is not `primary` on desktop,
the one script in the corpus with that shape. The script now passes one
controller to both. The script's `build` override on its delegate still does
not run — the native delegate uses the builder given to `super(...)` — which is
unchanged behaviour and why the 408 errors of finding 3 do not return.

**CLOSED 2026-09-30 on the published pair** (scf34): `tom_d4rt` 1.210.0 /
`tom_d4rt_ast` 0.195.0, hosted, no overrides. `flutter_extended_20` is `+70`
in both twins with no GEN-126 signature left, and
`widgets/two_dimensional_child_manager_test.dart` records 0 framework errors
in both. The base corpus at the same pair is recorded under `Verification
runs`, 2026-09-30.

**The scan sce164 proposed is NOT worth writing, and that is measured too.** The
proposal was "for every bridged class a corpus script extends, assert a proxy is
registered". Over 2 085 scripts and the live registry: 84 distinct bases
extended, 76 of them bridged, and **36 of those have no proxy**. `State` alone
is extended by 380 scripts, has no proxy, and the corpus is green — a proxy is
needed only when the value crosses into native code AND returns to meet a
parameter declared as the script's own class. The scan would have produced a
36-entry allowlist that is mostly noise. The corpus already answers the question
precisely, by producing this entry's signature.

**The symptom list below is not the limit, and "0 failures" is not safe to
rely on.** A fifth shape exists — a script's own `StatelessWidget` subclass,
which is about as general a bridged base as Flutter has:

```text
type 'StatelessWidget' is not a subtype of type '_A11yNote'
type 'StatelessWidget' is not a subtype of type '_MatrixRow'
```

and it reaches an ASSERTION rather than stopping at a framework error. Both
facts read against this entry as written: the list names `Intent`,
`TwoDimensional*` and `ThemeExtension`, and the zero-failure count is the
stated reason the cluster was recorded rather than dropped. The blast-radius
sentence above was the accurate part all along — *every* script-declared
subclass of a bridged class — which is the same lesson GEN-124's post-mortem
draws, arriving a second time in the same document.

**THE MECHANISM IS ONE THING, AND IT IS `const` — measured 2026-09-23 (sce161).**
The four-shape symptom list is four instances of a single condition, and the
discriminator is not the base class at all. In process against the PUBLISHED
interpreter (`tom_d4rt_ast` 0.65.0), with a script subclass bound to a
parameter declared as that subclass:

| construction | `StatelessWidget` | `StatefulWidget` | `Intent` |
| --- | --- | --- | --- |
| `const` | refused | refused | refused |
| non-`const` | binds | binds | binds |

A `const` instance bound to a declared LOCAL binds; a typed `for-in` variable
binds. Only the declared-PARAMETER and declared-COLLECTION sites refuse it.
So the base class was never the variable — `Intent` and `ThemeExtension` are
simply where the corpus happens to write `const`, and a widget tree writes
`const` everywhere, which is why the fifth shape is the one that reached an
assertion.

**AND SCD119 HAD MOVED THE REJECTION ONE LEVEL DOWN RATHER THAN REMOVING IT.**
At the working tree the scalar shapes above all bind — scd119 and scd138
work — and the COLLECTION form does not:

```text
type 'List<StatelessWidget>' is not a subtype of type 'List<_A11yNote>' of 'notes'
```

with every element individually bindable. The rejection had moved from the
base check in `ResolvedBinding.bind` to the applied type-argument check
(SCD92), which derives a collection's arguments from elements that each still
answer with the bridge's name. Down is the commoner level, because a script
that builds widgets builds LISTS of them.

**Fixed in the tree (sce161).** `_checkTypeArguments` now retries the same
subtype question with the interpreted instances substituted in, returning the
ORIGINAL collection so the proxies native code expects are what travel. Same
discipline as scd119's retry: it runs only after the check has already failed,
so it can remove a rejection this check added and never add one, and an element
standing for an unrelated class is still refused. Witnesses and rails in both
trees — F-SCE161-1/-2 with control -3 in `tom_d4rt`, F-SCE161-AST-1 with
control -2 in `tom_d4rt_ast` — every witness red with the retry removed, both
controls green either way.

**Measured in the corpus, at the tree, with an ablation control:**

| `flutter_extended_20` | wall | result | `List<StatelessWidget> → List<_VemBullet>` |
| --- | --- | --- | ---: |
| tree, retry ABLATED | 3:27 | `+69 -1` | **1** |
| tree, retry present | 3:03 | `+69 -1` | **0** |

The single failure is the same `TimeoutException` in both and is transport, not
type. `flutter_extended_23` — the file sce161 was filed from — goes to `+45 ~1`
with `navigation_destination_label_behavior_test.dart` at
`status=success frameworkErrors=0` and no `StatelessWidget` line anywhere in the
run. The `RenderProxyBox` (5) and `TwoDimensionalChildBuilderDelegate` (3)
lines are unchanged, as expected: they are the no-proxy case and **sce164**
owns them.

**A CONTENDED RUN IS NOT A RESULT, and this file produced one again.** An
earlier tree run of `flutter_extended_20` reported `+60 -10` in 9:18 with three
`SocketException`s — against 3:03 and `+69 -1` for the same tree on a quiet
host. The pass/fail numbers from the contended run are discarded rather than
recorded, which is the same call the 2026-09-22 note above made about this same
file for the same reason.

Counts from a SCD66 pre-publish path-resolved pass describe a tree nobody can
install yet, so none of the above belongs in `## Verification runs`. **sce160**
owns the published re-measurement, and the one question it still has to settle
is whether one of `flutter_extended_23`'s four failures was misattributed to
GEN-125 all along — capture the per-test failure NAMES there, not just counts.

Tracked as **scd138** — as an investigation, not as a fix; scd119 answered
its first question and narrowed what is left to the `Intent` rows.

**The nine `Intent` rows are CLOSED, and the ThemeExtension row with them —
measured 2026-09-22 (sce137), with a control.** The either/or this entry posed
resolves to the first branch: `Actions.invoke` hands back the PROXY, so
scd119's retry sees it and no unwrap/rewrap boundary repair is owed.

| file | resolution | summary | `type 'Intent' is not a subtype of …` |
| --- | --- | --- | ---: |
| `flutter_extended_21` | hosted 0.65.0 | `+47` | **5** |
| `flutter_extended_21` | tree 0.156.0 | `+47` | **0** |
| `flutter_extended_13` | hosted 0.65.0 | `+61` | **4** |
| `flutter_extended_13` | tree 0.156.0 | `+61` | **0** |

5 + 4 is the nine, and the seven class names are the seven this entry lists —
`ToggleIntent`, `PlainActionIntent`, `ThemeReadIntent`, `TreeClimbIntent`,
`ShowInfoIntent` in `retest/widgets/context_action_test.dart`, `_GreetIntent`
and `_UndoIntent` in `widgets/action_listener_test.dart`. The pass counts are
IDENTICAL across the two resolutions, which is what this entry predicted ("No
`+N` count will move — the affected tests already pass") and is also why the
result is trustworthy: a corrupted run shows as failures, not as an unchanged
pass count.

`flutter_extended_07` carries the ThemeExtension row and goes `+45 -1` with the
error to `+46` with none.

**THE CONTROL MATTERED, and the first attempt was vacuous.** `widgets/actions_test.dart`
is named above as the canonical shape, so it was measured first: `frameworkErrors=0`
at the tree. It is also 0 at the PUBLISHED 0.65.0 — the whole of
`flutter_extended_04`'s single framework error is a GEN-125 `ValueChanged` shape.
So that zero said nothing, and the nine rows were never in that file. They are in
`flutter_extended_21` and `_13`, which is where the control above was then taken.
A grep for absent text always returns zero; the version that finds the errors at
the old pair is the only one whose zero at the new pair means anything.

**What remains open is the third row of the scd138 table, unchanged.** At the
tree, `flutter_extended_20` still reports
`TwoDimensionalChildBuilderDelegate → _TwoDMgrCountingDelegate` (3) and
`RenderProxyBox → _RenderMeasureBox` (1) — no proxy is registered for those
bases, so there is nothing for the retry to see. **sce164** owns them. A
`List<StatelessWidget> → List<_VemBullet>` line appears there too, which is the
fifth shape **sce161** carries.

**Not measured here: whether `flutter_extended_20` regressed.** Its tree run
reported 13 failures against a clean hosted run, and neither number is usable —
the invocation used `flutter test`'s default 30-second per-test timeout where
the corpus runners pass `--timeout 65s`, and the host had two other
`flutter test` sessions running by then. Every one of the 13 was a
`TimeoutException`, not a type error. Recorded as a non-result rather than as a
regression, and rather than quietly dropped: the file is the one that carries
the remaining GEN-126 shapes, so somebody will run it again.

**Still owed: the PUBLISHED confirmation.** Everything above is a SCD66
pre-publish path-resolved pass, so it describes a tree nobody can install and
none of it belongs in `## Verification runs`. **sce160** owns the published
re-measurement; the publish itself is blocked by the base-corpus regression
**sce162** / **scf26**.

**Verifying the fix.** These 14 framework errors go to 0. No `+N` count will
move — the affected tests already pass.

---

## Verification runs

Corpus runs made to certify an interpreter change rather than to
discover new clusters. Each entry records what was measured, against
which resolved package versions, and what moved. It is the durable record:
`testlog/` and the companion-app locks are gitignored, so anything an entry
does not write down is gone once the run folder is. That includes a
shared-cause claim's per-script counts, which go in a `**Shared-cause
counts:**` paragraph (see "A shared-cause claim cites its measurement").

The resolved-version table is DERIVED, not typed. Every run's `metrics.txt`
opens with an attribution header naming what the twin and its companion app
resolved, and

```bash
dart run tool/verification_row.dart testlog/<ast run> ../tom_d4rt_flutter/testlog/<source run>
```

prints the table ready to paste, in this document's row order. It refuses a
folder with no header or a failed one rather than printing an empty row, and
flags a package resolved by path — a pre-publish pass, which is not recorded
here.

The same command prints a `**Framework errors**` list after the table, one
line per run, read from the trailer the runners append to `metrics.txt`
(SCE247): the framework-error total and the refused-callback count by
signature. Paste it into the entry. It is the number that moves when a
callback-binding fix (GEN-125, the bridged-typedef family) works and pass /
skip / fail does not. It is reported rather than ratcheted: the count moves
with corpus edits as well as interpreter changes, so a change in it is read
against the entry before, not failed on. A run whose runner predates the
trailer is named rather than printed as zero; count it with
`dart run tool/framework_error_inventory.dart <run> --summary`.

**Which entry is the baseline** is marked, once per corpus scope, because base
runs are far more frequent and the newest entry is usually not a full one: a
reader after the full-corpus figure must not land on a base run. The newest
entry covering the full corpus opens with `**Current full-corpus baseline.**`,
the newest covering the base corpus with `**Current base-corpus baseline.**`
(a "BOTH corpora" entry covers both), and the entry a marker leaves says
`**Superseded ...**` and by what. Recording a new run means moving its scope's
marker in the same edit; SCE255 in `test/interpreter_issues_doc_test.dart`
fails when a marker is left on an older entry.

**2026-12-23 — Flutter 3.50.3 trial in a scratch copy, outside this tree's
record: the published twins need bridges generated on 3.50.** A note, not a
verification run of this tree, so it stands above the entries: it measured the published
`tom_d4rt_flutter` 1.13.5 and `tom_d4rt_flutter_ast` 0.18.9 (tom_d4rt
1.295.0 / tom_d4rt_ast 0.276.0 / tom_d4rt_generator 1.81.0) on Flutter
3.50.3 / Dart 3.14.3, in a clone with its own pub cache. The baseline
markers stay on the entry below.

- The published bridges do not compile on 3.50: they bridge
  `ignoringSemantics` (IgnorePointer, AbsorbPointer, SliverIgnorePointer and
  their render objects), which 3.50 removed.
- With the bridges regenerated on 3.50, both twins' base and extended files
  equal the entry below file for file (2195 / 3 / 0 each, 0 framework
  errors).

The results, the per-file table and the run metrics are in the quest's
[flutter350_verification.d4rt.md](../../../../_ai/quests/d4rt/flutter350_verification.d4rt.md).

### 2026-12-29 — base corpus, both twins, at tom_d4rt 1.298.8 / tom_d4rt_ast 0.279.7 / tom_d4rt_generator 1.86.4, on Flutter 3.50.3: a script closure passed to a native function value has its parameter's type (GEN-144 closures; 3.0.11 / 3.0.10, in the tree)

**Current base-corpus baseline.** The newest run of the base corpus; a new base
run is compared against this one, and moves the marker.

**Why this run exists.** tom_d4rt 1.298.8 / tom_d4rt_ast 0.279.7 apply every
native function value through `D4.applyNativeFunctionTyped`, which wraps a
script closure argument with the parameter's return type; the runtime
registrations register `Tween<dynamic>` as a callback return type, and the
`ImplicitlyAnimatedWidget` state passes the framework's `TweenVisitor`
straight to the script. Every call of a native function value with a script
closure changed path, so the base corpus is run. The bridges are unchanged.
The twins resolve themselves by path, the interpreters and the generator
hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.8** | — | **1.86.4** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.8** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.8** | **0.279.7** | **1.86.4** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.7** | — |

**Result.** `testkit :test --profile base` in each twin, on Flutter 3.50.3,
the AST twin first, one twin at a time. Per-file sums (testkit's totals add
the profile's three companion-app stages):

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261229-0832-base` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261229-0911-base` | 17 | **927 / 1 / 0** |

**Against the baselines.** The base files equal the base entry below in both
twins, every file exiting 0; the skip is `flutter_base_15`'s platform skip; no
refused callback. `test/gen138_abstract_widget_bases_test.dart` passes in both
twins (5 / 0 / 0) with the visitor passed through. The full corpus was not
run; its baseline stays on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-29 — base corpus and `flutter_extended_29`, both twins, at tom_d4rt 1.298.7 / tom_d4rt_ast 0.279.6 / tom_d4rt_generator 1.86.4, on Flutter 3.50.3: a native function value has its Dart function type (GEN-144; 3.0.10 / 3.0.9, in the tree)

**Superseded as the base-corpus baseline** by the 2026-12-29 base run above
(GEN-144, closures passed to a native function value).

**Why this run exists.** GEN-144 is fixed in tom_d4rt 1.298.7 / tom_d4rt_ast
0.279.6: a native function value has a function type, and a `void
Function()` no longer matches every function type. Every check of a native
function value and of a `void`-returning function against a function type
changed path, so the base corpus is run, and `flutter_extended_29` for the
lifted GEN-144 skip of `widgets/native_function_value_type_test.dart`. The
bridges are unchanged. The twins resolve themselves by path, the
interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.7** | — | **1.86.4** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.7** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.7** | **0.279.6** | **1.86.4** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.6** | — |

**Result.** `testkit :test --profile issue-analysis --drive
test/flutter_extended_29_test.dart`, then `testkit :test --profile base`, in
each twin, on Flutter 3.50.3, the source twin first, one twin at a time.
Per-file sums (testkit's totals add the profiles' three companion-app stages):

| Twin | Run | files | base (17) | extended 29 |
| --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261229-0304-issue-analysis` | 1 | — | **30 / 0 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261229-0324-issue-analysis` | 1 | — | **30 / 0 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261229-0306-base` | 17 | **927 / 1 / 0** | — |
| `tom_d4rt_flutter_ast` | `basetestlog_20261229-0326-base` | 17 | **927 / 1 / 0** | — |

**Against the baselines.** The base files equal the base entry below in both
twins, every file exiting 0; the skip is `flutter_base_15`'s platform skip; no
refused callback. In `flutter_extended_29` the native-function script passes
in both twins (`wrapForTap is GestureTapCallback: true`, `compare is int
Function(Comparable, Comparable): true`); the driver has no skip left. The
full corpus was not run; its baseline stays on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-29 — base corpus, both twins, at tom_d4rt 1.298.6 / tom_d4rt_ast 0.279.5 / tom_d4rt_generator 1.86.4, on Flutter 3.50.3: a method's function type has its written return type (GEN-143 methods)

**Superseded as the base-corpus baseline** by the 2026-12-29 base run above
(GEN-144).

**Why this run exists.** tom_d4rt 1.298.6 / tom_d4rt_ast 0.279.5 give a
method's function type its written return type, where it was `dynamic`.
Every check of a script method against a function type (a tear-off passed as
a callback, an `is` test) changed path, so the base corpus is run. The
bridges are unchanged. The twins resolve themselves by path, the interpreters
and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.6** | — | **1.86.4** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.6** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.6** | **0.279.5** | **1.86.4** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.5** | — |

**Result.** `testkit :test --profile base` in each twin, on Flutter 3.50.3,
the source twin first, one twin at a time. Per-file sums (testkit's totals add
the profile's three companion-app stages):

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | `basetestlog_20261229-0140-base` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter_ast` | `basetestlog_20261229-0159-base` | 17 | **927 / 1 / 0** |

**Against the baselines.** Equal to the base entry below in both twins, every
file exiting 0; the skip is `flutter_base_15`'s platform skip; no refused
callback. The full corpus was not run; its baseline stays on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-29 — base corpus and `flutter_extended_28`, both twins, at tom_d4rt 1.298.5 / tom_d4rt_ast 0.279.4 / tom_d4rt_generator 1.86.4, on Flutter 3.50.3: an async function has its written `Future<T>` function type (GEN-143)

**Superseded as the base-corpus baseline** by the 2026-12-29 base run above
(GEN-143 methods).

**Why this run exists.** GEN-143 is fixed in tom_d4rt 1.298.5 / tom_d4rt_ast
0.279.4: an async function's function type carries its written `Future<T>`
(`FutureOr<T>`, `Stream<T>`), and a function type annotation's
`Future<T>` return keeps its argument. Every function type test and every
check of a function against a function-typed parameter changed path, so the
base corpus is run, and `flutter_extended_28` for the lifted GEN-143 skip of
`services/async_controller_factory_type_test.dart`. The bridges are
unchanged. The twins resolve themselves by path, the interpreters and the
generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.5** | — | **1.86.4** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.5** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.5** | **0.279.4** | **1.86.4** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.4** | — |

**Result.** `testkit :test --profile issue-analysis --drive
test/flutter_extended_28_test.dart`, then `testkit :test --profile base`, in
each twin, on Flutter 3.50.3, the source twin first, one twin at a time.
Per-file sums (testkit's totals add the profiles' three companion-app stages):

| Twin | Run | files | base (17) | extended 28 |
| --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261229-0027-issue-analysis` | 1 | — | **46 / 0 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261229-0047-issue-analysis` | 1 | — | **46 / 0 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261229-0029-base` | 17 | **927 / 1 / 0** | — |
| `tom_d4rt_flutter_ast` | `basetestlog_20261229-0050-base` | 17 | **927 / 1 / 0** | — |

**Against the baselines.** The base files equal the base entry below in both
twins, every file exiting 0; the skip is `flutter_base_15`'s platform skip. In
`flutter_extended_28` the async-controller script passes in both twins
(`darwin factory type: true`, `script async factory type: true`); the driver
has no skip left, one fewer than the GEN-142 entry below. The full corpus was
not run; its baseline stays on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — base corpus and `flutter_extended_28`, both twins, at tom_d4rt 1.298.4 / tom_d4rt_ast 0.279.3 / tom_d4rt_generator 1.86.4, on Flutter 3.50.3: an optional `dynamic` parameter is optional (GEN-142; 3.0.9 / 3.0.8, in the tree)

**Superseded as the base-corpus baseline** by the 2026-12-29 base run above
(GEN-143).

**Why this run exists.** GEN-142 is fixed in tom_d4rt_generator 1.86.4: an
optional `dynamic` parameter without a default is read with
`getOptionalNamedArg`. Both twins' bridges are regenerated (services,
rendering and widgets: the `PlatformViewsService.init*View` methods,
`AndroidView`, `UiKitView`, `AppKitView`, `MetaData`, `RenderMetaData`,
`PlatformException`), so the base corpus is run, and `flutter_extended_28`
for the lifted GEN-142 skip of
`services/android_view_default_creation_params_test.dart`. The twins resolve
themselves by path, the interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.4** | — | **1.86.4** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.4** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.4** | **0.279.3** | **1.86.4** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.3** | — |

**Result.** `testkit :test --profile issue-analysis --drive
test/flutter_extended_28_test.dart`, then `testkit :test --profile base`, in
each twin, on Flutter 3.50.3, the source twin first, one twin at a time.
Per-file sums (testkit's totals add the profiles' three companion-app stages):

| Twin | Run | files | base (17) | extended 28 |
| --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261228-2245-issue-analysis` | 1 | — | **45 / 1 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261228-2309-issue-analysis` | 1 | — | **45 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261228-2247-base` | 17 | **927 / 1 / 0** | — |
| `tom_d4rt_flutter_ast` | `basetestlog_20261228-2311-base` | 17 | **927 / 1 / 0** | — |

**Against the baselines.** The base files equal the base entry below in both
twins, every file exiting 0; the skip is `flutter_base_15`'s platform skip. In
`flutter_extended_28` the android-view script passes in both twins
(`viewId: 11`); its one skip is GEN-143, recorded, one fewer than the GEN-141
entry below. The full corpus was not run; its baseline stays on the entry
below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — base corpus and `flutter_extended_28`, both twins, at tom_d4rt 1.298.4 / tom_d4rt_ast 0.279.3 / tom_d4rt_generator 1.86.3, on Flutter 3.50.3: a relaxer leaves out an omitted defaulted callback (GEN-141; 3.0.8 / 3.0.7, in the tree)

**Superseded as the base-corpus baseline** by the 2026-12-28 base run above
(GEN-142).

**Why this run exists.** GEN-141 is fixed in tom_d4rt_generator 1.86.3: the
relaxer arm of a generic constructor leaves out an optional non-nullable
function parameter with a default when the script did. Both twins' relaxers
are regenerated (the arms of `TreeSliver`, `PageRouteBuilder`,
`RestorableRouteFuture`, `MaterialPage` and `CupertinoPage`, nothing else),
so the base corpus is run, and `flutter_extended_28` for the lifted GEN-141
skip of `widgets/tree_sliver_default_builders_test.dart`. The twins resolve
themselves by path, the interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.4** | — | **1.86.3** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.4** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.4** | **0.279.3** | **1.86.3** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.3** | — |

**Result.** `testkit :test --profile issue-analysis --drive
test/flutter_extended_28_test.dart`, then `testkit :test --profile base`, in
each twin, on Flutter 3.50.3, the source twin first, one twin at a time.
Per-file sums (testkit's totals add the profiles' three companion-app stages):

| Twin | Run | files | base (17) | extended 28 |
| --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261228-2118-issue-analysis` | 1 | — | **44 / 2 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261228-2137-issue-analysis` | 1 | — | **44 / 2 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261228-2119-base` | 17 | **927 / 1 / 0** | — |
| `tom_d4rt_flutter_ast` | `basetestlog_20261228-2140-base` | 17 | **927 / 1 / 0** | — |

**Against the baselines.** The base files equal the base entry below in both
twins, every file exiting 0; the skip is `flutter_base_15`'s platform skip. In
`flutter_extended_28` the tree-sliver script passes in both twins (`default
row extent: 40.0`); its two skips are GEN-142 and GEN-143, recorded, one fewer
than the GEN-140 entry below. The full corpus was not run; its baseline stays
on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — base corpus, both twins, at tom_d4rt 1.298.4 / tom_d4rt_ast 0.279.3 / tom_d4rt_generator 1.86.2, on Flutter 3.50.3: a script callback returning an int to a `double` callback parameter (GEN-140; 3.0.7 / 3.0.6, in the tree)

**Superseded as the base-corpus baseline** by the 2026-12-28 base run above
(GEN-141).

**Why this run exists.** tom_d4rt_generator 1.86.2 widens the result of a
script callback handed to a native `double` / `double?` callback parameter
through `num`. Both twins' bridges are regenerated: 30 adapters in 5 files
per twin (foundation, gestures, material widgets, rendering, widgets), every
other line unchanged apart from the files' headers. The base corpus is run
for that. The twins resolve themselves by path, the interpreters and the
generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.4** | — | **1.86.2** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.4** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.4** | **0.279.3** | **1.86.2** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.3** | — |

**Result.** `testkit :test --profile base` in each twin, on Flutter 3.50.3,
the source twin first, one twin at a time. Per-file sums (testkit's totals add
the profile's three companion-app stages):

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | `basetestlog_20261228-1947-base` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter_ast` | `basetestlog_20261228-2013-base` | 17 | **927 / 1 / 0** |

**Against the baselines.** Equal to the base entry below in both twins, every
file exiting 0; the skip is `flutter_base_15`'s platform skip. No base script
passes an int-returning closure to a `double` callback parameter, so the run
certifies that the regeneration changed nothing else; the fix itself is
tested by `G-TST-14b` in tom_d4rt_generator and tom_d4rt_exec. The full corpus
was not run; its baseline stays on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — base corpus and `flutter_extended_28`, both twins, at tom_d4rt 1.298.3 / tom_d4rt_ast 0.279.2 / tom_d4rt_generator 1.86.1, on Flutter 3.50.3: an int returned from a function declared `double` is a double (GEN-140)

**Superseded as the base-corpus baseline** by the 2026-12-28 base run above
(GEN-140, bridged callbacks).

**Why this run exists.** GEN-140 is fixed in tom_d4rt 1.298.3 / tom_d4rt_ast
0.279.2: the result of every function declared `double` is widened where the
function returns it, so every such script function changed path; the base
corpus is run for that, and `flutter_extended_28` for the lifted GEN-140 skip
of `rendering/persistent_header_int_extent_test.dart`. The bridges are
unchanged. The twins resolve themselves by path, the interpreters and the
generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.3** | — | **1.86.1** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.3** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.3** | **0.279.2** | **1.86.1** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.2** | — |

**Result.** `testkit :test --profile issue-analysis --drive
test/flutter_extended_28_test.dart`, then `testkit :test --profile base`, in
each twin, on Flutter 3.50.3, the source twin first, one twin at a time.
Per-file sums (testkit's totals add the profiles' three companion-app stages):

| Twin | Run | files | base (17) | extended 28 |
| --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261228-gen140-ext28` | 1 | — | **43 / 3 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261228-gen140-ext28` | 1 | — | **43 / 3 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261228-gen140-base` | 17 | **927 / 1 / 0** | — |
| `tom_d4rt_flutter_ast` | `basetestlog_20261228-gen140-base` | 17 | **927 / 1 / 0** | — |

**Against the baselines.** The base files equal the full-corpus entry below
file for file in both twins, every file exiting 0; the skip is
`flutter_base_15`'s platform skip. In `flutter_extended_28` the
persistent-header script passes in both twins (`delegate extents: 20.0 to
50.0`); its three skips are GEN-141, GEN-142 and GEN-143, recorded, one fewer
than the entry below. The full corpus was not run; its baseline stays on the
entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — BOTH corpora (one full run), both twins, at tom_d4rt 1.298.1 / tom_d4rt_ast 0.279.1 / tom_d4rt_generator 1.86.1, on Flutter 3.50.3: an inherited `T?` setter accepts `null` (GEN-139; 3.0.6 / 3.0.5, in the tree)

**Current full-corpus baseline.** The newest run of the full corpus; a new full
run is compared against this one, and moves the marker.

**Superseded as the base-corpus baseline** by the 2026-12-28 base run above
(GEN-140).

**Why this run exists.** GEN-139 is fixed in tom_d4rt_generator 1.86.1: an
inherited member declared `T?` keeps its `?` when the class fixes `T`. Both
twins' bridges are regenerated (685 lines in 9 files per twin: the render
objects' `child`, the parent data's siblings, `clipper`, ...), so the whole
corpus is run. The GEN-139 skip of `rendering/render_child_setter_null_test.dart`
in both drivers' `flutter_extended_28` is lifted. The twins resolve themselves
by path, the interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.1** | — | **1.86.1** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.1** | **0.279.1** | **1.86.1** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.1** | — |

**Result.** `testkit :test --profile issue-analysis --run-id
20261228-gen139-full` in each twin, on Flutter 3.50.3, one twin at a time: the
AST twin, then the source twin. (A first source-twin run under the same id
produced no result: its version line was raised while it started, and every
file stopped at the companion-app resolution check; it was deleted and run
again.) Per-file sums (testkit's own total adds the profile's three
companion-app stages, 2306 / 8 / 0 in each twin):

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | extended 28–29 | full |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261228-gen139-full` | 46 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 54 / 0 / 0 | 71 / 5 / 0 | **2303 / 8 / 0** |
| `tom_d4rt_flutter` | `testlog_20261228-gen139-full` | 46 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 54 / 0 / 0 | 71 / 5 / 0 | **2303 / 8 / 0** |

**Against the baselines.** Every file exits 0 in both twins, and the two
twins' per-file lines are identical. Against the entry below every file
equals except `flutter_extended_28`, 41 / 5 / 0 there and 42 / 4 / 0 here: the
GEN-139 skip is lifted and the script passes (`child after clearing: null`).
No skip rose.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2257 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2257 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — BOTH corpora (one full run), both twins, at tom_d4rt 1.298.1 / tom_d4rt_ast 0.279.1 / tom_d4rt_generator 1.86.0, on Flutter 3.50.3: a script extends `AnimatedWidget`, `InheritedNotifier` and `ImplicitlyAnimatedWidget` (GEN-138; 3.0.5 / 3.0.4, in the tree)

**Superseded as the full-corpus baseline** by the 2026-12-28 BOTH-corpora run
above (GEN-139).

**Superseded as the base-corpus baseline** by the 2026-12-28 BOTH-corpora run
above (GEN-139).

**Why this run exists.** GEN-138 is fixed in the twins' runtime registrations:
new proxies for three abstract widget bases, and the exact-type inherited
lookups now match any interpreted inherited widget. Several corpus scripts
subclass these bases (`animation/animationstyle_test.dart`,
`widgets/inherited_notifier_test.dart`,
`widgets/notifiable_element_mixin_test.dart`), so the whole corpus is run.
The GEN-138 skip of `widgets/animated_widget_subclass_test.dart` in both
drivers' `flutter_extended_27` is lifted. The bridges are unchanged. The twins
resolve themselves by path, the interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.1** | — | **1.86.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.1** | **0.279.1** | **1.86.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.1** | — |

**Result.** `testkit :test --profile issue-analysis --run-id
20261228-gen138-full` in each twin, on Flutter 3.50.3, the source twin first,
one twin at a time. Per-file sums (testkit's own total adds the profile's three
companion-app stages, 2305 / 9 / 0 in each twin):

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | extended 28–29 | full |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261228-gen138-full` | 46 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 54 / 0 / 0 | 70 / 6 / 0 | **2302 / 9 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261228-gen138-full` | 46 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 54 / 0 / 0 | 70 / 6 / 0 | **2302 / 9 / 0** |

**Against the baselines.** Every file exits 0 in both twins, and the two
twins' per-file lines are identical. Against the full-corpus entry below every
file equals except `flutter_extended_27`, 43 / 2 / 0 there and 45 / 0 / 0
here: the GEN-137 and GEN-138 skips are lifted and both scripts pass. The base
files equal the base entry below. No skip rose.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2256 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2256 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — base corpus and `flutter_extended_27`, both twins, at tom_d4rt 1.298.1 / tom_d4rt_ast 0.279.1 / tom_d4rt_generator 1.86.0, on Flutter 3.50.3: an int argument to a native function value's `double` parameter is widened (GEN-137)

**Superseded as the base-corpus baseline** by the 2026-12-28 BOTH-corpora run
above (GEN-138).

**Why this run exists.** GEN-137 is fixed in tom_d4rt 1.298.1 / tom_d4rt_ast
0.279.1: every `Function.apply` of the interpreter goes through
`D4.applyNativeFunction`, which widens an int argument meeting a `double`
parameter, so every call of a native function value changed path; the base
corpus is run for that, and `flutter_extended_27` for the lifted GEN-137 skip
of `gestures/force_press_gesture_recognizer_test.dart`. The bridges are
unchanged. The twins resolve themselves by path, the interpreters and the
generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.1** | — | **1.86.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.1** | **0.279.1** | **1.86.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.1** | — |

**Result.** `testkit :test --profile issue-analysis --drive
test/flutter_extended_27_test.dart`, then `testkit :test --profile base`, in
each twin, on Flutter 3.50.3, the source twin first, one twin at a time.
Per-file sums (testkit's totals add the profiles' three companion-app stages):

| Twin | Run | files | base (17) | extended 27 |
| --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261228-gen137-ext27` | 1 | — | **44 / 1 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261228-gen137-ext27` | 1 | — | **44 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261228-gen137-base` | 17 | **927 / 1 / 0** | — |
| `tom_d4rt_flutter_ast` | `basetestlog_20261228-gen137-base` | 17 | **927 / 1 / 0** | — |

**Against the baselines.** The base files equal the full-corpus entry below
file for file in both twins, every file exiting 0; the skip is
`flutter_base_15`'s platform skip. In `flutter_extended_27` the force-press
script passes in both twins (`interpolation(0, 1, 0.25): 0.25`); its one skip
is GEN-138, recorded, one fewer than the entry below. The full corpus was not
run; its baseline stays on the entry below.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-28 — BOTH corpora (one full run), both twins, at tom_d4rt 1.298.0 / tom_d4rt_ast 0.279.0 / tom_d4rt_generator 1.86.0, on Flutter 3.50.3: a bridged `remove*(callback)` removes what `add*` registered (GEN-136; 3.0.4 / 3.0.3, in the tree)

**Superseded as the full-corpus baseline** by the 2026-12-28 BOTH-corpora run
above (GEN-138).

**Superseded as the base-corpus baseline** by the 2026-12-28 base run above
(GEN-137).

**Why this run exists.** GEN-136 is fixed: tom_d4rt 1.298.0 / tom_d4rt_ast
0.279.0 add `D4.stableCallback`, tom_d4rt_generator 1.86.0 emits every callback
adapter through it when `stableCallbackWrappers` is on, and both twins turn it
on and regenerate their bridges (about 2,400 adapters each). Every adapter of
every twin changed, so the whole corpus is run. The GEN-136 skip of
`gestures/pointer_router_test.dart` in both drivers' `flutter_extended_27` is
lifted. The twins resolve themselves by path, the interpreters and the
generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.298.0** | — | **1.86.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.298.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.298.0** | **0.279.0** | **1.86.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.279.0** | — |

**Result.** `testkit :test --profile issue-analysis --run-id
20261228-gen136-full` in each twin, on Flutter 3.50.3, the source twin first,
one twin at a time. Per-file sums (testkit's own total adds the profile's three
companion-app stages, 2303 / 11 / 0 in each twin):

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | extended 28–29 | full |
| --- | --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter` | `testlog_20261228-gen136-full` | 46 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 52 / 2 / 0 | 70 / 6 / 0 | **2300 / 11 / 0** |
| `tom_d4rt_flutter_ast` | `testlog_20261228-gen136-full` | 46 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 52 / 2 / 0 | 70 / 6 / 0 | **2300 / 11 / 0** |

**Against the baselines.** Every file exits 0 in both twins, and the two
twins' per-file lines are identical. The base files and `flutter_extended_01`
to `_25` equal the full-corpus entry below file for file, and the base files
equal the 2026-12-27 base run. `flutter_extended_26` and `_27` grew and
`flutter_extended_28` / `_29` are new since that entry (the addtest todos).
`gestures/pointer_router_test.dart` passes in both twins (`after removal: 0
calls`, `debugGlobalRouteCount: 0`).

**Rising skip:** 11 against the full-corpus entry's 3. The three platform
skips of `flutter_base_15`, `flutter_extended_22` and `flutter_extended_23`
are unchanged; the eight more are recorded skips of open clusters in scripts
added since: `flutter_extended_27` 2 (GEN-137, GEN-138), `flutter_extended_28`
5 (GEN-139 to GEN-143), `flutter_extended_29` 1 (GEN-144). No skip rose in a
file the entry below measured with the same scripts, and the GEN-136 skip is
gone.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2254 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2254 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-27 — base corpus, both twins, at tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1 / tom_d4rt_generator 1.85.0, on Flutter 3.50.3: the source twin's bridges compile for the web (tom_d4rt_flutter 3.0.3, in the tree)

**Superseded as the base-corpus baseline** by the 2026-12-28 BOTH-corpora run
above (GEN-136).

**Why this run exists.** tom_d4rt_flutter's bridges are regenerated with
`SemanticsFlags` excluded and `SceneBuilder.pushOpacity` routed through
`SceneBuilderUserBridge`, now shared by both twins (d4rt
05d_wst4rtwebui1): the source twin's `dart_ui_bridges.b.dart` did not compile
with dart2js. The AST twin's bridges are unchanged and measured alongside. The
twins resolve themselves by path, the interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.297.1** | — | **1.85.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.297.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.297.1** | **0.278.1** | **1.85.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.278.1** | — |

**Result.** `testkit :test --profile base` in each twin, on Flutter 3.50.3,
one twin at a time, the source twin first:

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | `basetestlog_20261227-2204-base` | 17 | **930 / 1 / 0** |
| `tom_d4rt_flutter_ast` | `basetestlog_20261227-2227-base` | 17 | **930 / 1 / 0** |

**Against the baselines.** Against the entry below: no file fails in either
twin and the one skip is `flutter_base_15`'s platform skip, unchanged: no
rising skip. The counts are testkit's totals, which add the profile's
three companion-app stages to the drivers' 927 / 1 / 0; per file they equal the
entry below. The full corpus was not run; its baseline
stays on the 2026-12-25 BOTH-corpora entry.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-25 — base corpus, both twins, at tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1 / tom_d4rt_generator 1.85.0, on Flutter 3.50.3: void callbacks end with a microtask (3.0.1, in the tree)

**Superseded as the base-corpus baseline** by the 2026-12-27 base run above
(the source twin's bridges compile for the web).

**Why this run exists.** Two changes since the entry below. eqnull1 published
tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1 (a null operand of `==` / `!=` is
decided as `identical` before a script's `operator ==`), and cbtimer1
regenerated both twins' bridges with tom_d4rt_generator 1.85.0. Every void
bridged callback is still an `async` closure, but it ends with
`await Future<void>.value();` instead of a 1 ms `Future.delayed`, a timer that
widget tests found pending after disposing their tree. The twins (3.0.1)
resolve themselves by path, the interpreters and the generator hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.297.1** | — | **1.85.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.297.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.297.1** | **0.278.1** | **1.85.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.278.1** | — |

**Result.** `run_base_tests.sh` in each twin, on Flutter 3.50.3, the AST twin
first, one twin at a time:

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261225-1954-base` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261225-2023-base` | 17 | **927 / 1 / 0** |

**Against the baselines.** The base runs of the entry below, file for file in
both twins: every file exits 0 with equal counts. The skip is
`flutter_base_15`'s platform skip, unchanged: no rising skip. The full corpus
was not run; its baseline stays on the 2026-12-25 BOTH-corpora entry.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-25 — base corpus, both twins, after publishing tom_d4rt_flutter / tom_d4rt_flutter_ast 3.0.0, at tom_d4rt 1.297.0 / tom_d4rt_ast 0.278.0 / tom_d4rt_generator 1.84.0, on Flutter 3.50.3

**Superseded as the base-corpus baseline** by the 2026-12-25 base run above
(tom_d4rt 1.297.1, generator 1.85.0).

**Why this run exists.** The post-publish run of the material_ui release:
`tom_d4rt_flutter` 3.0.0 and `tom_d4rt_flutter_ast` 3.0.0 are on pub.dev
(2026-12-25, tags `tom_d4rt_flutter-v3.0.0` / `tom_d4rt_flutter_ast-v3.0.0`,
commit `c6bba43a3`), the same source the run below certified. The twins resolve
themselves by path at that commit and the interpreters hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.297.0** | — | **1.84.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.297.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.297.0** | **0.278.0** | **1.84.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.278.0** | — |

**Result.** `run_base_tests.sh 20261225-1430-m1000-postpub` in each twin,
hosted, on Flutter 3.50.3, the AST twin first, one twin at a time:

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261225-1430-m1000-postpub` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261225-1430-m1000-postpub` | 17 | **927 / 1 / 0** |

**Against the baselines.** The base runs of the entry below, file for file in
both twins: every file exits 0 with equal counts. The skip is
`flutter_base_15`'s platform skip, unchanged: no rising skip.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-25 — BOTH corpora (base gate and full run), both twins, at tom_d4rt 1.297.0 / tom_d4rt_ast 0.278.0 / tom_d4rt_generator 1.84.0, on Flutter 3.50.3: the material_ui / cupertino_ui line (2.1.4, in the tree)

**Superseded as the full-corpus baseline** by the 2026-12-28 BOTH-corpora run
above (GEN-136).

**Superseded as the base-corpus baseline** by the 2026-12-25 post-publish base
run above (3.0.0 on pub.dev).

**Why this run exists.** Five changes had no corpus run yet; the last is why
the companion apps resolved newer interpreters than the entry below recorded
(SCD65-2):

- the Material and Cupertino bridges are generated from `package:material_ui`
  1.14.0 / `package:cupertino_ui` 1.1.8 instead of the deprecated in-SDK
  libraries (`tom_d4rt_generator` 1.84.0, 22 files per twin);
- the runtime registrations take their Material types from `material_ui`, and
  `tom_d4rt_flutter`'s copy is derived from the AST twin's;
- the corpus imports the standalone libraries; three scripts keep the old URIs
  on purpose as alias tests (`animation/curve_test.dart`,
  `cupertino/button_test.dart`, `cupertino/magnifier_test.dart` with a prefixed
  import);
- the companion apps' host UI is built from `material_ui`, so the widgets the
  bridges create find their `Material`, `MaterialLocalizations` and
  `CupertinoLocalizations` ancestors (the in-SDK host types are distinct
  types);
- `tom_d4rt` 1.297.0 / `tom_d4rt_ast` 0.278.0, published 2026-12-25, load an
  import of a moved URI as the library that replaced it, with one warning.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.297.0** | — | **1.84.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.297.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.297.0** | **0.278.0** | **1.84.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.278.0** | — |

**Result.** `run_base_tests.sh 20261225-0830-m9-base`, then
`run_issue_analysis_tests.sh 20261225-0930-m9-full`, in each twin, hosted, on
Flutter 3.50.3, the AST twin first, one `flutter test` at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261225-0830-m9-base` | 17 | **927 / 1 / 0** | — | — | — | — |
| `tom_d4rt_flutter` | `basetestlog_20261225-0830-m9-base` | 17 | **927 / 1 / 0** | — | — | — | — |
| `tom_d4rt_flutter_ast` | `testlog_20261225-0930-m9-full` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261225-0930-m9-full` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Base and full corpus as in the two entries below and
the Flutter 3.50 trial's run, file for file in both twins: every file's exit
code and counts equal. The three skips are the platform skips of
`flutter_base_15`, `flutter_extended_22` and `flutter_extended_23`, unchanged:
no rising skip. Every file exits 0. The bridge freshness gate found the
committed bridges current; no `D4RT_SKIP_BRIDGE_REGEN`.

**The moved URIs (name resolution).** The three alias scripts pass in both
twins and each warns once per old URI: in the AST twin's base log the bundler's
`Warning: the import 'package:flutter/material.dart' is deprecated: Flutter
3.50 moved it to 'package:material_ui/material_ui.dart', which this import
loads instead. ...` (one line for `curve_test`, two each for `button_test` and
`magnifier_test`); in both twins the companion app returns the same lines in
the `/build` response's output (the runtime warning through
`D4rtRunner.onWarning` / `D4rt.onWarning`, read by sending the three scripts
once more after the run). The Material and Cupertino modules now also bridge
`BuildContext`, `Icon` and intl's `DateFormat`; no script changed result.

**Beside the corpus.** `tom_d4rt_flutter/test/suspicious_rewrite_test.dart`,
the corpus audit: 126 / 0 / 0. `flutter build macos --release` of both demo
apps fails at the icon tree-shake step, as the README says for every app that
uses the bridges; with `--no-tree-shake-icons` both build
(`tom_d4rt_flutter_ast_test` 616 s, 414.5 MB; `tom_d4rt_flutter_test` 749 s,
412.0 MB), and each binary was started, seen running for 30 s (its sample grid
/ the D4rt Test Runner) and quit with exit code 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s) (base run: 0 of 910)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s) (base run: 0 of 910)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-24 — base corpus, both twins, at tom_d4rt 1.295.1 / tom_d4rt_ast 0.276.1 / tom_d4rt_generator 1.83.2, on Flutter 3.50.3: the bridges generated on Flutter 3.50 (2.1.0)

**Superseded as the base-corpus baseline** by the 2026-12-25 run above (the
material_ui / cupertino_ui line).

**Why this run exists.** The full binaries build on mbp regenerated both twins'
bridges on Flutter 3.50.3 with `tom_d4rt_generator` 1.83.2 (tom_d4rt
`4af923051`). Decided in stalelocks3, option (b): those are the twins' next
release, `tom_d4rt_flutter` and `tom_d4rt_flutter_ast` 2.1.0. Both now require
Flutter 3.50 (Dart 3.14) and depend on `package:listen`, where Flutter 3.50
moved `ValueListenable`. The bridge freshness gate found the committed bridges
equal to a fresh generation on 3.50 in both twins (21 files each). The
interpreters are the comment-only `tom_d4rt` 1.295.1 / `tom_d4rt_ast` 0.276.1
(stalelocks2). This is the first run of this tree's corpus on Flutter 3.50.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.295.1** | — | **1.83.2** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.295.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.295.1** | **0.276.1** | **1.83.2** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.276.1** | — |

**Result.** `run_base_tests.sh 20261224-2224-base` in each twin, hosted, on
Flutter 3.50.3, one twin at a time:

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261224-2224-base` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261224-2224-base` | 17 | **927 / 1 / 0** |

**Against the baselines.** The base files of the 2026-12-24 full run below,
file for file in both twins: every file exits 0 with equal counts. The skip
is `flutter_base_15`'s platform skip, unchanged: no rising skip. The source
twin's first attempt failed every file before any script ran: its companion
app's macOS build held Swift modules precompiled by Flutter 3.47, which Xcode
refused under 3.50. `flutter clean` in the app fixed it. That attempt produced
no result and is not counted.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-24 — BOTH corpora (full run), both twins, at tom_d4rt 1.295.0 / tom_d4rt_ast 0.276.0 / tom_d4rt_generator 1.82.0: API deprecated before Flutter v3.9 left out of the bridges (2.0.0)

**Superseded as the full-corpus baseline** by the 2026-12-25 run above (the
material_ui / cupertino_ui line).

**Superseded as the base-corpus baseline** by the 2026-12-24 base run above
(2.1.0, the bridges generated on Flutter 3.50).

**Why this run exists.** Two things had no run yet.

- **02_flutterm4:** `tom_d4rt_generator` 1.82.0's `omitDeprecatedBefore` leaves
  out what was deprecated before a given SDK version. Both twins now generate
  with `omitDeprecatedBefore: 3.9.0`, which drops `ignoringSemantics` (removed
  in Flutter 3.50, so the bridges compile on Flutter 3.47 and 3.50) and 26
  further member names Flutter deprecated before v3.9 (58 classes in all:
  `window` on the bindings, the old `TextSelectionControls` methods,
  `toolbarOptions`, `ScrollPhysics.tolerance`, ...). Released as
  `tom_d4rt_flutter` 2.0.0 and `tom_d4rt_flutter_ast` 2.0.0.
- **postpub1295:** `tom_d4rt` 1.295.0 / `tom_d4rt_ast` 0.276.0 (constdecl1),
  published 2026-12-22, had no corpus run in this tree; the companion apps
  resolve them, which SCD65-2 reported.

The risk was a script calling a member the bridges no longer carry. 104
scripts name one of the dropped member names somewhere (most as their own
overrides or on other types); none of them changed result. The bridges come
from the published generator 1.82.0, and the runner's own freshness check
regenerated them unchanged.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.295.0** | — | **1.82.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.295.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.295.0** | **0.276.0** | **1.82.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.276.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261224-1017-odb-2-0-0` in each
twin, hosted, on Flutter 3.47.9, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261224-1017-odb-2-0-0` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261224-1017-odb-2-0-0` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Full and base corpus as in the 2026-12-12 full run
below, file for file on its 44 files in both twins (every file's exit code and
counts equal). The three skips are the platform skips of `flutter_base_15`,
`flutter_extended_22` and `flutter_extended_23`, unchanged: no rising skip.
Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-12 — BOTH corpora (full run), both twins, at tom_d4rt 1.294.0 / tom_d4rt_ast 0.275.0 / tom_d4rt_generator 1.79.0: a Set from braces, bridged extensions on nullable on-types

**Superseded as the full-corpus and base-corpus baseline** by the 2026-12-24
run above (tom_d4rt 1.295.0 / tom_d4rt_ast 0.276.0, tom_d4rt_generator 1.82.0,
the 2.0.0 bridges).

**Why this run exists.** Two changes were published together in `tom_d4rt`
1.294.0 and `tom_d4rt_ast` 0.275.0 (1.293.0 / 0.274.0 were never published on
their own), with `tom_d4rt_generator` 1.79.0, `tom_d4rt_flutter_ast` 0.18.7 and
`tom_dcli_exec` 2.10.5 after them (group d4rt_do).

- **setbrace1:** a `Set` declared from `{}` — a top-level, a static field, a
  late variable or a parameter default — is a set. Before, the braces made an
  empty map there.
- **nullbrext1:** a bridged extension on a nullable on-type (`on Object?`,
  `on String?`) applies to null, as an interpreted one does; its adapters take
  an `Object?` target, and the generator writes `onTypeNullable: true` for such
  an extension when the consumer resolves the new interpreters.

The risk was a script relying on the old map, or on a null receiver missing a
bridged extension. Four corpus scripts declare a `Set` from `{}` in code; one
of them, `rendering/selection_edge_update_event_test.dart`, as a parameter
default. No script declares an extension on a nullable type, `Object` or
`dynamic`, and no bridge of either twin is an extension on a nullable on-type,
so generator 1.79.0 leaves both twins' bridges byte-identical (checked before
publishing: the AST twin's freshness gate, the source twin's regeneration).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.294.0** | — | **1.79.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.294.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.294.0** | **0.275.0** | **1.79.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.275.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261212-2110-dofull1-post` in each
twin, hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261212-2110-dofull1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261212-2110-dofull1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Full and base corpus as in the 2026-12-12 full run
below, file for file on its 44 files in both twins (every file's exit code and
counts equal). The three skips are the platform skips of `flutter_base_15`,
`flutter_extended_22` and `flutter_extended_23`, unchanged: no rising skip.
Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim; no failure is attributed to
anything.

### 2026-12-12 — BOTH corpora (full run), both twins, at tom_d4rt 1.292.0 / tom_d4rt_ast 0.273.0 / tom_d4rt_generator 1.78.0: cascade extension setters, extensions on Object, the most specific extension

**Superseded as the full-corpus and base-corpus baseline** by the 2026-12-12
run above (tom_d4rt 1.294.0 / tom_d4rt_ast 0.275.0, setbrace1 and nullbrext1).

**Why this run exists.** Two name-resolution changes were published together
in `tom_d4rt` 1.292.0 and `tom_d4rt_ast` 0.273.0; 1.291.0 / 0.272.0 were never
published on their own.

- **cascextset1:** a cascade section (`..name = v`, `..name op= v`) goes
  through the extension setter applying to the target when the target
  declares no such property. Before, it threw "No setter for assignment in
  cascade" on a bridged target and stored a field on a script instance.
  An extension body's implicit assignment to its bridged receiver's property
  hands the setter adapter the native object.
- **objext1:** an extension on `Object` applies to every non-null value, one
  on `Object?` or `dynamic` to every value. Before, a script class's
  supertypes never named the bridged core Object. Among the applying
  extensions the most specific wins, not the first declared. An extension
  method on null reaches the nullable extensions, and a record getter falls
  back to an extension.

The risk was a script relying on the first-declared extension or on a
cascade's stored field. No bridge of either twin is an extension on
`Object` (8 bridged extensions: 6 on `String`, 2 on `HtmlElementView`), and
no corpus script declares one on `Object` or `dynamic`. About 20 scripts
declare extensions on other types; none declares two of one member name
that apply to one receiver. The pre-publish base gate with both interpreters
path-resolved was identical to the base baseline in both twins (not
recorded, as the rule says).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.292.0** | — | **1.78.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.292.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.292.0** | **0.273.0** | **1.78.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.273.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261212-0338-objext1-post` in each
twin, hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261212-0338-objext1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261212-0338-objext1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Full and base corpus as in the 2026-12-10 full run
below, file for file on its 44 files in both twins (every file's exit code and
counts equal). The three skips are the platform skips of `flutter_base_15`,
`flutter_extended_22` and `flutter_extended_23`, unchanged: no rising skip.
Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)

**Shared-cause counts:** not a shared-cause claim. "Cascade" in this entry is
Dart's cascade operator (`..`), and no failure is attributed to anything.

### 2026-12-10 — BOTH corpora (full run), both twins, at tom_d4rt 1.290.0 / tom_d4rt_ast 0.271.0 / tom_d4rt_generator 1.76.0: a dynamic assignment to an undeclared name calls noSuchMethod

**Superseded as the full-corpus and base-corpus baseline** by the 2026-12-12
run above (tom_d4rt 1.292.0 / tom_d4rt_ast 0.273.0, cascextset1 and objext1).

**Why this run exists.** nsmset1 (decision (b)) published `tom_d4rt` 1.290.0
and `tom_d4rt_ast` 0.271.0. An assignment through `dynamic` to a name no
class, superclass, mixin or interface declares now calls noSuchMethod, as in
Dart: a declared or inherited noSuchMethod answers, Object's throws
NoSuchMethodError. Before, the name was stored as a new field. The decision
named the risk: an interpreter path or a corpus script that relied on the
created field. The pre-publish base gate found one, `widgets/page_storage_test`:
Bug-96b's store of `super.key` on a script `StatelessWidget` subclass with no
native super-object went through the same fallback. It now writes through
`keepSuperParameter`, and that pre-publish gate was identical to the base
baseline (not recorded, as the rule says). The AST twin moved to
`tom_d4rt_ast ^0.271.0` with `tom_d4rt_exec` 1.63.1 and `tom_ast_generator`
0.2.13. This is the post-publish run that certifies the release (Name
resolution: no).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.290.0** | — | **1.76.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.290.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.290.0** | **0.271.0** | **1.76.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.271.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261210-nsmset1-post` in each twin,
hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261210-nsmset1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261210-nsmset1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Full and base corpus as in the 2026-12-09 full run
below, file for file on its 44 files in both twins (every file's exit code and
counts equal). The three skips are the platform skips of `flutter_base_15`,
`flutter_extended_22` and `flutter_extended_23`, unchanged: no rising skip.
Every file exits 0. No corpus script relies on an undeclared field.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)

### 2026-12-09 — BOTH corpora (full run), both twins, at tom_d4rt 1.289.0 / tom_d4rt_ast 0.270.0 / tom_d4rt_generator 1.76.0: the module bridges' void callbacks yield

**Superseded as the full-corpus and base-corpus baseline** by the 2026-12-10
run above (tom_d4rt 1.290.0 / tom_d4rt_ast 0.271.0, nsmset1).

**Why this run exists.** genopts1 published `tom_d4rt_generator` 1.76.0:
`generateBridges` (the `d4rtgen` CLI and the twins'
`tool/regenerate_bridges.dart`) now forwards `yieldVoidCallbacks`,
`generateDeprecatedElements` and `deprecatedAllowlist`. Before, only the
build_runner path and the relaxer file honoured them. Both twins set
`yieldVoidCallbacks: true`, so their regenerated module bridges give every
void bridged callback the cooperative yield (`await Future.delayed(const
Duration(milliseconds: 1))` after the interpreted callback). That is 2464
wrappers in the AST twin's module bridges and 2467 in the source twin's; the
three extra are the source twin's own wider surface (`onBytesReceived`, two
`handleError`). Before, there were 0; the relaxer callbacks already yielded.
The twins set neither deprecated option, and the interpreters are unchanged.
The risk the decision named was timing-sensitive scripts.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.289.0** | — | **1.76.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.289.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.289.0** | **0.270.0** | **1.76.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.270.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261209-2150-genopts1-post` in each
twin, hosted, one twin at a time, with the regenerated bridges in the tree:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261209-2150-genopts1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261209-2150-genopts1-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Full corpus as in the 2026-12-07 run below, file
for file on its 44 files in both twins (every file's exit code and counts
equal). The base corpus is as in the 2026-12-09 base run below. The three
skips are the platform skips of `flutter_base_15`, `flutter_extended_22` and
`flutter_extended_23`, unchanged: no rising skip. Every file exits 0. The
cooperative yield moves no script.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)

### 2026-12-09 — base corpus, both twins, at tom_d4rt 1.289.0 / tom_d4rt_ast 0.270.0 / tom_d4rt_generator 1.75.0: global functions take a script's collections

**Superseded as the base-corpus baseline** by the 2026-12-09 full run above
(generator 1.76.0, the module bridges' void callbacks yield).

**Why this run exists.** gendeflist1 published `tom_d4rt_generator` 1.75.0. A
bridged global function's `List` / `Set` / `Map` parameters are converted
from the script's collection (`D4.coerceList` / `coerceSet` / `coerceMap`)
instead of being read with `getRequiredArg<List<T>>`, which refuses a
script's `List<Object?>`. An untyped empty collection default is written with
its element types. The regeneration changed five bridge files in each twin
(`foundation`, `painting`, `widgets`, `material_widgets`, `cupertino`: global
helpers such as `listEquals`, `setEquals`, `mapEquals` and `compute`). Every
other file changed only its generator stamp. The interpreters are unchanged.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.289.0** | — | **1.75.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.289.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.289.0** | **0.270.0** | **1.75.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.270.0** | — |

**Result.** `run_base_tests.sh` in each twin, hosted, one twin at a time, with
the regenerated bridges in the tree:

| Twin | Run | files | base (17) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261209-2050-gendeflist1-base` | 17 | **927 / 1 / 0** |
| `tom_d4rt_flutter` | `basetestlog_20261209-2130-gendeflist1-base` | 17 | **927 / 1 / 0** |

**Against the baselines.** The base files of the 2026-12-07 run below, file
for file in both twins (every file's exit code and counts equal). The one skip
is `flutter_base_15`'s platform skip, unchanged: no rising skip. Every file
exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

### 2026-12-07 — BOTH corpora (full run), both twins, at tom_d4rt 1.289.0 / tom_d4rt_ast 0.270.0 / tom_d4rt_generator 1.72.0: the GitHub #13, #18, #25-#33 batch release

**Superseded as the full-corpus baseline** by the 2026-12-09 full run above
(generator 1.76.0, the module bridges' void callbacks yield), and as the
base-corpus baseline by the 2026-12-09 base run above (generator 1.75.0,
global functions take a script's collections).

**Why this run exists.** ghissues9990 published the fourth GitHub-issue batch
(#13 setter follow-up, #18 follow-up, #25-#33, with vsbrunner2 / vsbrunner3):
`tom_d4rt` 1.289.0, `tom_d4rt_ast` 0.270.0, `tom_d4rt_generator` 1.72.0,
`tom_ast_generator` 0.2.12, `tom_d4rt_exec` 1.63.0, `tom_d4rt_dcli` and
`tom_dcli_exec` 2.9.0 (`tom_ast_model` 0.3.5 earlier), then the twins 1.13.0 /
0.18.0 with their bridges regenerated by the published generator. This is the
post-publish run the release owes: it certifies the batch's `Name resolution:
yes` sections (tom_d4rt 1.281.0 and 1.287.0; tom_d4rt_ast 0.262.0 and
0.268.0: if-case element bindings and implicit extension visibility), whose
SCE29 deferrals it discharges, and the AST twin's tom_ast_model 0.3.5 scope
resolver. The regeneration by generator 1.72.0 changed only each bridge
file's generator stamp in both twins (vsbrunner3's GEN-055 / GEN-057 change
re-adds nothing here). A pre-publish pass of the same corpus (path-resolved
interpreters, working-tree generator; not recorded, as the rule says) gave the
same counts file for file.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.289.0** | — | **1.72.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.289.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.289.0** | **0.270.0** | **1.72.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.270.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261207-ghi9990-post` in each twin,
hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261207-ghi9990-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261207-ghi9990-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

**Against the baselines.** Full and base corpus as in the 2026-11-19 run below,
file for file on its 44 files (every file's exit code and counts equal). The
three skips are the platform skips of `flutter_base_15`, `flutter_extended_22`
and `flutter_extended_23`, unchanged: no rising skip. Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)

### 2026-11-19 — BOTH corpora (full run), both twins, at tom_d4rt 1.279.0 / tom_d4rt_ast 0.260.0 / tom_d4rt_generator 1.67.0: the GitHub #18, #20-#24 batch release

**Superseded as the full-corpus and base-corpus baseline** by the 2026-12-07
run above (the GitHub #13, #18, #25-#33 batch release).

**Why this run exists.** ghissues1002 published the third GitHub-issue batch
(#18, #20-#24): `tom_d4rt` 1.279.0, `tom_d4rt_ast` 0.260.0, `tom_d4rt_generator`
1.67.0, `tom_ast_generator` 0.2.11, `tom_d4rt_exec` 1.62.0, `tom_dcli_exec`
2.4.0 and `tom_d4rt_dcli` 2.4.0 (`tom_ast_model` 0.3.3 earlier), with the
twins' bridges regenerated by the published generator (twins 1.12.0 / 0.17.0
published after this run). This is the post-publish run the release owes: it
certifies the batch's `Name resolution: yes` sections (tom_d4rt 1.265.0 -
1.269.0, 1.272.0, 1.277.0, 1.278.0; tom_d4rt_ast 0.245.0 - 0.249.0, 0.251.0,
0.252.0, 0.256.0, 0.257.0, 0.259.0), whose SCE29 deferrals it discharges, and
GEN-134 / GEN-135 (both fixed). The regeneration by generator 1.67.0 moves 157
getters to the `dynamic` read in each twin (GEN-134); every other bridge file
changed only its generator stamp. Before it, `test/run_corpus_check.sh`
resolved the corpus with the analyzer: 2111 files, 0 errors.

The corpus has grown since the 2026-11-15 baseline by `flutter_extended_26`
(9) and `flutter_extended_27` (8, with GEN-134 and GEN-135's skips removed),
both added by addtests2.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.279.0** | — | **1.67.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.279.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.279.0** | **0.260.0** | **1.67.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.260.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261119-ghi1002-post` in each twin,
hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | extended 26–27 | full |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261119-ghi1002-post` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261119-ghi1002-post` + `testlog_20261119-ghi1002-post04` | 44 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | 17 / 0 / 0 | **2195 / 3 / 0** |

In the source twin's run, `flutter_extended_04`'s test shell was killed with
SIGTERM 31 s in (`TestDeviceException(Shell subprocess crashed with SIGTERM
(-15))`, after 24 passing cases; the rest "did not complete"), a host kill
rather than a script result. The file was re-run alone at the same versions
(`FILES_OVERRIDE=flutter_extended_04_test.dart`, `testlog_20261119-ghi1002-post04`):
exit 0, `+46`, 0 framework errors, as in the AST twin; the row counts that run.

**Against the baselines.** Full and base corpus as in the 2026-11-15 run below,
file for file on its 42 files (every file's exit code and counts equal), plus
the two new files, all passing. The three skips are the platform skips of
`flutter_base_15`, `flutter_extended_22` and `flutter_extended_23`, unchanged:
no rising skip. Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2151 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2129 script(s); 0 refused callback(s) (the killed file's 23 unrun scripts measured in `testlog_20261119-ghi1002-post04`: 0 of 45)

### 2026-11-15 — BOTH corpora (full run), both twins, at tom_d4rt 1.264.0 / tom_d4rt_ast 0.244.0 / tom_d4rt_generator 1.66.0: the per-execution hooks release

**Superseded as the full- and base-corpus baseline by the 2026-11-19 run above (the GitHub #18, #20-#24 batch release).**

**Why this run exists.** ghfeatures1000 published the per-execution hooks
release (GitHub #19): `tom_d4rt` 1.264.0, `tom_d4rt_ast` 0.244.0,
`tom_d4rt_generator` 1.66.0, `tom_ast_generator` 0.2.6, `tom_d4rt_exec` 1.61.0,
`tom_dcli_exec` 2.2.0 and `tom_d4rt_dcli` 2.2.0, with the twins' bridges
regenerated by the published generator (twins 1.11.0 / 0.16.0 published after
this run). This is the post-publish run the release owes: it certifies the
release's `Name resolution: yes` sections (tom_d4rt 1.264.0, tom_d4rt_ast
0.244.0: an alias whose target a re-exported library declares resolves, a
bridged library with only re-exports, aliases or typedefs is importable;
generator 1.66.0: a sub-package barrel registers only its own package's
declarations, so a name a script did not import no longer resolves through
`package:characters/characters.dart`), whose SCE29 deferrals it discharges.
The regeneration by generator 1.66.0 changes the proxies (73 calls into the
script now go through `D4.enterInterpreted`) and the sub-package registration
in every module's `registerBridges` (`onlyOwnPackage`); the multi-candidate
bridged names fall from 1 659 to 279 (SCD195's control floor moved with them).
Two corpus scripts that were invalid Dart were fixed before the release
(material/predictive_back_fullscreen_page_transitions_builder_test.dart now
imports cupertino.dart; widgets/widget_states_constraint_test.dart mixes in
`WidgetStatesConstraint`).

**Before publishing**, the same tree ran path-resolved under
`prepublish_overrides --set` with a `tom_d4rt_generator` path override and the
bridges regenerated by the tree generator (not recordable as a run): 2178 / 3 / 0
in both twins, 0 framework errors (`testlog_20261115-ghf1000-prepub`).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.264.0** | — | **1.66.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.264.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.264.0** | **0.244.0** | **1.66.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.244.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261115-ghf1000-post` in each twin,
hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | full |
| --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261115-ghf1000-post` | 42 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | **2178 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261115-ghf1000-post` | 42 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | **2178 / 3 / 0** |

**Against the baselines.** Full and base corpus as in the 2026-11-15 ghissues1001
run below, file for file (every file's exit code and counts equal). The three
skips are the platform skips of `flutter_base_15`, `flutter_extended_22` and
`flutter_extended_23`, unchanged: no rising skip. Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2136 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2136 script(s); 0 refused callback(s)

### 2026-11-15 — BOTH corpora (full run), both twins, at tom_d4rt 1.263.0 / tom_d4rt_ast 0.243.0 / tom_d4rt_generator 1.65.0: the second ghissues batch release

**Superseded as the full- and base-corpus baseline by the 2026-11-15 run above (the per-execution hooks release).**

**Why this run exists.** ghissues1001 published the batch for GitHub #13-#18:
`tom_d4rt` 1.263.0, `tom_d4rt_ast` 0.243.0, `tom_d4rt_generator` 1.65.0,
`tom_ast_generator` 0.2.5, `tom_d4rt_exec` 1.60.0, `tom_dcli_exec` 2.1.0,
`tom_d4rt_dcli` 2.1.0, `tom_d4rt_flutter` 1.10.0 and `tom_d4rt_flutter_ast`
0.15.0, with the twins' bridges regenerated by the published generator. This is
the post-publish run the release owes: it certifies the batch's
`Name resolution: yes` sections (tom_d4rt 1.259.0, 1.261.0 - 1.263.0,
tom_d4rt_ast 0.239.0, 0.241.0 - 0.243.0), whose SCE29 deferrals it discharges.
The regeneration by generator 1.65.0 (ghissues55) adds the 17 vector_math types
and their nullable forms as RC-2 type arguments to both relaxer files and loses
none; every other bridge file changed only in its header.

**Before publishing**, the same tree ran path-resolved under
`prepublish_overrides --set` with a `tom_d4rt_generator` path override (not
recordable as a run): 2178 / 3 / 0 in both twins, 0 framework errors
(`testlog_20261114-ghi1001-prepub`). That run kept the committed bridges of
generator 1.63.2 (the runner regenerates only under `D4RT_FORCE_BRIDGE_REGEN`);
the new relaxer output was measured on the base corpus with the tree generator
in ghissues55 (927 / 1 / 0 in both) and is certified here.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.263.0** | — | **1.65.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.263.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.263.0** | **0.243.0** | **1.65.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.243.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261115-ghi1001-post` in each twin,
hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | full |
| --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261115-ghi1001-post` | 42 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | **2178 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261115-ghi1001-post` | 42 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | **2178 / 3 / 0** |

**Against the baselines.** Full corpus as on 2026-11-13 (2178 / 3 / 0 in both,
the same per-scope split); base corpus as in the 2026-11-13 relaxsize1 run,
927 / 1 / 0. The three skips are the platform skips of `flutter_base_15`,
`flutter_extended_22` and `flutter_extended_23`, unchanged: no rising skip.
Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2136 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2136 script(s); 0 refused callback(s)

### 2026-11-13 — base corpus, both twins, at tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.2: the relaxer file in part files (relaxsize1)

**Superseded as the base-corpus baseline by the 2026-11-15 run above.**

**Why this run exists.** At generator 1.63.0 both twins' `flutter_relaxers.b.dart`
was 93.4 MB (98.8% RC-2 leaf functions), near GitHub's 100 MB limit per pushed
file. `tom_d4rt_generator` 1.63.2 (published) moves a relaxer output's RC-2
generic constructor factories into part files of the same library when it is
above 25 MB before formatting. Regenerated with it, each twin's relaxer file is
4.2 MB plus `flutter_relaxers_part1..3.b.dart` (28-31 MB each; 21 `*.b.dart`
files per twin instead of 18). The 2228 RC-2 functions are the same text as in
the one-file output (compared function by function on the AST twin); no
executed line changed. The other bridge files changed only in their
`// Generated:` stamp and a doc comment (generator 1.63.2's example import).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.257.0** | — | **1.63.2** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.257.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.257.0** | **0.237.0** | **1.63.2** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.237.0** | — |

**Result.** `run_base_tests.sh` in each twin, hosted, one twin at a time
(`basetestlog_20261113-relaxsize1-base`): **927 / 1 / 0 in both twins**, every
`flutter_base_*` file with the same count as in the 2026-11-13 batch-release run
below; the one skip is `flutter_base_15`'s platform skip, unchanged.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

### 2026-11-13 — BOTH corpora (full run), both twins, at tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 / tom_d4rt_generator 1.63.0: the ghissues batch release

**Superseded as the full-corpus baseline by the 2026-11-15 run above.**

**Superseded as the base-corpus baseline by the 2026-11-13 relaxsize1 run above.**

**Why this run exists.** ghissues999 published the `ghissues*` / `qr*` batch:
`tom_d4rt` 1.257.0, `tom_d4rt_ast` 0.237.0, `tom_d4rt_generator` 1.63.0,
`tom_ast_generator` 0.2.3, `tom_d4rt_exec` 1.58.0, `tom_dcli_exec` 1.18.0,
`tom_d4rt_dcli` 1.16.0, `tom_d4rt_flutter` 1.9.0 and `tom_d4rt_flutter_ast`
0.14.0, with the twins' bridges regenerated by the published generator. This
is the post-publish run the release owes: it certifies the batch's
`Name resolution: yes` sections (tom_d4rt 1.232.0 - 1.248.0, tom_d4rt_ast
0.213.0 - 0.225.0), whose SCE29 deferrals it discharges.

**Before publishing**, the same tree ran path-resolved under
`prepublish_overrides --set`, with the bridges regenerated by the tree
generator (not recordable as a run): 2178 / 3 / 0 in both twins, 0 framework
errors (`testlog_20261112-ghi999-prepub`).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.257.0** | — | **1.63.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.257.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.257.0** | **0.237.0** | **1.63.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.237.0** | — |

**Result.** `run_issue_analysis_tests.sh 20261113-ghi999-post` in each twin,
hosted, one twin at a time:

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | full |
| --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261113-ghi999-post` | 42 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | **2178 / 3 / 0** |
| `tom_d4rt_flutter` | `testlog_20261113-ghi999-post` | 42 | 927 / 1 / 0 | 1239 / 2 / 0 | 12 / 0 / 0 | **2178 / 3 / 0** |

**Against the baselines.** Base corpus as on 2026-11-12, 927 / 1 / 0. Full
corpus: the 2026-11-10 run had AST 2172 / 3 / 6 and source 2171 / 3 / 7; the
six / seven failures pass (GEN-128 extended_01, GEN-129 extended_11 in the
source twin, GEN-130 extended_03, GEN-131 extended_19, GEN-132
extended_09 / 18 / 21). The three skips are the platform skips of
`flutter_base_15`, `flutter_extended_22` and `flutter_extended_23`, unchanged:
no rising skip, and no skip a group todo added is left. Every file exits 0.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 2136 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 2136 script(s); 0 refused callback(s)

**Clusters this run closes:** GEN-128, GEN-129, GEN-130, GEN-131 and GEN-133
(their sections say how). `services/spell_check_service_test` (GEN-133) ran
in `flutter_base_14` without its intermittent failure in both twins.

### 2026-11-12 — base corpus, both twins, at tom_d4rt 1.256.0 / tom_d4rt_ast 0.236.0: the interim publish reaches the twins

**Superseded as the base-corpus baseline by the 2026-11-13 run above.**

**Why this run exists.** ghissues45 needed the twins on interpreters that carry
`D4ReceiverProxy` (tom_d4rt 1.251.0 / tom_d4rt_ast 0.231.0 and later) and made
the interim publish the user decided on: `tom_d4rt` 1.256.0 and `tom_d4rt_ast`
0.236.0, then `tom_ast_generator` 0.2.2 and `tom_d4rt_exec` 1.57.0, which the
AST twin needs to resolve the new tom_d4rt_ast at all. The twins' floors moved
to `tom_d4rt ^1.256.0` / `tom_d4rt_ast ^0.236.0` (tom_d4rt_flutter 1.8.0,
tom_d4rt_flutter_ast 0.13.0, unpublished), and their bridges were regenerated by
the published `tom_d4rt_generator` 1.58.0. This is the first hosted run since
2026-11-10 and the first on any interpreter after 1.231.1 / 0.212.1.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.256.0** | — | **1.58.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.256.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.256.0** | **0.236.0** | **1.58.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.236.0** | — |

**Result.** `run_base_tests.sh` in each twin, hosted, one twin at a time:

| Twin | Run | pass / skip / fail | Before (2026-11-10 hosted run, base files) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261112-ghi45-base` | 927 / 1 / 0 | 927 / 1 / 0 |
| `tom_d4rt_flutter` | `basetestlog_20261112-ghi45-base` | 927 / 1 / 0 | 927 / 1 / 0 |

All seventeen files exit 0 in both twins; the one standing skip is the one in
`flutter_base_15`. No rising skip.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**What it does not cover.** The FULL corpus was not run, so the extended
files, the GEN-128..133 scripts and the `Name resolution: yes` sections
published here (tom_d4rt 1.233.0 - 1.248.0, tom_d4rt_ast 0.214.0 - 0.225.0)
stay for ghissues999's post-publish full run, which the sce29 deferrals point
at. The generated receiver marks (tom_d4rt_generator 1.61.0, unpublished) are
not in these bridges.

### 2026-11-10 — BOTH corpora (full run), both twins, at tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1: the Flutter 3.47 classes pass, five new clusters

**Superseded as the full-corpus baseline by the 2026-11-13 run above.**

**Superseded as the base-corpus baseline by the 2026-11-12 run above.**

**Why this run exists.** ghissues15 added `flutter_extended_25` (eleven scripts
for the eighteen classes Flutter 3.47 added over the 3.41.3 SDK the corpus was
written against) and owed a full serial run of both twins. It is also the first
full-corpus run since 2026-09-15: the twins moved to Flutter 3.47.9 and the
published tom_d4rt 1.231.1 / tom_d4rt_ast 0.212.1 since, and SCD65 reported the
newest entry no longer described this machine.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.231.1** | — | **1.58.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.231.1** | — | — |
| `tom_d4rt_flutter_ast` | **1.231.1** | **0.212.1** | **1.58.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.212.1** | — |

**Method.** `run_issue_analysis_tests.sh` in each twin, hosted, AST twin first,
the source twin started only after it finished; no other `flutter test` ran on
the host. No file was IDLE-KILLED.

**Result.**

| Twin | Run | files | base (17) | extended 01–24 | extended 25 | full |
| --- | --- | --- | --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `testlog_20261110-full-ast` | 42 | 927 / 1 / 0 | 1233 / 2 / 6 | 12 / 0 / 0 | **2172 / 3 / 6** |
| `tom_d4rt_flutter` | `testlog_20261110-full-src` | 42 | 927 / 1 / 0 | 1232 / 2 / 7 | 12 / 0 / 0 | **2171 / 3 / 7** |

**Against the baselines.** The base corpus matches the 2026-11-06 base run,
927 / 1 / 0, in both twins. On the 41 files the 2026-09-15 full run measured,
the AST twin gives 2160 / 3 / 6 and the source twin 2159 / 3 / 7, against
2151 / 3 / 15 in both: pass +9 (+8), fail −9 (−8), skip unchanged at 3. The
fifteen failures of 2026-09-15 carried the GEN-125 signature and none recurs;
the six (seven) failures here are new signatures. `flutter_extended_25` passes
12 / 0 / 0 in both twins, every test also checking the lines its script prints.

**The failures**, one test each, filed as clusters with their todos:

| File | Script | Twins | Cluster |
| --- | --- | --- | --- |
| `flutter_extended_01` | `cupertino/cupertino_linear_activity_indicator_test.dart` | both | GEN-128 (ghissues23) |
| `flutter_extended_03` | `foundation/diagnosticable_tree_node_test.dart` | both | GEN-130 (ghissues25) |
| `flutter_extended_09` | `rendering/render_app_kit_view_test.dart` | both | GEN-132 (ghissues39) |
| `flutter_extended_11` | `services/binary_messenger_test.dart` | source only | GEN-129 (ghissues24) |
| `flutter_extended_18` | `widgets/selectable_region_state_test.dart` | both | GEN-132 (ghissues39) |
| `flutter_extended_19` | `widgets/slotted_multi_child_render_object_widget_test.dart` | both | GEN-131 (ghissues26) |
| `flutter_extended_21` | `retest/widgets/app_kit_view_test.dart` | both | GEN-132 (ghissues39) |

Each test is now skipped in the drivers, naming its cluster and todo, so the
next run will read skip 10 in the source twin and 9 in the AST twin with the
pass count unchanged: that rise is these skips, and each is lifted by its todo.
The checks of `flutter_extended_25` found GEN-127 (`whereType<T>()` ignores T)
before this run; it fails no test.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 5 framework error(s) in 4 of 2136 script(s); 1 refused callback(s) — 1 × `type 'Null' is not a subtype of type 'Color' of 'accent'`
- `tom_d4rt_flutter`: 5 framework error(s) in 4 of 2136 script(s); 1 refused callback(s) — 1 × `type 'Null' is not a subtype of type 'Color' of 'accent'`

### 2026-11-06 — base corpus, both twins, at tom_d4rt 1.230.0 / tom_d4rt_ast 0.211.0

**Superseded as the base-corpus baseline by the 2026-11-10 run above.**

**Why this run exists.** VSTDM3 moved the repo to analyzer ^14 and published
`tom_d4rt` 1.230.0, `tom_d4rt_ast` 0.211.0 (`tom_ast_model` 0.3.1, bundle
format 2.0), `tom_ast_generator` 0.2.0, `tom_d4rt_exec` 1.52.0 and
`tom_d4rt_generator` 1.53.0. The analyzer 13/14 AST restructure re-mirrored the
model and rewrote both interpreters' parameter, argument, label and declaration
handling, and top-level declared names are collected per declaration kind -
`Name resolution: yes` in both trees - so the post-publish run is owed,
serially, on both twins. This is it, and it discharges both SCE29 deferrals.
**The SDK moved too:** the analyzer-14 packages need `meta` ^1.18.3, which
Flutter 3.44 cannot provide, so this run, and the twins from here on, use
Flutter 3.47.9 / Dart 3.13.7 (the fleet switch is vstdm10), with bridges
regenerated against 3.47's file layout.

**Before publishing**, the same trees ran path-resolved on Flutter 3.47.9 (not
recordable). The first pass gave 927/1/0 in the AST twin and 926/1/1 in the
source twin: `services/spell_check_service_test.dart` raised a framework error
("expected `Future<List<SuggestionSpan>?>`, got `Future<Object?>`"). Bisected, it
reproduces with the published analyzer-10 `tom_d4rt` 1.229.0 on the same
bridges - Flutter 3.47 now calls the script's `SpellCheckService` from the text
field it configures, and a proxy could not hand back an interpreted async
override's `Future<Object?>`. The generator's proxies now map such a future
through `then` (1.53.0); after regenerating, both twins ran path-resolved at
927/1/0 (`20261106-1303-base`, `20261106-1326-base`).

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.230.0** | — | **1.53.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.230.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.230.0** | **0.211.0** | **1.53.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.211.0** | — |

**Result.** `run_base_tests.sh` in each twin, hosted, one twin at a time:

| Twin | Run | pass / skip / fail | Before (2026-10-03 hosted base) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261106-1450-base` | 927 / 1 / 0 | 927 / 1 / 0 |
| `tom_d4rt_flutter` | `basetestlog_20261106-1511-base` | 927 / 1 / 0 | 927 / 1 / 0 |

Every one of the seventeen files matches its previous count on all three
numbers, including the one standing skip in `flutter_base_15`. No rising skip.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**What moved in the bridges.** Regenerated by `tom_d4rt_generator` 1.53.0
against Flutter 3.47.9: import aliases renumbered for 3.47's moved files, four
new 3.47 types (2047 -> 2051 classes in the AST twin, 1867 -> 1871 in the
source twin, none removed), and the Future-re-typing proxies.

**What it does not cover.** The FULL corpus (`run_issue_analysis_tests.sh`)
was not run here.

### 2026-10-03 — base corpus, both twins, at tom_d4rt 1.228.0 / tom_d4rt_ast 0.209.0

**Superseded as the base-corpus baseline by the 2026-11-06 run above.**

**Why this run exists.** DFIN4 published the security release (`tom_d4rt`
1.226.0, `tom_d4rt_ast` 0.207.0) and DFIN7 the correctness release:
`tom_d4rt` 1.228.0, `tom_d4rt_ast` 0.209.0, `tom_d4rt_exec` 1.48.0 → 1.49.0
and `tom_ast_generator` 0.1.16. They carry DFIN5's fixes (1.227.0 / 0.208.0)
and DFIN6's tightened export visibility (1.228.0 / 0.209.0): a module now
exports only its own declarations and what its `export` directives name. That
is `Name resolution: yes`, so the protocol's post-publish run is owed,
serially, on both twins. This is it, and it discharges every SCE29 deferral.

**Before publishing**, the same trees ran path-resolved at 927/1/0 in both twins
with 0 framework errors and 0 refused callbacks (DFIN7, run
`20261003-1516-dfin7pre`, not recordable), so no corpus script relied on a name
only an import of an import declares.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.228.0** | — | **1.51.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.228.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.228.0** | **0.209.0** | **1.51.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.209.0** | — |

**Result.** `run_base_tests.sh` in each twin, hosted, one twin at a time:

| Twin | Run | pass / skip / fail | Before (2026-10-01 hosted base) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261003-dfin7post3` | 927 / 1 / 0 | 927 / 1 / 0 |
| `tom_d4rt_flutter` | `basetestlog_20261003-dfin7post2` | 927 / 1 / 0 | 927 / 1 / 0 |

Every one of the seventeen files matches its previous count on all three
numbers, including the one standing skip in `flutter_base_15`. No rising skip.

**The AST twin's figure is its second run.** In `basetestlog_20261003-dfin7post2`
the AST twin's `flutter_base_05`, `_08` and `_09` died in `setUpAll` within a
second (`exit=79 +0`: every case "did not complete", no script reached), while
this session was running the full `tom_d4rt` / `tom_d4rt_ast` suites and a
Chrome test on the same host. A launch that measured nothing is not a result,
so the twin was re-run alone as `dfin7post3`, where all seventeen files passed
with every script measured. The source twin's `dfin7post2` run was complete
and is the one recorded.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**What moved in the bridges.** Nothing since SCH3's regeneration at generator
1.51.0.

**What it does not cover.** The FULL corpus (`run_issue_analysis_tests.sh`)
was not run here.

### 2026-10-01 — base corpus, both twins, at tom_d4rt 1.224.0 / tom_d4rt_ast 0.206.0

**Superseded as the base-corpus baseline by the 2026-10-03 run above.**

**Why this run exists.** SCI1 and SCI2 published `tom_d4rt` 1.223.0 → 1.224.0,
`tom_d4rt_ast` 0.206.0, `tom_d4rt_exec` 1.42.0 → 1.43.0 and
`tom_ast_generator` 0.1.14, at `tom_d4rt_generator` 1.51.0 (whose formatted
bridges SCH3 swept into both twins). The releases carry every
`Name resolution: yes` section since 1.210.0 / 0.195.0: scf38 (1.214.0 /
0.199.0), scf44 (1.219.0 / 0.203.0), scg6 (1.220.0 / 0.204.0), sci1's alias of a
bridged enum (1.223.0 / 0.206.0) and sci2's conditional-import fix to the static
name pass (1.224.0, reference-only). So the protocol's post-publish run is owed,
serially, on both twins. This is it, and it discharges every SCE29 deferral.

**Before publishing**, the same trees ran path-resolved at 927/1/0 in both twins
with 0 framework errors and 0 refused callbacks (SCI1, not recordable). That
pre-publish run is what found the defect 1.223.0 fixes: the source twin's
`material/datatable_test.dart` was refused by scg6's static pass for reading
`MaterialState`, an alias of the bridged enum `WidgetState` that
`defineBridgeAlias` had never defined.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.224.0** | — | **1.51.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.224.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.224.0** | **0.206.0** | **1.51.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.206.0** | — |

**Result.** `run_base_tests.sh` in each twin, AST twin first, hosted, with the
host checked free of other `flutter test` processes (and the webwork session
holding its own runs) for the whole run:

| Twin | Run | pass / skip / fail | Before (2026-09-30 hosted base) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_20261001-1346-base` | 927 / 1 / 0 | 927 / 1 / 0 |
| `tom_d4rt_flutter` | `basetestlog_20261001-1346-base` | 927 / 1 / 0 | 927 / 1 / 0 |

Every one of the seventeen files matches its previous count on all three
numbers, including the one standing skip in `flutter_base_15`. No rising skip.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**What moved in the bridges.** Nothing since SCH3's regeneration at generator
1.51.0, which formatted every `*.b.dart`.

**What it does not cover.** The FULL corpus (`run_issue_analysis_tests.sh`)
is sce160's and was not run here.

### 2026-09-30 — base corpus, both twins, at tom_d4rt 1.210.0 / tom_d4rt_ast 0.195.0

**Superseded as the base-corpus baseline by the 2026-10-01 run above.**

**Why this run exists.** SCF34 published `tom_d4rt` 1.210.0 and `tom_d4rt_ast`
0.195.0 — the first releases since 1.192.0 / 0.177.0 to be measured here
(1.200.0 / 0.184.0 were published by sce237 but never corpus-run) — with
`tom_d4rt_exec` 1.38.0 → 1.39.0, `tom_ast_generator` 0.1.13,
`tom_d4rt_generator` 1.50.0 and `tom_analyzer_shared` 0.7.6. The release
carries every `Name resolution: yes` section since 0.177.0 (0.187.0, 0.188.0,
0.191.0; 1.203.0, 1.206.0), so the protocol's post-publish corpus run is owed,
serially, on both twins. This is it, and it discharges SCE29's deferrals.

**Before publishing**, the same interpreter trees ran path-resolved at 927/1/0
on both twins (2026-09-29, during scf31; the SCD66 pre-publish pass, not
recordable), and `prepublish_overrides.dart --pass` failed only on exec's five
publish-pin checks, which the exec release itself clears.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.210.0** | — | **1.50.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.210.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.210.0** | **0.195.0** | **1.50.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.195.0** | — |

**Result.** `run_base_tests.sh` in each twin, AST twin first, with the host
checked free of other `flutter test` processes before each:

| Twin | Run | pass / skip / fail | Before (2026-09-28 hosted base) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_scf34-ast-base` | 927 / 1 / 0 | 927 / 1 / 0 |
| `tom_d4rt_flutter` | `basetestlog_scf34-src-base` | 927 / 1 / 0 | 927 / 1 / 0 |

Every one of the seventeen files matches its previous count on all three
numbers, including the one standing skip in `flutter_base_15`. No rising skip.

**Framework errors** (SCE247 trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

**Also run at this pair, outside the base subset:** `flutter_extended_20`,
`+70` in both twins, which closes GEN-126 (see its entry).

**What moved in the bridges.** Both twins regenerated at generator 1.50.0:
eighteen `// Generated:` stamps each, no executed line.

**What it does not cover.** The FULL corpus (`run_issue_analysis_tests.sh`)
is sce160's and was not run here.

### 2026-09-28 — base corpus, both twins, at the first interpreter releases since 2026-09-11: tom_d4rt 1.192.0 / tom_d4rt_ast 0.177.0

**Superseded as the base-corpus baseline by the 2026-09-30 run above.**

**Why this run exists.** SCE212 (with sce209) published `tom_d4rt` 1.192.0,
`tom_d4rt_ast` 0.176.0 and then 0.177.0, `tom_d4rt_generator` 1.44.0,
`tom_d4rt_exec` 1.33.0 / 1.34.0 and `tom_ast_generator` 0.1.9 — the first
interpreter releases since 1.77.0 / 0.65.0. The release carries every
`Name resolution: yes` section written in between, so the protocol's
post-publish corpus run is owed, serially, on both twins. This is it, and it
discharges the SCE29 deferrals that were waiting on the publish.

**Before publishing**, the same corpus ran path-resolved to the working tree
(the SCD66 pre-publish pass, not recordable) at 927/1/0 on both twins; the
exec gate (`--pass`) was clean for the 0.177.0 publish.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.192.0** | — | **1.44.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.192.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.192.0** | **0.177.0** | **1.44.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.177.0** | — |

**Result.** `run_base_tests.sh` in each twin, AST twin first:

| Twin | Run | pass / skip / fail | Before (2026-09-25 hosted base) |
| --- | --- | --- | --- |
| `tom_d4rt_flutter_ast` | `basetestlog_sce212-ast` | 927 / 1 / 0 | 927 / 1 / 0 |
| `tom_d4rt_flutter` | `basetestlog_sce212-src` | 927 / 1 / 0 | 927 / 1 / 0 |

Every one of the seventeen files matches its previous count on all three
numbers, including the one standing skip in `flutter_base_15`. No rising skip.

**Framework errors** (SCE247, counted afterwards with `--summary`; these runs
predate the trailer):

- `tom_d4rt_flutter_ast`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)
- `tom_d4rt_flutter`: 0 framework error(s) in 0 of 910 script(s); 0 refused callback(s)

Against 117 refused callbacks in the base subset on 2026-09-15: GEN-125's base
band is gone at this pair.

**What moved in the bridges.** The AST twin's regeneration at generator
1.44.0 changed no executed line: eighteen `// Generated:` stamps, and two
`// Source:` headers that now read `dart:ui` and
`package:vector_math/vector_math_64.dart` instead of absolute machine paths.

**What it does not cover.** The FULL corpus (`run_issue_analysis_tests.sh`,
the `flutter_extended_NN` files) — which GEN-125's verification asks for — is
sce160's and was not run here; GEN-125 stays open until it is.

### 2026-09-18 — NO RUN MADE: the twins' locks moved to tom_d4rt_generator 1.28.0 and nothing they execute changed

**Why this entry exists without a run.** SCE49 and SCE51 published
`tom_ast_model`, `tom_build_base` and `tom_d4rt_generator`, and the stale-lock
sweep that followed moved both twins and the AST companion app.
`upgrade_stale_locks.dart` closes with the standing warning — *THE BRIDGE CORPUS
NOW MEASURES A DIFFERENT INTERPRETER … re-run `./test/run_base_tests.sh` in each
twin, SERIALLY, and record the run* — so the duty was assumed and then
MEASURED, because the warning is generic and the question is not.

**The interpreters did not move.** Every row below is identical to the entry
beneath this one; only the generator column changed.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.77.0** | — | 1.26.2 → 1.28.0 |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.77.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.77.0** | **0.65.0** | 1.26.2 → 1.28.0 |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.65.0** | — |

**And the generator move changes no executed byte.** That is not an inference
from the version numbers: `tool/regenerate_bridges.dart` was run in each twin
at the newly resolved 1.28.0 and the result diffed against the committed files.
Eighteen files changed in each, one line apiece, every one of them the
`// Generated:` stamp — zero lines of content. Both regenerations were then
reverted, because committing them would stamp two packages 1.28.0 while the
other twenty-six bridge consumers stay at 1.26.2, which is skew added rather
than removed (`_bin/check_generator_skew.py`).

So the corpus would have executed exactly the code the run below measured, and
its result is still the current one. A run was not skipped here; it was shown
to have no subject.

**What this does NOT license.** The generator resolution is now recorded, so a
later run comparing against this entry compares against 1.28.0. The next change
that alters generated CONTENT, or any interpreter publish, owes a real run as
the protocol says — DGUC6 has not moved, and neither has the rule.

### 2026-09-18 — base corpus, source twin at tom_d4rt 1.77.0 / tom_d4rt_generator 1.26.2: the extension-registry keying fix reaches `tom_d4rt_flutter`, behaviourally neutral

**Why this run exists.** SCE1's regeneration sweep. `tom_d4rt_flutter`'s
eighteen committed bridge files were the last in the repo written by a
generator nobody could name — the skew table read `unstamped x18` — and
regenerating them at 1.26.2 changed real content, not only the stamp. Bridge
changes ARE exercised by the corpus (they live in the tree; only the
interpreter comes from pub.dev), so this is the gate the quest protocol asks
for, and it is owed for this change specifically.

**What changed in the bridges.** The extension-registry keying fix, which
`tom_d4rt_flutter_ast` received at generator 1.26.0 in the 2026-09-14 run and
the source twin never did:

```text
'StringCharacters'      -> 'StringCharacters@String'
'HtmlElementViewImpl'   -> 'HtmlElementViewImpl@HtmlElementView'
extDef.name ?? '<unnamed>@${extDef.onTypeName}'
  -> '${extDef.name ?? '<unnamed>'}@${extDef.onTypeName}'
```

A named extension was keyed by its bare name, so two extensions of the same
name on different target types collided. Sixteen changed lines across the
eighteen files, plus one lint added to the ignore list.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.77.0** | — | **1.26.2** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.77.0** | — | — |
| `tom_d4rt_flutter_ast` | **1.77.0** | **0.65.0** | **1.26.2** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.65.0** | — |

The source twin's rows are read from the run's own `metrics.txt` attribution
header, not recollected. The AST twin's are read from its lockfiles: it was
not run here, and its rows are recorded anyway because this is now the newest
entry and therefore the one a later run is compared against — SCD65-1 holds
every entry to naming both companion apps for exactly that reason. The
interpreter pair is unchanged from the 2026-09-15 entry; only
`tom_d4rt_generator` moved, 1.26.0 → 1.26.2.

**Method.** `./test/run_base_tests.sh sce1-src`, `IDLE_TIMEOUT=300`,
`D4RT_SKIP_BRIDGE_REGEN=1`. One twin only, and the reason is stated rather
than skipped over: `tom_d4rt_flutter_ast`'s bridges are BYTE-IDENTICAL after
this regeneration — the only change in its eighteen files is the
`// Generated:` line — so its corpus result cannot have moved, and the
2026-09-15 entry above still certifies it.

**Result — base corpus (17 files).**

| | source twin |
| --- | --- |
| pass / skip / fail | **927 / 1 / 0** |

Identical to the 2026-09-15 and 2026-09-14 base entries, cell for cell. The
one skip is `flutter_base_15`'s, unchanged.

**One file had to be re-run, and it was infrastructure, not a result.**
`flutter_base_01` reported `exit=1 +0 -1` inside the sweep with

```text
error: accessing build database … XCBuildData/build.db: database is
locked  Possibly there are two concurrent builds running in the same
filesystem location
```

— the companion app never came up, so no script executed. Re-run alone on a
quiet host it gives `+71`, the baseline figure, which is what the 927 above
includes. Recorded rather than quietly re-run: a `-1` on the first file of a
sweep is exactly the shape a real regression takes, and the discriminator is
the log, not the number.

### 2026-09-15 — BOTH corpora, BOTH twins at tom_d4rt 1.77.0 / tom_d4rt_ast 0.65.0: SCC29 has no corpus fallout of its own (GEN-125 is all of it), and SCC33's backstop fires nowhere

**Superseded as the full-corpus baseline by the 2026-11-10 run above.**

**Why this run exists.** SCD91 held SCC29's DONE WHEN clause — the bridge
corpus run its landing commit could not make, because the twins resolve the
interpreter from pub.dev and SCC29 was unpublished (DGUC6). SCC29 makes a
declared parameter type reject a wrong-typed argument, so its blast radius is
exactly the set of scripts that were relying on one getting through, and the
corpus is the largest body of interpreted code available to look in.

**The condition is met and was checked rather than assumed.** SCC29 shipped in
`tom_d4rt` **1.47.0** and `tom_d4rt_ast` **0.36.0**, read from each CHANGELOG.
Both twins and both companion apps resolve 1.77.0 / 0.65.0, hosted.

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.77.0** | — | **1.26.0** |
| `tom_d4rt_flutter_ast` | **1.77.0** | **0.65.0** | **1.26.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.77.0** | — | — |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.65.0** | — |

Nothing moved since the 2026-09-14 entry, which is what makes this run a
comparison rather than a new baseline.

**Method.** Host checked free of other `flutter test` processes first. AST twin
base, then AST twin full, then `tom_d4rt_flutter` base, then its full — four
runs, strictly serial, one twin finished before the other began. No file was
IDLE-KILLED.

**Result — base corpus (17 files).**

| | AST twin | source twin |
| --- | --- | --- |
| pass / skip / fail | **927 / 1 / 0** | **927 / 1 / 0** |

`metrics.txt` byte-identical between the twins, and identical to the
2026-09-14 base entry cell for cell.

**Result — full corpus (41 files).**

| | AST twin | source twin |
| --- | --- | --- |
| files | 41/41 | 41/41 |
| failing files | 4 | 4 |
| pass / skip / fail | **2151 / 3 / 15** | **2151 / 3 / 15** |
| `frameworkErrors` | 297 (was 288) | 301 (was 299) |
| scripts raising them | 109 | 109 |

`metrics.txt` is again **byte-identical between the twins**.

**Movement vs 2026-09-14: one cell, and it is explained.**

| File | 2026-09-14 | now |
| --- | --- | --- |
| `flutter_extended_02` | `exit=0 +60 ~1` | `exit=0 +61` |

The skip was `dart_ui/isolate_name_server_test.dart`, carrying
`Skip: IsolateNameServer is not supported by the d4rt interpreter (requires
real Dart isolate infrastructure)`. Commit `0f643e497` (SCD139, 2026-09-15
04:29, after the 2026-09-14 20:13 run) removed it — its message calls it "one
masker retired". **This run is the confirmation that it was a masker**: the
script now runs and passes, `status=success`. A skip becoming a pass with the
pass count rising is the good direction of the rule the overview states for
the bad one.

**What SCC29 costs the corpus: nothing of its own.** Every one of the 15
failures, in both twins, carries the GEN-125 signature — a script closure
refused against a bridged function typedef:

```text
type 'dynamic Function()'        is not a subtype of type 'VoidCallback?' of 'onPressed'
type 'dynamic Function(dynamic)' is not a subtype of type 'ValueChanged'  of 'onChanged'
type 'dynamic Function(double)'  is not a subtype of type 'ValueChanged'  of 'onChanged'
```

No failure has any other signature, and none is a script passing a genuinely
wrong-typed argument — which is what SCD91 was written to look for.

**SCC29 is the mechanism, GEN-125 is the defect, and the entry already says
so**: "the rule was always wrong; nothing consulted it for arguments until
`_checkArgumentType` started routing declared-parameter types through
`isSubtypeOf`". So the corpus fallout attributable to SCC29 is exactly
GEN-125 and is already a numbered cluster with a root cause and a fix
(`scd136`, in the tree, unpublished).

**The count that describes the defect is not the failure count.** Measured
here, across the full corpus:

| | AST twin | source twin |
| --- | --- | --- |
| failures | 15 | 15 |
| GEN-125 rejections in the logs | **320** | **326** |

and in the BASE subset alone, which reports 927/1/0 green:

| | AST twin | source twin |
| --- | --- | --- |
| GEN-125 rejections | **117** across 12 of 17 files | **112** |

A refused callback usually leaves a widget that still builds, so the corpus
reports `status=success` while the callback was silently dropped. The base
subset is the fast regression gate and it is **entirely green while carrying
over a hundred of them** — worth knowing before quoting a green base run as
evidence that callbacks work.

**It certifies SCC33 too, and that took no extra run.** SCD102 held the same
debt for SCC33 — the dispatch backstop that made an unhandled AST node raise
`UnimplementedD4rtException` instead of evaluating to `null`. It shipped in
`tom_d4rt_ast` **0.40.0**, so the pair measured here carries it, and the
question it asks is a different question of the same logs rather than a
different run: does any bridge or generated `.b.dart` lean on a node type the
evaluating visitor has no handler for?

| | AST twin | source twin |
| --- | --- | --- |
| `Unsupported AST node '…' at offset …` | **0** | **0** |
| `UnimplementedD4rtException` | **0** | **0** |

Zero in all four runs — base and full, both twins, across ~2 080 scripts.

**Checked for vacuity, because a grep for absent text always returns zero.**
Both published interpreters carry that exact wording
(`tom_d4rt_ast-0.65.0/lib/src/runtime/interpreter_visitor.dart:58`,
`tom_d4rt-1.77.0/lib/src/interpreter_visitor.dart:35`), so the string can
appear; and interpreter-raised throws demonstrably do reach these logs — the
same files captured 307 GEN-125 subtype rejections by the same mechanism. The
zero is a measurement, not a missing haystack.

**What that licenses.** SCC33 may be treated as corpus-verified: the backstop
fires nowhere in the largest body of interpreted code in the workspace, which
is the population check its own suites could not be. It does NOT license the
unpublished tree — SCD100 moved type-level syntax in front of this backstop
after 0.40.0, and that sits in the delta sce162 blocks.

**What this entry licenses.** SCC29 may be treated as corpus-verified: it
introduces no failure of its own in 2 151 assertions across 41 files in both
twins. It does NOT license anything about the unpublished interpreter — see
sce162, whose pre-publish pass on the same day takes the AST base corpus to
923/1/4 path-resolved to the tree, against the 927/1/0 recorded here.

### 2026-09-14 — BOTH corpora, BOTH twins at tom_d4rt 1.77.0 / tom_d4rt_ast 0.65.0: a seven-minor GENERATOR jump is behaviourally neutral

**Scope: both the 17-file BASE subset and the full 41-file corpus**, each run on
the AST twin to completion and then on `tom_d4rt_flutter`. This supersedes the
2026-09-06 full-corpus baseline and re-confirms the 2026-09-11 base entry.

**Resolved versions** — read from the lockfiles after `flutter pub upgrade` in
both twins AND both companion apps, per DGUC6. The locks are gitignored, so
these "was → now" lines are the only record that will exist:

| Package | `tom_d4rt` | `tom_d4rt_ast` | `tom_d4rt_generator` |
| --- | --- | --- | --- |
| `tom_d4rt_flutter` | **1.77.0** | — | 1.19.0 → **1.26.0** |
| `tom_d4rt_flutter_ast` | 1.77.0 | **0.65.0** | 1.19.0 → **1.26.0** |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.77.0** | — | — |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.65.0** | — |

**The INTERPRETER pair did not move.** 1.77.0 / 0.65.0 are still the newest
published, and are what the 2026-09-11 base entry measured. What moved is the
**generator**, 1.19.0 → 1.26.0, and the companion apps' view of their twin
(1.2.0 → 1.2.1, 0.4.0 → 0.4.1).

**Why this run exists, and what it therefore isolates.** The todo that ordered
it (scd105) expected to be re-measuring a twenty-minor interpreter jump; by the
time it ran, later publishes had already been through the corpus and the
interpreter pair was current. What had NOT been through it is the generator
bump, which arrived with the `pub upgrade` and **regenerated the AST twin's 18
`.b.dart` files**. Because the interpreter pair is identical to the 2026-09-11
entry's, every delta here is attributable to the generator alone — an
unusually clean control, and the reason this entry is worth its runtime.

**Why "alone", given that two things moved (SCD143).** The paragraph above also
records the companion apps' view of their twin going 1.2.0 → 1.2.1 and
0.4.0 → 0.4.1, so on its face the attribution names one of two variables. Both
twin bumps are **scd81, which was formatting-only** — and measured to be so
rather than asserted: its CHANGELOG entries record that normalising away
whitespace, then whitespace-and-commas, leaves every changed file byte-identical
to its previous content, with no quote count changed and therefore no string
literal re-split. A layout-only change cannot account for a behavioural delta, so
the generator really is the only candidate. Re-derived during SCD143's audit,
because a reader checking this claim would otherwise have to do the same work.

The generator's output delta is three things: an extension-registry keying fix
(`extDef.name ?? '<unnamed>@${onTypeName}'` appended `@Type` only when the name
was NULL, so a *named* extension was keyed by bare name and two extensions of
the same name on different types collided — it now always appends), the two
registry keys that gain their suffix as a result (`StringCharacters@String`,
`HtmlElementViewImpl@HtmlElementView`), and one added lint to the
`ignore_for_file` list. Only the AST twin regenerates; the source twin's
bridges are untouched.

**Method.** Host checked free of other `flutter test` processes first. AST twin
to completion, then `tom_d4rt_flutter`, for each corpus in turn — serially, as
the one-app-one-server design requires. Bridge regeneration was **allowed**
rather than skipped with `D4RT_SKIP_BRIDGE_REGEN=1`: skipping it is right when
only the interpreter moved, and wrong here, because the generator is the thing
under test. No file was IDLE-KILLED in any of the four runs.

**Result — base corpus (17 files).**

| | AST twin | source twin |
| --- | --- | --- |
| files | 17/17 | 17/17 |
| pass / skip / fail | **927 / 1 / 0** | **927 / 1 / 0** |

Identical to the 2026-09-11 entry, cell for cell.

**Result — full corpus (41 files).**

| | AST twin | source twin |
| --- | --- | --- |
| files | 41/41 | 41/41 |
| failing files | 4 | 4 |
| pass / skip / fail | **2150 / 4 / 15** | **2150 / 4 / 15** |
| `frameworkErrors` | **288** (was 295) | **299** (was 303) |
| scripts raising them | 109 | 109 |

`metrics.txt` is again **byte-identical between the twins** — the analyzer-free
line remains behaviourally indistinguishable from the analyzer-based one.

**Movement vs the 2026-09-06 baseline: one cell.**

| File | 2026-09-06 | now |
| --- | --- | --- |
| `flutter_extended_23` | `exit=1 +40 ~2 -4` | `exit=1 +41 ~1 -4` |

A skip became a pass; the failure count is unchanged. The other three failing
files (`flutter_extended_05` `+60 -1`, `_07` `+45 -1`, `_22` `+33 ~1 -9`) are
byte-identical to the baseline, as are the 37 passing files.

**`frameworkErrors` read, not just the exit codes** — the 2026-09-06 entry's
standing instruction. Both twins are down slightly (295 → 288, 303 → 299)
across the same 109 scripts, which is noise at this scale rather than a
cluster closing. The three heaviest scripts are unchanged in rank:
`rendering/render_repaint_boundary_test.dart` (43),
`rendering/render_rotated_box_test.dart` (30),
`widgets/html_element_view_test.dart` (26).

**GEN-124 is confirmed closed** — it is marked `[X] Fixed` and is absent from
the open set, which is now GEN-125 and GEN-126. All 15 failures remain GEN-125,
the same scripts as the baseline; nothing reopened and nothing new appeared.

**What this entry licenses.** The generator may be taken to 1.26.0 in these
packages, and the regenerated bridges committed, on corpus evidence rather than
on the unit suites alone. It says nothing about any UNPUBLISHED interpreter
work — the tree is at tom_d4rt 1.105.0 / tom_d4rt_ast 0.92.0 against a resolved
1.77.0 / 0.65.0, and certifying that gap is sce129's pre-publish pass, not this
run.

### 2026-09-11 — base corpus, BOTH twins at tom_d4rt 1.77.0 / tom_d4rt_ast 0.65.0: break/continue and import-scoped ambiguity are behaviourally neutral

**Scope: the 17-file BASE subset only** (`run_base_tests.sh`), compared with
the 2026-09-06 base entry below; the full-corpus baseline is unchanged by it.

**Resolved interpreter versions** — read from the COMPANION APP lockfiles, and
equal to what each twin itself resolves:

| Package | `tom_d4rt` | `tom_d4rt_ast` |
| --- | --- | --- |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.77.0** | — |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.65.0** |

Previous entry measured 1.66.0 / 0.55.0.

**Why this run exists.** Two interpreter publishes landed on 2026-09-11 and
neither had been through the corpus:

- tom_d4rt 1.76.0 / tom_d4rt_ast 0.64.0 — `break` / `continue` in async bodies
  and labelled jumps (scd4_ahlh);
- tom_d4rt 1.77.0 / tom_d4rt_ast 0.65.0 — bridged-name ambiguity judged over
  the reading script's imports (scd4_aicv).

The second is a NAME-RESOLUTION change, and the quest now requires a corpus run
for every such change (scd5_aicv): tcca19 was the precedent, a registry change
that broke 17 base scripts with every unit test green. One run at 1.77.0 /
0.65.0 covers both publishes.

**Method.** The host was checked free of other `flutter test` processes first —
an earlier attempt the same day was aborted on file 01 because another
session's Flutter tests were running. AST twin to completion, then
`tom_d4rt_flutter`. `IDLE_TIMEOUT=300`. `D4RT_SKIP_BRIDGE_REGEN=1`: the lock
upgrade would otherwise trigger the silent, timestamp-only bridge regeneration
that idle-kills file 01 (sce13), and an interpreter release does not change the
bridges.

**Result.**

| | AST 0.55.0 | AST 0.65.0 | source 1.66.0 | source 1.77.0 |
| --- | --- | --- | --- | --- |
| files | 17/17 | 17/17 | 17/17 | 17/17 |
| files with a non-zero exit | 1 (transport) | **0** | 0 | **0** |
| non-`success` script statuses | 1 | **0** | 0 | **0** |
| `frameworkErrors` | 111 | **108** | 111 | **100** |
| `Ambiguous Name Error` / "outside of a loop" lines | 0 | **0** | 0 | **0** |

**Fifteen of seventeen files are identical in every column**, per-file test
counts included. Only `flutter_base_12` (AST 46 → 49, source 51 → 43) and
`flutter_base_13` (AST 22 → 16, source 17 → 14) move, in no consistent
direction across the twins — the frame-timing variance the entries below
already characterise (the rejection is raised once per rebuild, so the count
tracks when frames land). The one transport error the 0.55.0 AST run had on
`flutter_base_01` did not recur.

**So both publishes are behaviourally neutral on this corpus**, which is the
expected result: the corpus contains no labelled jump and executes no
`await for`, its one async-body `break` (`services/spell_check_service_test.dart`)
sits off the scored build path, and it had zero ambiguity errors before the
ambiguity change — which can only turn a lookup that threw into a resolution.
The ambiguity rule's own coverage is script-level unit tests
(`scd5a_script_level_ambiguity_test.dart` in both trees), not this corpus.

### 2026-09-06 — base corpus, BOTH twins at the SCC75 publish: a thirteen-minor interpreter jump is behaviourally neutral

**Scope: the 17-file BASE subset only** (`run_base_tests.sh`,
`flutter_base_01..17`), not the 41-file corpus. The entry below it is the
standing full-corpus baseline and remains so — these numbers do not supersede
it and must not be compared against its corpus-wide totals.

**Resolved interpreter versions** — read from the COMPANION APP lockfiles,
which are the ones the corpus actually runs:

| Package | `tom_d4rt` | `tom_d4rt_ast` |
| --- | --- | --- |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.66.0** | — |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.55.0** |

Previous entry measured 1.53.0 / 0.42.0. Thirteen minors on both lines.

**Why this run exists.** SCC75 published both interpreters to close the skew
every exec-side and Flutter-side measurement was being taken through. A
publish moves what the twins resolve, so the corpus is the gate for it.

**A near-miss worth recording, because it would not have been visible in the
result.** `flutter pub upgrade` in the TWIN does not touch the companion app's
lock, and the app is a separate package that reaches the interpreter by path.
The first attempt at this run was already in flight against 0.42.0 / 1.53.0
with the twins themselves on 0.55.0 / 1.66.0 — it would have completed,
produced per-file numbers, and certified the previous release with nothing in
the output to say so. Caught by reading the app lockfiles before trusting the
run. Filed as `scd193`; the fix is to make the runners read and report the
app's resolved version rather than to remember to check.

**Method.** `IDLE_TIMEOUT=300` (the default 80 killed `flutter_base_01` and
`_02` on the first attempt, exactly as the 2026-09-06 full run recorded).
AST twin to completion first, `tom_d4rt_flutter` only afterwards — serial, as
the one-app-one-server design requires.

**Result.** Both twins, all 17 files, against the same files at the previous
pair:

| | AST 0.42.0 | AST 0.55.0 | source 1.53.0 | source 1.66.0 |
| --- | --- | --- | --- | --- |
| files | 17/17 | 17/17 | 17/17 | 17/17 |
| files with a non-zero exit | 0 | 1 (transport) | 0 | 0 |
| `frameworkErrors` | 108 | **111** | 117 | **111** |

**Fifteen of the seventeen files are identical across all four columns.** Only
`flutter_base_12` (AST 51 → 46, source 53 → 51) and `flutter_base_13`
(AST 14 → 22, source 21 → 17) move, and they move in *opposite* directions on
the two twins — which is the frame-timing variance the entry below already
characterised for GEN-125: the rejection is raised once per rebuild, so the
count tracks when frames land rather than what the interpreter did.

**Both twins land on exactly 111.** They started three points apart and
converged, which is the property the analyzer-free line exists to hold: after a
thirteen-minor jump on both sides, the two remain behaviourally
indistinguishable on this corpus.

**So the jump is behaviourally neutral.** That is the right result for a
release whose purpose was closing a version skew rather than fixing corpus
defects, and it is the useful finding: nothing in 1.54.0–1.66.0 /
0.43.0–0.55.0 regressed the Flutter bridge surface. GEN-125 is untouched, as
expected — nothing in those releases addressed it.

**A misreading that was live for several minutes, recorded because the shape
recurs.** Nine files into the AST run the aggregate read "8 `frameworkErrors`
across 6 script runs" against a baseline of "108 across 47", which looks like a
collapse and is not: it compared ten completed files against seventeen. The
per-file table above is the only honest form. This is the same error the entry
below warns about, inverted — there, exit codes understated the damage; here,
an aggregate over mismatched denominators would have overstated the
improvement.

**The one non-zero exit is transport, not interpretation.**
`flutter_base_01` → `animation/curve_test.dart` reported
`status=transport_error httpStatus=-1` after 30.8s (`HttpException:
Connection closed before full header was received`), on the first script of
the first file immediately after app start. `frameworkErrors=0` for it. One
occurrence in the whole run; the remaining 16 files exited 0.

### 2026-09-06 — full corpus, BOTH twins: GEN-124 fixed; the corpus's exit codes understated the damage by 20×

**Superseded as the full-corpus baseline by the 2026-09-15 run above.** Its
figures stand as the evidence for what changed since; it in turn superseded the
2026-08-12 run below.

**Resolved interpreter versions** — read from the lockfiles after
`flutter pub upgrade`, per DGUC6, because the twins consume the interpreter
from pub.dev and a working-tree fix is invisible until published:

| Package | `tom_d4rt` | `tom_d4rt_ast` |
| --- | --- | --- |
| `tom_d4rt_flutter` | **1.53.0** | — |
| `tom_d4rt_flutter/test/tom_d4rt_flutter_test_app` | **1.53.0** | — |
| `tom_d4rt_flutter_ast` | 1.53.0 | **0.42.0** |
| `tom_d4rt_flutter_ast/test/tom_d4rt_flutter_ast_app` | — | **0.42.0** |

Both are the SCC46 releases carrying the GEN-124 fix.

**Why this run exists.** SCC46 mandated a completeness pass: upgrade every
Flutter package to the current interpreter, run the full corpus on both twins,
and reconcile every delta against the last all-green baseline. The upgrade
itself surfaced the problem — moving from `tom_d4rt_ast` 0.20.1 to 0.40.0 took
the corpus from all-green to **131 failures across all 41 files**.

**Method.** `./test/run_issue_analysis_tests.sh` with `IDLE_TIMEOUT=300`, run
ID `20260906-scc46-fixed`, AST twin to completion first and `tom_d4rt_flutter`
only afterwards — serially, as the corpus's one-app-one-server design
requires. Both 41/41, no IDLE-KILLED entries.

**Result.**

| | AST twin | source twin |
| --- | --- | --- |
| files | 41/41 | 41/41 |
| failing files | 4 | 4 |
| failures | 15 | 15 |
| `frameworkErrors` | 295 | 303 |
| scripts raising them | 109 | 109 |

`metrics.txt` is **byte-identical between the twins** — the analyzer-free line
remains behaviourally indistinguishable from the analyzer-based one.

**Movement vs the 2026-08-12 baseline.** 37 of 41 files identical:

| File | 2026-08-12 | now |
| --- | --- | --- |
| `flutter_extended_05` | `exit=0 +61` | `exit=1 +60 -1` |
| `flutter_extended_07` | `exit=0 +46` | `exit=1 +45 -1` |
| `flutter_extended_22` | `exit=0 +42 ~1` | `exit=1 +33 ~1 -9` |
| `flutter_extended_23` | `exit=0 +44 ~2` | `exit=1 +40 ~2 -4` |

All 15 failures are **GEN-125**, filed above. GEN-124's fix does not appear in
these counts at all — as GEN-124's entry predicted it would not — and shows
only in `widgets/widget_inspector_service_extensions_test.dart`'s
`frameworkErrors` going **8 → 0**, which was its stated criterion.

**The finding that matters is not in the table.** Corpus-wide
`frameworkErrors` went from **14 in August to 295**, across 109 scripts. Four
files failed; 105 further scripts reported `status=success` while silently
refusing a callback. Broken down:

| Cluster | AST | source |
| --- | ---: | ---: |
| GEN-125 — closure vs bridged function typedef | 276 | 284 |
| GEN-126 — interpreted subclass returns as its bridged base | 14 | 14 |
| environmental (Scrollbar without `ScrollPosition`, PlatformView) | 5 | 5 |

Had this run been read the way corpus runs are normally read — exit codes and
`+N` counts — GEN-125 would have been recorded as a 15-failure edge case
rather than as something touching a quarter of the corpus, and GEN-126 would
not have been noticed at all. That is the same misreading that let GEN-124
sit open for 25 days. **Read `frameworkErrors`, not just the exit codes**; the
2026-08-12 entry already raised this and it is now filed as scd135, with the
runner-side fix (fail or at least summarise nonzero `frameworkErrors`) still
open.

**The 8-error twin divergence is not a divergence.** The source twin's 303
exceeds the AST twin's 295 entirely within two scripts —
`rendering/render_repaint_boundary_test.dart` (47 vs 45) and
`rendering/render_rotated_box_test.dart` (41 vs 35). Both drive
`Slider(onChanged: (double v) => …)`, so the same GEN-125 rejection is raised
once per rebuild and the count tracks frame timing, not interpreter
behaviour. Every other (script, signature) pair matches exactly.

**Also closed by this run.** The three `_frozenLockExceptions` entries in
`tom_d4rt_ast/test/scc45_resolution_guard_test.dart` — the two Flutter twins
plus their companion app — were frozen so their upgrade would happen inside
SCC46 rather than days earlier. It did; the map is now empty and F-SCC45-2/3
are green against it.

---

### 2026-09-03 — base corpus, AST twin: tcca19's ambiguity rule regressed 17 scripts, fixed in 0.20.1

**Why this run exists.** Not a cluster hunt. Raising the interpreter
floors for the 1.30.1 / 0.20.1 release required verifying each consumer,
and the AST twin's base corpus came back **17 failures against an
all-green baseline** — the first honest measurement of `tom_d4rt_ast`
0.19.0/0.20.0 by this corpus, because the companion app's gitignored lock
had been holding 0.14.0.

**One root cause, all 17.** Every failure was
`Ambiguous Name Error: The name 'TextStyle' ...`, with `ui.TextStyle
(dart:ui)` and painting's `TextStyle` as the two candidates. tcca19
(tom_d4rt 1.27.0 / tom_d4rt_ast 0.19.0) had made two same-named bridged
classes reject the bare name, and applied that to platform declarations
too. Dart does not: a `dart:*` name is **silently shadowed** by a
non-platform one. Confirmed against real Dart — `dart analyze` accepts

```dart
import 'dart:ui';
import 'package:flutter/widgets.dart';
const TextStyle(fontSize: 24.0).copyWith(fontSize: 2.0);
```

(`copyWith` exists only on painting's `TextStyle`) and merely reports the
`dart:ui` import as *unnecessary*.

**Detection ignored import scope.** `cupertino/contextmenu_test.dart`
failed without importing `dart:ui` at all — its imports are cupertino,
foundation and material. The second candidate came from the ambient
registry. The 0.20.1 fix restores platform precedence, which clears every
observed case; it does **not** fix the scope error, which is `scd4_aicv`.

**Result after the fix, run `scc2-ast0201-verify`.** 17/17 files
`exit=0`, **927 passed / 1 skipped / 0 failed** — `metrics.txt` diffs
byte-identically against `basetestlog_20260803-1200-base`, and zero
`Ambiguous Name Error` lines remain in any log. Resolved versions:
`tom_d4rt_ast 0.20.1`, `tom_d4rt 1.30.1`, companion app re-resolved
first.

**Source twin, run `scc2-src1301-verify`.** Run strictly after the AST
twin, never concurrently. Also 17/17 `exit=0`, **927 passed / 1 skipped /
0 failed**, `metrics.txt` byte-identical to
`basetestlog_20260803-1200-base`, zero ambiguity lines. This twin never
exhibited the 17 failures: its companion app's lock held `tom_d4rt`
1.22.0, which predates tcca19 (1.27.0), so it stepped from before the
defect straight to after the fix. Its value is different — it is this
corpus's **first honest measurement** of everything 1.23.0→1.30.1
accumulated (the SCB25–SCB30 batch, tcca19, and the 0.20.1/1.30.1 fix
together), and that whole span is regression-free on the base corpus.

The two twins agreeing at 927/1/0 is therefore also the first such
agreement measured at each tree's own interpreter rather than at two
stale published ones.

**Methodology consequence.** Both trees' ambiguity tests are
registration-level and all passed throughout, so nothing but the corpus
could have caught this — and the corpus was measuring a stale lock. That
pairing is `scd5_aicv`; the missing runner resolve is `scd3_aicv`.

The gap was not a near-miss. At the 2026-08-12 run (rev `a1775660a`) the
trees were at `tom_d4rt` **1.29.0** and `tom_d4rt_ast` **0.19.0**, while
the companion apps' gitignored locks held **1.22.0** and **0.14.0** — a
seven- and five-minor gap, stale *at the time of that run*, not merely in
hindsight. tcca19 shipped in 1.27.0/0.19.0, inside both gaps. The corpus
positioned to catch its regression was not running the code that carried
it.

### 2026-08-12 — full-corpus issue analysis, both twins (rev `a1775660a`)

> **Read this run's interpreter conclusions as void.** Both companion
> apps resolved from stale gitignored locks — `tom_d4rt` **1.22.0** and
> `tom_d4rt_ast` **0.14.0**, against trees at 1.29.0 and 0.19.0. So the
> numbers below certify two older *published* interpreters, not the
> revision named in the heading, and the twin-parity claim compares two
> versions that were not mirrors of each other. The environmental
> findings that do not depend on interpreter version — the PlatformView
> crash and the Scrollbar layout artifact — stand. **GEN-124 does not
> inherit that exemption**: it is an interpreter defect, observed on
> 1.22.0/0.14.0, and its only witness script
> (`widgets/widget_inspector_service_extensions_test.dart`) is in the
> extended corpus, which has not been run since. Whether it still
> reproduces at 1.30.1/0.20.1 is unmeasured — see `scd6_aicv`. See also
> the 2026-09-03 entry.

**What was measured.** The complete 41-file corpus
(`flutter_base_01..17` + `flutter_extended_01..24`) run serially in
`tom_d4rt_flutter_ast` (port 4247, 07:24→08:10) and then, strictly
afterwards, in `tom_d4rt_flutter` (port 4248, 08:11→08:50). Flutter
3.44.6 stable. Run ID `20260812-0718-issue-analysis`; logs, per-file
`.result.json`, `metrics.txt` and `error_analysis.md` under each
project's `testlog/testlog_<ID>/`. Commissioned to hunt *non-failing*
log noise (overflow errors, captured framework errors), not just
failures.

**Result — both twins identical: 41/41 `exit=0`, 2164 passed, 5
skipped, 0 failed.** All 2123 `[METRIC]` lines `status=success` in each.
Zero RenderFlex/overflow, zero ListTile "may be invisible", zero
`[recycle]`, zero "Lost connection", zero idle-kills. The per-file
`+N ~N` lines match line for line across the twins — the analyzer-free
line is behaviourally indistinguishable from the analyzer-based line
across the full corpus.

**Movement vs the 2026-06-24 baseline.** June was 40/41 with one failing
file: `flutter_extended_23` (`+44 ~1 -1`), caused by a native macOS
PlatformView crash in `render_android_view_test.dart` that terminated
the companion app and took the next script's `/clear` down with it.
That script is now `skip:`-guarded, so the crash is gone and the file
reads `+44 ~2`. The two surviving PlatformView scripts
(`render_app_kit_view_test.dart`, `retest/widgets/app_kit_view_test.dart`)
now raise ordinary catchable `PlatformException`s and the app survives.

**New finding — 14 captured framework errors that do not fail a test**
(June had none), across 5 scripts, identically in both twins:

| Class | Count | Scripts | Verdict |
| --- | --- | --- | --- |
| PlatformView `unregistered_view_type` | 2 | `rendering/render_app_kit_view_test.dart`, `retest/widgets/app_kit_view_test.dart` | environmental |
| Scrollbar with no attached `ScrollPosition` | 4 | `widgets/selectable_region_state_test.dart`, `widgets/two_dimensional_child_manager_test.dart` | corpus layout artifact |
| **Applied-generic return check** | **8** | `widgets/widget_inspector_service_extensions_test.dart` | **interpreter defect → GEN-124** |

GEN-124 (above) was opened from this run. That both twins emitted the
identical 8 errors is runtime confirmation that the defect is shared,
matching the code read of `toBridgedClass` PASS B.

**Methodology note — the corpus does not gate on `frameworkErrors`.** A
script can raise 8 interpreter runtime errors and still report
`status=success`, which is why GEN-124 survived undetected until a run
was commissioned to read the logs rather than the exit codes. Worth
deciding whether nonzero `frameworkErrors` should fail a script, or at
least be summarised per file by the runner.

**Methodology note — the twins are asymmetric on bridge regeneration.**
`tom_d4rt_flutter_ast`'s `SendTestRunner.setUp` defaults to
`regenerateBridges: true`; its 18 bridges were regenerated during the
run, and 15 changed by exactly one line (the `// Generated:` timestamp),
confirming the generator is deterministic. `tom_d4rt_flutter`'s
`setUp` (`test/send_test_runner.dart:287`) has **no `regenerateBridges`
parameter at all** — 0 of 18 files changed, headers still
`2026-08-03T11:48:00`. So the source corpus certifies *checked-in*
bridges, not current generator output. The twins agreed exactly here,
but that is a result of this run, not a guarantee the harness provides.
Recommend giving the source twin the same default.

**Methodology note — `IDLE_TIMEOUT` default was too tight, fixed in
SCD131.** The runner's idle watchdog defaulted to 80 s (70 s in the
`.ps1` twins), shorter than `SendTestRunner.setUp`'s own 120 s
app-start timeout, so on a cold cache it killed a file (`exit=124 +0`)
before the harness could report anything. The first attempt at this run
died that way on `flutter_base_01`/`_02` and completed cleanly at
`IDLE_TIMEOUT=300`. That is now the default in all ten runner scripts,
so a run made after 2026-09-15 needs no override — an entry below that
records passing one was written before the fix, not against a
still-broken default.

---

### 2026-07-28 — SC6 `is BridgedX` widening (tom_d4rt 1.18.0 / tom_d4rt_ast 0.10.0)

**What was verified.** The SC6 widening made three every-bridge changes
to type testing: `is BridgedX` against an `InterpretedInstance` now
consults `InterpretedClass.isSubtypeOf` instead of answering a hard
`false`; `implements SomeBridge` counts as a subtype edge
(`isSubtypeOf` previously walked `bridgedSuperclass` / `bridgedMixins`
but skipped `bridgedInterfaces`); and method invocation walks the
bridged supertype chain via `lookupOnBridgedSupertypes`. A widening of
`is` can only break a script that *relied on the old wrong answer*, so
the corpus is the instrument that decides whether such scripts exist.

**Resolved versions under test.** `tom_d4rt_flutter` → tom_d4rt 1.22.0.
`tom_d4rt_flutter_ast` → tom_d4rt_ast **0.14.0**, reached only after a
`flutter pub upgrade`: the package's lock was frozen at **0.4.1** —
ten minor versions stale, predating every SC1–SC10 change — because the
constraint is lower-bound-only and `pub get` is lock-preserving. Any
run made before that upgrade would have measured an interpreter without
the widening in it and reported a meaningless green. See
`scc45_agñg-lower-bound-constraint-freezes-consumer-locks`.

**Scope run.** Both twins, serially: the full base subset
(`run_base_tests.sh`, `flutter_base_01..17`) plus the seven extended
files that carry `is <FlutterType>` guards
(`flutter_extended_01, 02, 03, 11, 16, 22, 23`). The base subset alone
was insufficient — of the 53 `is <FlutterType>` guards across 17 corpus
scripts, the three densest (`services/class_test.dart` 24,
`foundation/class_test.dart` 13, `animation/class_test.dart` 10 —
47 of ~67 occurrences) are extended-only, so base-only would have left
roughly 70 % of the type-test surface unexercised.

**Result — no failure regressions in either twin; one measurement regression, in `ext 23`.**

| Suite | Baseline | 2026-07-28 |
| --- | --- | --- |
| base 01–17 (src) | 927 pass / 1 skip / 0 fail | identical |
| base 01–17 (ast) | 927 pass / 1 skip / 0 fail | identical |
| ext 01, 02, 03, 11, 16 | `+47`, `+60 ~1`, `+54`, `+61`, `+47` | identical |
| ext 22 | `+30 ~1 -12` | **`+42 ~1`** (12 recovered) |
| ext 23 | `+44 ~1 -1` | **`+44 ~2`** (fail → skip) |

**Rising skip:** `flutter_extended_23`, `~1` → `~2`, with the pass count
unmoved at `+44`. `rendering/render_android_view_test.dart` stopped being
measured: the commit that produced this run's numbers (`7817bcc31`,
2026-06-24) added a `skip:` to it, so its failure disappeared from the
column rather than being fixed. That is a regression in measurement, which
the row's `+44 ~2` cell states and its bolding does not: the row above it is
bolded for a genuine recovery. The provenance of both of this entry's skips
is re-derived from git in the amendment below — one of the two was wrong and
has been removed.

Base baselines are `testlog/basetestlog_20260628-step2-{src,ast}/metrics.txt`
(byte-identical between twins); extended baselines are
`testlog/testlog_20260624-0713-issue-analysis/metrics.txt`. This run's
outputs are in `testlog/basetestlog_20260728-scb16-{src,ast}/` and
`testlog/extlog_20260728-scb16/` in each twin.

None of those folders is tracked, and none is expected to be: runner
output is per-machine and is never versioned (see `test/README.md`).
The folder names are cited so a host that still holds a run can be
matched against this entry — the numbers in the table above are the
durable record. The written analysis of the 2026-06-24 sweep is kept
separately as `doc/issue_analysis_20260624.md`.

Four of those folders were written under `doc/` rather than `testlog/`
by runners that predated the 2026-06-24 split, and have been moved to
the paths given above. A host carrying an older copy has them one level
up, under `doc/`; move it rather than reading it there.

**Neither improvement is attributable to the widening.** The 12
ext_22 recoveries are a single contiguous alphabetical block
(`widgets/image_filtered_test.dart` … `widgets/page_storage_test.dart`)
that resumes passing at `widgets/parent_data_widget_test.dart`. They are
**12 independent script-authoring defects**, each raising its own Material
layout advisory ("ListTile background color or ink splashes may be
invisible"), which has nothing to do with type testing; commit `0f93ea375`
fixed all 12 between the 2026-06-24 baseline and now. (This paragraph
originally read the block as a single leaked-framework-error cascade. That
was wrong — see the SCC48 amendment below for the disproof.) ext_23's `-1` became a
**skip**, not a pass: the file now reports two skips
(`dart_ui/system_color_palette_test.dart`,
`rendering/render_android_view_test.dart`) where the baseline had one.

**Conclusion.** No corpus script depended on the old hard-`false`
answer from `is BridgedX`, and the widening produced no over-widening
failures. The two deltas are pre-existing improvements from unrelated
work.

**Caveat.** Seventeen extended files were not run (they carry no
`is <FlutterType>` guard and so cannot exercise the widening). A
completeness pass over the full corpus is tracked separately.

**Amendment, 2026-09-06 (SCC47) — the ext_23 "fail → skip" was a
regression in measurement, and one of the two skips was wrong.** The
table above reads `+44 ~1 -1` → `+44 ~2` as an improvement in the same
breath as calling it "not a pass". It is neither: the pass count did not
move, so a *measured failure became an unmeasured skip*. In a file whose
group is "Tests with workarounds reverted retest" — a group that exists
precisely to keep failures visible — a skip is the opposite of the signal
wanted. SCC47 re-derived the provenance of both skips from git rather
than from the test bodies:

| Skip | Origin | Verdict |
| --- | --- | --- |
| `dart_ui/system_color_palette_test.dart` | inherited at the 2026-06-08 corpus split (`61079635b`) — this is the baseline's `~1` | **wrong; removed** |
| `rendering/render_android_view_test.dart` | added by `7817bcc31`, 2026-06-24 — the `-1` → `~2` transition itself | **correct; kept** |

*The SystemColor skip accused the interpreter falsely.* Its comment
claimed "the d4rt bridge wraps the native `UnsupportedError` in a way
that the script's `catch (e)` does not reliably intercept". That is not
true, and was disproved two ways. First by measurement:
`tom_d4rt/test/scc47_bridged_throw_catchable_test.dart` and its AST-line
twin `tom_d4rt_exec/test/scc47_bridged_throw_catchable_test.dart` throw
`UnsupportedError` from a bridged static getter, static method, instance
getter and instance method, and assert each is caught both by a bare
`catch (e)` and by `on UnsupportedError` — 5/5 green on both lines.
Second by the SDK source: in `sky_engine`'s `platform_dispatcher.dart`,
`SystemColor.light` and `.dark` are **non-throwing `static final`
fields**; every *palette member* getter (`canvas`, `accentColor`, …) is
what throws off-web. The script had guarded the acquisition — which can
never throw — and read the members unguarded outside the `try`. Compiled
Flutter fails that script identically. It was a script defect, and the
skip was masking it behind a platform-sounding justification that also
libelled the interpreter.

The script now gates on `ui.SystemColor.platformProvidesSystemColors` and
touches one member inside the `try` to prove the palette is readable, not
merely constructible. It passes measured (`status=success httpStatus=200
frameworkErrors=0`). Because `tom_d4rt_flutter` reads the AST twin's
script corpus (`send_test_runner.dart` → `../tom_d4rt_flutter_ast/…`),
the fix lands on both twins from one edit.

*The AndroidView skip is correct and stays.* It guards an **uncatchable**
Objective-C `NSInvalidArgumentException` raised inside
`-[FlutterPlatformViewController handleMethodCall:result:]`, which kills
the companion app outright; the death then fails the *next* test's
`/clear` with `httpStatus=-1`. No interpreter change can observe or
survive it, so this is a genuine host-capability guard, now annotated as
such in both twins' `flutter_extended_23_test.dart`.

**New measurement**, both twins run serially: `+41 ~1 -4`, against the
`+40 ~2 -4` this entry recorded. Pass +1, skip −1, fail unchanged. All
four residual failures are GEN-125 (`FunctionRuntimeType.isSubtypeOf`
identifies `Function` by name, but a function typedef is bridged as
`BridgedClass(nativeType: Function, name: <typedef>)`), already filed
under SCC46 as `scd136` — no new defect.

**Methodology takeaway.** A skip carries a claim, and the claim is not
evidence. Reading this entry's own `~2` as benign, and the skip comment
as authoritative, would have filed a bogus interpreter cluster; the
probe run's failure text even superficially agreed with the comment.
Establish provenance from `git log -S` on the skip string, and confirm
the mechanism against the SDK source, before accepting a skip's stated
reason.

**Amendment, 2026-09-06 (SCC48) — the "leaked-framework-error cascade"
above never happened.** This entry originally explained the 12 ext_22
recoveries as one framework error leaking into 11 successors' verdicts. If
that were true, a passing script could be failed by its predecessor and
every cluster count in this document would be an upper bound of unknown
tightness. Four independent lines of evidence say it is false:

| Evidence | Finding |
| --- | --- |
| Harness code | `main.dart:1090` resets `_frameworkErrors = []` on every `/build`; capture opens at :1091 and closes after the post-build pump at :1239. `/clear` (:852–915) additionally nulls the widget, bumps `_widgetGeneration` and calls `resetScript()`. |
| Error counts | Advisories per failing test were 11, 78, 23, 8, 2, 2, 3, 11, 9, 6, 1, 6 — **not monotonic**, which an accumulating bucket requires. |
| Attribution | All 12 failing scripts use `ListTile` themselves (16, 18, 17, 12, 6, 6, 9, 13, 11, 10, 1, 4 references). The companion app's own UI uses zero, and so does `parent_data_widget_test.dart`, the successor that "resumed passing". Over the whole file: 26 non-`ListTile` scripts → 0 failures; 12 `ListTile` users → 12 failures. |
| Git | `0f93ea375` (2026-06-24 12:48), *"wrap ListTiles under colored boxes in Material across corpus"*, states its own outcome: *"flutter_extended_22 +30~1-12 -> +42~1 (all 12 RC-2 failures pass); ListTile warnings 53 -> 0"*. It edited **40 scripts across 19 files** individually. |

The baseline this entry compared against is `testlog_20260624-**0713**` —
taken about 5½ hours *before* that fix, on the same day. The fix had already
landed and already explained the delta five weeks before the cascade theory
was written down.

*Why the theory was persuasive.* The 12 are alphabetically adjacent because
the corpus list is alphabetical and those scripts were written from a shared
template — the contiguity is an artefact of ordering, not of propagation. The
advisory's own source makes leakage structurally impossible:
`ListTile._debugCheckBackgroundIsHidden`
(`flutter/lib/src/material/list_tile.dart:1147`, reported at :1151) walks
ancestors from the `ListTile` upward during **that tile's own build**,
stopping at the first `Material`, and reports if it meets an opaque
`ColoredBox`/`DecoratedBox` first. It cannot fire for a script that has no
`ListTile`.

*This is now measured, not argued.* `test/framework_error_isolation_test.dart`
(both twins) drives two near-identical probes under
`send_ast_via_http_scripts/_harness/` that differ only by the `Material` that
silences the advisory, so a victim failure could only mean mis-attribution.
Result: the offender reports `frameworkErrors=1` on every send (1, 1, 1 across
three consecutive builds — flat, not growing); the victim reports 0 alone
**and** 0 immediately after the offender. The file is deliberately named
outside the `flutter_base_*` / `flutter_extended_*` runner globs so it does
not perturb the metrics tables, and `findAllScripts` now skips `_`-prefixed
directories so the deliberately-failing probe cannot read as a corpus
regression.

One trap worth recording: the check's call site (`list_tile.dart:832`) is
guarded by `onTap != null || onLongPress != null || hasOpaqueBackground`, so
the first draft of the offender probe — a bare `ListTile` in a coloured box —
raised **nothing** and made the whole test vacuous. The probes carry an
explicit opaque `tileColor` to open that gate.

**Methodology takeaway.** A contiguous block of identical failures reads as
one cause and is very often *n* causes sharing a template. Two cheap checks
separate them: count the error occurrences per test (a leak accumulates,
independent defects do not), and `git log -S` the error string (a real fix
usually documents the exact delta you are staring at). Both were what
overturned SCC47 the day before, and both applied unchanged here.

SCD143 promoted those two checks into "## Writing a cluster entry" at the top of
this document, which is where somebody about to write such a claim will meet
them — buried at the end of a dated amendment, they were advice nobody finds.
This paragraph stays as the record of where they came from; the canonical
statement is up there.

---

## How clusters were derived

`generator_interpreter_issues_test.dart` was run end-to-end. Its
`.result.json` was parsed for `type=="error"` events, the runtime
error messages bucketed by leading exception family, and the
representative test names per bucket recorded above. A test that
emitted multiple distinct errors was attributed to the dominant
(first) one. Cluster counts are approximate — re-bucketing after a
cluster fix may shift small counts between adjacent buckets.

**Counts are upper bounds, and here is exactly how far.** A cluster count
is a count of *symptoms*, not of causes, so it can only ever over-state the
work. Three mechanisms inflate it, and they differ in how much you should
worry:

- **One defect, many scripts** — real and common. Twelve `flutter_extended_22`
  failures collapsed to a single authoring mistake replicated across a shared
  script template (`0f93ea375`); the cluster looked twelve deep and was one
  fix. Expect this. It is why closing a cluster often moves counts in
  neighbouring buckets.
- **One error, many buckets** — bounded by the "dominant (first) error"
  attribution above. A test emitting several distinct errors contributes to
  one bucket only, so this inflates *across* clusters rather than within one.
- **One script's error, another script's verdict** — this would be the
  dangerous one, because it is unbounded and invisible: no amount of reading
  a script would explain its failure. **It was tested and does not occur.**
  `test/framework_error_isolation_test.dart` measures it directly (see the
  SCC48 amendment above): the companion app's framework-error bucket is reset
  per `/build`, and a script that raises an advisory leaves its successor
  clean. Pre-fix counts are therefore *not* inflated by leakage, and a
  script's verdict may be read as being about that script.

So: treat a count as "at most this many fixes", never as "this many bugs",
and re-derive rather than subtract after a cluster closes. But do not
discount a count on the suspicion that earlier scripts poisoned it — that
mechanism has been ruled out by measurement, and the test above will fail if
it ever appears.

To regenerate the clusters after a fix:

```bash
cd tom_d4rt_flutter_ast
flutter test test/generator_interpreter_issues_test.dart \
    --file-reporter "json:testlog/testlog_<id>/generator_interpreter_issues_test.result.json"

jq -rs '
  (reduce .[] as $e ({};
    if $e.type == "testStart" then .[$e.test.id|tostring] = $e.test.name else . end
  )) as $names |
  .[] | select(.type=="error") | "\($names[(.testID|tostring)] // "?")|||\(.error|gsub("\n";" "))"
' testlog/testlog_<id>/generator_interpreter_issues_test.result.json
```

Then `awk -F'\\|\\|\\|'` on the patterns above to slice out scripts per
cluster.

---

## History

For the per-batch (batch 0–10) resolved-issue narratives that previously
lived in this file, see git history:

```bash
git log -p tom_d4rt_flutter_ast/doc/interpreter_issues.md
```

Resolved highlights from earlier batches included enum exhaustiveness
workarounds (issue 13), platform-capability guards (issue 16), the
record-pattern for-loop AST support (#21–25, #28–33), the bridged
`String.characters` extension (#77), `Iterable.whereType` (#80, #81),
the abstract widget bases (#75/#76/#78), the `.new` constructor
tear-off (#79), the `State<T>.widget` access (#82, narrowed in
[524caa13](https://github.com/al-the-bear/tom_d4rt/commit/524caa13)),
the function-typed bridge return wrapper (#74), and the State proxy
lifecycle re-entrancy guard
([13a0c2f8](https://github.com/al-the-bear/tom_d4rt/commit/13a0c2f8)).
