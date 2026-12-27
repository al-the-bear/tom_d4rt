# Writing a corpus script

How a script of the Flutter corpus is written: what it is for, where it goes,
how it is shaped for each kind of class, how a driver sends it, how it is run,
and what follows. The `addtest_base*` and `addtest_extended*` todos link here;
every new corpus script follows it.

The corpus is `test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/`
in this package. Both twins send it: `tom_d4rt_flutter_ast` as AST bundles,
`tom_d4rt_flutter` as source.

## 1. What a corpus script is for

A corpus script runs a bridged class through the interpreter, inside a widget
tree the companion app builds, and prints what the class computed. A driver
test sends it and checks those lines.

**A class counts only when a running script names it in code.** The testplans
(`dart run tool/testplan_report.dart`) count a bridged class as exercised when
a script that a driver sends, in a test that is not skipped, names it in its
code. These do not count:

- the name in a comment or a doc comment;
- the name in a string, such as a printed heading (`print('=== RenderFlex ===')`
  alone does not exercise `RenderFlex`);
- a class of that name the script declares itself (a local shim does not
  exercise the bridge);
- a script no driver sends, or one whose test is skipped.

**The pattern to avoid:**
[rendering/render_animated_opacity_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/rendering/render_animated_opacity_test.dart).
It has 1,725 lines, is sent by `flutter_base_12`, and calls itself a
"RenderAnimatedOpacity Deep Demo". It names `RenderAnimatedOpacity` only in
comments and prints, so the class is not exercised. A short script that
constructs the class and reads it back is worth more than a long tour around
it.

## 2. Where it goes

- **Path:** `send_ast_via_http_scripts/<library>/<name>_test.dart`, where
  `<library>` is the library that declares the class (`rendering`, `widgets`,
  `gestures`, `material`, `cupertino`, ...). Write one script per class, or one
  per small group of classes that belong together (an entry and its abstract
  base, a widget and its theme).
- **The name must be free.** The corpus already holds about 2,000 scripts, and
  a class still ⬜ often has one that names it only in comments and strings.
  Check that the path does not exist (`ls`, or `git status` showing the new file
  as `A` / `??`, never `M`) before writing; overwriting an existing script
  silently changes what its own driver sends. Pick a more specific name instead
  (`<class>_<aspect>_test.dart`).
- **Header:** `// ignore_for_file: avoid_print` (plus any other lint the script
  needs to silence), then a comment that says what the class is and what the
  script does with it, in two to five lines.
- **One corpus serves every runtime.** Never copy a script into the source twin:
  both twins send this folder, so a script fix is one edit, and identical
  result lines in both twins are expected.

## 3. Imports

- Import the **narrowest libraries** the script needs.
- **A framework class's script imports framework libraries only**:
  `package:flutter/widgets.dart`, `rendering.dart`, `gestures.dart`,
  `services.dart`, `painting.dart`, `animation.dart`, `foundation.dart`,
  `scheduler.dart`, `semantics.dart`, `dart:ui`. Never Material or Cupertino: a
  `Scaffold`, `ListTile` or `Icons` around a rendering demo ties the script to a
  design library it does not test. Return plain widgets (`Column`, `Row`,
  `Text`, `SizedBox`, `Padding`, `ColoredBox`).
- **Material and Cupertino classes** come from the standalone libraries:
  `package:material_ui/material_ui.dart` and
  `package:cupertino_ui/cupertino_ui.dart`. The deprecated
  `package:flutter/material.dart` and `cupertino.dart` URIs still load (the
  interpreters map them to the standalone libraries with a warning), but a new
  script never uses them. Only the three alias scripts in the corpus keep them,
  on purpose.

## 4. Shape

- The script defines `dynamic build(BuildContext context)`. The companion app
  calls it and mounts what it returns.
- Its first line prints `=== <Class> ===` (one heading per class for a group).
- It prints **values the class computes**: getters, `copyWith` results, `==` and
  `hashCode`, `is` checks, results of methods, values the framework passes into
  callbacks. It does not print constants the script wrote itself
  (`print('created successfully')` checks nothing).
- **Only prints made during the script's `build` call are captured.** The
  companion app collects output in the zone of that call; a print from a nested
  `Builder`, a script `State.build`, a post-frame callback or anything later
  reaches no driver. A value that can only be read later (after layout, after
  the first frame) is checked in the script instead: it throws a `StateError`
  naming the wrong value, and the run reports it, so `expectSuccess` fails.
  Models: the nested `Builder` of `material/material_ink_controller_test.dart`,
  and `LineProbe` in `services/text_boundary_test.dart`, which reads a laid-out
  `RenderEditable` in the build after the first frame. Throw from a build, not
  from the post-frame callback itself: an error thrown in the callback reaches
  no driver, so the callback only calls `setState` and the next build checks
  (`material/dialog_and_sheet_routes_test.dart` opens a bottom sheet that way).
  Prove such a check runs once with a deliberately wrong expected value.
