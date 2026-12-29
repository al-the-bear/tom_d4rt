# Interpreter & Generator — Verified Open Issues

**Quest:** d4rt
**Created:** 2026-06-04
**Status:** Triage — every entry below was re-verified against the current
`tom_ai/d4rt` source + commit history (HEAD `2e38dd0b`). Items fixed in the
meantime are **excluded** (listed in §1 for traceability).

**2026-08-04 re-verification:** the corpus was run again against both runtimes.
The red set is now **A.2, A.3, A.5, C.1 (U3 + U5)** — identical on both, as in
June. **B.1, B.5 and B.9 no longer reproduce** and moved to §1; each of their
reproduction scripts was re-read first to confirm it still exercises the defect
(B.5 and B.9 throw explicitly when reproduced), so the green result reflects an
interpreter fix rather than a neutered script.

**2026-06-04 re-verification:** the `open_issues/` reproduction corpus was run
against **both** runtimes — source-direct (`tom_d4rt`, via `tom_d4rt_flutter`)
and analyzer-free AST (`tom_d4rt_ast`, via `tom_d4rt_flutter_ast`). The two
runtimes agreed exactly. **9 entries fully removed** (A.8, B.2, B.3, B.4, B.6,
B.7, B.8, B.10, C.2) — their documented defect no longer reproduces on either
runtime; they are recorded in §1 and their numbering is **not** reused.
**2 entries narrowed** (C.5, C.6) — the verified-fixed sub-parts (C.5
`semanticsBuilder`/idx 310, C.6 `EagerGestureRecognizer.new`/idx 77·79·329) are
recorded in §1, but each entry **stays open** for the still-uncovered sub-parts.
The still-open reproductions are A.2, A.3, A.5, C.1 (plus
the narrowed C.5/C.6 remainders). **A.6 no longer reproduces** — the inline PNG
literals were malformed, not a bridge bug; corrected to valid PNGs + the live
ImageIcon case flipped back to `MemoryImage` (see A.6 below). A.7 still reproduces but is non-fatal (cosmetic), so it is not assertable
as a build failure. **A.4
(`vector_math_64` import) no longer reproduces** — the opt-in `vector_math_64`
module shipped (19 bridged classes on both twins); only its integration +
serial base-test gate remains (see A.4 below).

The three source logs (`generator_issues.md`, `interpreter_issues.md`,
`interpreter_unfixable.md`) were **not kept up to date** — their in-doc status
tags (`[WEDGE — Open]`, `Plan E2 (open)`, "deferred, feature-scale") predate the
fixes that have since landed. This document is the reconciled, evidence-checked
view.

Numbering: **A.x** genuinely unfixable (→ add to
`interpreter_limits_and_workarounds.md`), **B.x** interpreter-fixable,
**C.x** generator-fixable.

## Status register

DERIVED FROM THE `###` headings and the `**Repro:**` lines below — do not edit
these numbers or lists by hand. `test/sce159_open_issues_doc_test.dart`
recomputes them from the entries and fails when this block disagrees, the same
arrangement `interpreter_issues.md` uses for its header table and for the same
reason: a summary that can drift from its entries is worse than no summary,
because it is believed.

| state | count |
| --- | ---: |
| entries (`###` headings) | 16 |
| open | 13 |
| marked resolved (✅) | 3 |

**Still reproducing (the red set): A.2, A.3, A.5, C.1** — these are the entries
whose reproduction in `test/interpreter_generator_open_issues_test.dart` is
expected to FAIL, and does. Measured 2026-09-23 against `tom_d4rt_ast` 0.65.0,
the interpreter the twins actually resolve: the suite reports 15 passed
/ 9 skipped / 5 failed, and the five are A.2, A.3, A.5, C.1 — C.1 twice, once
per subclass target.

**Open entries whose reproduction is GREEN: A.4, C.5, C.6.** This is not
drift and each entry says why on its own `**Repro:**` line — A.4's defect is
fixed and only its integration gate keeps it open; C.5 and C.6 have a repro for
the sub-part that was verified fixed and none for the remainder they stay open
for. Recorded rather than left to be rediscovered: a green test under an open
entry is exactly what looks like a stale document to the next reader.

Every open entry carries a `**Blast radius:**` statement of what the defect can
REACH, rather than a count of how many consumers currently trip over it. Counts
belong under `**Measured:**` with the run that produced them. That convention is
defined in `interpreter_issues.md` § `Writing a cluster entry` and is enforced
here by the same rule its ISSUES-4/5 apply there.

---

## 1. Excluded — verified FIXED since the logs were written

Do not re-file these; evidence in parentheses.

