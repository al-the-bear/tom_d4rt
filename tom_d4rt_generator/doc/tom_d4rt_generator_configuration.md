# tom_d4rt_generator Configuration Guide

This is the **authoritative reference** for configuring the D4rt bridge
generator. Every knob lives under a single top-level `d4rtgen:` block in
`buildkit.yaml` (or `build.yaml`). This guide enumerates the full model; for
the *mechanism* behind the relaxer / generic-constructor / proxy machinery it
links to the dedicated docs rather than re-explaining them — see
[index.md](index.md) for the map.

> **Generated files are never hand-edited.** Every `*.b.dart` is owned by this
> generator. To change generated output, change the config (or the generator)
> and regenerate.

## Where configuration lives

| File | Role |
| --- | --- |
| `buildkit.yaml` → `d4rtgen:` | The configuration consumed by the `d4rtgen` CLI. Authoritative. |
| `build.yaml` → `targets: … d4rt_bridge_builder` | The `build_runner` builder options (see [bridgegenerator_user_reference.md](bridgegenerator_user_reference.md)). |
| `tom_build.yaml` | Workspace discovery marker for `d4rtgen --scan`. |

Both run paths read the **same** `d4rtgen:` model. Pick the CLI
([d4rt_generator_cli_user_guide.md](d4rt_generator_cli_user_guide.md)) for CI /
batch / one-shot generation, or `build_runner` for watch mode.

## Minimal configuration

```yaml
# buildkit.yaml
d4rtgen:
  name: my_package
  generateBarrel: true
  barrelPath: lib/d4rt_bridges.b.dart
  generateDartscript: true
  dartscriptPath: lib/dartscript.b.dart
  registrationClass: MyPackageBridge
  modules:
    - name: all
      barrelFiles:
        - lib/my_package.dart
      barrelImport: package:my_package/my_package.dart
      outputPath: lib/src/d4rt_bridges/my_package_bridges.b.dart
```

## Top-level keys (`d4rtgen:`)

Mirrors `BridgeConfig` in `lib/src/bridge_config.dart`.