- It **returns a widget that uses the object**, so the framework consumes it: a
  border in an `InputDecoration`, a cache extent in a `ListView`, a render
  object under a script `RenderObjectWidget`.
- It stays short. The models below have 47 to 82 lines; a small helper function
  keeps `build` readable.

## 5. Kinds of class and their patterns

The strategies named here are those of
[d4rt_flutter_testing_extended.md](d4rt_flutter_testing_extended.md), section 4.

- **Value and data classes** (borders, extents, insets, theme data): construct
  them with each constructor, read every getter, `copyWith` one field and check
  that another is kept, compare with `==`, then hand the value to the widget
  that consumes it (Strategy H). Model:
  [material/shaped_input_border_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/material/shaped_input_border_test.dart).
- **Widgets:** build them with the arguments that matter, read their fields
  back, and return them in the tree.
- **Theme widgets** (`<X>Theme`): wrap a subtree in the theme widget and read
  the data back with `<X>Theme.of(context)` inside a `Builder` below it
  (Strategy E). Print values of the data read back, not of the data passed in.
- **Render objects** (`Render*`, parent data): a script `RenderObjectWidget`
  whose `createRenderObject` returns the class, mounted in the returned tree,
  with `updateRenderObject` setting its properties. Model: `_DemoInsetWidget`
  and `_DemoOverlayRenderBox` in
  [widgets/render_object_element_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/widgets/render_object_element_test.dart).
  **A detached layout works under both interpreters** (tried 2026-12-25 on
  Flutter 3.50.3, tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1): a render object
  built in the script and laid out with
  `layout(BoxConstraints.loose(...), parentUsesSize: true)` without being
  attached gives the same size and child offsets as native Flutter. A
  horizontal `RenderFlex` of a 40×20 and a 30×50 box under
  `BoxConstraints.loose(Size(300, 300))` reads `size=Size(300.0, 50.0)` and the
  second child's `FlexParentData.offset` `Offset(40.0, 0.0)` in both twins. So
  a script may lay a render object out directly in `build` and print its
  `size`, its children's parent data and the results of its intrinsic methods,
  then also mount it through a script `RenderObjectWidget`. Give a render
  object everything its layout asserts on (a horizontal `RenderFlex` needs a
  `textDirection`). Do not change a property that marks the parent for layout
  on a detached render object (`RenderOffstage.offstage`, anything that changes
  how it is sized by its parent): it asserts that the parent is not null. Build
  a second object with the other value instead. Baselines need an attached
  tree: `getDistanceToBaseline`, and laying out a `RenderBaseline`, fail on a
  detached object; measure them with `getDryLayout` and `getDryBaseline`.
- **Mixins, markers and abstract classes:** a script class mixes the type in or
  extends it, a plain class does not, and the `is` checks go both ways
  (Strategy B). `whereType<T>()` over a mixed list reads the same relation.
  Model:
  [gestures/native_hit_test_target_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/gestures/native_hit_test_target_test.dart).
- **Bindings and singletons** (`*Binding`, `SystemChrome`, registries): use
  `.instance` and read state. Never change global state that outlives the
  script (system UI overlays, global flags, registered handlers left behind).
- **Platform-only and device-only classes** (platform-view controllers,
  device sensors): name the class in a type position (a variable, a parameter, a
  `List<...>` element type, an `is` check), add a comment giving the reason the
  script goes no further, and print what can be read without the device.
- **Elements:** reach them through a `Builder`: `context as Element`, then walk
  with `visitAncestorElements` / `visitChildren` to the element kind and check
  it with `is` (Strategy C).
- **Type arguments do not reach native code** (`interpreter_unfixable.md`,
  E3): `findAncestorRenderObjectOfType<T>()` and `findAncestorStateOfType<T>()`
  return the nearest ancestor of any type. Walk with `visitAncestorElements`
  and check `element.renderObject` (or the state) with `is`. Model:
  `wheelAbove` in
  [rendering/render_animated_size_list_wheel_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/rendering/render_animated_size_list_wheel_test.dart),
  which also builds a `RenderAnimatedSize` with a script
  `SingleTickerProviderStateMixin` State as its `vsync`.
  The context a `SliverChildBuilderDelegate` passes its builder is the sliver
  element itself: check `context.findRenderObject()` before the ancestors.
  Model: `sliverAbove` in
  [rendering/render_sliver_extent_lists_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/rendering/render_sliver_extent_lists_test.dart).

## 6. The driver entry