| Was claimed open | Real status | Evidence |
| --- | --- | --- |
| Plan E2 — null-receiver BuildContext on `dependOnInheritedWidgetOfExactType` | **FIXED** (interpreter) | `920032c7` (C14: `nativeStateProxy` getter fallback) + `80c5d1d4`; regression tests `_plan_e2_static_in_closure_test.dart` |
| U10 / E12 — `_InterpretedDiagnosticableTreeMixin` adapter proxy | **FIXED** | `3a068fd8`; registered `d4rt_runtime_registrations.dart:597`, proxy `:4860`. Doc "deferred, feature-scale" is stale |
| L1 — `ChangeNotifier`/`Listenable` subtype crossing | **FIXED** | `registerInterfaceProxy` at `:554`/`:563` |
| Object() default-constructor bridge | **FIXED** (generator) | GEN-042, `element_mode_extractor.dart:1029-1037` |
| int→double constructor-factory coercion | **FIXED** (generator) | GEN-075, `relaxer_generator.dart` `_coerceToV` (`:630`), `48e56052` |
| `Iterable.whereType` lookup + `String.characters` | **FIXED** (runtime stdlib) | `66ad44a8`; `list.dart:221`, `registration.dart:296` (note: `whereType<T>` resolves but the `<T>` filter is erased — see A.2) |
| InterpretedInstance→Widget: `StatelessWidget`/`StatefulWidget` core | **FIXED** | `registerInterfaceProxy('StatelessWidget')` `:292`, `('StatefulWidget')` `:305` |
| Inherited `State.widget` / `setState` exposure | **FIXED** (runtime) | `registerSupplementaryMethod('State','widget')` `:2023`, `('setState')` `:2047`; `StateUserBridge`; generator `c092d361` (GEN-112) |
| WEDGE W1–W5 (context_action, default_text_editing_shortcuts, live_text_input_status, lock_state, animated_switcher) — as *interpreter* bugs | **FIXED as scripts** — de-skipped, pass in isolation | Cluster R `interpreter_unfixable.md:167-194`; de-skip commits `056743e7`, `89997a53`, relocated to `timeout_tests_test.dart:488-504`. The *transport-cascade* residue is A.1 |
| [META] watchdog / per-test process restart | **DEFERRED, not a bug** | `50bfc8a8` formally defers; rendered moot once W1–W5 proved isolation-clean |
| A.8 — private SDK view `_ByteDataView.lengthInBytes` unreachable | **NO LONGER REPRODUCES** (runtime) | 2026-06-04 both runtimes; `ByteData.view(...).lengthInBytes` resolves via the public `ByteData` static type. Repro `open_issues/a8_private_view_type_unreachable_test.dart` |
| B.2 — C-style `for(;;)` shares one loop variable across closures | **FIXED** (interpreter) | 2026-06-04 both runtimes; closures now capture per-iteration values (`[0, 1, 2]`). Repro `open_issues/b2_cstyle_for_closure_capture_test.dart` |
| B.3 — `runtimeType.toString()` on interpreted classes | **FIXED** (interpreter) | 2026-06-04 both runtimes; yields the declared class name. Repro `open_issues/b3_runtimetype_tostring_test.dart` |
| B.4 — `const`-shaped constructor bypasses static-method registration | **FIXED** (interpreter) | 2026-06-04 both runtimes; `const Stream<int>.empty()` constructs. Repro `open_issues/b4_const_stream_empty_static_bypass_test.dart` |
| B.6 — `switch` over a `BridgedEnum` falls through to null | **FIXED** (interpreter) | 2026-06-04 both runtimes; bridged-enum cases match. Repro `open_issues/b6_switch_over_bridged_enum_test.dart` |
| B.7 — `_ConstMap` (`const {}`) missing from Map bridge `nativeNames` | **FIXED** (interpreter/stdlib) | 2026-06-04 both runtimes; const-map member access works. Repro `open_issues/b7_const_map_native_name_test.dart` |
| B.8 — spurious `!` null-check error on nullable static getters | **FIXED** (interpreter) | 2026-06-04 both runtimes; `!` on a static getter no longer raises. Repro `open_issues/b8_null_assert_on_static_getter_test.dart` |
| B.10 — private script class with a parameterized unnamed constructor | **FIXED** (interpreter) | 2026-06-04 both runtimes; parameterized unnamed ctor on a private interpreted class instantiates. Repro `open_issues/b10_private_class_parameterized_ctor_test.dart` |
| C.2 — proxies emitted with `<dynamic>` type args | **FIXED** (generator) | 2026-06-04 both runtimes; `LeafRenderObjectWidget` subclass crosses to native. Repro `open_issues/c2_typed_proxy_emission_test.dart` |
| C.5 (partial) — nullable callback param coercion (`semanticsBuilder`, idx 310) | **FIXED** (generator) | 2026-06-04 both runtimes; nullable function-typed param crosses the bridge. Repro `open_issues/c5_nullable_callback_param_coercion_test.dart`. **C.5 stays open** for the generic-`T` callback signature + `VoidCallback?` (idx 290) parts, which are not yet covered by a repro |
| C.6 (partial) — static constructor tearoff (`EagerGestureRecognizer.new`, idx 77/79/329) | **FIXED** (generator) | 2026-06-04 both runtimes; static constructor tearoff resolves. Repro `open_issues/c6_eager_gesture_recognizer_tearoff_test.dart`. **C.6 stays open** for `Key.label` (idx 14) and `ByteData` symbol resolution (idx 279), not yet covered by a repro |
| B.1 — redirecting factory `factory X() = Y` not implemented (R1) | **FIXED** (interpreter) | 2026-08-04 both runtimes; `factory _Shape() = _Circle` resolves and the redirected class instantiates. Repro `open_issues/b1_redirecting_factory_test.dart` |
| B.5 — bridge-wrapped exceptions escape typed `on` / bare `catch` (U13, U24) | **FIXED** (interpreter) | 2026-08-04 both runtimes; the native `FormatException` from `int.parse` is matched by a typed `on FormatException` clause. Repro `open_issues/b5_bridge_wrapped_exception_typed_catch_test.dart` |
| B.9 — static-field write from a sibling static method not persisting | **FIXED** (interpreter) | 2026-08-04 both runtimes; two `bump()` calls leave the static slot at 2. Repro `open_issues/b9_static_field_write_sibling_method_test.dart` |

