// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
// REPO-WIDE GUARD (tom_d4rt_flutter_ast) — asserts a property of the INTERPRETER's
// name resolution (`Environment.findAllBridgedClassesByName`) across this
// package's entire bridge registry. It lives here for the same reason SCD133
// does: this is where a registry large enough to collide exists. SCC76 asks
// the same question of the stdlib's 205 names; this asks it of 2 426.
//
// So it runs only when tom_d4rt_flutter_ast's suite runs, and a session working
// elsewhere in the repo reaches none of it. SCD129 made that arrangement
// visible rather than incidental: `grep -rn 'REPO-WIDE GUARD' */test` lists
// every one, and `tom_d4rt/test/scd129_repo_wide_guard_index_test.dart` fails
// if a new one arrives without this banner.
//
// SCD195 — the collision check, one layer above the stdlib.
//
// SCC76 registers the eight `dart:` stdlib registrars into one environment and
// asserts each name resolves to exactly one bridge. Green at 205 names, and
// silent about the layer where cross-PACKAGE collision actually happens.
// `environment.dart`'s own comment names that shape: "two distinct bridges
// register under the same simple name (e.g. `tom_doc_scanner` and
// `tom_md2latex` both export a `MarkdownParser`)". The generated Flutter
// bridges are it — 18 `*.b.dart` bridge files (plus the relaxer's part
// files) covering material, widgets, rendering,
// painting, gestures, animation, foundation, cupertino, dart:ui and
// vector_math, all re-exporting each other, with a
// `PerPackageBridgeOrchestrator` in the generator that exists to deduplicate
// the overlap. A dedup step is an admission that the input collides.
//
// SCD195 EXPECTED THIS TO LAND RED. It does not, and the measurement is why
// the file asserts what it asserts rather than copying SCC76:
//
//     class names in the live registry          2 426
//     names with more than one candidate        1 659
//     ... every candidate the same nativeType   1 659   <- re-exports
//     ... two DIFFERENT nativeTypes                 0   <- the defect
//
// So a straight copy of SCC76's `_collisions` would report 1 659 findings and
// be discarded within a week. The distinction SCD195 predicted would be needed
// IS needed, and it is the whole content of this guard: `defineBridgeLazy`
// already treats same-`nativeType` candidates as a re-export and different ones
// as Dart's ambiguous-import case, so the guard asks the same question the
// registry does.
//
// F-SCD195-2 IS NOT DECORATION. Both other cases are emptiness assertions over
// a walk, and a walk that found nothing satisfies them. Worse here than usual:
// the re-export count is 1 659, so a registry that half-loaded could plausibly
// show a small non-zero number and still look alive. The floors are set against
// the measured figures, well below them.
//
// THE ENUM AXIS has two cases. F-SCD195-3 asks the cross-namespace question —
// no name registered as both a class and an enum. F-SCD195-4 asks the sharper
// one, through SCD194's `findAllBridgedEnumsByName`, which is the only thing
// that can see an enum displaced WITHIN a frame. A per-frame walk of
// `bridgedEnumNames` returns each frame's PRIMARY binding and would look like
// the same check while missing exactly that case. It waited for a published
// `tom_d4rt_ast` carrying the API (DGUC6) and was added by SCG4.
//
// EACH CASE HAS BEEN SEEN TO FAIL:
//
//   | Injected fault                                        | Fires |
//   | ----------------------------------------------------- | ----- |
//   | a second bridge for a different native type, one name  | 1     |
//   | the registry replaced with a bare Environment          | 2     |
//   | a bridged class registered under an existing enum name | 3     |
//   | a second enum, different native type, one name         | 4     |

library;

import 'package:flutter_test/flutter_test.dart';
// Host-side source→bundle compiler (test-only). The runtime executes the
// resulting AstBundle; `lib/` stays analyzer-free.
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstBundler;
import 'package:tom_d4rt_ast/d4rt.dart';
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

/// A script importing what essentially every corpus script imports, so the
/// environment under test is one a real build produces.
const String _probeScript = '''
import 'package:flutter/material.dart';

int main() => 1;
''';

