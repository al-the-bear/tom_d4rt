# D4rt Bridge Generator — Testing Strategy

This document describes the end-to-end testing strategy for the D4rt bridge generator (`tom_d4rt_generator`). It covers the D4rtTester infrastructure, test script conventions, user bridge verification, and issue tracking workflow.

---

## Overview

The bridge generator tests use a **subprocess-based end-to-end strategy**: bridges are generated in-memory, a test runner is produced, and D4rt scripts are executed in a subprocess with structured output capture. This validates the full pipeline from config loading through bridge generation to runtime execution.

**Key principle:** Tests exist to find bugs, not to work around them. When a test reveals a generator defect, document it in `doc/issues.md` — do not modify tests to avoid the failure.

**Test coverage tracking:** See `tom_d4rt_generator/doc/test_coverage.md` for the complete feature inventory, coverage status per feature, and gap analysis. Update it when adding new tests.

---

## Environment Reconstruction Framing

The bridge generator's purpose is to **reconstruct the full API surface** of host Dart packages so that interpreted scripts see the exact same environment as compiled code. This framing is critical when evaluating bugs, missing features, and test requirements.

### The Core Principle

> **If it works in compiled Dart, it must work in the bridged environment too.**

When a script runs against generated bridges, it should behave identically to the same code compiled natively. Every class, method, constructor, operator, constant, and type relationship that the script can access in compiled Dart must be present and functional in the bridged environment.

### Applying the Principle to Bugs and Requirements

When evaluating whether something is a bug or a missing feature, ask:

1. **Does this work in compiled Dart?** If yes → the bridge generator must support it.
2. **What would the script author expect?** They write standard Dart — they don't know or care about bridging internals.
3. **Is the generated environment complete?** Missing members mean the script will fail at runtime with "not found" errors, even though the code is syntactically and semantically correct.

### Examples

| Scenario | Compiled Dart | Bridge Requirement |
| ---------- | --------------- | -------------------- |
| `await obj.fetchData()` | Works — async method returns Future | Bridge must return the Future from the host method |
| `for (var x in obj.items())` | Works — sync* method returns Iterable | Bridge must return the Iterable from the host generator method |
| `await for (var e in obj.events())` | Works — async* method returns Stream | Bridge must return the Stream from the host generator method |
| `print(MyClass.maxCount)` | Works — static const is accessible | Bridge must expose the const value (override not needed — would violate const contract) |
| `var s = Stack()` | Works — implicit default constructor | Bridge must emit constructor bridge (GEN-042) |
| `transform(list, (x) => x * 2)` | Works — closure passed as argument | Bridge must wrap InterpretedFunction into native closure (GEN-005) |

### Dart Generators Are Just Methods

Dart generators (`sync*`/`async*`) are not special declarations — they are **regular methods with a body modifier** that changes the return mechanism. They can appear as:

- **Top-level functions** (ASYNC02, ASYNC03)
- **Instance methods** on classes (ASYNC06, ASYNC07)
- **Static methods** on classes (ASYNC08)

The generator's class analysis must recognize these return types (`Iterable<T>`, `Stream<T>`) and produce method bridge adapters that correctly pass through the returned iterable or stream. The interpreter already supports `for-in` and `await for` — the bridge just needs to wire the host method into the environment so its return value reaches the script.

### What This Means for Testing

Tests should verify that the **script-visible behavior** matches compiled Dart, not just that the generator produces syntactically valid code. A test passes when the script runs identically to how it would run if compiled. A test fails when the bridged environment is incomplete or behaves differently from the compiled version — this is always a generator bug, not a test problem.

---

## Architecture

```text
D4rtTester (test process)              Subprocess (generated test runner)
───────────────────────                ──────────────────────────────────
1. generateBridges(config)
   → bridge files + test runner
   (in-memory, same process)

2. Process.start('dart',
   ['run', 'bin/d4rtrun.b.dart',
    '--test', scriptFile])             → _runTestScript(scriptFile)
                                           │
                                           ├─ runZonedGuarded(
                                           │    () { d4rt.execute(source) },
                                           │    onError: capture exceptions,
                                           │    zoneSpec: capture print(),
                                           │  )
                                           │
   ← stdout: ###D4RT_TEST_RESULT###    ← _emitTestResult(output, exceptions)
     {"output":"...","exceptions":[]}

3. timeout? → process.kill()

4. D4rtTestResult.fromTestProcess()
     → .success / .timedOut / .exceptions / .processOutput
```

### Components

| Component | Location | Purpose |
| ----------- | ---------- | --------- |
| `D4rtTester` | `lib/src/testing/d4rt_tester.dart` | Generates bridges in-memory, spawns subprocess, enforces timeout |
| `D4rtTestResult` | `lib/src/testing/d4rt_test_result.dart` | Parses `###D4RT_TEST_RESULT###` JSON marker from subprocess stdout |
| `BuildConfigLoader` | `lib/src/build_config_loader.dart` | Loads `BridgeConfig` from a project's `buildkit.yaml` |
| `d4rt_tester_test.dart` | `test/d4rt_tester_test.dart` | Main test file with groups for each example project |