---

## 2. A — Genuinely unfixable limitations (→ limits doc)

These cannot be fixed in the interpreter or generator; each needs a curated
entry in `interpreter_limits_and_workarounds.md` with the explanation + workaround
below.

### A.1 — Test-app HTTP transport wedge cascade (W1–W5)

**Blast radius:** Every multi-script run against a long-lived companion app, on both twins — the wedge lives in the shared HTTP transport, so any suite keeping one app alive long enough can hit it whatever scripts it runs. No interpreted program is affected: a script that wedges a suite runs clean in a fresh process.

**Repro:** none — the reproduction suite skips it: the wedge needs ~13 minutes of accumulated process state and cannot be asserted as a single build.

**Symptom:** Running certain scripts in-sequence against the long-lived test app
wedges a later `/clear` or `/build` (HttpException / hang); each script passes
cleanly in a fresh process.
**Root cause:** Not an interpreter or generator defect. The driver app uses a
single shared local HTTP server; after the process has been alive long enough
(W4: ~13 min) and accumulated framework/native state, the transport layer
stalls. `frameworkErrors=0` for every W-script in isolation (Cluster R table).
**Why unfixable here:** the cascade lives in the test harness/transport, below
the interpreter; the proper fix (a per-test watchdog / process restart) is
multi-day test-infra work that was formally deferred (`50bfc8a8`) and is moot for
correctness — the scripts themselves are clean.
**Workaround:** run wedge-prone scripts in isolation or with a `waitBeforeClear`
buffer; never run multiple `flutter test` invocations in parallel in this
package (already a standing quest rule).

### A.2 — Generic type-argument erasure at the d4rt→native bridge boundary

**Blast radius:** Every script depending on a type argument surviving into native code, which is most of the Flutter ancestor-lookup surface — `findAncestorStateOfType`, `dependOnInheritedWidgetOfExactType`, `InheritedModel.inheritFrom`, `whereType`. Per-method interceptors cover the handful that mattered most; anything off that list silently sees `dynamic` rather than failing, so the reach is wider than the failures are.

**Repro:** `open_issues/a2_generic_typearg_erasure_test.dart` — **red**, which is the correct result while the entry is open (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).

**Symptom:** `findAncestorStateOfType<T>()`, `Iterable.whereType<T>()`,
`dependOnInheritedWidgetOfExactType<T>()` and similar lose `<T>` when they cross
into native code; the call resolves but `T` is treated as `dynamic`.
**Root cause:** Dart has **no runtime generic synthesis** — the interpreter
cannot reify a script's type argument into a real native `<T>`. The generated
bridge adapter therefore drops it. (E3, E7.)
**Why unfixable in general:** a native generic method keyed on the reified `T`
(e.g. `_inheritedElements[_Scope<T>]`) can never be satisfied from interpreted
code. Per-method interceptors (`registerBridgedMethodInterceptor` for
`Element.dependOn…`, `ThemeData.extension`, `InheritedModel.inheritFrom`,
`RadioGroup.maybeOf`) patch *specific* methods by walking ancestors and matching
on `klass.name`, but the general limit stands.
**Workaround:** don't rely on `<T>` across the boundary — pass values/controllers
down explicitly, filter/cast manually instead of `whereType<T>`.

### A.3 — Runtime mixin application & type-arg reification are impossible (proxy-explosion root)

**Blast radius:** Every script subclassing a bridged abstract or mixin base with a mixin set or type argument nobody pre-generated a proxy for. This is the root of the proxy explosion, so its reach is the whole hand-written proxy table plus every combination not yet in it; C.1 reduces how many must be written by hand and cannot reduce how many must exist.

**Repro:** `open_issues/a3_runtime_mixin_application_test.dart` — **red**, correct while open (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).

