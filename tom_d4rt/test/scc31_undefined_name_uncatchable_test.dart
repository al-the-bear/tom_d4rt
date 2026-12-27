// REPO-WIDE GUARD (tom_d4rt) — neither tree lets interpreted code catch an undefined name.
//
// Its subject reaches OUTSIDE this package, so it runs only when tom_d4rt's suite
// runs and a session working elsewhere in the repo reaches none of it. SCD129
// made that arrangement visible rather than incidental: `grep -rn 'REPO-WIDE
// GUARD' */test` lists every one, and
// `tom_d4rt/test/scd129_repo_wide_guard_index_test.dart` fails if a new one
// arrives without this banner.
@Tags(['repo-wide-guard'])
library;

import 'dart:io';

import 'package:tom_d4rt/d4rt.dart';
import 'package:test/test.dart';
import 'interpreter_test.dart' show execute;

/// SCC31 — an undefined name cannot be caught by interpreted code.
///
/// Reading a name that resolves to nothing raised a plain
/// `RuntimeD4rtException`, and a bare `catch (e)` in the script caught it like
/// any other runtime condition. Real Dart never reaches that point: an
/// undefined identifier is a *compile-time* error, so the program does not run
/// and no handler can exist to see it. D4rt was therefore more permissive than
/// Dart in the one direction that hides bugs — a typo did not fail, it took
/// whichever branch the handler wrote and the script carried on with a value
/// the author never intended.
///
/// **The fix is a type, not a resolver.** The honest fix is to resolve names
/// before execution and reject the program, which is a project rather than an
/// afternoon (recorded as SCD95). What lands here is the cheap half that
/// removes the bug-swallowing: the failure is raised as
/// [UndefinedNameD4rtException], and both catch-dispatch sites decline to match
/// any clause against it, so it unwinds past every handler to the host.
///
/// **Two dispatch sites, and the second one is the surprise.**
/// `visitTryStatement` does proper `on T` matching, so a guard there is the
/// obvious half. But an `async` body takes an entirely different path —
/// `_handleAsyncError` in `callable.dart` — which picks
/// `catchClauses.first` with *no type matching at all*. Before this change an
/// undefined name inside an `async` function was swallowed even by a clause as
/// narrow as `on FormatException`, which is why the async cases below are not
/// redundant with the sync ones.
///
/// **`finally` still runs.** The property wanted is that no *catch clause* can
/// claim the error, not that cleanup is skipped. The guard therefore empties
/// the clause list rather than short-circuiting the whole block, so the finally
/// block executes on the way out and the error still propagates.
///
/// **Why the mirror is pinned by a source scan.** The behavioural cases below
/// can only measure `tom_d4rt`: the analyzer-free twin has no parser, so a
/// script-level case cannot be written there at all, and `tom_d4rt_exec`
/// resolves `tom_d4rt_ast` from pub.dev (DGUC6) so its suite reports the
/// *published* interpreter. F-SCC31-17/18 read both trees' sources from one
/// process instead — the same device SCC28 used, and the only one that fails
/// when a guard lands in one half and not the other.

/// Packages whose sources are mirrors of one another, relative to the repo root.
const _mirroredPackages = ['tom_d4rt', 'tom_d4rt_ast', 'tom_d4rt_exec'];

/// The files that raise an undefined-name failure, in both trees.
const _raiseSites = [
  'tom_d4rt/lib/src/environment.dart',
  'tom_d4rt_ast/lib/src/runtime/environment.dart',
  'tom_d4rt/lib/src/interpreter_visitor.dart',
  'tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart',
];

/// The d4rt repo root, found by walking up from the current directory.
///
/// Same approach as SCC26 and SCC28: look for a directory holding all the
/// mirrored packages rather than counting `..` segments, because the runner's
/// cwd is a convention rather than a guarantee of the layout.
Directory? _repoRoot() {
  var dir = Directory.current.absolute;
  for (var i = 0; i < 6; i++) {
    final hasAll = _mirroredPackages.every(
      (p) => Directory('${dir.path}/$p').existsSync(),
    );
    if (hasAll) return dir;
    final parent = dir.parent;
    if (parent.path == dir.path) break;
    dir = parent;
  }
  return null;
}

/// Non-comment lines of [file] that raise an undefined-name failure without
/// going through the one factory.
///
/// A site that still writes `RuntimeD4rtException(undefinedVariableMessage(…))`
/// produces the right *message* and the wrong *type*, so the failure it raises
/// is catchable again — and nothing but this scan would say so, because the
/// diagnostic is byte-identical either way.
List<String> _untypedRaiseLines(File file) {
  final hits = <String>[];
  final lines = file.readAsLinesSync();
  for (var i = 0; i < lines.length; i++) {
    final line = lines[i];
    if (line.trimLeft().startsWith('//')) continue;
    if (!line.contains('undefinedVariableMessage(')) continue;
    if (line.contains('RuntimeD4rtException(')) {
      hits.add('${file.path}:${i + 1}: ${line.trim()}');
    }
  }
  return hits;
}