---

## Example Projects

Each example project in `example/` is a standalone Dart project with:

- `pubspec.yaml` — depends on `tom_d4rt` (path dependency)
- `buildkit.yaml` — bridge generation config (`d4rtgen:` section)
- `lib/` — source code to be bridged
- `test/` — D4rt test scripts (not `package:test` tests — plain Dart scripts run by the interpreter)

| Project | What It Tests |
| --------- | --------------- |
| `example_project` | Classes, constructors, enums, enum fields |
| `user_guide` | Calculator/Greeter classes (basic bridging) |
| `user_reference` | User, Product, Order models (complex types) |
| `userbridge_override` | User bridges: MyList, globals, top-level functions |
| `dart_overview` | Declarations, generics, implicit constructors, enhanced enums |
| `userbridge_user_guide` | User bridges: Vector2D/Matrix2x2 operators with print markers |

---

## Test Script Conventions

D4rt test scripts are **plain Dart files** executed by the D4rt interpreter, not `package:test` tests. They follow this pattern:

### Structure

```dart
// D4rt test script for <project>
// Tests <what is being tested>

import 'package:<project>/<barrel>.dart';

void main() {
  var errors = <String>[];

  // ── Test section ─────────────────────────────────────────────────

  var result = someOperation();
  if (result != expected) errors.add('description, got $result');

  // ── Summary ──────────────────────────────────────────────────────

  if (errors.isEmpty) {
    print('ALL_TESTS_PASSED');
  } else {
    print('FAILURES:');
    for (var e in errors) {
      print('  - $e');
    }
  }
}
```

You can use try-catch in the tests to capture errors to report the test result better. Sometimes exception might be expected, too.

### Rules

1. **Error collection pattern** — Collect errors in a `List<String>`, report at the end
2. **Success marker** — Print `ALL_TESTS_PASSED` (or a specific marker like `ALL_ENUM_FIELD_TESTS_PASSED`) on success
3. **Section comments** — Use `// ── Section Name ──` dividers for readability
4. **No test framework** — These run inside D4rt, not with `package:test`
5. **Import the barrel** — Use the project's barrel export, not individual source files
6. **File location** — Place in `<project>/test/d4rt_test_<name>.dart`

---

## Test Ids

A test name starts with its id. Two kinds:

- **An issue's tests** carry the issue id: `GEN-076` in `gen076_required_nullable_test.dart`, `G-ISS-<n>` for the cases of `issue_sample_test.dart`. When one issue's file has several groups or tests, the first carries the issue id and the others a letter segment after it (`GEN-076-B`, `GEN-121-C`; issuekit reads no lower-case letter in an id), never the same id.
- **Every other test** carries its file's prefix and a number (`G-STAMP-<n>`, `F-SCE144-<n>`); a new test takes the next number of the prefix in the package (`grep -rhoE "G-ISS-[0-9]+" test | sort -t- -k3 -n | tail -1`).

Every id is unique in the package (the workspace rule: `dart/test_tracking.md` § ID Conventions): `issuekit :validate` reports a second use as `Duplicate <id>`. `tom_d4rt_exec` and `tom_ast_generator` hold copies of some of these tests (`generator_tests/`): a rename is made in every copy alike.

## Test File Structure (package:test)

Tests in `tom_d4rt_generator/test/` use `package:test` and follow two patterns:

1. **Generated code inspection** — Generate bridges, verify the code content
2. **D4rtTester subprocess execution** — Generate bridges, run D4rt script via subprocess

### Complete Test File Example

A typical generator test file structure:

```dart
@TestOn('vm')  // Required for subprocess tests
@Timeout(Duration(minutes: 2))  // Bridge generation + subprocess needs time

import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  late String testFixturesDir;
  late String tempOutputDir;

  setUpAll(() {
    testFixturesDir = p.join(Directory.current.path, 'test', 'fixtures');
    tempOutputDir = Directory.systemTemp.createTempSync('test_').path;
  });

  tearDownAll(() {
    try {
      Directory(tempOutputDir).deleteSync(recursive: true);
    } catch (_) {}
  });

  group('Feature Category', () {
    late String generatedCode;
    late BridgeGeneratorResult result;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
        sourceImport: 'test_source.dart',
        packageName: 'test_package',
        verbose: false,
      );

      final sourceFile = p.join(testFixturesDir, 'test_source.dart');
      final outputFile = p.join(tempOutputDir, 'test_output.dart');

      result = await generator.generateBridges(
        sourceFiles: [sourceFile],
        outputPath: outputFile,
        moduleName: 'test',
      );

      expect(result.errors, isEmpty, reason: 'Should generate without errors');
      generatedCode = await File(result.outputFiles.first).readAsString();
    });

    test('G-XX-1: feature description [2026-02-10 06:37] (PASS)', () {
      // Inspect generated code
      expect(generatedCode, contains('ExpectedPattern'));
    });
  });
}
```