**Symptom:** A script `extends RenderBox with ContainerRenderObjectMixin`, or
`extends CustomClipper<Path>`, needs a *distinct* native proxy per mixin-set and
per type argument (`_InterpretedRenderBoxContainer`,
`_InterpretedCustomClipperPath`, …).
**Root cause:** Dart cannot add a mixin to a class at runtime, and cannot
construct a generic type from a runtime type name. So one native proxy class must
be pre-written/pre-generated per `{mixin set}` × `{type arg}` combination.
**Why unfixable:** this is a language limitation; the *number* of proxies can be
reduced by generation (see C.1), but the need for concrete-per-variant classes
cannot be eliminated.
**Workaround:** provide a concrete proxy variant per used mixin-set / type arg
(today hand-written in `d4rt_runtime_registrations.dart`; see
`../../tom_d4rt/doc/manual_bridge_interventions.md` §3 for the automation path).

### A.4 — `vector_math_64` types — opt-in module shipped (generation done; integration/base-test gate pending)

**Blast radius:** No interpreted program — the module ships and its bridged classes are live on both twins. What remains open is the integration and serial base-test gate, so the reach is the release process rather than any script, which is also why its reproduction is green.

**Repro:** `open_issues/a4_vector_math_64_unreachable_test.dart` — **green**, and that is correct rather than drift: the defect is fixed and only the integration gate keeps this entry open (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).

**Symptom (historical):** `import 'package:vector_math/vector_math_64.dart';` was
unresolvable; only `Matrix4` (re-exported by Flutter) was bridged. (U6, U21.)
**Resolution (generation/config side — done).** The opt-in `vector_math_64`
module is now in `buildkit.yaml`
(`barrelImport: package:vector_math/vector_math_64.dart` →
`lib/src/bridges/vector_math_bridges.b.dart`), bridging **19 classes** (Aabb2,
Aabb3, Colors, Frustum, IntersectionResult, Matrix2, Matrix3, Matrix4, Obb3,
Plane, Quad, Quaternion, Ray, Sphere, Triangle, Vector, Vector2, Vector3,
Vector4) on **both twins**. Scripts can now
`import 'package:vector_math/vector_math_64.dart'` and compute matrix·vector
products directly. `Matrix4` is intentionally re-registered here even though the
Flutter painting barrel also re-exports it (`show Matrix4`): a script importing
`vector_math_64` directly expects `Matrix4` to resolve from that library. The
duplicate is harmless — `Environment.defineBridge` is keyed by simple name and is
last-write-wins (warns, never throws), and both definitions wrap the same native
`vector_math` `Matrix4`.
**Remaining tail (deferred):** integration-test the executed matrix·vector path on
both runtimes + the serial flutter base-test gate (shared HTTP companion app)
while recording the bridge-size delta. Until that gate runs, the script-side
fallback (drop the import; use `Matrix4.storage` / indexable accessors) remains
safe but is no longer mandatory.

### A.5 — `@Deprecated` SDK symbols absent from the bridge surface — per-symbol allowlist shipped (regen/integration gate pending)

**Blast radius:** Any script naming an SDK symbol Flutter has deprecated. The allowlist is per-symbol, so the reach grows with every Flutter release that deprecates something a script uses, and an unlisted symbol is absent rather than warned about.

**Repro:** `open_issues/a5_deprecated_symbol_absent_test.dart` — **red**, correct while open (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).

**Symptom:** deprecated Flutter/Dart symbols are "undefined" in scripts. (U12.)
**Root cause:** `ElementModeExtractor.generateDeprecatedElements = false` skips
every `@Deprecated` element by default, to keep the bridge aligned with the
non-deprecated API.
**Resolution (generator core — done).** The all-or-nothing boolean now has a
fine-grained companion: `ModuleConfig.deprecatedAllowlist` (a per-module list of
simple symbol names → `PackageInfo` union → `BridgeGenerator.deprecatedAllowlist`
→ `ElementModeExtractor._isDeprecatedExcluded`). A module can opt **one**
deprecated top-level symbol back in without flipping the whole module to
`generateDeprecatedElements: true`. Empty default ⇒ byte-identical to the
historical policy. Unit tests `G-DEP-1..4` (incl. the content-identical default)
are green; the knob is documented in
`tom_d4rt_generator/doc/deprecated_allowlist.md`. Granularity is top-level
simple-name only — a deprecated *member* on a live class still needs a
`@D4rtUserBridge` override.
**Remaining tail (deferred):** the byte-identical both-twin regen + the
end-to-end integration of one allowlisted deprecated symbol under the serial
flutter base-test gate.
**Workaround (until a symbol is allowlisted):** declare a local stand-in, or swap
to the modern symbol name.

### A.6 — `MemoryImage(Uint8List)` PNG codec rejection (U29) — ✅ RESOLVED (2026-06-07)

**Repro:** `open_issues/a6_memory_image_png_codec_test.dart` — skipped in the reproduction suite (non-fatal, not assertable as a build failure).