/// Floors, not equalities — the counts move with every Flutter SDK bump and
/// every regeneration. Measured 2026-09-15: 2 426 class names, 1 659 of them
/// re-exported under more than one barrel, 213 bridged enums. Measured
/// 2026-11-15, bridges by tom_d4rt_generator 1.66.0: 279 names with more than
/// one candidate. The drop is not a loss of re-exports - most of the 1 659 were
/// every class of the cupertino, material and widgets modules also registered
/// under `package:characters/characters.dart` (a module that bridged one
/// `characters` extension was registered whole under that barrel); 1.66.0
/// registers a sub-package barrel with its own package's declarations only.
const int _minClassNames = 1500;
const int _minReExports = 200;
const int _minEnumNames = 120;

/// Every bridged class name reachable from [env], across the scope chain.
///
/// `bridgedClassNames` reports ONE frame. The generated bridges land in the
/// warm parent and the script runs in a child, so a single-frame read sees a
/// fraction of the registry — which for an emptiness assertion is a pass.
Set<String> _classNames(Environment env) {
  final names = <String>{};
  for (Environment? frame = env; frame != null; frame = frame.enclosing) {
    names.addAll(frame.bridgedClassNames);
  }
  return names;
}

Set<String> _enumNames(Environment env) {
  final names = <String>{};
  for (Environment? frame = env; frame != null; frame = frame.enclosing) {
    names.addAll(frame.bridgedEnumNames);
  }
  return names;
}

/// `name -> the distinct native types registered under it`, for every name with
/// more than one.
///
/// A single entry means a re-export: the same class reached through two
/// barrels, which `defineBridgeLazy` deduplicates on purpose. Two or more is
/// the defect — the last registration wins and the other class's members are
/// unreachable under that name, which is SCB26's shape.
/// `enum name -> the distinct native enum types registered under it`, for
/// every enum name with more than one.
///
/// The enum counterpart of [_candidateTypes], and it compares NATIVE TYPES for
/// the same reason: a re-export can arrive as a second `BridgedEnum` object for
/// one native enum, which is not a collision. A native enum's type is read
/// from its values, since a `BridgedEnum` carries no `nativeType` of its own;
/// an enum with no values is keyed by its bridge name, which keeps it
/// distinct rather than hiding it.
Map<String, List<String>> _enumCandidateTypes(Environment env) {
  final out = <String, List<String>>{};
  for (final name in _enumNames(env)) {
    final candidates = env.findAllBridgedEnumsByName(name);
    if (candidates.length <= 1) continue;
    out[name] = (candidates
        .map(
          (e) => e.values.isEmpty
              ? '<no values: ${e.name}>'
              : e.values.values.first.nativeValue.runtimeType.toString(),
        )
        .toSet()
        .toList()
      ..sort());
  }
  return out;
}

Map<String, List<String>> _candidateTypes(Environment env) {
  final out = <String, List<String>>{};
  for (final name in _classNames(env)) {
    final candidates = env.findAllBridgedClassesByName(name);
    if (candidates.length <= 1) continue;
    out[name] = (candidates.map((b) => b.nativeType.toString()).toSet().toList()
      ..sort());
  }
  return out;
}

/// Builds the real environment, taken from the visitor AFTER the probe script
/// has run — the same object a build resolves names against.
///
/// Exactly one [FlutterD4rt] is constructed, and that matters: bridge
/// registration is pooled per process, so a second instance registers nothing
/// and reports an empty registry.
Future<Environment> _liveRegistry() async {
  final d4rt = FlutterD4rt();
  final bundle = await AstBundler(
    bridgedLibraries: d4rt.interpreter.bridgedLibraryUris,
  ).createFromSource(_probeScript);
  d4rt.execute<int>(bundle, name: 'main');
  return d4rt.interpreter.visitor!.globalEnvironment;
}