- **Which driver:** the todo names it; otherwise the newest
  `test/flutter_extended_NN_test.dart`. A driver holds about 50 tests; open the
  next number when it is full. A new driver file is written **in both twins**
  (`tom_d4rt_flutter_ast/test/` and `tom_d4rt_flutter/test/`, the same name and
  the same tests), and keeps the `Test App Health` group first, like every
  driver.
- **One `test` per script**, named after the script path, with a comment line
  naming the classes it covers:

  ```dart
      // ShapedInputBorder
      test('material/shaped_input_border_test.dart', () async {
        final result = await SendTestRunner.send(
          'material/shaped_input_border_test.dart',
        );
        SendTestRunner.expectSuccess(result);
        expect(
          result.output,
          containsAll(<String>[
            'stadium isOutline: true',
            'copyWith keeps gapPadding: 6.0',
            'is InputBorder: true',
          ]),
        );
      });
  ```

  Check three to six printed lines of computed values, as
  [flutter_extended_25_test.dart](../test/flutter_extended_25_test.dart) does.
- **A `skip:`** states the mechanism that makes the case fail and its evidence,
  and names the cluster (`test/scd140_skip_hygiene_test.dart` checks the form).
  A skip that is only true in one runtime goes into that runtime's driver only.

## 7. Running

- Run the driver alone, in each twin, one after the other:

  ```bash
  testkit :test --profile issue-analysis --drive flutter_extended_NN_test.dart
  ```

  `flutter test` runs **strictly one at a time**, across all packages: the
  corpus drives one companion app through one local server.
- **Compare all three numbers**, pass / skip / fail. `+44 ~2` and `+44 ~1 -1`
  are not the same result. A skip count that rises while the pass count stays
  is a regression and is recorded under a `**Rising skip:**` field in the
  verification entry.

## 8. Afterwards

1. Run `dart run tool/testplan_report.dart`: the testplans and the generated
   block of [flutter_bridge_test_plan.md](flutter_bridge_test_plan.md) are
   rewritten. Each class the script names in code is now ✅.
2. Run `test/testplan_fresh_test.dart` (part of `testkit :test --profile guards`,
   with `scd140`, `scd142` and `sce170`). A new test file outside the corpus
   that both twins carry (a regression test for a fix found on the way) needs
   an entry in `sce170_twin_test_infrastructure_test.dart` and in both twins'
   guards profiles (`buildkit.yaml`). `sce170` reads `git ls-files`, so `git add -N` the new files
   before running the guards, or an untracked pair passes unnoticed.
3. Commit the scripts, both twins' drivers and the regenerated plans together.
4. A script that fails through an interpreter or generator fault is a cluster:
   reproduce it, file it in `doc/interpreter_issues.md` with its own todo, and
   skip its test as section 6 says, under the cluster-fix protocol. A fault in
   the script itself is fixed in the script.

## 9. Models

All five are sent with output checks. Read them before writing a script.

| Script | Lines | Why it is a model |
| --- | --- | --- |
| [material/shaped_input_border_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/material/shaped_input_border_test.dart) | 50 | A value class end to end: two constructors, every getter, `copyWith` changing one field and keeping another, an `is` check, then the object used where Flutter consumes it (three `TextField` decorations). Every printed line is a computed value. |
| [cupertino/cupertino_menu_anchor_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/cupertino/cupertino_menu_anchor_test.dart) | 82 | Four related classes in one script, as a seven-class todo needs. It imports only `cupertino_ui`; the abstract `CupertinoMenuEntry` is used through `is` / `whereType`; a callback (`builder`) the framework calls with its controller. |
| [gestures/native_hit_test_target_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/gestures/native_hit_test_target_test.dart) | 53 | A class with nothing to construct (a marker mixin): a script class mixes it in and a plain class does not, and the type checks go both ways. The pattern for the mixins and abstract classes. Do not copy its `material_ui` import, `ListTile` and `Icons`: a framework script returns plain widgets. |
| [rendering/scroll_cache_extent_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/rendering/scroll_cache_extent_test.dart) | 47 | A rendering class handed to the widget that uses it (`ListView.builder(scrollCacheExtent:)`), with both named constructors and their enum read back; a small helper function keeps `build` short. Its `material_ui` import and `ListTile` are, again, not for a framework script to copy. |
| `_DemoInsetWidget` and `_DemoOverlayRenderBox` in [widgets/render_object_element_test.dart](../test/tom_d4rt_flutter_ast_app/test/send_ast_via_http_scripts/widgets/render_object_element_test.dart), lines 221–319 | excerpt | The render-object pattern: `createRenderObject` and `updateRenderObject` on a single-child widget, then a `ParentDataWidget`, its parent data and a script `RenderBox` laying out its children. The shape most `Render*` and parent-data classes need. Only this excerpt: the script as a whole (967 lines) is too long to model on. |

`flutter_extended_25` sends the first four, `flutter_base_16` the fifth.