**Resolution:** never a bridge bug. The `image_icon_test.dart` `_png1x1White` /
`_png1x1Black` literals were **malformed PNGs** — the IDAT chunk carried an
invalid CRC and the white literal's zlib stream would not inflate — so "Codec
failed to produce an image" was the *correct* result for invalid input. The
bridge preserves `Uint8List` bytes by identity (proven by the
`memory_image_bytes_roundtrip` mirror tests in tom_d4rt / tom_d4rt_ast; §U29 in
`interpreter_unfixable.md`).
**Fix shipped:** regenerated both literals as genuinely valid 1×1 opaque PNGs
(IHDR/IDAT/IEND CRCs verified, IDAT inflates cleanly) and flipped the live
ImageIcon widgets from the `AssetImage(...)` workaround back to
`MemoryImage(<valid bytes>)`. Analyzer-clean.
**Remaining tail (blocked):** the gated corpus integration run (serial flutter
companion-app sweep) to confirm zero captured codec banners end-to-end.

### A.7 — Empty `Text('')` / per-char non-Latin `TextSpan` → NaN layout assertion

**Blast radius:** Cosmetic and bounded — a `NaN` banner from a zero-glyph paragraph or a per-character non-Latin span tree. No test fails and no value is wrong, but the banner appears in any run containing either shape, which is why it survives in runner output rather than in results.

**Repro:** `open_issues/a7_empty_text_nan_layout_test.dart` — skipped in the reproduction suite (non-fatal/cosmetic, not assertable as a build failure).

**Symptom:** non-fatal `Offset`/`Rect` `NaN` banner from an empty `Text` (U16) or
a per-character non-Latin `TextSpan` stream (U19).
**Root cause:** a text-layout edge in the bridged paragraph path; non-fatal
(tests pass) but the underlying bridge bug persists. The control test
`tom_d4rt_flutter/test/a7_empty_text_nan_control_test.dart` proves native
(non-interpreted) Flutter lays both cases out cleanly, so the NaN is a genuine
bridged-paragraph-path defect — the bridge feeds a `NaN` into an `Offset`
construction for a **zero-glyph** paragraph (U16) and into a `Rect`
construction for a **per-character non-Latin** span tree (U19).
**Why in the limits doc:** longstanding, cosmetic, no clean fix yet.
**Candidate fix (U16, shipped INERT):**
`@D4rtUserBridge('package:flutter/src/widgets/text.dart','Text')` in
`lib/src/d4rt_user_bridges/text_user_bridge.dart` normalizes an empty `data` to a
zero-width space so the paragraph always has a glyph to lay out. It is INERT
until the bridges are regenerated, and MUST be validated against a live render
before the script-side workarounds and banner-suppression are removed.
**U19 is not addressed** by a `Text`-level override (it
cannot reach a `RichText`/`TextSpan` tree); it needs `TextSpan`/`RichText`
normalization or a deeper bridged-paragraph trace.
The reproduction script named above
exercises both U16 (`Text('')`) and U19 (`Text.rich` per-char `'こんにちは'`).
**Workaround:** substitute a single space for empty `Text`; avoid per-character
non-Latin `TextSpan` construction.

---

## 3. B — Interpreter-fixable issues

Real interpreter-semantics gaps; fix in the interpreter and **mirror tom_d4rt ↔
tom_d4rt_ast** per the quest rule.

The three entries that were purely semantic gaps — B.1 (redirecting factory),
B.5 (typed catch across the bridge) and B.9 (static-field write from a sibling
static method) — no longer reproduce on either runtime and moved to §1 on
2026-08-04. What remains in this section is not the same kind of problem: B.11
and B.14 are timing/scheduling behaviours rather than evaluator bugs, and B.12
and B.13 already carry their resolution inline.

### B.11 — No app-startup / parser warmup (cold-start flakiness) (U25)

**Blast radius:** The first script after `setUpAll` in every suite on both twins, and only that one. The reach is per-run rather than per-script: the cost is flakiness under host load, not a defect any interpreted program can observe.

**Repro:** none — skipped in the reproduction suite: cold-start flakiness is non-deterministic.
The first script after `setUpAll` flakes under host load because the parser +
interpreter infrastructure cold-starts mid-test. The shipped reset API does not
warm anything. *Workaround:* re-run the first-after-setup script individually.
*Fix:* an interpreter warmup pass (or `/warmup` endpoint) that pre-builds the
parser and bridge infrastructure before the first real build.

### B.12 — Framework/runtime state accumulates across `/build` cycles; reset API is a no-op (U28) — ✅ FIXED (2026-06-05)

**Repro:** none — skipped in the reproduction suite; the entry carries its resolution inline.
Repeated `/build` cycles accumulated native-side state. The audit
(`interpreter_unfixable.md:7304-7326`) ranked the `D4._nativeToInterpreted`
**Expando** as the #1 genuine cross-build accumulator: its entries are weak, but
they are pinned by framework objects (Flutter Elements / RenderObjects /
animations) the embedder keeps alive across `/build` cycles, so they do NOT
self-clear the way the per-call-fresh `_values` environment map does. The shipped
`resetScriptDeclarations`/`resetScript` API walked only `_values` and never
touched the Expando — hence the no-op.