### D4rtTester Pattern (for Example Projects)

```dart
group('<project_name>', () {
  late D4rtTester tester;
  late BridgeConfig config;

  setUpAll(() {
    final projectPath = p.join(_exampleRoot, '<project_name>');
    config = BuildConfigLoader.loadFromTomBuildYaml(projectPath)!;
    tester = D4rtTester(
      projectPath: projectPath,
      defaultTimeout: const Duration(seconds: 30),
    );
  });

  test('<descriptive name>', () async {
    final result = await tester.runScript(
      config,
      'test/d4rt_test_<name>.dart',
    );
    _expectSuccess(result, '<project_name>');
    expect(result.processOutput, contains('ALL_TESTS_PASSED'));
  });
});
```

### Helper

The `_expectSuccess()` helper provides detailed failure diagnostics:

```dart
void _expectSuccess(D4rtTestResult result, String projectName) {
  if (!result.success) {
    final buf = StringBuffer('$projectName test failed:\n');
    buf.writeln('  timedOut: ${result.timedOut}');
    buf.writeln('  exitCode: ${result.exitCode}');
    // ... exceptions, processOutput, processError
    fail(buf.toString());
  }
}
```

### Test Annotations

```dart
@Tags(['generation'])  // Runs the generator — see below. REQUIRED, and pinned
library;               // by G-GENTAG-1; the tag attaches to a library directive
@TestOn('vm')          // Subprocess execution requires VM
@Timeout(Duration(minutes: 2))  // Bridge generation + subprocess needs time
```

### A test that runs the generator is tagged `generation`

**Rule: if a test file mentions `BridgeGenerator(`, `generateBridges(`,
`checkBridgeFreshness`, `previewGeneration` or `D4rtTester(`, it carries
`@Tags(['generation'])`.** `test/generation_tag_coverage_test.dart`
(G-GENTAG-1) fails when one does not, and G-GENTAG-2 fails if the tag stops
being worth carrying.

**Why.** Such a test runs the analyzer over a project and its whole dependency
graph. That costs seconds when the workspace summary cache
(`<workspace>/.tom/analyzer-cache`) is warm, and minutes when it is cold — and
it is cold right after any dependency change, which is exactly when somebody
runs the suite. `package:test`'s default 30-second budget is a deadline for a
fixed amount of work; these tests do not have one. `dart_test.yaml` gives the
tag a `10x` factor, multiplying whatever the file or test already declares.

**What it looked like before.** A `TimeoutException` on whichever
generation-bound file happened to be loading when the machine was busy —
`d4rt_tester_test.dart` at 12 minutes once, `gen070` and `gen119` at 30 seconds
months later. Because it moved between files, raising one file's `@Timeout`
could never have fixed it, and the suite's headline count was not reproducible:
a real regression was indistinguishable from the noise.

**Reproducing it.** It does not appear on an idle machine with a warm cache —
two full runs passed while this was being diagnosed. Both stressors are needed:

```bash
CACHE=$(mktemp -d)                       # a cold summary cache, in isolation
for i in $(seq 1 16); do python3 -c "
import time
end = time.time() + 900
while time.time() < end: pass
" & done                                  # saturate the CPU
TOM_TOOL_CACHE=$CACHE dart test
pkill -f "end = time.time"
```

Use `TOM_TOOL_CACHE` rather than deleting `<workspace>/.tom/analyzer-cache`:
that cache is shared with every other session on the machine, and deleting it
costs them minutes.

Measured 2026-09-12 on mbp (10 cores): cold cache alone 3:07 green; load alone
4:31 green; both together 6:49 **red** — `G-GEN119-04`, 30 seconds, 1014/1.
With the tag: 6:03 and 6:26, green, twice. Setting the factor back to `1x`
reproduced the identical failure, which is what proves the tag is doing the
work rather than the run being lucky.

**The serial lane, if it is ever needed.** The tag also names the heavy set, so
`dart test --tags generation -j 1` and `dart test --exclude-tags generation`
split the suite without anyone re-deriving which files are which.

---

## Inline Script Testing with TestScriptRunner

Just like `tom_d4rt` tests can use inline scripts (embedded in the test code), generator tests can also use inline scripts instead of external test files. The key requirement is that **script execution must run in a separate process** to pick up the generated bridges—bridges are generated by the test runner process and cannot be imported in the same process.

### Why Subprocess Execution?

The bridge generator produces Dart source files that must be compiled/loaded. The test runner process **already has its imports resolved**, so it cannot dynamically import newly generated bridges. The solution is to:

1. Generate bridges in the test runner process
2. Execute the D4rt script in a **subprocess** with the generated bridges available
3. Capture subprocess output to verify test results

### TestScriptRunner Pattern

A `TestScriptRunner` can accept a script via stdin, eliminating the need for external test files:

```dart
/// TestScriptRunner - accepts D4rt script via stdin, executes in subprocess
class TestScriptRunner {
  final String projectPath;
  final Duration defaultTimeout;
  
  TestScriptRunner({required this.projectPath, this.defaultTimeout = const Duration(seconds: 30)});
  
  /// Run an inline script via subprocess
  Future<D4rtTestResult> runInlineScript(BridgeConfig config, String scriptSource) async {
    // Generate bridges to temp directory
    final bridges = await generateBridges(config);
    
    // Spawn subprocess with generated test runner
    // Pass script via stdin or temp file
    final result = await Process.run('dart', [
      'run', bridges.testRunnerPath,
      '--inline-script',
    ], input: scriptSource);
    
    return D4rtTestResult.fromProcess(result);
  }
}
```

### Inline Script Test Example

```dart
test('G-XX-1: inline calculator test [2026-02-10 06:37] (PASS)', () async {
  final result = await runner.runInlineScript(config, '''
    import 'package:calculator/calculator.dart';
    
    void main() {
      var errors = <String>[];
      
      var calc = Calculator();
      var sum = calc.add(2, 3);
      if (sum != 5) errors.add('add(2,3) = \$sum, expected 5');
      
      if (errors.isEmpty) {
        print('ALL_TESTS_PASSED');
      } else {
        for (var e in errors) print('FAIL: \$e');
      }
    }
  ''');
  
  _expectSuccess(result, 'inline calculator');
  expect(result.processOutput, contains('ALL_TESTS_PASSED'));
});
```

### Benefits of Inline Scripts

- **Self-contained tests**: Script and assertions in one place
- **Easier debugging**: See the test script right next to the expectations
- **Simpler test authoring**: No need to create separate test script files
- **Same subprocess isolation**: Still runs in separate process with generated bridges

### When to Use Each Approach

| Approach | Use When |
| ---------- | ---------- |
| **External script files** | Large scripts, shared across tests, complex multi-file scenarios |
| **Inline scripts** | Simple verification, self-documenting tests, quick feature checks |

---

## User Bridge Verification

User bridges override specific methods/operators in generated bridge code with custom implementations. The testing strategy uses **print markers** to verify that user bridge code runs instead of generated code.

### How It Works

1. **User bridge classes** print a marker when their override methods execute:

   ```dart
   @override
   BridgedMethodAdapter? get overrideOperatorPlus => (visitor, instance, args, namedArgs, typeArgs) {
     print('[Vector2DUserBridge] operator+ called');
     // actual implementation...
   };
   ```

2. **D4rt test scripts** exercise the bridged operators/methods, which triggers the print markers

3. **Test assertions** verify both correctness AND that user bridge code ran:

   ```dart
   // Verify functional correctness
   expect(result.processOutput, contains('ALL_TESTS_PASSED'));

   // Verify user bridge code executed (not generated code)
   expect(
     result.processOutput,
     contains('[Vector2DUserBridge] operator+ called'),
     reason: 'Vector2D operator+ should use user bridge code',
   );
   ```

### Print Marker Convention

```text
[<UserBridgeClassName>] <operation> called
```

Examples:

- `[Vector2DUserBridge] operator+ called`
- `[Vector2DUserBridge] binary operator- called`
- `[Vector2DUserBridge] unary operator- called`
- `[Matrix2x2UserBridge] operator[] called`
- `[Vector2DUserBridge] dot() called`

### User Bridge Requirements

User bridge classes **must** have:

1. `extends D4UserBridge` — base class for user bridge overrides
2. `@D4rtUserBridge('package:<pkg>/src/<file>.dart')` — annotation linking to the bridged source file (required by the scanner — without it the class is ignored with a warning)

### User Bridge Method Signatures

Override methods must match the bridge system's adapter typedefs:

| Override Type | Signature |
| --------------- | ----------- |
| Method/Operator | `BridgedMethodAdapter`: `(InterpreterVisitor, Object, List<Object?>, Map<String, Object?>, List<RuntimeType>?)` |
| Instance Getter | `BridgedInstanceGetterAdapter`: `(InterpreterVisitor?, Object)` |
| Constructor | `BridgedConstructorCallable`: `(InterpreterVisitor, List<Object?>, Map<String, Object?>)` |

### Override Naming Conventions

**Per-class overrides** (in `FooUserBridge extends D4UserBridge`):

