# Tom D4rt AST Generator Project Guidelines

**Project:** `tom_ast_generator` (formerly `tom_d4rt_astgen`)  
**Type:** CLI Tool

## Global Guidelines

| Document | Purpose |
| ---------- | --------- |
| [Documentation Guidelines](../../../../../../../../_agent_guidelines/documentation_guidelines.md) | Where to place user docs vs development docs |

## Dart Guidelines

| Document | Purpose |
| ---------- | --------- |
| [Coding Guidelines](../../../../_agent_guidelines/dart/coding_guidelines.md) | Naming conventions, error handling, patterns |
| [Unit Tests](../../../../_agent_guidelines/dart/unit_tests.md) | Test structure, matchers, mocking patterns |
| [Examples](../../../../_agent_guidelines/dart/examples.md) | Example file creation guidelines |

## Project-Specific Guidelines

| File | Description |
| ------ | ------------- |
| [implementation_hints.md](implementation_hints.md) | tom_build_base integration and CLI infrastructure |

## Quick Reference

**Purpose:** Convert Dart source files to serialized AST YAML files

**Key Components:**
- **astgen** CLI — Command-line AST generation tool
- AST serialization to YAML format
- Integration with D4rt runtime

**Documentation:**
- [astgen CLI](../doc/astgen_build_yaml.md) — the `astgen:` section of `buildkit.yaml`, CLI options and errors
- [README](../README.md) — Quick start guide

## Related Packages

- [tom_build_base](../../../basics/tom_build_base/) — Shared CLI infrastructure (navigation, project discovery)
- [tom_d4rt](../../tom_d4rt/) — D4rt interpreter that uses AST files
- [tom_d4rt_generator](../../tom_d4rt_generator/) — Bridge generator

## Dependencies

This package depends on **tom_build_base** for:
- Workspace navigation options (`-s`, `-r`, `-R`, `-p`, `-x`, etc.)
- Project discovery and scanning
- Configuration loading (TomBuildConfig)
- CLI standardization (help/version commands)

See [implementation_hints.md](implementation_hints.md) for details.

## Test Ids

A test name starts with its id, `<PREFIX>-<n>: <description>`. Each test file has prefixes of its own (`AST-*` for `v2/astgen_traversal_test.dart`, `DCL-*` for `generator_tests/dcli_bridge_gaps_test.dart`, `AG-*` for the generator's own checks). The files under `test/generator_tests/` are copies of `tom_d4rt_generator`'s tests and keep its ids (`G-ISS-<n>`, `GEN-<n>`); a rename there is made in every copy alike.

Every id is unique in the package (the workspace rule: `dart/test_tracking.md` § ID Conventions): `issuekit :validate` reports a second use as `Duplicate <id>`. A new test continues after the highest number of its prefix; a group that carries an id takes `<PREFIX>-G<n>`.