**Fix:** added `D4.resetNativeAccumulators()` (swaps in a fresh Expando — the only
way to bulk-drop entries, since Expando exposes no `clear()`/iterator — and zeroes
a new `D4.nativeRegistrationCount` instrumentation counter) and wired it into
`resetScriptDeclarations()` on both runtimes. The D4 static *registration* caches
(`_interfaceProxies`, `_genericConstructors`, `_typeCoercions`, …) are deliberately
**not** cleared — they are populated once at bridge finalization and must persist.
*Workaround retained:* `SendTestRunner.requestRecycle()` stays as the
belt-and-braces fallback.

- a. ✅ Added `D4.resetNativeAccumulators()` + `nativeRegistrationCount` getter in
  `tom_d4rt_ast/lib/src/runtime/generator/d4.dart`; **mirrored** in
  `tom_d4rt/lib/src/generator/d4.dart`. Wired into
  `D4rtRunner.resetScriptDeclarations()` (AST) and `D4rt.resetScriptDeclarations()`
  (VM); `tom_d4rt_exec` inherits it via its runner forward. Docstrings updated
  (the old "Expando is NOT touched" note replaced).
- b. ✅ **Unit/integration test (both runtimes):** N repeated build cycles without
  a reset grow the counter (the bug); with a reset between cycles the accumulator
  returns to baseline and previously-mapped keys read back `null` even while still
  reachable; the runner/facade reset API clears the native state too.
  `tom_d4rt_ast/test/runtime/native_accumulator_reset_test.dart` (6 cases) +
  `tom_d4rt/test/open_issues/b12_native_accumulator_reset_test.dart` (6 cases).
- c. ✅ **Base-test gate** both (tom_d4rt +1826/−1, tom_d4rt_ast +147, tom_d4rt_exec
  +2308/−1 — only the pre-existing `I-BUG-14a` "Won't Fix"). `requestRecycle()`
  kept; the `interpreter_unfixable.md` §U28 audit note updated. `dart analyze` clean on all touched files.

### B.13 — Interpreted-element dependent registrations not cleared on `/clear` (U30, latent) — ✅ ASSESSED / GUARDED

**Repro:** none — skipped in the reproduction suite; latent, and the entry carries its assessment inline.
Interpreted `InheritedElement` dependents leak across `/clear`; currently **no
observable failure** (the one reproducing script was rewritten, `da4b3234`), so
this is latent. `interpreter_unfixable.md` §U30 is **FULLY CLOSED** — the historical reproducer is
non-reproducible and the `'check that it really is our descendant'` entry was
**removed** from both test apps' `ignoredPatterns` (the removal is itself the
active guard: a returning cascade now surfaces in `_frameworkErrors` and fails
the flutter suite instead of being silenced). The concern lives **entirely in
the Flutter bridge layer** — the core interpreter has no element/dependent
tracking. *Workaround:* none needed today. *Fix (deferred):* track
interpreted-element lifecycle and clear interpreted-element dependent
registrations on `/clear` — stays deferred until the cascade resurfaces.

- a. ✅ **Keep-on-radar** — no code change until it resurfaces.
- b. ✅ **Guard added** — `test/b13_inherited_dependent_leak_test.dart` pins the
  suppression-removal (pure source-level check; fails if the descendant-check
  string is re-added as a live `ignoredPatterns` entry). A repro that fails when
  the leak itself returns stays deferred with the fix.

### B.14 — Interpreter starves the embedder's input/frame pump during long sync runs (cooperative yielding)

**Blast radius:** Every interpreted program doing sustained synchronous work — interpreted `paint`, `build`, and the non-Timer sync entry points. It starves the embedder itself rather than only the script: a pure-Dart key handler installed in the host `main()` is equally starved, so the reach is the whole application for as long as an interpreted frame is running.

**Repro:** none — skipped in the reproduction suite: interactive input starvation is not observable from a single build.

**Symptom:** Auto-ticker samples driven by `Timer.periodic` (snake, tron) ignore
keyboard input mid-game. Verified below the script: a pure-Dart
`HardwareKeyboard.instance.addHandler` installed in the host `main()` (never
through d4rt) is *also* starved during interpreted gameplay; every queued
`KeyEvent` flushes the instant `_ticker.cancel()` runs at game-over. Slowing the
tick (snake 250→600 ms, tron 110→180 ms) restores input but feels sluggish.

**Root cause:** `InterpreterVisitor` (and its `tom_d4rt_ast` mirror) is a
synchronous `GeneralizingAstVisitor`. Every sync entry point — Timer callbacks,
`KeyEvent` handlers, `paint`, `build` — runs straight through to completion with
**no yield**, so the Dart isolate's main loop never returns control to the
embedder to pump GTK/Wayland/NSRunLoop input or schedule frames. The existing
`AsyncSuspensionRequest`/`AsyncExecutionState` machinery
(`async_state.dart`, `callable.dart:1240`) only triggers inside script-declared
`async` functions; the sync `_callImpl` branch (`callable.dart:1287`) runs
`executeBlock` to completion.

**What has shipped (partial, does NOT close it):**

- `7011045a` — one `await Future.delayed(Duration.zero)` after each Timer
  callback. Didn't move the needle.