| Dart Member | Override Property Name |
| ------------- | ---------------------- |
| `Foo()` (default ctor) | `overrideConstructor` |
| `Foo.named()` | `overrideConstructorNamed` |
| `myMethod()` | `overrideMethodMyMethod` |
| `get myProp` | `overrideGetterMyProp` |
| `set myProp=` | `overrideSetterMyProp` |
| `static get instance` | `overrideStaticGetterInstance` |
| `static set config=` | `overrideStaticSetterConfig` |
| `static create()` | `overrideStaticMethodCreate` |
| `toString()` | `overrideMethodToString` |
| `operator+` | `overrideOperatorPlus` |
| `operator-` | `overrideOperatorMinus` |
| `operator- (unary)` | `overrideOperatorUnaryMinus` |
| `operator*` | `overrideOperatorMultiply` |
| `operator[]` | `overrideOperatorIndex` |
| `operator[]=` | `overrideOperatorIndexAssign` |
| `nativeNames` | `List<String> get nativeNames` |

**Global overrides** (in `GlobalsUserBridge extends D4UserBridge`):

| Global Member | Override Property Name |
| --------------- | ---------------------- |
| Global variable `appName` | `overrideGlobalVariableAppName` |
| Global getter `vscode` | `overrideGlobalGetterVscode` |
| Top-level function `greet()` | `overrideGlobalFunctionGreet` |

### User Bridge Design Gaps

The following features are **not yet covered** by the user bridge override design (`userbridge_override_design.md`):

| Gap | Description | Affected Features |
| ----- | ------------- | ------------------- |
| Global setter override | No `overrideGlobalSetter{Name}` pattern for top-level setters | TOP28 |
| Enhanced enum overrides | Not explicitly documented, but should work via standard `overrideMethod{Name}` on enum bridges | TOP09–TOP12 |

**Reference documents:**
- `doc/user_bridge_user_guide.md` — practical user guide
- `doc/userbridge_override_design.md` — full design specification

---

## Dual Testing: Generator Coverage vs User Bridge Tests

Bridge generator testing involves **two distinct concerns** that are tested separately:

### Generator Coverage Tests

Coverage tests verify that the **generator output works correctly** for each Dart language feature. They test whether the bridge generator properly handles classes, constructors, enums, mixins, generics, operators, etc.

- **What they test:** The generated bridge code itself — can a D4rt script instantiate a bridged class, call its methods, read its fields, use its operators?
- **Test location:** `example/dart_overview/test/` (feature-specific scripts like `top01_concrete_class.dart`, `cls07_static_field.dart`)
- **Tracked in:** `doc/test_coverage.md` → "Coverage Test" column
- **Feature IDs:** TOP, CLS, CTOR, OP, PAR, GNRC, INH, ASYNC, TYPE, VIS (11 categories)
- **Test runner:** `test/d4rt_coverage_test.dart` — uses `D4rtTester.runScriptOnly()` (no regeneration per test)

### User Bridge Tests

User bridge tests verify that the **override mechanism works** — that user-written bridge code is invoked instead of the generated code. This is a separate concern from whether the generator output is correct.

- **What they test:** The user bridge override system — does `overrideOperatorPlus` actually run when `+` is used? Does `overrideMethodMyMethod` intercept method calls?
- **Test location:** `example/userbridge_user_guide/test/` and `example/userbridge_override/test/`
- **Tracked in:** `doc/test_coverage.md` → "UB Test" column
- **Verification:** Print markers (e.g., `[Vector2DUserBridge] operator+ called`) confirm user bridge code executed

### Which Features Need Which Tests

| Feature Category | Coverage Test | User Bridge Test | Rationale |
| ----------------- | --------------- | ------------------ | ----------- |
| Concrete class | ✅ Yes | ✅ Yes | Methods, getters, constructors can all be overridden |
| Abstract class | ✅ Yes | ✅ Yes | Subclass methods/getters can be overridden on the abstract bridge |
| Sealed/base/interface/final class | ✅ Yes | ✅ Yes | Same as concrete — subtypes have overridable members |
| Mixin class | ✅ Yes | ✅ Yes | Methods and getters applied via mixin can be overridden |
| Mixin | ✅ Yes | ✅ Yes | Mixin methods/getters can be overridden on the mixin bridge |
| Simple enum | ✅ Yes | not needed | Simple enums have no custom methods to override |
| Enhanced enum (fields/methods) | ✅ Yes | ✅ Yes | Custom methods on enhanced enums can be overridden |
| Constructors | ✅ Yes | ✅ Yes | Constructors can be overridden via `overrideConstructor{Name}` |
| Instance methods | ✅ Yes | ✅ Yes | Methods can be overridden via `overrideMethod{Name}` |
| Instance fields/getters | ✅ Yes | ✅ Yes | Getters can be overridden via `overrideGetter{Name}` |
| Operators | ✅ Yes | ✅ Yes | Operators are a primary user bridge use case |
| Static members | ✅ Yes | ✅ Yes | Static getters/setters/methods overridable via `overrideStaticGetter/Setter/Method{Name}` |
| Top-level functions | ✅ Yes | ✅ Yes | Can be overridden via `overrideGlobalFunction{Name}` |
| Top-level variables | ✅ Yes | ✅ Yes | Can be overridden via `overrideGlobalVariable{Name}` |
| Top-level getters | ✅ Yes | ✅ Yes | Can be overridden via `overrideGlobalGetter{Name}` |
| Top-level setters | ✅ Yes | — | Design gap: no `overrideGlobalSetter{Name}` pattern defined yet |
| Top-level consts | ✅ Yes | not needed | Constants cannot be overridden |
| Extensions / extension types | ✅ Yes | not supported | Extensions use static dispatch, not overridable |
| Typedefs | ✅ Yes | not needed | Type aliases have no behavior to override |
| Parameters | ✅ Yes | not needed | Parameter styles tested via method/constructor UB tests |
| Generics | ✅ Yes | ✅ Yes | Generic classes have overridable methods and constructors |
| Inheritance | ✅ Yes | ✅ Yes | Inherited/overridden methods can be overridden via user bridges |
| Special types (records, nullable) | ✅ Yes | not needed | Type handling is a generator concern |
| Visibility & exports | ✅ Yes | not needed | Infrastructure feature, no runtime behavior to override |

