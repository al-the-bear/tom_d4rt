# Changelog

## 3.0.11

### Changed — source comments name the documents their `§` references cite

Comments only, no code change: every `§` reference in the shipped sources
names the document it indexes (`interpreter_unfixable.md` for the `U`
entries), and references to plans or analyses that are not in the
repository say what they mean instead (`buildkit :check` rule
`docs.section-refs`).

## 3.0.10

### Fixed — a script's tween constructor reaches the framework's `TweenVisitor` as a `TweenConstructor`

Requires tom_d4rt 1.298.8 / tom_d4rt_ast 0.279.7, where a script closure
passed to a native function value is wrapped with the parameter's function
type. The `ImplicitlyAnimatedWidget` state passes the framework's
`TweenVisitor` straight to a script's `forEachTween`; the runtime
registrations register `Tween<dynamic>` as a callback return type
(`D4.registerCallbackReturnType`), so the closure the script passes back
is a `(dynamic) => Tween<dynamic>`.

## 3.0.9

### Fixed — a native function value has its Dart function type (GEN-144)

Requires tom_d4rt 1.298.7 / tom_d4rt_ast 0.279.6. A closure a bridged API
returns (`Feedback.wrapForTap`) passes `is GestureTapCallback`, a tear-off
such as `Comparable.compare` passes `is int Function(Comparable,
Comparable)`, and a script parameter typed with a function typedef accepts
a native function value (the framework's `TweenVisitor` reaches a script's
`forEachTween`). The `ImplicitlyAnimatedWidget` state still adapts the tween
constructor closure a script passes back to that visitor.

## 3.0.8

### Fixed — an omitted optional `dynamic` parameter reaches native code as null (GEN-142)

The bridges are regenerated with tom_d4rt_generator 1.86.4. An optional
`dynamic` parameter without a default is read as optional:
`PlatformViewsService.initAndroidView(...)` and the other `init*View` methods
accept a call without `creationParams` instead of failing with `Parameter
"creationParams" has non-wrappable default`. `AndroidView`, `UiKitView`,
`AppKitView` (`creationParams`), `MetaData`, `RenderMetaData` (`metaData`)
and `PlatformException` (`details`) take an explicit `null` too. Requires
tom_d4rt_generator 1.86.4.

## 3.0.7

### Fixed — a generic constructor accepts an omitted defaulted callback (GEN-141)

The bridges are regenerated with tom_d4rt_generator 1.86.3. A generic
constructor called with a type argument no longer passes a defaulted function
parameter the script left out: `TreeSliver<String>(tree: ...)` keeps its
default `treeNodeBuilder`, `treeRowExtentBuilder` and `semanticIndexCallback`
instead of failing with `Expected a callable function, got null`; the same for
`PageRouteBuilder<T>.transitionsBuilder`,
`RestorableRouteFuture<T>.navigatorFinder` and the `onPopInvoked` of
`MaterialPage<T>` and `CupertinoPage<T>`. Requires tom_d4rt_generator 1.86.3.

## 3.0.6

### Fixed — a script callback returning an int to a `double` callback parameter (GEN-140)

The bridges are regenerated with tom_d4rt_generator 1.86.2. A native
parameter typed as a function returning `double` / `double?` now takes a
script closure that returns an int literal, as Dart reads it: the result is
widened to a double instead of failing with `type 'int' is not a subtype of
type 'double' in type cast`. Among them
`RenderSliverVariedExtentList.itemExtentBuilder` (`(index, dimensions) =>
50`) and the `getChildBaseline` callback of
`RenderParagraph.layoutInlineChildren`; 30 adapters in all. Requires
tom_d4rt_generator 1.86.2.

## 3.0.5

### Fixed — an inherited `T?` setter of a bridged class accepts `null` (GEN-139)

The bridges are regenerated with tom_d4rt_generator 1.86.1, which keeps the
`?` of an inherited member declared `T?` when the class fixes `T`. A script
can clear a render object's child (`render.child = null` on
`RenderMergeSemantics`, `RenderSliverPadding` and every other
`RenderObjectWithChildMixin` user), a parent data's `nextSibling` /
`previousSibling`, a clip render object's `clipper`, and the other inherited
`T?` setters; their signatures show the `?`. Requires tom_d4rt_generator
1.86.1.

## 3.0.4

### Fixed — a script extends `AnimatedWidget`, `InheritedNotifier` and `ImplicitlyAnimatedWidget` (GEN-138)

A script class extending one of these abstract widget bases failed at its
`super(...)` call: `Bridged superclass 'AnimatedWidget' does not have a
constructor named ''`. Each now has an interface proxy in the runtime
registrations, built from the arguments the script passes to `super(...)`
(`listenable`, `notifier` and `child`, `duration` / `curve` / `onEnd`), and
kept as the instance's native object so the members it inherits
(`listenable`, `notifier`, `duration`) answer in the script. The framework
calls the script's `build`; an `ImplicitlyAnimatedWidget` subclass's
`AnimatedWidgetBaseState` runs the script's `forEachTween` and `build` and
animates to each new target. `dependOnInheritedWidgetOfExactType` and
`InheritedModel.inheritFrom` find a script `InheritedNotifier` subclass by
its class. `InheritedWidget`, `InheritedModel` and `ParentDataWidget`
subclasses already worked. Covered by
`test/gen138_abstract_widget_bases_test.dart`.

## 3.0.3

### Fixed — a bridged `remove*(callback)` removes what `add*` registered (GEN-136)

The bridges are regenerated with tom_d4rt_generator 1.86.0 and
`stableCallbackWrappers: true`: every callback adapter goes through
`D4.stableCallback`, which hands the same native wrapper for the same script
function and callback type. `removeListener`, `PointerRouter.removeRoute`
and the other `remove*` APIs now find the closure `add*` registered; before,
`removeListener` leaked silently and `removeRoute` failed its assertion.
Requires tom_d4rt_ast 0.279.0.

## 3.0.2

### Fixed — a script RouterDelegate's route reaches the Router