- `13528d0a` — multi-yield in the Timer bridge (`_yieldEventLoop`: 1 ms + 2×
  zero, `tom_d4rt/lib/src/stdlib/async/timer.dart:18`). Helps *between-tick*
  input on slower ticks but cannot help when a single tick's interpreted work
  exceeds a frame, and does nothing for non-Timer paths.

**Why still open:** the Timer-bridge yield only covers void Timer callbacks.
Three classes of work remain unyielded and are the real blockers:

1. **Interpreted `paint`/`build`** — the framework calls these *synchronously*
   (`RenderCustomPaint` finalizes the `PictureRecorder` via `endRecording()` the
   moment `paint` returns, so microtask-deferring the interpreted paint draws
   nothing — ruled out). `_InterpretedCustomPainter.paint`
   (`d4rt_runtime_registrations.dart:2826`) and `_InterpretedState.build` cannot
   be async-wrapped.
2. **Non-void bridged callbacks** (`Widget Function(BuildContext)` builders,
   `bool shouldRepaint`, `int compareTo`) — async-wrapping changes the return
   type to `Future`, which the framework can't consume.
3. **Recursive interpreted game logic** longer than one frame.

**Fix direction (interpreter, large):** make the visitor *resumable* — an
op-count or wall-clock budget that suspends the sync visitor at node boundaries
and returns control to the event loop, reusing/extending `AsyncExecutionState`
to capture the next AST node + loop/try stacks. This is the only fix that covers
paint/build/non-void/recursive cases. It is a multi-week refactor (every
control-flow node needs resumption logic; the bridged-call layer must save the
visitor stack at each sync boundary) and must be guarded by the full regression
suite. Do **not** async-fy the entire visitor (option 5.4) — the per-node
microtask overhead would measurably slow CLI/build scripting, the main d4rt use
case.

**Partial generator mitigation (switch on in both twins):** the bridge
generator wraps *every void* bridged callback in an `async` closure that ends
with `await Future<void>.value();` (`voidCallbackYieldStatement`, a microtask)
— emitters `_voidCallbackClosure` and the void branch of the function wrapper
in `tom_d4rt_generator/lib/src/bridge_generator.dart`, and
`_rc2GenerateFunctionWrapper` in `relaxer_generator.dart`. The choke point
`D4.callInterpreterCallback` (`tom_d4rt/lib/src/generator/d4.dart`) returns
`Object?`, so the wrapper is where the closure turns `async`: the native caller
gets a `Future` back as soon as the interpreted callback has run, and an
exception the script throws lands in that `Future`. Native APIs accepting
`void Function(...)` accept `Future<void> Function(...)` too. The trailing
statement only completes the closure; it is no timer, because a timer stays
pending when a widget test disposes its tree right after such a callback.
Covers KeyEvent/gesture/`onChanged`/listener callbacks but **not** the three
blockers above.

- **Switch:** `yieldVoidCallbacks` (default off), plumbed through
  `BridgeConfig` and pinned by `tom_d4rt_generator/test/yield_void_callbacks_test.dart`
  (G-B14-1…5, G-CBT1-1). Off ⇒ byte-identical historical synchronous wrappers;
  on ⇒ void wrappers become `async` and end with the microtask, non-void
  wrappers untouched.
- **Config:** `yieldVoidCallbacks: true` under `d4rtgen:` in **both**
  `tom_d4rt_flutter/buildkit.yaml` and `tom_d4rt_flutter_ast/buildkit.yaml`;
  the relaxer callbacks and the module bridges' callbacks both carry it.
- **No hand-written proxy yield-edits:** neither twin's non-generated `lib/`
  nor `flutter_proxies.b.dart` holds a `Future.delayed`/`async`-yield edit.
- **Open check:** the snake/tron keyboard-not-starved check on a live window.

**Workaround in use:** widen the tick interval until the embedder gets idle time
between firings (stopgap, not a fix; e.g. tron `_tickRate = 250 ms`). Narrowing
the tick back to verify input is no longer starved is part of the gated tail.

---

## 4. C — Generator-fixable issues

Bridge-generator gaps. Several are *functionally* worked around today by
hand-written runtime registrations (see
`../../tom_d4rt/doc/manual_bridge_interventions.md`); they
remain open as **generator** work because the generator cannot yet emit the fix
automatically.

### C.1 — Auto-synthesize interface proxies for unregistered script-subclassable abstract/mixin bases

**Blast radius:** Every script subclassing one of the bridged abstract or mixin bases with no registered proxy — `Curve`, `NotchedShape`, `FloatingActionButtonLocation`, `Enum`, `RouteAware`, `HitTestTarget` today, and any base added tomorrow. The set is open-ended by construction: a base gains a proxy only when somebody writes one, so the reach grows with the bridge surface instead of shrinking.