### UB Test Column Values

The "UB Test" column in `doc/test_coverage.md` uses these values:

| Value | Meaning |
| ------- | --------- |
| `e2e: <project>` | Covered by an existing e2e test in the named example project |
| `ub_<name>` | Covered by a dedicated user bridge test script |
| `not needed` | Feature has no user-overridable behavior |
| `not supported` | Generator doesn't support user bridging for this feature |
| `—` | Not yet tested (needs a user bridge test) |
| `🔲` | Cannot test yet (blocked by unimplemented generator feature) |

---

## Freshness of Committed Bridges

Script tests such as `D4rtTester.runScriptOnly()` run against the *committed*
`*.b.dart` files and never regenerate them, and outside the Flutter twins no
test suite regenerates as a side effect. A generator change can therefore land
with every suite green while every consumer still tests its old bridges.

`checkBridgeFreshness(projectPath)` (`lib/src/bridge_freshness.dart`) closes
that gap: it regenerates a package from its own `buildkit.yaml` and compares the
result with the committed files, ignoring the `// Generated:` line. Consumers
assert it in one test (see the README, "Checking that committed bridges are
current").

That line carries the generator version as well as the time
(`lib/src/generated_stamp.dart`), which is why the version costs no freshness:
every comparison of generated output — this gate, the example ratchet, the
flutter corpus — drops the whole line. Any new emitter must write
`generatedStampLine()` in its header; G-FRESH-08 checks the four files the
fixture produces and PROXY-A2-10 checks the proxy file.

It runs the unmodified `generateBridges` through `previewGeneration`
(`lib/src/generation_preview.dart`), which wraps the scratch overlay in
`lib/src/scratch_overlay.dart`: writes to package `*.b.dart` files go into
`.dart_tool/tom_d4rt_generator/<purpose>/<run>/`, reads see those copies only
where the run wrote one, and the result is every file written, classed as
`created` / `changed` / `unchanged` against the package. `d4rtgen --dry-run`
is the other caller — it runs the CLI's own generation path the same way and
prints that list (D4GEN-DRY-1..3 in `test/v2/d4rtgen_dry_run_test.dart`) — so a
dry run and the freshness gate classify a change the same way. They do not yet
generate the same way: the gate drives `bridge_api.dart`'s `generateBridges`,
the CLI drives the v2 executor's own orchestration, and the two can drift
(sce28).
A dry run must never grow its own "is this a dry run?" checks at write sites:
the overlay is what makes every current and future writer safe. Two
constraints shaped that design and must survive any change to it:

- **Do not re-root the configured output paths.** The generator derives content
  from them — the test runner chooses between a `package:` and a relative import
  from its own location, and quotes its path in usage comments — so re-rooted
  generation is not byte-comparable, and every package reads as stale.
- **Do not redirect reads.** Packages import their own generated files
  (`tom_d4rt_dcli` imports its `dartscript.b.dart`); with reads redirected the
  analyzer meets one library under two URIs and fails with a library-cycle
  error.

`test/example_bridges_fresh_test.dart` applies the check to every `example/`
project with a `d4rtgen:` section — the projects `buildkit_skip.yaml` hides from
workspace scans. It is a ratchet: examples on its `knownStale` list must still
be stale, every other example must be fresh. The discovery, resolution and
verdict live in `lib/src/testing/example_freshness.dart` (exported from
`testing.dart`), because `tom_d4rt_exec` and `tom_ast_generator` run the same
test over their own examples. Regenerate an example with
`dart run bin/d4rtgen.dart -s example/<name>` and delete its entry in the same
commit; the test fails until you do.

`test/example_resolution_test.dart` covers every `example/` project with a
`pubspec.yaml` — the script-only ones too — by asking pub whether it resolves
(`resolveIfUnresolved` in `lib/src/testing/package_resolution.dart`):
`dart pub get --offline`, then online only if that fails, then a read of the
package config for the one damage pub cannot see, a cached directory without
its `pubspec.yaml`. A stale config is repaired; a project that cannot resolve
fails with pub's own message. Do not replace the resolve with a cheaper
"`pubspec.yaml` is newer than the config" test: `dart pub get` rewrites neither
file when the resolution is unchanged, so that comparison stays "stale"
forever. `D4rtTester.prepareBridges` runs the same step, so an unresolvable
example fails there with the cause rather than with a compile error.

**Resolving is not the same as resolving the way this package does.** The same
file also asserts parity, per example, with `compareFixtureResolution`
(`lib/src/testing/fixture_resolution_parity.dart`). An example reaches this
package by `path:`, and a path dependency supplies the SOURCE but not the
RESOLUTION: the example compiles this package's current `lib/` against the
EXAMPLE's lock. So an example can resolve perfectly and still type-check
current first-party source against an old third-party dependency. What the
reader is shown is a compile error inside `../../lib/` — a directory the
example does not own, whose contents are correct — and the pubspec that is
wrong names no version at all. Measured in `tom_d4rt_exec`: every
`example/*/pubspec.lock` pinned `tom_d4rt_ast` 0.19.0 against a lib needing
0.20.x, surfacing as `The getter 'Logger' isn't defined for the type
'ModuleLoader'` and costing a full triage cycle (scd9_aicx). Lock files are
gitignored, so the drift never appears in `git status`.

Only the host's RUNTIME dependencies are compared — `direct main` and
`transitive` in the lock, the ones its `lib/` is compiled against. Comparing
every shared hosted package instead reports benign differences: measured across
the three packages with examples, all seven were `lints`, a dev-only ruleset no
library imports. The repair is `dart pub get` in the named fixture.

`test/bridge_freshness_test.dart` pins both the verdicts and the absence of
writes, the latter by snapshotting the fixture before and after each check.
Keep that snapshot relative to the fixture root: the fixture lives under this
package's `.dart_tool/`, so filtering `.dart_tool` from absolute paths drops
every entry and makes the comparison vacuously equal. The fixture also asserts
that its snapshot names the bridge file, which catches an empty snapshot
directly. After changing either file, inject the fault — turn redirection off
by changing the default `redirectedSuffix` — and confirm the five gate tests
fail on the snapshot assertion before trusting a green run.

## Issue Tracking Workflow

When a test reveals a generator bug:

1. **Do NOT modify the test** to work around the failure
2. **Document the issue** in `tom_d4rt_generator/doc/issues.md`:
   - Add entry to the index table at the top (GEN-NNN, title, status, date)
   - Add detailed section with: description, root cause, affected constructs, reproduction steps
3. **Leave the test failing** — it serves as a regression test for when the fix is implemented
4. **Label tests with the issue ID** in the test name (e.g., `'GEN-041: enhanced enum fields'`)

### Issue ID Format

```text
GEN-NNN
```

Sequential numbering. Current issues file: `tom_d4rt_generator/doc/issues.md`.

---

## Running Tests

```bash
# Run all D4rtTester e2e tests
cd tom_ai/d4rt/tom_d4rt_generator
dart test test/d4rt_tester_test.dart

# Run a specific group
dart test test/d4rt_tester_test.dart --name "userbridge_user_guide"

# Run with verbose output
dart test test/d4rt_tester_test.dart -r expanded
```

### Expected Results

Tests for known bugs (GEN-041, GEN-042) are expected to fail. The passing baseline is all tests not tagged with a GEN issue ID.

---

## Adding a New Example Project

1. **Create the project** in `example/<name>/`:
   - `pubspec.yaml` with `tom_d4rt` path dependency
   - `analysis_options.yaml` including the workspace root config
   - `lib/` with source code and barrel file
   - `buildkit.yaml` with `d4rtgen:` section

2. **Generate bridges**:

   ```bash
   cd example/<name>
   dart run tom_d4rt_generator:d4rtgen
   ```

3. **Create D4rt test script** in `test/d4rt_test_<name>.dart`:
   - Use the error collection pattern
   - Print `ALL_TESTS_PASSED` on success
   - For user bridges, add print markers in override methods

4. **Add test group** in `test/d4rt_tester_test.dart`:
   - `setUpAll`: load config, create tester
   - `test`: run script, assert `_expectSuccess` + `contains('ALL_TESTS_PASSED')`
   - For user bridges: also assert print markers appear in output

5. **Run `dart analyze`** on both the example project and the generator
6. **Run `dart test`** to verify

---

## Test Results Tracking with Testkit Baselines

Test results are tracked using **testkit baselines** in `testlog/baseline_MMDD_HHMM.csv`. The most recent baseline file is the currently relevant one.

### Running Tests

Use `testkit` commands from the project root (e.g., `tom_d4rt_generator/`):

```bash
# Run all tests and compare against baseline
testkit :test

# Create a new baseline (after confirming test state is acceptable)
testkit :baseline

# Run tests with dart test directly (for targeted debugging)
dart test --reporter compact
```

### Baseline CSV Format

The baseline file has these columns:

| Column | Description |
| -------- | ------------- |
| **ID** | Test ID (e.g., `G-TE-1`) extracted from the test name |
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

### Test ID Convention

Tracked tests use a structured naming convention in the test code:

```dart
test('G-TE-1: T.runtimeType bypasses type erasure [2026-02-10 08:00] (FAIL)', () {
  // test code
});
```

#### Format

`<ID>: <description> [<creation date>] (<expected result>)`

- **ID**: Unique identifier with `G-` prefix (Generator) followed by category
- **Description**: Brief explanation of what the test validates
- **Creation date**: When the test was first created (YYYY-MM-DD HH:MM)
- **Expected result**: `FAIL` for known limitations/bugs, `PASS` for tests expected to pass

#### ID Categories

| Prefix | Category | Example |
| -------- | ---------- | --------- |
| `G-TE-n` | Type erasure | G-TE-1 |
| `G-CB-n` | Callback wrapping | G-CB-1 |
| `G-GB-n` | Global bridge | G-GB-1 |
| `G-UB-n` | User bridge overrides | G-UB-1 |
| `G-TOP-n` | Top-level coverage | G-TOP-12 |
| `G-CLS-n` | Class member coverage | G-CLS-6 |
| `G-PAR-n` | Parameter coverage | G-PAR-6 |
| `G-GNRC-n` | Generics coverage | G-GNRC-7 |
| `G-OP-n` | Operator coverage | G-OP-8 |
| `G-ASYNC-n` | Async feature coverage | G-ASYNC-1 |
| `G-TYPE-n` | Type feature coverage | G-TYPE-1 |

#### Benefits

- **Traceability**: ID allows cross-referencing between baseline results and test code
- **History**: Creation date shows when test was introduced
- **Searchability**: Easy to find specific tests by ID in codebase

### Expected Failures

Tests marked `(FAIL)` in their name are known limitations:
- `G-TE-*`: Type erasure (Dart limitation)
- `G-TOP-12/13`: Enum edge cases (Dart limitation)
- `G-GNRC-7`: F-bounded polymorphism (Dart limitation)
- `G-TYPE-*`: Record types (not dynamically creatable)

---

## Pre-Release Integration Test

Before releasing a new version of `tom_d4rt_generator`, you **must** run the generator against `tom_d4rt_dcli` and verify the generated bridges compile cleanly.

### Why tom_d4rt_dcli?

`tom_d4rt_dcli` is the production D4rt bridge package that bridges the DCli shell scripting library and VS Code scripting APIs. It exercises:

- **Multiple modules** (cli_api, tom_vscode_scripting_api, dcli, tom_chattools)
- **External package bridging** (dcli, dcli_core)
- **Complex exclusion patterns** (skipReExports, excludePatterns, excludeSourcePatterns)
- **Real-world API surfaces** with hundreds of classes, functions, and types
- **Barrel file generation** and test runner generation

If the generator produces valid bridges for `tom_d4rt_dcli`, it is likely to work correctly for other projects.

### Integration Test Procedure

1. **Navigate to tom_d4rt_dcli**:

   ```bash
   cd tom_ai/d4rt/tom_d4rt_dcli
   ```

2. **Ensure dependencies are current**:

   ```bash
   dart pub get
   ```

3. **Run the generator**:

   ```bash
   dart run tom_d4rt_generator:d4rtgen --verbose
   ```
   
   Expected output: `✓ Complete` with no errors.

4. **Verify generated code compiles**:

   ```bash
   dart analyze lib/
   dart analyze bin/
   ```
   
   Expected output: `No issues found!` for both directories.

### Automated Check

The following command sequence performs the full integration test:

```bash
cd tom_ai/d4rt/tom_d4rt_dcli && \
dart pub get && \
dart run tom_d4rt_generator:d4rtgen && \
dart analyze lib/ && \
dart analyze bin/
```

All commands must succeed for the release to proceed.

### What to Do If It Fails

1. **Generator crash**: Debug the crash in the generator code, fix, and retry
2. **Analyzer errors in generated code**: The generator produced invalid Dart — fix the generator templates
3. **Warnings**: Some warnings (like missing exports) may be acceptable if intentional; compile errors are not

---

## Related Documentation

- `testlog/baseline_*.csv` — Test result baselines (most recent is current)
- `doc/issues.md` — Bug and issue documentation
- `doc/test_coverage.md` — Feature coverage matrix