The hand-written proxy behind a script subclass of `RouterDelegate`
forwarded `setNewRoutePath`, `popRoute`, `build` and the listener methods,
but not the overridable `currentConfiguration`, `setInitialRoutePath` and
`setRestoredRoutePath`: natively the Router read `currentConfiguration` as
null and the framework defaults ran in place of the script's initial and
restored route handling. The proxy now runs a script override of each and
falls back to the framework default otherwise.
`test/addtestext32_router_delegate_proxy_forwarding_test.dart` checks a
script delegate in both twins.

### Fixed — a script delegate's or clipper's value reaches native code

The hand-written proxies behind script subclasses of
`SingleChildLayoutDelegate` (`getSize`, `getConstraintsForChild`,
`getPositionForChild`), `CustomClipper` (`getClip`, all four typed variants)
and `RenderAligningShiftedBox` (`computeDryLayout`) took the script's result
only when it already was the native type. `tom_d4rt` hands a value the script
built (`const Size(100, 60)`) back as a `BridgedInstance`, so the proxy fell
back to the framework default without a word: the box took
`constraints.biggest`, the child sat at `Offset.zero`, the clip covered the
whole box. The result is now unwrapped with `D4.unwrapInterpreterValue` first.
`test/addtestext5_proxy_value_unwrap_test.dart` checks a script delegate and
clipper in both twins.

## 3.0.1

### Fixed — a bridged void callback leaves no timer pending (tom_d4rt_generator 1.85.0)

The bridges are regenerated by tom_d4rt_generator 1.85.0 (dev dependency
`^1.85.0`). A void bridged callback is still an `async` closure, which hands
its `Future` back to the native caller as soon as the interpreted callback has
run; it now ends with `await Future<void>.value();` instead of a 1 ms
`Future.delayed`. That timer was still pending when a widget test disposed its
tree right after such a callback (a `FocusNode` listener, `Dismissible`'s
`onResize`), and flutter_test failed the test.
`test/cbtimer1_bridged_callback_no_pending_timer_test.dart` pumps a bridged
`FocusNode` listener and checks every committed bridge.

## 3.0.0

### Breaking — Material and Cupertino come from material_ui / cupertino_ui

Flutter 3.50 moved the Material and Cupertino libraries into the standalone
packages `package:material_ui` and `package:cupertino_ui` and deprecated the
in-SDK `package:flutter/material.dart` / `cupertino.dart`. Their types are
distinct types: an in-SDK `ThemeData` is not a material_ui `ThemeData`.

- **The bridges are generated from `package:material_ui` and
  `package:cupertino_ui`**, not from the in-SDK libraries: 537 Material and 207
  Cupertino classes (405 and 89 before), among them the Material 3 additions
  and the localization classes; 22 generated files, the relaxer's generic
  constructor factories in four parts. Tested with material_ui 1.14.0 and
  cupertino_ui 1.1.8; the package depends on `material_ui: ^1.14.0`,
  `cupertino_ui: ^1.1.8` and `intl: ^0.20.2` (the bridges import its date and
  number symbols and `DateFormat`).
- **The host app builds its UI from material_ui / cupertino_ui.** The widgets a
  script creates are material_ui widgets and look up material_ui ancestors: under
  an in-SDK `MaterialApp`, `Scaffold` or `Material` they fail with `No
  MaterialLocalizations found` or `No Material widget found`. Import
  `package:material_ui/material_ui.dart` (and `package:cupertino_ui/cupertino_ui.dart`)
  in the code that hosts the interpreted widgets; material_ui's `MaterialApp`
  registers the Cupertino localizations as well.
- **Scripts import the standalone libraries.** A script that still imports
  `package:flutter/material.dart` or `package:flutter/cupertino.dart` loads the
  standalone library in its place, with one warning per script through
  `D4rtRunner.onWarning` (the interpreters this release requires).
- **Requires Flutter 3.50 / Dart 3.14**, as since 2.1.0. Consumers on Flutter
  3.47 keep 2.0.x; consumers on Flutter 3.50 whose host app stays on the in-SDK
  libraries keep 2.1.0.

### Changed — the runtime registrations use material_ui and are the source of both twins

`lib/src/d4rt_runtime_registrations.dart` takes `ButtonSegment`,
`DropdownMenuEntry`, `DropdownMenuItem`, `ScaffoldState`, `ThemeData` and
`ThemeExtension` from `package:material_ui`, the library the bridges are
generated from, so its proxies and the bridges name the same types.

`tool/sync_shared_user_bridges.dart` now also writes tom_d4rt_flutter's copy of
the registrations from this one, replacing the block of `package:tom_d4rt_ast/`
imports with `package:tom_d4rt/d4rt.dart` under a banner and changing nothing
else; `--check` covers it, from the repository's pre-commit hook and both twins'
`test/run_guard_tests.sh`, and `test/sync_shared_user_bridges_test.dart` holds
the rewrite (SYNC-REG-1..5) and the committed copy. The line-by-line comparison
`sce165_runtime_registrations_mirror_test.dart` is retired: a derived copy
needs no comparison below its prologue.

### Changed — testplans follow the libraries the bridges come from

The test priorities classify the Material and Cupertino classes in
`testpriority_material_ui.md` / `testpriority_cupertino_ui.md`, and
`ChangeNotifier`, `ValueNotifier`, `Listenable` and `ValueListenable` in
`testpriority_listen.md` (Flutter 3.50 declares them in `package:listen`);
`tool/testplan_report.dart` counts an unprefixed name a script reaches through
`package:material_ui` or `package:cupertino_ui` as Flutter's, and the testplans
are regenerated.

### Changed — the corpus imports material_ui / cupertino_ui

The shared script corpus imports `package:material_ui/material_ui.dart` and
`package:cupertino_ui/cupertino_ui.dart` instead of the deprecated in-SDK
libraries; three scripts keep the old URIs on purpose as alias tests
(`animation/curve_test.dart`, `cupertino/button_test.dart`,
`cupertino/magnifier_test.dart`). The README and the testing guidelines show
the standalone import form and say that the old URIs load the standalone
libraries with a warning. `tool/testplan_report.dart` writes compact tables
(the shared markdownlint style).

