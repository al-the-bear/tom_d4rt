# AST Generator Test Projects

The sample projects the `astgen` command-line test runs on:
`astgen_cli_smoke_test.dart` (AST-CLI-1..2) copies both into a scratch folder
under the package's `.dart_tool/` (astgen refuses a scan path outside the
workspace) and runs `bin/astgen.dart` there, so nothing tracked is written.

```bash
testkit :test --test-args="test/astgen_cli_smoke_test.dart"
```

## Directory Structure

```text
test/
├── astgen_test_project/          # Source project with files to convert
│   ├── buildkit.yaml             # astgen configuration (`astgen: convert:`)
│   ├── pubspec.yaml
│   ├── lib/
│   │   ├── main.runner.dart
│   │   ├── tools/
│   │   │   ├── tool.runner.dart
│   │   │   └── tool.test.dart    # Excluded by `**/*.test.dart`
│   │   └── utils/
│   │       └── helper.runner.dart
│   └── tools/scripts/
│       └── cleanup.dart
│
├── astgen_test_output/           # Output project, resolved by `project:` notation
│   └── pubspec.yaml
│
└── README_TEST.md                # This file
```

## Conversions

`astgen_test_project/buildkit.yaml` defines three conversions:

| Conversion | Entrypoints | Output | Structure | Sourcemap |
| --- | --- | --- | --- | --- |
| 1 Basic flat output | `lib/*.runner.dart` | `project:astgen_test_output/assets` | flat | yes |
| 2 Nested, structure kept | `**/*.runner.dart` under `lib`, without `*.g.dart` / `*.test.dart` | `project:astgen_test_output/assets/structured` | kept | yes |
| 3 Scripts, relative output | `scripts/*.dart` under `tools` | `../astgen_test_output/scripts` | flat | no |

## Expected Output

```text
astgen_test_output/
├── assets/
│   └── main.runner.ast.yaml              # 1
├── assets/structured/
│   ├── main.runner.ast.yaml              # 2
│   ├── tools/tool.runner.ast.yaml
│   └── utils/helper.runner.ast.yaml
└── scripts/
    └── cleanup.ast.yaml                  # 3
```

The test checks exactly these five files, that `assets/tools/` does not exist
(conversion 1 is flat), that `assets/main.runner.ast.yaml` carries a
`sourcemap:` and `scripts/cleanup.ast.yaml` none, and that a `--dry-run` names
the conversions and writes nothing.

## Adding a Test Case

1. Add the source files to `astgen_test_project/`.
2. Add the conversion to its `buildkit.yaml`.
3. Extend the expected files in `astgen_cli_smoke_test.dart` and the tables
   above.