void main() {
  late Environment env;
  late Map<String, List<String>> candidates;

  setUpAll(() async {
    env = await _liveRegistry();
    candidates = _candidateTypes(env);
  });

  group('SCD195: bridged-name collisions in the generated registry', () {
    test('F-SCD195-2 (control): the registry loaded, and re-exports exist '
        '[2026-09-15] (PASS)', () {
      // Ordered first in intent. Both assertions below are emptinesses over
      // this walk, and the second half of this case is the unusual one: the
      // guard's whole content is telling a re-export from a collision, so a
      // registry with NO re-exports would satisfy F-SCD195-1 while proving the
      // distinction was never exercised.
      expect(
        _classNames(env).length,
        greaterThanOrEqualTo(_minClassNames),
        reason:
            'Only ${_classNames(env).length} bridged class names are '
            'reachable. That is not a finding about collisions — the registry '
            'did not load, or the scope chain is not being walked.',
      );
      expect(
        candidates.length,
        greaterThanOrEqualTo(_minReExports),
        reason:
            'Only ${candidates.length} names have more than one candidate. '
            'The generated bridges re-export each other (279 such names on '
            '2026-11-15), so a number near zero means '
            'findAllBridgedClassesByName is not seeing the shadowed entries '
            'and F-SCD195-1 is passing over nothing.',
      );
      // The enum floor, shared by F-SCD195-3 and F-SCD195-4: both are
      // emptinesses over the enum names, so an enum registry that did not load
      // would satisfy either.
      expect(
        _enumNames(env).length,
        greaterThanOrEqualTo(_minEnumNames),
        reason:
            'Only ${_enumNames(env).length} bridged enums are reachable, so '
            'F-SCD195-3 and F-SCD195-4 are passing over an empty set.',
      );
    });

    test('F-SCD195-1: no bridged name covers two different native classes '
        '[2026-09-15] (PASS)', () {
      final real = <String>[
        for (final entry in (candidates.keys.toList()..sort()))
          if (candidates[entry]!.length > 1)
            '  $entry -> ${candidates[entry]!.join(' | ')}',
      ];

      expect(
        real,
        isEmpty,
        reason:
            'These bridged names resolve to more than one NATIVE CLASS:\n'
            '${real.join('\n')}\n\n'
            'The last registration wins, so every member the loser declared '
            'and the winner does not is unreachable under that name — SCB26, '
            'where `StringSink` lost three members for its whole lifetime.\n\n'
            'Candidates that all share one nativeType are NOT reported: that '
            'is one class reached through several barrels, which '
            '`defineBridgeLazy` deduplicates on purpose and which describes '
            'most of the names here.\n\n'
            'Fix the GENERATOR, not the `.b.dart`. Its `Dedup:` line names '
            'every class generated from different sources under one name. A '
            'build-time refusal was decided against while this case was '
            'green (sce231: the five shared names then were legitimate '
            'dart:ui/Flutter and material/vector_math pairs). This case going '
            'red is the moment to revisit that.',
      );
    });

    test('F-SCD195-3: no name is both a bridged class and a bridged enum '
        '[2026-09-15] (PASS)', () {
      // The cross-namespace case `defineBridgedEnum` warns about and then
      // registers anyway, so which one a bare name reaches depends on lookup
      // order rather than on any rule. Neither registry can see it alone. The
      // enum floor it relies on is asserted in F-SCD195-2.
      final enums = _enumNames(env);
      final both = (enums.intersection(_classNames(env)).toList()..sort());
      expect(
        both,
        isEmpty,
        reason:
            'These names are registered in BOTH namespaces: '
            '${both.join(', ')}.\n'
            'Which one a bare name reaches depends on lookup order. Register '
            'the enum as a BridgedClass, or rename one of them.',
      );
    });

    test('F-SCD195-4: no enum name covers two different native enums '
        '[2026-09-30] (PASS)', () {
      // Two definitions competing for one enum name within a frame: the later
      // registration displaces the earlier, and every value the loser declared
      // is unreachable under that name. Only `findAllBridgedEnumsByName` sees
      // the displaced one; a per-frame name walk sees the winner alone.
      final enumCandidates = _enumCandidateTypes(env);
      final real = <String>[
        for (final name in (enumCandidates.keys.toList()..sort()))
          if (enumCandidates[name]!.length > 1)
            '  $name -> ${enumCandidates[name]!.join(' | ')}',
      ];
      expect(
        real,
        isEmpty,
        reason:
            'These bridged ENUM names resolve to more than one native enum:\n'
            '${real.join('\n')}\n\n'
            'The last registration wins and the other enum\'s values are '
            'unreachable under that name. Candidates sharing one native type '
            'are re-exports and are not reported. Fix the generator, not the '
            '`.b.dart`.',
      );
    });
  });
}