### Identity & entry-point generation

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `String` | **required** | Project name used for class/identifier naming. |
| `modules` | `List` | **required** | One or more module definitions (see below). |
| `d4rtImport` | `String` | `package:tom_d4rt/d4rt.dart` | D4rt runtime import emitted in generated files. Override to `package:tom_d4rt_exec/d4rt.dart` for the analyzer-free exec runtime. |
| `helpersImport` | `String` | `package:tom_d4rt/tom_d4rt.dart` | D4rt helper (`D4`) import. |
| `generateBarrel` | `bool` | `true` | Emit a barrel file re-exporting all module bridges. |
| `barrelPath` | `String` | — | Output path for the barrel file. |
| `generateDartscript` | `bool` | `true` | Emit a `dartscript.b.dart` registration entry-point. |
| `dartscriptPath` | `String` | — | Output path for the dartscript file. |
| `registrationClass` | `String` | — | Name of the top-level registration class. |
| `libraryPath` | `String` | auto-derived | **build_runner only** — directory for per-package bridge files. Ignored by `d4rtgen` and `generateBridges`, which warn when it is set. See [Builder-only options](#builder-only-options). |
| `generateTestRunner` | `bool` | `false` | Emit an executable `d4rtrun.b.dart` test runner. |
| `testRunnerPath` | `String` | — | Output path for the test runner. |
| `importedBridges` | `List` | `[]` | External bridge packages to import and chain (entry: `{import, class}`). |

### Builder-only options

Three things generate bridges from the same `d4rtgen:` block: the `d4rtgen`
CLI, the `generateBridges` library API (which the CLI calls), and the
build_runner builder (`package:tom_d4rt_generator/builder.dart`). An option
only the builder reads is still accepted by the other two and does nothing —
which reads as "configured" to anyone looking at the file.

| Key | Read by |
| --- | --- |
| `libraryPath` | `PerPackageBridgeOrchestrator`, under build_runner only |

`d4rtgen` and `generateBridges` print a warning naming any such option they
find, and carry it on `GenerationResult.warnings`.

**The builder does not produce the same files.** From one configuration it
writes a per-package bridge file for each dependency, a delegating barrel, and
a `bridges_trigger.b.dart` whose deletion forces the next build to regenerate.
The CLI writes one self-contained module file per configured module. Output
from one is not a drop-in for the other, so a package that has moved from
build_runner to the CLI keeps the builder's files only as dead weight — they
are not regenerated, and `d4rtgen --dry-run` and `checkBridgeFreshness` report
them as orphaned.

The builder declares `auto_apply: dependents`, so it applies to any package
that depends on `tom_d4rt_generator` and runs `build_runner`, whether or not
that package meant to use it.

### Relaxers, proxies, generic constructors (mechanism toggles)

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `recursiveBoundTypes` | `List<String>` | `[]` | Extra types for recursive-bound dispatch (`T extends Comparable<T>`). Bare name or `package:uri.dart:Type`. |
| `generateProxies` | `bool` | `false` | Emit proxy subclasses for abstract delegates (Category D). |
| `proxiesOutputPath` | `String` | — | Output path for the proxies file. |
| `proxyClasses` | `List` | `[]` | Abstract classes to proxy (see [proxy entry shapes](#proxy-class-entries)). |
| `relaxerOutputPath` | `String` | `lib/src/relaxers.b.dart` | Output path for the relaxer wrappers file. |
| `priorRelaxerModules` | `List<String>` | `[]` | Upstream package names whose relaxers to import instead of re-generating. |
| `generateAllRelaxers` | `bool` | `true` | When `true`, enumerate *every* bridged class as a candidate generic type-arg (full combinatorial B/C surface — large output). When `false`, restrict to discovered sites + `relaxerClasses` + `additionalRelaxerTypes`. |
| `relaxerClasses` | `List` | `[]` | Extra classes kept eligible as relaxer and generic constructor type-args when `generateAllRelaxers: false`. |
| `additionalRelaxerTypes` | `List<String>` | `[]` | Extra type names kept eligible when `generateAllRelaxers: false` (this is what the `scan_corpus_types` corpus scanner emits into `corpus_relaxer_allowlist.yaml`). |
| `recreatorClasses` | `List` | `[]` | Single-type-param widgets to emit `registerGenericTypeWrapper` re-creators for. |
| `genericInterceptors` | `List` | `[]` | Type-arg-keyed re-dispatch interceptors (e.g. `RadioGroup.maybeOf<T>`). Dormant when empty. |
| `genericConstructors` | `List` | `[]` | Templated generic constructor factories (e.g. `GlobalKey<NavigatorState>()`). Dormant when empty. |
| `yieldVoidCallbacks` | `bool` | `false` | Wrap every *void* bridged callback in an `async` closure that ends with `await Future<void>.value();` (a microtask, never a timer) after invoking the interpreted callback. For `tom_d4rt_flutter*` configs only — keep `false` for CLI/build scripting. Non-void callbacks are left untouched. |
| `stableCallbackWrappers` | `bool` | `false` | Hand every bridged callback to native code as `D4.stableCallback(<callback>, <wrapper>)`: one native wrapper per script function and native function type, so a bridged `remove*(callback)` (`removeListener`, `PointerRouter.removeRoute`, ...) finds what `add*(callback)` registered (GEN-136). Emitted only for a project resolving tom_d4rt >= 1.298.0 / tom_d4rt_ast >= 0.279.0; otherwise the wrappers stay fresh closures, with a warning. |
| `receiverProxies` | `bool` | `true` | Make every generated proxy the receiver of its script instance (`D4.markProxyIsReceiver`): a member a script class inherits from the abstract bridged class runs on the proxy natively instead of answering null, and a script's `super.m()` runs the native member (`D4ReceiverProxy`). Emitted only for a project resolving tom_d4rt >= 1.251.0 / tom_d4rt_ast >= 0.231.0; otherwise the proxy is generated without the receiver mark, with a warning. |
| `receiverProxyExclude` | `List<String>` | `[]` | Proxy classes (by class name) not made receivers even with `receiverProxies` on. |
| `strictNamedArgs` | `bool` | `false` | Generated adapters that take named arguments refuse the ones their declaration does not have; see [Strict named arguments](#strict-named-arguments). A module's own `strictNamedArgs` overrides it. |
| `omitDeprecatedBefore` | `String` | unset | Leave out what was deprecated before this SDK version (`major.minor.patch`), read from each `@Deprecated` message; see [Leaving out old deprecated API](#leaving-out-old-deprecated-api). |

When all four dormant lists (`recreatorClasses`, `genericInterceptors`,
`genericConstructors`) are empty and `generateAllRelaxers` keeps its default,
generated `*.b.dart` output is byte-identical to the historical behaviour.

### Leaving out old deprecated API

`omitDeprecatedBefore: 3.9.0` leaves out every declaration whose
`@Deprecated` message names a version before 3.9.0 in Flutter's form
("... This feature was deprecated after v3.8.0-12.0.pre."): class members
(declared and inherited), constructors, optional named parameters of
constructors and methods, and top-level declarations, also where
`generateDeprecatedElements` would bridge them. A getter and the setter of the
same property go together. A deprecation naming no version, and a required
parameter, are kept.

It lets bridges generated on one SDK compile on a newer one that removed old
deprecated API. Flutter 3.50 removed `ignoringSemantics` (deprecated after
v3.8.0-12.0.pre), so the Flutter twins generate on 3.47 with `3.9.0` and
compile on both. Flutter removes deprecated API by its own schedule, not by
age, so a cutoff also leaves out older deprecated members the newer SDK still
has; read the bridge diff after setting it. A value that is no
`major.minor.patch` is refused when the configuration is read.

```yaml
d4rtgen:
  omitDeprecatedBefore: 3.9.0
```

### Strict named arguments

A generated adapter reads the named arguments it knows and ignores every other
key, so a script's `Entry.create(key: 'k', typo: 1)` runs as
`Entry.create(key: 'k')`, where Dart refuses the call. With
`strictNamedArgs: true` every generated constructor, method, static method,
extension method and top-level function adapter that takes named arguments
starts with

```dart
D4.rejectUnknownNamedArgs(named, const {'key', 'title', 'tags'}, 'Entry.create');
```

which throws `ArgumentD4rtException: Entry.create: unknown named argument
"typo" (known: key, title, tags)`, naming every unknown key in call order.

- **Known names** are every named parameter of the declaration, bridgeable
  or not, so no valid Dart call is refused.
- **Not checked:** adapters without named parameters, user bridges (they are
  hand-written) and the templated `genericConstructors` reifiers (their
  arguments are configured by hand). The generic-constructor factories
  of the relaxer file (`Box<int>(value: 1)`) are checked when the option is
  on for any module, since the relaxer file serves them all.
- **Per module:** a module's own `strictNamedArgs` (true or false) overrides
  the top-level setting.
- **Interpreter floor:** the helper is in tom_d4rt 1.284.0 and tom_d4rt_ast
  0.265.0. A project resolving an older interpreter (or another one) gets a
  warning and no check, so its bridges still compile.
- **Off by default:** the generated output is then byte-identical to the
  output of a generator without the option.

**What it costs.** Measured on the AST Flutter twin (`tom_d4rt_flutter_ast`,
21 generated files) in a scratch copy, 2026-12-06:

- 8 040 checks emitted; the generated files grow by 1 437 770 bytes, from
  125.2 MB to 126.7 MB (+1.15 %). The module bridge files grow by 1.4 % to
  5.4 % each (`widgets_bridges.b.dart` +5.05 %), the relaxer parts by 0.03 %.
- Apart from the check lines the output is byte-identical to the committed
  one.
- The base corpus gate (`flutter_base_01` .. `17`) gave the same pass / skip /
  fail counts as the run without the option, and no script was refused: no
  corpus script passes an unknown named argument.
- At run time each checked call walks the keys of its `named` map once
  (nothing when the call has no named arguments).

```yaml
d4rtgen:
  strictNamedArgs: true
  modules:
    - name: legacy
      strictNamedArgs: false   # this module keeps the lenient adapters
```

### Type-mapping escape hatch

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `typeMappings` | `Map<String,String>` | `{}` | Substitute an awkward source type with another type at emission time. Keyed by source type name (`SomeType`) or its exact nullable spelling (`SomeType?`); the value is emitted verbatim wherever that type would appear — parameters, fields, return types, and each type argument inside generics. A bare key covers both nullable and non-nullable occurrences. The mapped type's own bridge registration is left intact. |
| `additionalImports` | `List<String>` | `[]` | Full `import` URIs added to every generated bridge file. Pairs with `typeMappings` when a substitute type lives in a package the generator would not otherwise import. |

This is the config seam behind the "fix the generator, not the generated code"
rule: a downstream package can resolve a hard-to-bridge type through
`buildkit.yaml` instead of patching the generator. Both keys default to empty,
so with no entries generated `*.b.dart` output is byte-identical.

```yaml
d4rtgen:
  typeMappings:
    SomeAwkwardType: dynamic
    SomeSealedBase: Object?
  additionalImports:
    - package:my_pkg/shims.dart
```

## Per-module keys (`modules[*]`)

Mirrors `ModuleConfig` in `lib/src/bridge_config.dart`.

| Key | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `String` | **required** | Module name. |
| `barrelFiles` | `List<String>` | required (or inferred from `barrelImport`) | Barrel files to scan; export graph is followed recursively. Each is a `package:` URI or a path from the package root (`lib/my_package.dart`). |
| `barrelImport` | `String` | first of `barrelFiles` | The import scripts use for the module, under which the bridges are registered: a `package:` URI or a path relative to `lib/`. Paths become `package:<name>/...`. |
| `outputPath` | `String` | **required** | Output `*.b.dart` file path. |
| `excludePatterns` | `List<String>` | `[]` | Class-name glob patterns to skip. |
| `excludeClasses` | `List<String>` | `[]` | Exact class names to skip, also when a kept function or variable names the class in its signature (an API surface dependency). |
| `excludeEnums` | `List<String>` | `[]` | Enum names to skip. |
| `excludeFunctions` | `List<String>` | `[]` | Top-level function names to skip. |
| `excludeConstructors` | `List<String>` | `[]` | Constructor names to skip (`Class.named`). |
| `excludeVariables` | `List<String>` | `[]` | Top-level variable names to skip. |
| `excludeSourcePatterns` | `List<String>` | `[]` | Source-URI glob patterns to skip; supports `#symbol` selectors for symbol-level exclusion. Matched against the **whole** source URI, so a bare file name matches nothing — write `package:pkg/src/thing.dart` or a glob such as `**/thing.dart`. An extension declared in a `part of` file is excluded by either the part's URI or its parent library's. Applies to API surface dependencies too. |
| `followAllReExports` | `bool` | `true` | Follow all external re-exports by default. |
| `skipReExports` | `List<String>` | `[]` | Package names to skip when following re-exports. |
| `followReExports` | `List<String>` | `[]` | Package names to follow when `followAllReExports: false`. |
| `importShowClause` | `List<String>` | `[]` | Symbols to include in generated `import … show`. |
| `importHideClause` | `List<String>` | `[]` | Symbols to include in generated `import … hide`. |
| `generateDeprecatedElements` | `bool` | `false` | Include `@deprecated` elements in output. |
| `deprecatedAllowlist` | `List<String>` | `[]` | Per-symbol opt-in for deprecated elements even when `generateDeprecatedElements: false`. See [deprecated_allowlist.md](deprecated_allowlist.md). |
| `strictNamedArgs` | `bool` | inherits | This module's `strictNamedArgs` setting, overriding the top-level one ([Strict named arguments](#strict-named-arguments)). |

**The interpreter's own runtime types are never bridged (GEN-136).** A class of
`tom_d4rt` or `tom_d4rt_ast` that is, or implements, `RuntimeType` or
`RuntimeValue` (`BridgedClass`, `BridgedInstance`, `InterpretedClass`, ...) is
left out without configuration, whether the barrel exports it or a kept API
names it, and the generator prints a GEN-136 warning naming that API. A class
reference in a script evaluates to such an object, so a script has no use for
it as data. Other `tom_d4rt` classes, `D4rt` among them, are bridged as usual.

## Advanced entry shapes

### Proxy class entries

`proxyClasses` accepts a bare string (`CustomPainter`) or a map. The map form
unlocks the typed/variant proxy machinery (Category D). Full detail in
[proxy_class_generation.md](proxy_class_generation.md).

```yaml
d4rtgen:
  generateProxies: true
  proxiesOutputPath: lib/src/bridges/flutter_proxies.b.dart
  proxyClasses:
    - CustomPainter                      # simple: D4rtCustomPainter
    - className: CustomClipper
      proxyName: D4rtCustomClipper       # custom proxy name
      typeArgVariants:                   # one typed proxy per T
        - typeArg: Path                  #   first entry is the default arm
          defaultExpr: Path()
        - typeArg: Rect
          defaultExpr: Offset.zero & size
    - className: State                   # mixin-bearing variants
      mixinVariants:
        - SingleTickerProviderStateMixin
        - RestorationMixin
    - className: BoxScrollView           # super-formal defaults for an
      superArgDefaults:                  #   abstract base the proxy extends
        scrollDirection: Axis.vertical
        reverse: 'false'
        clipBehavior: Clip.hardEdge
```

The three map keys on a proxy entry are independent and may be combined:

| Proxy key | Type | Purpose |
| --- | --- | --- |
| `proxyName` | `String` | Override the generated proxy class name (default `D4rt<ClassName>`). |
| `mixinVariants` | `List<String>` | Emit one proxy variant per mixin so an interpreted subclass can mix in `SingleTickerProviderStateMixin` etc. |
| `typeArgVariants` | `List<{typeArg, defaultExpr}>` | Emit one typed proxy per type argument; the first entry is the default arm. |
| `superArgDefaults` | `Map<String,String>` | Default expressions for the **required** super-formal parameters of the abstract base the proxy extends, so the generated proxy can call `super(...)` without the script supplying them. Keys are parameter names; values are Dart expressions (quote bare literals like `'false'`). |

### Generic constructor entries

`genericConstructors` reifies a script's explicit type argument into a concrete
native generic (work the type-erased bridge constructor boundary cannot do).
Each entry has a `kind` discriminator. Full detail in
[generic_constructor_and_other_extensions.md](generic_constructor_and_other_extensions.md).

```yaml
d4rtgen:
  genericConstructors:
    - className: GlobalKey
      kind: namedPassthrough          # forwards named args to Class<T>(named…)
      typeArgVariants: [NavigatorState, ScaffoldState]
      namedArgs:
        - name: debugLabel
          type: String
    - className: ValueNotifier
      kind: nullableValue             # value is T ? Class<T>(v) : Class<T?>(v as T?)
      typeArgVariants: [int, String, double]
      includeDynamicArm: true         # adds a leading <dynamic> arm
```

A script's type argument is matched by its name with its own type arguments
taken off and its `?` kept: `GlobalKey<PopupMenuButtonState<String>>` matches
`PopupMenuButtonState`, `ValueNotifier<String?>` matches `String?`. A variant
written with type arguments (`PopupMenuButtonState<String>`) matches verbatim,
and each `nullableValue` variant `T` also gets a `T?` arm. The generated generic
constructor factories match the same way and give the primitives (`String`,
`int`, `double`, `bool`, `num`) a nullable arm; a nullable class argument
(`X<Widget?>`) takes their default, the bridge constructor.

### Generic interceptor entries

`genericInterceptors` templates the re-dispatch half of a type-arg-keyed
lookup (e.g. `RadioGroup.maybeOf<T>(context)`) that the bridge boundary would
otherwise collapse to `<dynamic>`. Emitted inline into `registerRelaxers()`.

```yaml
d4rtgen:
  genericInterceptors:
    - className: RadioGroup
      methodName: maybeOf
      isStatic: true
      typeArgVariants: [int, String]
      contextArgIndex: 0
      contextArgType: BuildContext
      fallbackExpr: null
```

### Recreator entries

`recreatorClasses` accepts a bare class name or `{className, innerTypes}`. When
`innerTypes` is omitted it defaults to `[String, int, double, bool, num]`.

```yaml
d4rtgen:
  recreatorClasses:
    - ValueListenableBuilder
    - className: Tween
      innerTypes: [double, Offset, Color]
```

## Registration facades & annotation directives

Two configuration *surfaces* live outside `buildkit.yaml`:

1. **Runtime registration facades** — `registerRelaxerFactory`,
   `registerInterfaceProxy`, `registerGenericConstructor` are called on the
   `D4rt` runtime to register what the generator emits (and to hand-register
   extras). They are documented on the runtime side — see the
   [tom_d4rt User Guide → Extension Registration and Facades](../../tom_d4rt/doc/d4rt_user_guide.md#extension-registration-and-facades).
   The generated `registerRelaxers()` / `registerGenericConstructors()` /
   proxy registrations call these for you.

2. **Annotation directives** — `@D4rtUserProxy` / `@D4rtUserRelaxer` let a
   downstream project declare proxy/relaxer generation for its **own** generic
   classes (including multi-type-parameter generics the auto-generator does not
   cover) without editing `buildkit.yaml`. They mirror the `@D4rtUserBridge`
   override convention. Full detail in
   [user_proxy_relaxer_annotations.md](user_proxy_relaxer_annotations.md) and,
   for hand-written member overrides, [user_bridge_user_guide.md](user_bridge_user_guide.md).

## Output files

The generator emits, per project: per-module `<outputPath>` bridges, a
`relaxers.b.dart` (wrappers + `registerRelaxers()` + `registerGenericConstructors()`),
an optional `proxies.b.dart`, a barrel, a `dartscript.b.dart` entry-point, and
an optional `d4rtrun.b.dart` test runner. See the README "Generated file
conventions" table for the full list and the `*.b.dart` header/extension rules.

Every file is written as the generator emits it: one declaration, table
entry or case per line, indented by its nesting, so a change to the bridged
API shows as a line diff. No formatter runs over the output (it had been most
of a large run's time). A package that runs `dart format` over its own code
should exclude its `*.b.dart` files, or the next generation rewrites them
back.

## See also

- [index.md](index.md) — documentation map (the four mechanism areas A–D).
- [bridgegenerator_user_guide.md](bridgegenerator_user_guide.md) — quick start.
- [d4rt_generator_cli_user_guide.md](d4rt_generator_cli_user_guide.md) — the `d4rtgen` CLI.
- [generics_wrapper_and_type_relaxation_strategy.md](generics_wrapper_and_type_relaxation_strategy.md) — why relaxers (A/B) exist.