### Changed — bridges regenerated with tom_d4rt_generator 1.84.0

The generated comments above the generic constructor factories no longer
carry the `RC-2` label; no generated code changed. Requires tom_d4rt_ast 0.278.0, tom_d4rt_exec 1.65.1 and tom_ast_generator 0.2.21, their Dart 3.14 releases.

### Changed — shipped text states the current state (asis1)

The doc comments, `doc/` pages and README no longer carry work-item ids,
history narration or citations of quest documents (`buildkit :check --rule
docs.as-is --rule docs.no-ai-citations`): each says what the code does now
and why; guard tests are named by their test file.

Comment and documentation only; no behaviour changes.

## 2.1.4

Not published: its changes are part of 3.0.0.

## 2.1.3

Not published: its changes are part of 3.0.0.

## 2.1.2

Not published: its changes are part of 3.0.0.

## 2.1.1

Not published: its changes are part of 3.0.0.

## 2.1.0

### Changed — the bridges are generated on Flutter 3.50; the package requires Flutter 3.50 (stalelocks3)

The bridges are now generated on Flutter 3.50.3 (Dart 3.14.3) with
tom_d4rt_generator 1.83.2, so they bridge Flutter 3.50's API (for example
`FadeInImageTransition`) and import `ValueListenable` and its kin from
`package:listen`, where Flutter 3.50 moved them. The package requires
`flutter: ">=3.50.0"` (Dart `^3.14.0`) and depends on `listen: ^1.0.1`, as
Flutter does. On Flutter 3.47, pub keeps resolving 2.0.x, whose bridges compile
on 3.47 and 3.50. `omitDeprecatedBefore: 3.9.0` stays.

Name resolution: no

## 2.0.1

### Changed — doc comments name only what exists (02_flutterm8)

The `_InterpretedInheritedElement` doc names Flutter's private `_deactivateRecursively` in backticks rather than as a reference, which named nothing in the library (`buildkit :check --rule dartdoc`). `doc/interpreter_unfixable.md`: the table of contents links the renamed E8, L1, U6, U7, U15 and U17 entries by their current headings (E8 with its current title and status), and the RC-9 link points at the guide's current section.

Comment and documentation only; no behaviour changes.

Name resolution: no

## 2.0.0

### Breaking — the bridges compile on Flutter 3.47 and 3.50; API deprecated before Flutter v3.9 is no longer bridged (02_flutterm4)

0.18.9 does not compile on Flutter 3.50: its bridges, generated on Flutter
3.47.9, bridge `ignoringSemantics`, which Flutter 3.50 removed. The bridges
are now generated with tom_d4rt_generator 1.82.0's `omitDeprecatedBefore:
3.9.0`, which leaves out everything Flutter marked "deprecated after vX" with X
before 3.9.0, and the package compiles on Flutter 3.47 and 3.50 alike
(`flutter: ">=3.47.0"` unchanged).

No longer bridged: `ignoringSemantics` on `IgnorePointer`, `AbsorbPointer`, `SliverIgnorePointer`
and their render objects (removed in Flutter 3.50), and further API Flutter
deprecated before v3.9: `window` on the bindings, `TextSelectionControls`'s
`buildToolbar` / `canCopy` / `canCut` / `canPaste` / `canSelectAll` /
`handleCopy` / `handleCut` / `handlePaste` / `handleSelectAll`,
`toolbarOptions`, `useInheritedMediaQuery`, `dataRowHeight`, `didPushRoute`,
`ScrollPhysics.tolerance`, `MediaQueryData.fromWindow`,
`EdgeInsets.fromWindowPadding`, `ImageProvider.loadBuffer`,
`instantiateImageCodecFromBuffer`, `renderViewElement`,
`RouteInformation.location` and a few more (27 member names in 58 classes). A script that calls one of them gets "no such
member" instead of the native call; one that passes such a named argument has
it ignored. Use the replacement each deprecation names (`View.of(context)`
for `window`, `contextMenuBuilder` for the text selection controls and
`toolbarOptions`, ...). The script corpus is unaffected: both packages' base
and extended corpus give the same results as with 0.18.9.

The dev dependency floor is tom_d4rt_generator ^1.82.0.

## 0.18.9

### Changed — bridges regenerated by tom_d4rt_generator 1.81.0 (gen_strict)

The bridges are regenerated by tom_d4rt_generator 1.81.0 (dev dependency floor
^1.81.0). Every generated file adds `// ignore_for_file: type=lint,
strict_raw_type, inference_failure_on_instance_creation,
inference_failure_on_function_invocation`, so a consumer's own analysis reports
no lint and nothing only the strict modes report in them, and a plain
double-quoted default is written single-quoted (`[String separator = '']`).
No bridged behaviour changes.

This version also carries the regeneration by generator 1.80.0 of 2026-12-22
(a default written `1e-3` instead of `0.001`, the same value).

## 0.18.8

### Changed — tom_d4rt_ast ^0.276.0 (constdecl1)

The interpreter floor moves to tom_d4rt_ast 0.276.0 (with tom_d4rt_exec
^1.63.4 and tom_ast_generator ^0.2.17). There a list, set or map literal in a
constant context is const, written `const` or not: `const List<int> l = [];
l.add(1)` throws UnsupportedError, as in Dart, and so does growing a literal
passed to a const constructor or held by an enum constant.

Name resolution: no.

## 0.18.7

### Changed — tom_d4rt_ast ^0.275.0 (setbrace1, nullbrext1)

The interpreter floor moves to tom_d4rt_ast 0.275.0 (with tom_d4rt_exec
^1.63.3, tom_ast_generator ^0.2.16 and tom_d4rt_generator ^1.79.0). There a
bridged extension on a nullable on-type (`on Object?`, `on String?`) applies to
null, its adapters taking an `Object?` target, and a `Set` declared from `{}`
(a top-level, a static field or a parameter default) is a set.

Name resolution: yes — through tom_d4rt_ast 0.275.0 (a bridged extension on a
nullable on-type applies to a null receiver).

## 0.18.6

### Changed — tom_d4rt_ast ^0.273.0 (cascextset1, objext1)

The interpreter floor moves to tom_d4rt_ast 0.273.0 (with tom_d4rt_exec
^1.63.2 and tom_ast_generator ^0.2.15). There a cascade section assigns
through an extension setter, an extension on Object applies to every
non-null value (one on Object? or dynamic to every value), and the most
specific applying extension wins.

## 0.18.5

### Changed — bridges written as emitted, without dart format (tom_d4rt_generator 1.78.0)

The bridges are regenerated by tom_d4rt_generator 1.78.0 (dev dependency
`^1.78.0`), which writes the generated code as its emitters produce it instead
of running `dart format` over it. Only the layout changes: formatted with
`dart format`, every regenerated file equals the previous one, so the code is
the same.

## 0.18.4

### Changed — on tom_d4rt_ast 0.271.0 (nsmset1)

`tom_d4rt_ast` ^0.271.0, with `tom_d4rt_exec` ^1.63.1 and `tom_ast_generator`
^0.2.13. An assignment through `dynamic` to a name no class, superclass, mixin
or interface declares calls noSuchMethod as in Dart: a declared or inherited
one answers, Object's throws NoSuchMethodError. It no longer stores a new
field. A script subclass of a bridged widget still keeps its `super.key`. The
full corpus is unchanged in both twins (see `doc/interpreter_issues.md`,
Verification runs, 2026-12-10).

## 0.18.3

### Changed — the module bridges' void callbacks yield (tom_d4rt_generator 1.76.0)

The bridges are regenerated by tom_d4rt_generator 1.76.0 (dev dependency
`^1.76.0`), whose `d4rtgen` / `generateBridges` now honours this package's
`yieldVoidCallbacks: true`. Before, only the relaxer file did. Every void
bridged callback in the module bridges (`onPressed`, `onChanged`, ...) now
yields about 1 ms after the interpreted callback, as the relaxer callbacks
already did. The full corpus is unchanged in both twins (2195 / 3 / 0, see
`doc/interpreter_issues.md`, Verification runs, 2026-12-09).

## 0.18.2

### Fixed — global functions take a script's collections (tom_d4rt_generator 1.75.0)

The bridges are regenerated by tom_d4rt_generator 1.75.0 (dev dependency
`^1.75.0`). A bridged global function's `List` / `Set` / `Map` parameters are
converted from the script's collection (`D4.coerceList` / `coerceSet` /
`coerceMap`) instead of being read with `getRequiredArg<List<T>>`, which
refused a script's `List<Object?>`: `listEquals`, `setEquals`, `mapEquals`,
`compute` and the other global helpers in the foundation, painting,
widgets, material widgets and cupertino bridges. The base corpus is
unchanged in both twins (927 / 1 / 0, see `doc/interpreter_issues.md`,
Verification runs, 2026-12-09).

## 0.18.1

### Changed — the relaxer parts are committed unformatted (tom_d4rt_generator 1.74.1)

The three `flutter_relaxers_part<N>.b.dart` files are above the generator's
`formatMaxBytes` (10 MB) and are now written as emitted, behind a
`// Not formatted:` first line: formatting them took most of a regeneration
(201 s → 79 s). Their code is the same; formatted, they are the previous
files. The dev dependency on the generator is `^1.74.1`, the first release
that writes them so and whose freshness check compares the part files.

