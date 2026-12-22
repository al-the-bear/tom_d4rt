# D4rt Generator CLI User Guide

The D4rt Bridge Generator provides a command-line interface (CLI) called `d4rtgen` for generating bridges without using `build_runner`. This is useful for:

- Quick generation during development
- CI/CD pipelines where build_runner overhead is undesirable
- Projects that don't use build_runner
- Batch processing multiple projects in a workspace

## Related Documentation

This tool uses the shared CLI infrastructure from **tom_build_base**:

- [CLI Tools Navigation](https://github.com/al-the-bear/tom_basics/blob/main/tom_build_base/doc/cli_tools_navigation.md) — Standard CLI commands, execution modes, and navigation options
- [Build Base User Guide](https://github.com/al-the-bear/tom_basics/blob/main/tom_build_base/doc/build_base_user_guide.md) — Configuration loading, project discovery, and workspace mode

## Installation

The CLI is included with the `tom_d4rt_generator` package. Add it as a dev dependency:

```bash
dart pub add --dev tom_d4rt_generator
```

## Basic Usage

```bash
# Generate bridges for current directory
d4rtgen

# Or run via dart run
dart run tom_d4rt_generator:d4rtgen
```

## Command-Line Options

### Tool-Specific Options

| Option | Short | Description |
| -------- | ------- | ------------- |
| `--version` | | Display the version of the D4rt Bridge Generator |
| `--config=<file>` | `-c` | Path to specific `d4rt_bridging.json` file |
| `--verbose` | `-v` | Show detailed output during generation |
| `--list` | `-l` | List projects that would be processed (no action) |
| `--dry-run` | `-n` | Report the files a run would write and how each differs from the project's copy; write nothing |
| `--force` | `-f` | Rewrite every generated file, also one whose code is unchanged (its `// Generated:` line then carries this run) |
| `--show` | | With `--list`, show buildkit.yaml d4rtgen configuration for each project |
| `--timings` | | Print a timing breakdown after the run: time per phase and how often each source file was resolved |
| `--verify-output` / `--no-verify-output` | | Analyse the files the run wrote and fail on any error or warning in them (default: on) |
| `--help` | `-h` | Show usage help |

### Unchanged Files and `--force`

A run leaves a generated file as it is when the code it produces is the same
and only the `// Generated:` line would change: a new generator release that
emits the same code, or a build that regenerates every package, leaves no
working-tree changes behind. The stamp then names the run that last changed
the file's code. `d4rtgen --force` rewrites every file, with a stamp of now;
`buildkit --force :d4rtgen` passes it on.

### Output Verification (`--verify-output`)

After writing, d4rtgen analyses the files it wrote and fails the run on any
error or warning inside them; problems elsewhere in the package do not count.
A lint never fails it, whatever its severity.

The files are analysed in the package's own resolution, but under the
generator's options, not the package's `analysis_options.yaml`: the
analyzer's defaults, with no strict modes and no lints. A package's settings
can therefore neither fail the verification (a strict mode, a lint raised to
`warning`) nor hide a defect from it (an error code set to `ignore`). The
options file the analysis uses is written to
`.dart_tool/tom_d4rt_generator/verify_analysis_options.yaml`.

`--no-verify-output` skips the verification. It takes about as long as a
`dart analyze` of the written files: about a minute for the 21 files of a
Flutter bridge package, a few seconds for a small one.

What a package's own `dart analyze` sees in the generated files is governed
by their header: besides the generator's known, reviewed codes, every file
carries `// ignore_for_file: type=lint, strict_raw_type,
inference_failure_on_instance_creation, inference_failure_on_function_invocation`.
Lints, also raised ones, and the findings only the strict modes
`strict-inference` and `strict-raw-types` report are therefore not reported in
generated code. `strict-casts` is not silenced.

### Timing Breakdown (`--timings`)

`d4rtgen --timings` prints, after the run, where its time went. Each phase
shows how often it ran, its *self* time (without the phases nested in it) and
its *inclusive* time. The self times add up to the total; what no phase
covers is listed as `unattributed`.

```text
d4rtgen timings (--timings), total 24.85 s

Phase                                                 Calls  Self s  Self %  Inclusive s
----------------------------------------------------  -----  ------  ------  -----------
summary cache stage                                       1    0.72   2.9 %         0.72
module generation (emission, the rest)                   14    9.51  38.3 %        18.50
export parsing                                           14    3.01  12.1 %         3.01
library resolution (getLibraryByUri)                   3029    0.80   3.2 %         0.80
element extraction (classes)                            644    2.03   8.2 %         2.03
relaxers                                                  1    1.83   7.4 %         2.03
output write                                             19    0.33   1.3 %         0.33
...

Per-file passes
  parseFile (classes): 1558 call(s), 644 distinct file(s)
  library resolution: 3029 call(s), 644 distinct file(s)
  element extraction from the run cache: 2385 call(s), 644 distinct file(s)
```

The phases are the summary-cache stage, the user-bridge pre-scan, each
module's generation (its self time is the code emission), the export walk,
analysis-context creation, library resolution, element extraction, the
registration files, proxies, relaxers, writing and, with
`--verify-output`, the verification. The per-file passes count how often a
source file is resolved and walked: each file is extracted once per run, and
every later pass over it is served from the run's cache.

`--timings` only measures: the generated files are byte-identical with and
without it. From the API, wrap the call:

```dart
final timings = GenerationTimings();
await timings.run(() => generateBridges(config: config, projectPath: dir));
print(timings.report());
```

**Path dependencies are read from summaries.** The summary-cache stage gives
every `path` dependency a summary keyed by the content of its `pubspec.yaml`
and `lib/` files, so a path package is analysed from source only on the first
run after it changes. `generateBridges(cachePathDependencies: false)` turns
this off; the generated files are the same either way.

### Dry Run (`-n, --dry-run`)

`d4rtgen -n` runs the full generation but writes nothing to the project. It
reports every file a real run would write, and how each relates to the copy
the project has:

```text
[DRY RUN] tom_ai/d4rt/tom_d4rt_generator/example/user_guide: a run would write 5 file(s); nothing was written.
  unchanged     bin/d4rtrun.b.dart
  unchanged     lib/d4rt_bridges.b.dart
  would change  lib/dartscript.b.dart
  would create  lib/src/d4rt_bridges/relaxers.b.dart
  would change  lib/src/d4rt_bridges/user_guide_bridges.b.dart
```

`unchanged` ignores the `// Generated:` header line, which differs on every
run. Use it before regenerating a package whose bridges should not move, or to
see what a generator upgrade would do to a consumer.

The generation runs for real, with its writes sent to a scratch directory under
the project's `.dart_tool/` that is deleted afterwards. So a dry run takes as
long as a normal one, reports any error a normal run would hit, and still
warms the analyzer summary cache, which lives outside the project. Progress
lines printed by the generator along the way may name the file paths it is
writing; the final `[DRY RUN]` report is the authority — nothing reached the
project.

### Workspace Navigation Options

These options provide consistent workspace traversal behavior across all Tom build tools (d4rtgen, astgen, versioner, compiler, etc.).

| Option | Short | Description |
| -------- | ------- | ------------- |
| `--scan=<dir>` | `-s` | Scan directory for all D4rt projects |
| `--recursive` | `-r` | Recursively process subprojects within each project |
| `--build-order` | `-b` | Sort projects in dependency build order |
| `--project=<pattern>` | `-p` | Project(s) to process (comma-separated, globs supported) |
| `--root[=<path>]` | `-R` | Workspace root (bare: detected, path: specified workspace) |
| `--workspace-recursion` | `-w` | Shell out to sub-workspaces instead of skipping |
| `--inner-first-git` | `-i` | Scan git repos, process innermost (deepest) first |
| `--outer-first-git` | `-o` | Scan git repos, process outermost (shallowest) first |
| `--exclude=<glob>` | `-x` | Exclude patterns (path-based globs) |
| `--exclude-projects=<pattern>` | | Exclude projects by name or path (e.g., `zom_*`) |
| `--recursion-exclude=<glob>` | | Glob patterns to exclude from recursive traversal |

### Workspace Root (`-R, --root`)

The `-R` option enables workspace-wide processing from any subdirectory:

```bash
# Auto-detect workspace root (bare -R)
d4rtgen -R -l

# Specify workspace root explicitly
d4rtgen -R /path/to/workspace

# Run from workspace root with recursive scanning
d4rtgen -R -r
```

When used without a path argument, the tool automatically detects the workspace root by looking for `buildkit_master.yaml`.

### Default Behavior

When no explicit navigation options are provided, the tool applies these defaults:
- `--scan .` (scan current directory)
- `--recursive` (enabled)
- `--build-order` (enabled)

This means running `d4rtgen` without arguments is equivalent to:

```bash
d4rtgen --scan=. --recursive --build-order
```

### Project Selection (`--project`)

The `--project` option supports multiple ways to specify projects:

- **Single project**: `--project=my_app`
- **Comma-separated**: `--project='project1,project2,project3'`
- **Glob patterns**: `--project='tom_*'` (matches projects starting with `tom_`)
- **Workspace-relative id globs**: `--project='xternal/tom_module_d4rt/*'`

Multiple patterns can be combined: `--project='tom_*_builder,tom_d4rt_*'`

A pattern is matched against each scanned project's id, name, folder name and
workspace-relative path — never against the filesystem as a shell would. So
`./*` and `./**/*` select nothing: the leading `./` is part of the pattern and
no project id starts with it. Use `--scan` to widen *where* the tool looks and
leave `--project` to say *which* of the projects found there to process; see
[Selecting projects](#selecting-projects---project-vs---scan).

A selector that matches no project fails the run (exit non-zero) rather than
generating nothing and reporting success — pass `--allow-empty` if matching
nothing is intended.

### Version Information

To display the version of the D4rt Bridge Generator:

```bash
d4rtgen --version
# or
d4rtgen version
```

Output example:

```text
D4rt Bridge Generator 1.0.0+0
```

### Error Handling

When invalid options or unknown arguments are provided, the CLI displays an error message followed by the full help text:

```bash
d4rtgen --unknown-option
# Error: Could not find an option named '--unknown-option'
# [followed by help text]

d4rtgen unknownarg
# Error: Unknown arguments: unknownarg
# [followed by help text]
```

## Configuration Sources

The CLI reads configuration from multiple sources, in order of precedence:

### 1. Project-Local buildkit.yaml (Highest Priority)

When processing a project (via `--scan`, `--project`, or `--recursive`), the tool checks for a `buildkit.yaml` with a `dartgen:` section in that project's directory. **Project-local config takes precedence over command-line options** for that specific project.

### 2. Command-Line Arguments

Command-line options apply when no project-local config exists.

### 3. buildkit.yaml in Current Directory (Fallback)

If no command-line options are provided, the CLI looks for `buildkit.yaml` in the current directory:

```yaml
# buildkit.yaml
dartgen:
  scan: .
  recursive: true
  exclude:
    - "**/test_*"
    - "**/zom_*"
  recursion-exclude:
    - "**/node_modules/**"
    - "**/build/**"
  verbose: true
```

This allows you to configure the CLI once and run `d4rtgen` without arguments.

When processing subprojects with `--recursive` or `--scan`, the tool also looks for `buildkit.yaml` in each subproject directory. If found, the `dartgen:` settings are used for that specific subproject, allowing per-project customization.

## Path Containment Rules

**All paths must be within the current working directory or project directory:**

- Command-line options (`--project`, `--scan`, `--config`) can only reference paths within the current working directory
- Project-local `buildkit.yaml` files can only reference paths within that project's directory
- Patterns starting with `..` (parent directory references) are not allowed
- To process projects across multiple directories, run from the workspace root

### 3. build.yaml (Per-Project)

If a project has a `build.yaml` file with D4rt generator configuration, the CLI uses it:

```yaml
# build.yaml
targets:
  $default:
    builders:
      tom_d4rt_generator:d4rt_bridge_builder:
        options:
          name: my_package
          generateBarrel: true
          generateDartscript: true
          modules:
            - name: all
              barrelFiles:
                - lib/my_package.dart
              outputPath: lib/src/d4rt_bridges/my_package_bridges.b.dart
```

### 4. d4rt_bridging.json (Per-Project Fallback)

If no `build.yaml` is found, the CLI looks for `d4rt_bridging.json`:

```json
{
  "name": "my_package",
  "generateBarrel": true,
  "generateDartscript": true,
  "modules": [
    {
      "name": "all",
      "barrelFiles": ["lib/my_package.dart"],
      "outputPath": "lib/src/d4rt_bridges/my_package_bridges.b.dart"
    }
  ]
}
```

## Project Detection

A directory is considered a D4rt project if it contains:
- `pubspec.yaml`, AND
- Either `build.yaml` (with `tom_d4rt_generator` or `d4rt_bridge_builder` config)
- Or `d4rt_bridging.json`
- Or `buildkit.yaml` with a `dartgen:` section

## Usage Examples

### Generate for Current Project

```bash
# Uses build.yaml or d4rt_bridging.json in current directory
d4rtgen
```

### Generate for Specific Project

`--project` selects by project **name** or workspace-relative **id**, not by
filesystem path — see [Selecting projects](#selecting-projects---project-vs---scan)
below.

```bash
# Process a project by name
d4rtgen --project=user_reference

# ...or by its full workspace-relative id
d4rtgen --project=example/user_reference

# With verbose output
d4rtgen -p user_reference -v

# When you have a path rather than a name, scan it instead
d4rtgen --scan=example/user_reference --not-recursive
```

### Selecting projects: `--project` vs `--scan`

`--scan=<path>` says *where to look* and takes a directory (default: the
current directory). `--project=<pattern>` says *what to pick* out of that tree
and takes names and workspace-relative ids, with globs.

A selector that matches nothing is an error: the run exits non-zero and names
both the selector and the root it was searched under, so the two common
mistakes — passing an absolute path, or passing a partial id such as
`core/tom_core_d4rt` instead of the full `tom_ai/core/tom_core_d4rt` — report
themselves instead of looking like successful runs.

```text
Error: --project selector matched no project: 'core/tom_core_d4rt' (scanned /ws)
Use --allow-empty if matching nothing is intended.
```

If you are holding a path, use `--scan`. If a selector is deliberately used as
an "if present" filter — a shared script run across workspaces that do not all
contain the project — pass `--allow-empty`.

### Use Explicit Config File

```bash
# Specify a JSON config file directly
d4rtgen --config=path/to/d4rt_bridging.json
```

### Process Projects by Pattern

```bash
# Process all tom_* projects
d4rtgen --project='tom_*'

# Process multiple patterns (comma-separated)
d4rtgen --project='apps/*,packages/*'

# Process all projects in the current directory tree. This is a --scan job,
# not a --project one: './*' is a path glob and matches no project id.
d4rtgen --scan=. --recursive
```

### Scan Workspace for Projects

```bash
# Scan current directory (non-recursive)
d4rtgen --scan=.

# Recursive scan (finds projects in example/, test/, etc.)
d4rtgen --scan=. --recursive

# Recursive scan with exclusions
d4rtgen -s . -r -x "**/test_*" -x "**/zom_*"
```

### Process Project with Subprojects

```bash
# Process a project and all its subprojects
d4rtgen --project=my_monorepo --recursive

# With recursion exclusions (skip node_modules, build folders)
d4rtgen -p my_monorepo -r --recursion-exclude="**/node_modules/**" -R "**/build/**"
```

### Using buildkit.yaml

Create a `buildkit.yaml` in your workspace root:

```yaml
# buildkit.yaml
dartgen:
  scan: .
  recursive: true
  exclude:
    - "**/test_*"
    - "**/zom_*"
    - "**/example/*"
  recursion-exclude:
    - "**/node_modules/**"
    - "**/build/**"
    - "**/.dart_tool/**"
  verbose: false
```

Then just run:

```bash
d4rtgen
```

### Per-Project Configuration

When recursing into subprojects, each subproject can have its own `buildkit.yaml`:

```yaml
# subproject/buildkit.yaml
dartgen:
  # This overrides the parent settings for this subproject
  recursive: false
  verbose: true
```

## Output

### Normal Output

```text
Processing project: example/user_reference
  Using configuration from d4rt_bridging.json

======================================================================
Bridge generation complete:
  Success: 1
======================================================================
```

### Verbose Output (`--verbose`)

```text
Found 3 D4rt project(s):
  - example/user_reference
  - example/user_guide
  - example/userbridge_override

Processing project: example/user_reference
  Using configuration from d4rt_bridging.json
Processing: example/user_reference/d4rt_bridging.json
  Project: user_reference_example
  Modules: 1
  Generating module: all
    Generated 6 classes
  Generating barrel: example/user_reference/lib/d4rt_bridges.dart
  Generating dartscript: example/user_reference/lib/dartscript.dart
  ✓ Complete

...

======================================================================
Bridge generation complete:
  Success: 3
======================================================================
```

## Exit Codes

| Code | Meaning |
| ------ | --------- |
| 0 | Success |
| 1 | Error (config not found, generation failed, etc.) |

## CLI vs build_runner

| Feature | d4rtgen CLI | build_runner |
| --------- | ------------- | -------------- |
| **Speed** | Faster (no watcher overhead) | Slower startup |
| **Configuration** | `buildkit.yaml`, `build.yaml`, or JSON | `build.yaml` only |
| **Batch Processing** | Yes (`--project='pattern'`, `--scan --recursive`) | Per-project only |
| **Glob Patterns** | Yes (`--project='tom_*'`, `--exclude`) | No |
| **Watch Mode** | No | Yes |
| **Incremental Builds** | No (always regenerates) | Yes |
| **Subproject Support** | Yes (with `--recursive`) | Manual |

**They do not produce the same files.** This is not a performance trade-off
with one output: from one configuration the builder writes a per-package bridge
file for each dependency, a delegating barrel, and a `bridges_trigger.b.dart`
whose deletion forces the next build to regenerate. The CLI writes one
self-contained module file per configured module. Output from one is not a
drop-in for the other.

A package that moves from build_runner to the CLI therefore keeps the builder's
files as dead weight — nothing regenerates them, so they can only rot or be
hand-edited. `d4rtgen --dry-run` and `checkBridgeFreshness` report them as
orphaned; deleting them is a decision the tool leaves to you.

**Builder-only options.** `libraryPath` is read only by the builder's
`PerPackageBridgeOrchestrator`. The CLI accepts it, ignores it, and warns:

```text
  Warning: 'libraryPath' is set to 'lib/src/d4rt_library_bridges', but it has
  no effect here: the per-package output directory, read only by
  PerPackageBridgeOrchestrator when build_runner drives generation. Remove it,
  or run generation through build_runner.
```

Note also that the builder declares `auto_apply: dependents`, so it applies to
any package depending on `tom_d4rt_generator` that runs `build_runner` —
whether or not that package meant to use it.

**Recommendation:**
- Use CLI for quick generation, CI/CD, or batch processing
- Use build_runner for development with watch mode and incremental builds

## Integration with CI/CD

Example GitHub Actions workflow:

```yaml
- name: Generate D4rt Bridges
  run: |
    dart pub get
    d4rtgen --scan=. --recursive --exclude="**/test_*"
    dart analyze lib/generated/
```

## Troubleshooting

### "No D4rt configuration found"

The CLI couldn't find `build.yaml` or `d4rt_bridging.json` in the project directory.

**Solution:** Ensure one of these files exists in the project root.

### "No projects found matching patterns"

When using `--project` with patterns, no directories matching the pattern are D4rt projects.

**Solution:**
- Check your pattern syntax
- Ensure matching directories have `pubspec.yaml` and D4rt config

### "No D4rt projects found"

When using `--scan`, no D4rt projects were found in the directory.

**Solution:**
- Use `--recursive` to search subdirectories
- Verify your projects have `d4rt_bridging.json` or `build.yaml` with D4rt config

### Exclusions not working

Glob patterns may need adjustment based on relative paths.

**Solution:**
- Use `**` for recursive matching
- Test with `--verbose` to see which projects are found

## See Also

- [Bridge Generator User Guide](bridgegenerator_user_guide.md) - Full configuration reference
- [Bridge Generator Configuration Reference](bridgegenerator_user_reference.md) - Detailed `build.yaml` options
- [User Bridge Guide](user_bridge_user_guide.md) - Manual bridge overrides