void main() {
  /// Runs [source] and returns the exception it threw, failing the test if it
  /// returned normally.
  ///
  /// Every case here asserts a *throw*, so the assertion that matters is the
  /// same in all of them; returning the error keeps each test to the part that
  /// differs.
  Object runExpectingThrow(String source) {
    try {
      final result = execute(source);
      fail('Expected a throw, got: $result');
    } catch (e) {
      return e;
    }
  }

  group('SCC31: an undefined name escapes every interpreted catch', () {
    test('F-SCC31-1: a bare `catch (e)` does not catch it [2026-09-05]', () {
      final e = runExpectingThrow('''
        main() {
          try {
            return totallyUndefinedThing;
          } catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
      expect((e as UndefinedNameD4rtException).name, 'totallyUndefinedThing');
    });

    test('F-SCC31-2: `on Object` does not catch it [2026-09-05]', () {
      final e = runExpectingThrow('''
        main() {
          try {
            return totallyUndefinedThing;
          } on Object catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
    });

    test('F-SCC31-3: `on Error` does not catch it [2026-09-05]', () {
      final e = runExpectingThrow('''
        main() {
          try {
            return totallyUndefinedThing;
          } on Error catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
    });

    test('F-SCC31-4: `on Exception` does not catch it [2026-09-05]', () {
      final e = runExpectingThrow('''
        main() {
          try {
            return totallyUndefinedThing;
          } on Exception catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
    });

    test('F-SCC31-5: an outer catch cannot claim it either [2026-09-05]', () {
      // The escape is not "past one frame" — it is all the way out. A handler
      // two levels up is as unable to see it as the immediately enclosing one.
      final e = runExpectingThrow('''
        main() {
          try {
            try {
              return totallyUndefinedThing;
            } catch (e) {
              return 'inner';
            }
          } catch (e) {
            return 'outer';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
    });

    test('F-SCC31-6: a catch in the calling function cannot claim it '
        '[2026-09-05]', () {
      final e = runExpectingThrow('''
        String inner() => totallyUndefinedThing;
        main() {
          try {
            return inner();
          } catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
    });

    test('F-SCC31-7: an undefined name used as a call target escapes '
        '[2026-09-05]', () {
      // The raise site for an invocation differs from the one for a plain read,
      // and both have to be converted for the guard to mean anything.
      final e = runExpectingThrow('''
        main() {
          try {
            return totallyUndefinedFunction(1, 2);
          } catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
      expect(
        (e as UndefinedNameD4rtException).name,
        'totallyUndefinedFunction',
      );
    });
  });

  group('SCC31: the async path escapes too', () {
    test('F-SCC31-8: a bare `catch (e)` in an async body does not catch it '
        '[2026-09-05]', () async {
      await expectLater(
        () async =>
            await (execute('''
          Future<String> go() async {
            try {
              await Future.value(1);
              return totallyUndefinedThing;
            } catch (e) {
              return 'swallowed';
            }
          }
          main() async => await go();
        ''')
                as Future),
        throwsA(isA<UndefinedNameD4rtException>()),
      );
    });

    test('F-SCC31-9: a typed clause in an async body does not catch it '
        '[2026-09-05]', () async {
      // `_handleAsyncError` takes `catchClauses.first` without asking what type
      // it names, so before SCC31 this `on FormatException` swallowed a name
      // error it could never legitimately match. The guard is what stops it.
      await expectLater(
        () async =>
            await (execute('''
          Future<String> go() async {
            try {
              await Future.value(1);
              return totallyUndefinedThing;
            } on FormatException catch (e) {
              return 'swallowed';
            }
          }
          main() async => await go();
        ''')
                as Future),
        throwsA(isA<UndefinedNameD4rtException>()),
      );
    });
  });

  group('SCC31: what deliberately still works', () {
    test('F-SCC31-10: a statically undefined name is refused before main, so '
        'no finally runs at all [2026-09-30]', () {
      // REWRITTEN BY SCG6. This case pinned that the runtime guard kept a
      // `finally` running while an undefined name escaped: emptying the clause
      // list, rather than skipping the whole block, is what kept it true. A
      // name written in `main` is now refused BEFORE `main` runs, as Dart
      // rejects it at compile time, so the program never enters the `try` and
      // the host-owned list stays empty. The runtime guard is unchanged and
      // still owns every name the static pass cannot judge; there, the
      // clause-emptying that kept `finally` running still applies.
      final ran = <String>[];
      expect(
        () => execute(
          '''
          main(List log) {
            try {
              return totallyUndefinedThing;
            } finally {
              log.add('cleanup');
            }
          }
        ''',
          args: [ran],
        ),
        throwsA(isA<UndefinedNameD4rtException>()),
      );
      expect(
        ran,
        isEmpty,
        reason: 'the program must be refused before main enters the try',
      );
    });

    test('F-SCC31-11: an ordinary error in the same try is still catchable '
        '[2026-09-05]', () {
      // The guard keys on one type. Everything else dispatches exactly as
      // before — this is the case that fails if the check is written too wide.
      expect(
        execute('''
        main() {
          try {
            throw FormatException('boom');
          } on FormatException catch (e) {
            return 'caught';
          }
        }
      '''),
        'caught',
      );
    });

    test('F-SCC31-12: an undefined *member* stays catchable [2026-09-05]', () {
      // SCC28's `UndefinedMemberD4rtException` is a sibling failure and a
      // sibling subtype, but it is NOT covered by this change: `x.nope` on a
      // real object is a `NoSuchMethodError` at runtime in Dart too, so
      // catching it is correct behaviour rather than bug-swallowing.
      expect(
        execute('''
        main() {
          try {
            return 'abc'.noSuchMemberHere();
          } catch (e) {
            return 'caught';
          }
        }
      '''),
        'caught',
      );
    });

    test('F-SCC31-13: a deliberately-unbridged name still carries its reason '
        '[2026-09-05]', () {
      // SCB30 appends "why this is absent" to the message for names the stdlib
      // does not bridge on purpose. Routing every raise through one factory is
      // what keeps the message and the new type together; this pins that the
      // reason survived the conversion.
      final e = runExpectingThrow('''
        main() {
          try {
            return Expando();
          } catch (e) {
            return 'swallowed';
          }
        }
      ''');
      expect(e, isA<UndefinedNameD4rtException>());
      expect(e.toString(), contains('Undefined variable: Expando'));
      expect(e.toString(), contains('not bridged:'));
      expect(e.toString(), contains('doc/d4rt_limitations.md'));
    });

    test('F-SCC31-14: it is still a RuntimeD4rtException for host code '
        '[2026-09-05]', () {
      // Subtyping is load-bearing, not cosmetic: `Environment.get` throws on
      // every miss and is called speculatively across the interpreter and the
      // module loader, each caller catching `RuntimeD4rtException` to try the
      // next strategy. A sibling type would have turned those fallbacks into
      // hard failures.
      final e = runExpectingThrow('main() => totallyUndefinedThing;');
      expect(e, isA<RuntimeD4rtException>());
      expect(e, isA<D4rtException>());
    });

    test('F-SCC31-15: host code around execute() can still catch it '
        '[2026-09-05]', () {
      // The change makes *interpreted* clauses skip; it says nothing about the
      // host. The REPLs (dcli / d4rt / tom) report a typo at the prompt by
      // catching around `eval()`, and that still works.
      var reported = false;
      try {
        execute('main() => totallyUndefinedThing;');
      } catch (_) {
        reported = true;
      }
      expect(reported, isTrue);
    });
  });

  group('SCC31: extension resolution still uses the signal', () {
    test('F-SCC31-16: `on <unknown type>` in an extension is a miss, not a '
        'crash [2026-09-05]', () {
      // The extension-resolution path used to branch on
      // `e.message.contains("Undefined variable: $onTypeName")` — a formatted
      // diagnostic as a branch condition, the exact pattern SCC28 removed for
      // members. It now asks `e is UndefinedNameD4rtException && e.name == …`.
      // An extension declared on a bridged core type still resolves, which is
      // what that branch exists to make possible.
      expect(
        execute('''
        extension on String {
          String shout() => this + '!';
        }
        main() => 'hi'.shout();
      '''),
        'hi!',
      );
    });
  });

  group('SCC31: the guard is present in both mirrored trees', () {
    final repoRoot = _repoRoot();

    test('F-SCC31-17: the one catch-dispatch decision declines the type, and '
        'both trees route to it [2026-09-05]', () {
      // Needs the sibling checkout. A published copy of this package cannot see
      // `tom_d4rt_ast`, and a red test there would be noise rather than a
      // finding.
      if (repoRoot == null) {
        markTestSkipped('mirrored checkout not present');
        return;
      }

      // SCD41 changed what this case can usefully assert. There used to be TWO
      // implementations of catch-clause matching — `visitTryStatement` for
      // synchronous code and `_handleAsyncError` for async — so the guard
      // checked that the undefined-name rule appeared in all four files, and
      // the duplication was the thing that made the check necessary.
      //
      // The async site no longer matches at all: it calls `selectCatchClause`,
      // the one decision procedure, which carries the rule. So the property is
      // now structural rather than replicated, and the honest assertion is the
      // stronger pair — the rule lives in the decision, and nothing
      // re-implements the decision beside it.
      final decisionSites = [
        'tom_d4rt/lib/src/interpreter_visitor.dart',
        'tom_d4rt_ast/lib/src/runtime/interpreter_visitor.dart',
      ];
      final delegatingSites = [
        'tom_d4rt/lib/src/callable.dart',
        'tom_d4rt_ast/lib/src/runtime/callable.dart',
      ];

      final missingRule = <String>[];
      for (final relative in decisionSites) {
        final file = File('${repoRoot.path}/$relative');
        expect(file.existsSync(), isTrue, reason: '$relative should exist');
        final source = file.readAsStringSync();
        // Whole-word (SCE194): both are bare identifiers whose ABSENCE is the
        // finding, so a longer name sharing the prefix must not satisfy them.
        if (!_namesIdentifier(source, 'selectCatchClause') ||
            !_namesIdentifier(source, 'UndefinedNameD4rtException')) {
          missingRule.add(relative);
        }
      }
      expect(
        missingRule,
        isEmpty,
        reason:
            'The shared catch-clause decision must carry the undefined-name '
            'rule. Without it a typo inside a try becomes catchable again, and '
            'the two trees would disagree about whether a typo is a '
            'bug:\n${missingRule.join('\n')}',
      );

      final notDelegating = <String>[];
      for (final relative in delegatingSites) {
        final file = File('${repoRoot.path}/$relative');
        expect(file.existsSync(), isTrue, reason: '$relative should exist');
        final source = file.readAsStringSync();
        // Calls the shared decision, and does NOT pick a clause by position.
        // `catchClauses.first` is the exact shortcut SCD41 removed: it ran
        // `on StateError catch` for an `ArgumentError`, and it also bypassed
        // the undefined-name rule unless a second copy of that rule sat beside
        // it — which is the duplication this case used to be forced to accept.
        //
        // Comment lines are skipped, as `_untypedRaiseLines` already does in
        // this file: the shortcut is NAMED in the comment that explains why it
        // is gone, and a whole-file `contains` matched that prose. A guard that
        // fires on the description of the thing it forbids is a guard nobody
        // can leave a note next to.
        final reimplements = source
            .split('\n')
            .where((l) => !l.trimLeft().startsWith('//'))
            .any((l) => l.contains('catchClauses.first'));
        if (!_namesIdentifier(source, 'selectCatchClause') || reimplements) {
          notDelegating.add(relative);
        }
      }
      expect(
        notDelegating,
        isEmpty,
        reason:
            'The async error path must select its catch clause through '
            '`selectCatchClause` rather than re-implementing the choice. A '
            'second implementation is how the async path came to differ from '
            'the synchronous one in the first place, and no behavioural test '
            'names that divergence:\n${notDelegating.join('\n')}',
      );
    });

    test('F-SCC31-18: no raise site produces the message without the type '
        '[2026-09-05]', () {
      if (repoRoot == null) {
        markTestSkipped('mirrored checkout not present');
        return;
      }
      final hits = <String>[];
      for (final relative in _raiseSites) {
        hits.addAll(_untypedRaiseLines(File('${repoRoot.path}/$relative')));
      }
      expect(
        hits,
        isEmpty,
        reason:
            'These sites raise an undefined-name failure as a plain '
            'RuntimeD4rtException, which is catchable from script again. Use '
            '`undefinedNameError(name)` — it composes the same message and the '
            'right type, so the two cannot drift apart:\n${hits.join('\n')}',
      );
    });
  });
}

/// Whether [source] names [identifier] in CODE — a whole-word match over the
/// non-comment lines.
///
/// SCE194. A bare identifier gated with `contains` accepts any longer
/// identifier that starts with it: rename the helper to `<name>ForMaps` and a
/// guard asserting the fix is present stays green while the name it checks
/// for is gone. The same shape F-SCD161-1 was caught with by ablation. A
/// multi-token phrase (`int get hashCode => nativeObject.hashCode`) cannot be
/// a prefix of an unrelated identifier, so those checks keep `contains`.
/// Comment lines are skipped for the reason `catchClauses.first` below is: a
/// name also appears in the prose explaining it.
bool _namesIdentifier(String source, String identifier) {
  final code = source
      .split('\n')
      .where((l) => !l.trimLeft().startsWith('//'))
      .join('\n');
  return RegExp('\\b${RegExp.escape(identifier)}\\b').hasMatch(code);
}