**Repro:** `open_issues/c1_curve_subclass_proxy_test.dart` and `open_issues/c1_notched_shape_subclass_proxy_test.dart` — both **red**, correct while open (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).
**Open targets** (no proxy registered, so script subclasses still fail to cross
to native): `Curve` (U3), `NotchedShape` / `FloatingActionButtonLocation` (U5),
`Enum` (U8), `RouteAware` (U9), `HitTestTarget` (U11) and `GestureArenaMember`
(05b_addtest_base7). `AnimatedWidget`, `InheritedNotifier` and
`ImplicitlyAnimatedWidget` (with its `AnimatedWidgetBaseState`) have
hand-written proxies in `lib/src/d4rt_runtime_registrations.dart` (cluster
GEN-138 in `interpreter_issues.md`, fixed). ~36 proxies exist, all
hand-written one-per-type. *Fix:* generator auto-emits an interface proxy for any
script-defined subclass of a bridged abstract/mixin (the templatable majority;
the non-templatable residue is A.3). See the automated-interface-proxy entry in
`../../tom_d4rt/doc/manual_bridge_interventions.md` §3.

### C.3 — Non-wrappable arithmetic defaults on positional native ctors (U2)

**Blast radius:** Any bridged constructor carrying a positional default that contains an operator. Narrow in count and awkward in shape — the generated default throws at the call site, so every caller must supply all preceding positionals explicitly even when it wants the default.

**Repro:** none — skipped in the reproduction suite: it needs a specific bridged constructor with an operator-bearing positional default.
`BridgeGenerator._wrapDefaultValue` returns null for any default containing an
operator (`math.pi * 2`), emitting a throwing `getRequiredArgTodoDefault`.
*Workaround:* at every call site supply all preceding positionals with literal
defaults. *Fix:* evaluate/emit operator-bearing constant default expressions.

### C.4 — `getNamedArgWithDefault<T?>` collapses explicit `null` vs absent (G1)

**Blast radius:** Every bridged call passing an explicit `null` to a parameter that has a bridge default. Silent rather than loud: the `null` is replaced by the default, so the script observes a wrong value instead of an error, which is what makes the reach impossible to bound from the failures alone.

**Repro:** none — skipped in the reproduction suite: it needs a specific bridged parameter with a default to distinguish absent from explicit-null.
The helper guards on `!named.containsKey(p) || named[p] == null`, conflating
"argument absent" with "argument present-but-null", so an explicit `null` gets
overwritten by the bridge default. *Workaround:* avoid passing explicit `null`.
*Fix:* distinguish absence from explicit-null in the generated default guard.

### C.5 — Generic-`T` callback signature (Gap 7 residue)

**Blast radius:** Callback parameters whose signature mentions a class-level `T`, of which `BasicMessageChannel<T>.setMessageHandler` is the live case, worked around today by a hand-written user bridge. Bounded to generic-carrying callbacks rather than callbacks generally, since the arity-preserving and `Future`-returning cases are fixed.

**Repro:** `open_issues/c5_nullable_callback_param_coercion_test.dart` — **green**, and correct rather than drift: it covers the `semanticsBuilder` sub-part that was verified fixed. The open remainder (class-generic `T`, `VoidCallback?` idx 290) has no reproduction (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).
`Future<X>` callback-return wrapping is fixed (`239cf773`) and arity-preserving
param closures work, but class-generic-`T` callback signatures
(`BasicMessageChannel<T>.setMessageHandler`) are only worked around by a
hand-written user bridge. *Fix:* generate callback adapters that preserve the
class-level `T`. (The nullable `semanticsBuilder` param-coercion sub-part — idx
310 — was verified fixed 2026-06-04, see §1; the `VoidCallback?` idx 290
sub-part is not yet covered by a repro.)

### C.6 — Missing member / static exposure (Gap 8 residue)

**Blast radius:** Two named members — `Key.label` and `ByteData` symbol resolution — and whatever shares their exposure gap. The reach is a lookup failure at the point of use, so it is loud and bounded: a script either names the member or it does not.

**Repro:** `open_issues/c6_eager_gesture_recognizer_tearoff_test.dart` — **green**, and correct rather than drift: it covers the tearoff sub-part that was verified fixed. The open remainder (`Key.label`, `ByteData` symbol resolution) has no reproduction (measured 2026-09-23, `tom_d4rt_ast` 0.65.0).
Still undefined: `Key.label` (idx 14), `ByteData` symbol resolution (idx 279).
*Fix:* expose the missing members in the bridge.
(`_ByteDataView.lengthInBytes` was A.8 — now non-reproducing, see §1.
`EagerGestureRecognizer.new` static-constructor tearoff — idx 77/79/329 — was
verified fixed 2026-06-04, see §1.)

---

## 5. Follow-up housekeeping (not an issue, but worth doing)

The three source logs still carry stale status tags that produced the original
"all open" miscount. When convenient, re-tag in place:

- `interpreter_issues.md` lines 2931, 3029, 3089, 3128, 3142, 3196, 3235 →
  point W1–W5 at Cluster R, Plan E2 at `920032c7`/`80c5d1d4`, META at `50bfc8a8`.
- `interpreter_unfixable.md` U10/E12 → mark the DiagnosticableTreeMixin proxy
  FIXED (`3a068fd8`), correct the "✅" headers on U28 (no-op reset) and
  U29/U30 (suppression/rewrite, not the named deep fix).