## 0.18.0

### Changed — on the interpreter release for GitHub #13, #18, #25-#33, bridges by tom_d4rt_generator 1.72.0

The floor is `tom_d4rt_ast ^0.270.0` (with `tom_d4rt_exec ^1.63.0`, `tom_ast_generator ^0.2.12`): the batch's interpreter fixes (collection if-case elements (#27), explicit
null for a required named argument (#28), null elements in coerced lists and
sets (#29), `D4rtExecutionContext.track` (#31), `await f(await g())` calls `f`
(#33), implicit extension visibility (#32), interface setters through
noSuchMethod (#13), `bindExtensionTypeParametersWithSource` (#18), a class
value never wrapped as a bridged instance (vsbrunner2)). The bridges are regenerated by the
published tom_d4rt_generator 1.72.0 (dev dependency `^1.72.0`: `$` escaped in
supertype and alias tables, pub workspace members, the opt-in
`strictNamedArgs`, class exclusions reaching the API surface, runtime types
never bridged); every bridge file changed only its generator stamp.

Name resolution: yes — through tom_d4rt_ast 0.262.0 (if-case element bindings) and 0.268.0 (implicit extension visibility).

## 0.17.0

### Changed — on the interpreter release for GitHub #18, #20-#24, bridges by tom_d4rt_generator 1.67.0

The floor is `tom_d4rt_ast ^0.260.0` (with `tom_d4rt_exec ^1.62.0`, `tom_ast_generator ^0.2.11`): the batch's interpreter fixes (a top-level function signature
across an import cycle, parts and library privacy, `await` inside `is` / `?:`
/ switch / patterns, block scopes in async functions, enum values through an
import prefix, collections keeping their written type arguments, a generic
instance's `runtimeType`, deferred imports, `MapView` and the
`dart:collection` bases as superclasses, extension operators and setters,
`prefix.Class.new`, `T == List<String>`), and GEN-135: a private native class
implementing a bridged interface its bridged superclass does not
(`Material.of(context)`, a `MaterialInkController`) answers that interface's
members. The bridges are regenerated by the published tom_d4rt_generator
1.67.0 (dev dependency `^1.67.0`): 157 getters whose type nests a class type
parameter (`ValueChanged<T?>?`, ...) read the field through `dynamic` (GEN-134:
`RadioMenuButton<int>.onChanged` read back failed Dart's covariance check);
every other bridge file changed only its generator stamp. The two
`flutter_extended_27` cases skipped for GEN-134 and GEN-135 run.

Name resolution: yes — through the interpreter release (parts resolve in their
library, an imported library's `_` names do not resolve in its importers).

## 0.16.0

### Changed — on the interpreter release with per-execution hooks (GitHub #19), bridges by tom_d4rt_generator 1.66.0

The floor is `tom_d4rt_ast ^0.244.0` (with `tom_d4rt_exec ^1.61.0`, `tom_ast_generator ^0.2.6`): embedders get `D4rtExecutionHooks` (refuse a run,
intercept and refuse entries of script code, revocation with drain, per-run
permissions and output); a bridged class alias whose target a re-exported
library declares resolves, and a bridged library with only re-exports,
aliases or typedefs is importable. The bridges are regenerated by the
published tom_d4rt_generator 1.66.0 (dev dependency `^1.66.0`):

- the generated proxies call the script through `D4.enterInterpreted` (kind
  `proxyMethod`, `Class.member`), so a proxy call is an entry of a run with
  hooks;
- a sub-package barrel registers only its own package's declarations. The
  cupertino, material and widgets modules each bridge `StringCharacters`
  from `package:characters`, and every class of theirs was registered under
  `package:characters/characters.dart`, which `widgets.dart` re-exports, so a
  script importing only `material.dart` could use cupertino classes. Now it
  cannot, as in Dart (test/ghfeatures2_sub_package_barrel_test.dart; the same
  in tom_d4rt_flutter).

Name resolution: yes — a name a script did not import no longer resolves
through `package:characters/characters.dart`; aliases resolve through
re-exports.

## 0.15.0

### Changed — on the interpreter release for GitHub #13-#18, bridges by tom_d4rt_generator 1.65.0

The floor is `tom_d4rt_ast ^0.243.0` (with `tom_d4rt_exec ^1.60.0`, `tom_ast_generator ^0.2.5`): a bridged `noSuchMethod` satisfies an interface, the
extensions of a prefixed import apply, generic function references keep their
type arguments, an extension's own type parameters are bound, explicit
extension overrides `E(x).member` work, and an extension holds a getter and a
setter of one name. The bridges are regenerated by the published
tom_d4rt_generator 1.65.0 (dev dependency `^1.65.0`), which decides the
relaxer file's types by what its imports export: the 17 vector_math types
(`Vector2` ... `Vector4`, `Matrix2` ... `Matrix4`, `Quaternion`, `Aabb2` / `Aabb3`, `Frustum`,
`Obb3`, `Plane`, `Quad`, `Ray`, `Sphere`, `Triangle`, `IntersectionResult`) and
their nullable forms are now RC-2 type arguments (`ValueNotifier<Vector3>`);
`Colors` stays out (material and vector_math both export one). The other
bridge files change only in their header.

Name resolution: yes — through the interpreter release (an extension member
through a prefixed import, a call of an extension's name as an explicit
override, an extension setter beside its getter).

## 0.14.1

### Changed — the relaxer file's generic constructor factories are in part files (relaxsize1)

The bridges are regenerated by tom_d4rt_generator 1.63.2, which splits a relaxer
output above 25 MB: `lib/src/bridges/flutter_relaxers.b.dart` (93.4 MB at 1.63.0,
near GitHub's 100 MB limit per pushed file) is now 4.2 MB, and its RC-2 generic
constructor factories are in `flutter_relaxers_part1.b.dart` …
`flutter_relaxers_part3.b.dart` (28-31 MB each), part files of the same library.
The code is the same function by function; nothing a consumer imports changes.
The generator dev dependency is `^1.63.2`, and
`test/relaxsize1_bridge_file_size_test.dart` (guard runner) holds every
`*.b.dart` at or below 50 MB.

Name resolution: no.

## 0.14.0

### Changed — on the batch release: tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0, bridges by tom_d4rt_generator 1.63.0

The floor is `tom_d4rt_ast ^0.237.0`, `tom_d4rt_exec ^1.58.0` and `tom_ast_generator ^0.2.3`, and the bridges are regenerated by the published
tom_d4rt_generator 1.63.0: the 15 generated proxies are receivers
(`D4.markProxyIsReceiver`, a script's `super.m()` runs the native member once),
a proxied override returning `List<E>` hands native code a `List<E>`
(GEN-133), and the generic constructors match `T?` / `T<U>` type arguments.
The generator dev dependency is `^1.63.0`.

Name resolution: no.

## 0.13.0

### Changed — Flutter 3.47 floor (GitHub #5)

`flutter: ">=3.47.0"`: the bridges are generated against Flutter 3.47.9 and use
its API. They import Flutter classes through its public libraries, so a release
that only moves a `src` file no longer breaks them; the README's new "Flutter
versions" section says what still needs a regeneration.

Name resolution: no.

### Fixed — a script's `super.m()` on a hand-written receiver proxy runs the native member once (ghissues45)

The hand-written proxies the runtime registrations install for `CustomPainter`,
`SingleChildLayoutDelegate` and the `Diagnosticable` family stand in as a
script instance's native object, so a script override's `super.m()` reached the
proxy, which forwarded the member to the script again: the override recursed
until the stack overflowed (about 4000 calls, swallowed), and
`shouldRebuildSemantics` answered the inverse, `getSize` 0x0. The proxies now
implement `D4ReceiverProxy` (`_D4rtSuperCalls`, `_DiagnosticsForwarder.superCall`):
while the interpreter runs a script's `super` call inside `d4rtSuperCall`, they
answer the native member. `ChangeNotifier` and `DiagnosticableTree` are marked
as receivers (`D4.markProxyIsReceiver`). MultiChildLayoutDelegate and the
CustomClipper proxies forward only abstract members, which no `super` call
reaches, and are unchanged.

### Changed — on the published interpreter (ghissues45)

The interpreter floor is `tom_d4rt_ast ^0.236.0` (with `tom_d4rt_exec ^1.57.0` and `tom_ast_generator ^0.2.2`), which the receiver code needs, and the bridges
are regenerated by the published tom_d4rt_generator 1.58.0.

Name resolution: no.

## 0.12.0

### Fixed — name-keyed generic dispatch reads `T?` and `T<U>` type arguments (ghissues42)

Since tom_d4rt 1.257.0 / tom_d4rt_ast 0.237.0 a type argument's name keeps
its `?` and its own type arguments. The runtime registrations switched on the
plain name, so `ValueNotifier<String?>('a')` took the bridge constructor's
inferred `ValueNotifier<String>`, and
`dependOnInheritedWidgetOfExactType<_Scope<int>>()` and
`ThemeData.extension<_Brand<int>>()` found nothing. The `GlobalKey`,
`ValueKey`, `ValueNotifier` and `RadioGroup.maybeOf` dispatch now matches the
name without its type arguments and with its `?`; `ValueKey` and
`ValueNotifier` have nullable arms (`ValueNotifier<String?>(...)` is a
`ValueNotifier<String?>` whatever its value). The inherited-element and theme
extension lookups match a script class by its class name (`_Scope<int>` as
`_Scope`) and a native one by its whole type name. Takes effect with tom_d4rt
1.257.0 / tom_d4rt_ast 0.237.0; with an older interpreter nothing changes.

Name resolution: no.

## 0.11.0

### Fixed — script `DiagnosticableTree` and `Diagnosticable` classes (ghissues25)

A script class mixing in `Diagnosticable` threw `Invalid target: expected
Diagnosticable, got InterpretedInstance` from `toString()` and
`toDiagnosticsNode()`; a script class extending `DiagnosticableTree` answered
null from `toDiagnosticsNode()`, `toStringDeep()` and `toStringShort()` (GEN-130).
The runtime registrations add proxies for both (`_InterpretedDiagnosticable`,
`_InterpretedDiagnosticableTree`) that call the script's `toStringShort`,
`debugFillProperties` and `debugDescribeChildren` overrides; the existing
`DiagnosticableTreeMixin` proxy shares their forwarding, and the default
`toStringShort` of all three names the script class (`Leaf#1a2b3`) rather than
the proxy class. The `Diagnosticable` case works with the published
interpreter. The `DiagnosticableTree` proxy runs a script class's inherited
members once it is marked as the instance's receiver
(`D4.markProxyIsReceiver`), which needs tom_d4rt 1.249.0 / tom_d4rt_ast
0.229.0.

Name resolution: no.

## 0.10.0

### Changed — analyzer 14 stack and Flutter 3.47 (vstdm3)

Bridges regenerated by `tom_d4rt_generator` 1.53.0 (analyzer 14) against
Flutter 3.47.9 / Dart 3.13.7. Flutter 3.44 cannot resolve the analyzer-14
packages (it pins `meta` 1.18.0), so **this release needs Flutter 3.47 or
later**; the regenerated bridges import 3.47's file layout (no more
`widgets/visibility.dart`, the break GitHub #5 reported). The bridged surface
is preserved and gains four Flutter 3.47 types (HitTestRequest,
HitTestResponse, NativeHitTestTarget, ContextMenuButtonKind). Proxies now
re-type the `Future` an interpreted `async` override returns, so native code
calling such an override (Flutter 3.47's text field asking a script's
`SpellCheckService`) gets a `Future<T>`. The companion app's macOS deployment
target is 12.0, Flutter 3.47's minimum.

Resolves `tom_d4rt_ast` ^0.211.0 (bundle format 2.0), `tom_d4rt_exec` ^1.52.0, `tom_ast_generator` ^0.2.0 and `tom_d4rt_generator` ^1.53.0.

Name resolution: no.

## 0.9.8

### Changed — resolves the web int fix release (dfin9)

`tom_d4rt_ast` ^0.210.0, `tom_d4rt_exec` ^1.51.0, `tom_ast_generator` ^0.1.17, carrying the fix for integers typed as `double` on the web. No code change; the bridges are unchanged.

Name resolution: no.

## 0.9.7

### Changed — resolves the correctness release (dfin7)

`tom_d4rt_ast` ^0.209.0, `tom_d4rt_exec` ^1.49.0, `tom_ast_generator` ^0.1.16. No code change; the bridges are unchanged.

Name resolution: no.

## 0.9.6

### Changed — resolves the security release (dfin4)

`tom_d4rt_ast` ^0.207.0, `tom_d4rt_exec` ^1.46.0, `tom_ast_generator` ^0.1.15. No code change; the bridges are unchanged.

Name resolution: no.

## 0.9.5

### Changed — resolves the interpreter releases sci1/sci2 published (sci3)

`tom_d4rt_ast` ^0.206.0, `tom_d4rt_exec` ^1.43.0, `tom_ast_generator` ^0.1.14. No code change; the bridges are unchanged.

Name resolution: no.

## 0.9.4

### Changed — bridges regenerated with tom_d4rt_generator 1.51.0 (sch3)

`tom_d4rt_generator` ^1.51.0. 1.51.0 formats its output at this package's language version, so every generated `*.b.dart` is now `dart format`-clean as written. The generator's other 1.51.0 changes are in its own CHANGELOG.

Name resolution: no.

## 0.9.3

### Changed — resolves tom_d4rt_ast 0.195.0; bridges regenerated with tom_d4rt_generator 1.50.0 (scf34)

`tom_d4rt_ast` ^0.195.0, `tom_d4rt_exec` ^1.39.0, `tom_ast_generator`
^0.1.13, `tom_d4rt_generator` ^1.50.0. The regeneration changes only each
file's `// Generated:` line. Generator 1.50.0 is also the release that produces
the same bridges on Windows (scf32), so the `D4RT_SKIP_BRIDGE_REGEN`
workaround for Windows is no longer needed once a host resolves it.

Name resolution: no.

## 0.9.2

### Changed — the withheld GEN-126 registrations are documented as settled (scf31)

Comment only. The note where the `RenderProxyBox` and
`TwoDimensionalChildBuilderDelegate` proxies would be registered now records
that scf31 repaired the case in the interpreter (tom_d4rt 1.210.0 /
tom_d4rt_ast 0.195.0) by recognising a bridged super object when it comes
back, and why the two proxies must therefore stay unregistered. No behaviour
changes in this package.

Name resolution: no.

## 0.9.1

### Changed — bridges regenerated with tom_d4rt_generator 1.47.0 (scf17)

All 18 generated bridge files were rewritten by one generator, the same one tom_d4rt_flutter 1.4.1 uses, so the twins record a single writer. Only the header lines changed; every bridge body is byte-identical, so no script behaviour moves.

Name resolution: no.

## 0.9.0

### Changed — resolves the current interpreter (sce212)

`tom_d4rt_ast` ^0.177.0, `tom_d4rt_exec` ^1.34.0 and `tom_ast_generator`
^0.1.9 — the first interpreter releases since 0.65.0. The bridges were
regenerated at `tom_d4rt_generator` 1.44.0 with no change to executed code:
the generator stamps, and two `// Source:` headers that now name `dart:ui` and
a `package:` URI instead of an absolute machine path. The base corpus at this
resolution is 927/1/0, equal to the previous run on every file; framework
errors now fail a script, which changed no verdict (zero across all 910).

Name resolution: no.

## 0.8.0

### Fixed — `AutomaticKeepAliveClientMixin` was structurally absent on this line (sce165)

A script mixing `AutomaticKeepAliveClientMixin` into its `State` subclass
"compiled" and did nothing: the proxy the framework mounted was a plain
`State`, so `KeepAliveNotification` was never dispatched and any surrounding
`TabBarView` / `PageView` / `KeepAlive` treated the child as disposable. The
source twin has had `_InterpretedKeepAliveState` and the mixin detection since
the twins were split; this line never got them. 28 corpus scripts use the mixin
and it is bridged on both lines, so the gap was silent.

Ported verbatim from `tom_d4rt_flutter`, together with two smaller divergences
found by the same comparison: `const` on nine proxy constructors (measured —
adding it analyzes clean, so it was drift, not a constraint) and one
constructor-argument ordering.

Found by comparing the two copies as CODE rather than as text. The twins'
`d4rt_runtime_registrations.dart` is ~200 KB duplicated BY HAND with nothing
checking it agreed; a raw diff showed 327 lines, which is mostly comments and
wrapping. Compared with full-line comments stripped and the package layouts
normalised, the real figure was 42 lines in three groups, of which this was
one.

`test/sce165_runtime_registrations_mirror_test.dart` now compares the two
copies line for line below their import prologues, so the next edit that lands
on one twin and not the other is a red test rather than a discovery.

Base corpus, hosted, this twin: 927 / 1 / 0, every file `exit=0` — unchanged
from the baseline.

Name resolution: no.

## 0.7.0

### Documented — why GEN-126's last two bases have no interface proxy (sce164)

`RenderProxyBox` and `TwoDimensionalChildBuilderDelegate` are the third and last
case of GEN-126: a script subclass returns as its bridged base and the
declared-parameter check refuses it. The obvious repair is a proxy registration.
Both were written, registered, measured and reverted; the analysis is recorded
in `d4rt_runtime_registrations.dart` where the registrations would go.

- A registration alone does nothing for these two. The proxy registry is
  consulted only when the bridged super class has NO constructor adapter — the
  ABSTRACT bases. Both of these are concrete, so the native base is built
  directly and handed across and the proxy is never constructed.
- Flipping that preference fixes the binding and WEDGES the app:
  `rendering/render_shrink_wrapping_viewport_test.dart` times out and
  `flutter_base_13` goes `+54` → `+52 -2`. Reverting restores `+54` exactly.
- The delegate proxy removes three type errors and produces 408 framework
  errors, because it makes the script's `build` override run for the first time
  and that override calls setState during build.

Comment-only in `lib/`. `test/sce164_proxy_registry_parity_test.dart` (AST twin,
covering both) fails if either is registered again, and independently holds that
the two hand-duplicated registries agree and that every proxy class exposes its
interpreted instance. scf31 owns the remaining work.

Name resolution: no.

## 0.6.0

### Changed — bridges re-stamped at generator 1.26.2 (sce1)

Regenerated as part of the workspace-wide sweep. The eighteen files are
BYTE-IDENTICAL to their previous contents — only the `// Generated:` line
differs — because this package already received generator 1.26.0's
extension-registry keying fix, and 1.26.1 and 1.26.2 were a formatting pass
and a docstring.

The stamp is committed rather than reverted because it is the durable,
in-repository record of which generator produced a file. The lockfile that
would otherwise answer is gitignored, so without the stamp the question has no
answer a diff can carry.

No behaviour change, and no corpus run is owed: byte-identical bridges cannot
move a corpus result.

Name resolution: no.

## 0.5.2

### Fixed - a script subclass now binds as itself after a round trip (scd138 / GEN-126)

A script declaring `class _A11yNote extends StatelessWidget` and handing
instances to Flutter got the bridged BASE back when the value returned to a
parameter declared as its own class:

```text
type 'StatelessWidget' is not a subtype of type '_A11yNote'
```

scd119 (tom_d4rt 1.106.0 / tom_d4rt_ast 0.93.0) fixed the MECHANISM:
`ResolvedBinding.bind` retries against the interpreted instance behind a
`D4InterpretedProxy` after the base check has failed. What it could not fix is
a proxy that does not expose one - and 21 of this package's 40 interpreted
proxies did not implement the interface, so the retry saw nothing and refused a
value that works.

Among them were the two bases a script is most likely to extend
(`StatelessWidget`, `StatefulWidget`) and several GEN-126 names its symptom
list.

Each now implements `D4InterpretedProxy` and exposes its instance. Purely
additive: the retry runs only after the base check has already failed, so it
can remove a rejection but never add one, and no program that binds today stops
binding.

**Needs an interpreter carrying scd119.** Below that the retry does not exist
and these declarations are inert.

Name resolution: no.

## 0.5.1

### Fixed — a dangling citation in `d4rt_runtime_registrations.dart`

The `// Why:` above the slotted render-object proxy explained itself in full and
then cited `doc/testlog_20260427-1339-post-c22/error_analysis.md` for the D7
label. That folder was pruned in April along with every other run folder, so the
path had been unresolvable in any clone for months while still reading as
something a reader could open.

The comment now names the run (`20260427-1339-post-c22`) rather than a path,
which is the convention `interpreter_unfixable.md` states for a past pass: a run
id is the name of a pass, not a location. No behaviour changes.

Name resolution: no.

## 0.5.0

### Changed — bridges regenerated at tom_d4rt_generator 1.26.0 (scd105)

The 18 `lib/src/bridges/*.b.dart` files are regenerated by generator 1.26.0
(was 1.19.0). The output delta is small and behavioural:

- **An extension-registry keying fix.** The generator emitted
  `extDef.name ?? '<unnamed>@${extDef.onTypeName}'`, which appended the
  `@Type` suffix only when the extension's name was NULL — so a *named*
  extension was keyed by its bare name, and two extensions sharing a name on
  different target types collided. It now always appends:
  `'${extDef.name ?? '<unnamed>'}@${extDef.onTypeName}'`.
- Two registry keys gain their suffix as a result: `StringCharacters@String`
  and `HtmlElementViewImpl@HtmlElementView`.
- One lint added to the generated `ignore_for_file` list (`unused_element`).

**Corpus-verified, and unusually cleanly.** The resolved interpreter pair is
unchanged at `tom_d4rt` 1.77.0 / `tom_d4rt_ast` 0.65.0 — the same pair the
2026-09-11 base entry measured — so the generator is the only variable. Both
corpora were run on both twins with regeneration ALLOWED rather than skipped:
base 927/1/0 (identical to the previous entry) and full 2150/4/15 with
`metrics.txt` byte-identical between the twins. `frameworkErrors` moved 295 →
288 (AST) and 303 → 299 (source) across the same 109 scripts. See
`doc/interpreter_issues.md` § Verification runs, 2026-09-14.

Only the AST twin regenerates; `tom_d4rt_flutter`'s bridges are untouched.

Name resolution: no.

## 0.4.1

### Changed — formatted the hand-written half of `lib/` (scd81)

The formatter had never been run here, so until this commit `dart format` on any
single file rewrote it wholesale and buried whatever real edit came with it. That
matters more in these two packages than in most: they are twins, and the shared
`d4rt_user_bridges/` set is derived by `sync_shared_user_bridges.dart` rewriting
one import line and checked by comparing TEXT.

**Only the hand-written files — the 18 generated `*.b.dart` are deliberately
untouched.** `tom_d4rt_generator` emits them by string concatenation and depends
on no formatter, so formatting them would start a permanent fight: format,
regenerate, and the diff is back. Teaching the generator to format its own output
is tracked separately, and needs a workspace-wide regeneration because every
consumer's freshness guard reads committed output.

Layout-only, measured rather than asserted: normalising away whitespace and then
whitespace-and-commas leaves every changed file byte-identical to its previous
content, and no quote count changed, so no string literal was re-split and no
D4rt script text moved. `dart analyze` clean in both twins.

Name resolution: no.

## 0.4.0

### Fixed — the TwoDimensional proxies follow Flutter's `ScrollCacheExtent` rename

`TwoDimensionalChildDelegate` and its neighbours moved from a raw `double`
cache extent to `ScrollCacheExtent`, so the generated proxies no longer matched
the abstract members they override.

*(Bumped 2026-09-12 by scd60. `e60560ff6` changed `lib/` and no version
followed it, so the change would otherwise have shipped inside the already
written 0.3.0 section — the SCC17 failure mode.)*

Name resolution: no.

## 0.3.0

- Migrate the `TwoDimensionalChildDelegate` proxies to `ScrollCacheExtent`,
  following the Flutter SDK's replacement of the raw cache-extent doubles
  (RCK22). The source twin `tom_d4rt_flutter` took this in its own 1.2.0; this
  release closes the resulting divergence, so both twins again expose the same
  constructor surface to interpreted subclasses.
- Add `ProfilingMetrics` (exported from `tom_d4rt_flutter_ast.dart`) — a single
  compile-time switch mirroring the interpreter's `D4rtProfiler.enabled`, plus
  `snapshot()`, `report()` and `reset()`. The test app and the test drivers now
  read one source of truth for whether D4rt's init-path profiler is compiled
  in. The published default is off, so every profiling branch behind it is
  dead-code-eliminated at zero runtime cost.
- Regenerate all 15 Flutter bridge files under the upgraded Flutter SDK on
  `tom_d4rt_generator` 1.14.0. The visible surface change is that bridged enums
  now carry their static methods — e.g. `KeyboardLockMode.findLockByLogicalKey`
  is callable from interpreted code.

## 0.2.0

- Add `FlutterD4rt.warmup()` — forwards to `D4rtRunner.warmup()` so embedders
  can pay the residual eager warm-up cost (warm-parent `Environment`, stdlib)
  off the first frame instead of stalling the first script build. The
  recommended call site is a post-first-frame callback:
  `WidgetsBinding.instance.addPostFrameCallback((_) => d4rt.warmup())`.
  Idempotent and script-neutral.

## 0.1.1

- Housekeeping: test artifacts now live in a gitignored `testlog/` folder; `doc/` no longer ships machine-generated baselines or last_testrun.json. No code changes.

## 0.1.0

Initial pub.dev release of the analyzer-free Flutter Material bridge runtime —
the AST-driven counterpart to `tom_d4rt_flutter`, specialized for over-the-air
and web delivery (no `analyzer` dependency).

- `FlutterD4rt` — executes D4rt scripts that return Flutter widget trees, built
  on the zero-dependency `tom_d4rt_ast` interpreter (no `analyzer`, no
  `dart:io`). Web-safe: suitable for shipping in a Flutter app that downloads
  pre-compiled `AstBundle` JSON and renders UI on device.
- `build<Widget>(...)` renders from a reconstructed `AstBundle` / `SAstNode`
  tree rather than parsing source on device.
- Full generated Flutter Material bridge surface plus hand-written runtime
  registrations (interface proxies, type relaxers, generic factories) and
  `d4rt_user_bridges/` overrides — kept in sync with the source-based
  `tom_d4rt_flutter`, differing only in the analyzer-free execution path.
