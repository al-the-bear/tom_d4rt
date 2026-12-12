/// Tests for the thunk-capable bridge registry (import-optimization plan
/// step #3). A bridged class registered via [Environment.defineBridgeLazy] is
/// stored as a deferred `() => BridgedClass` thunk and built — then memoized —
/// only when the name (or native type) is first resolved.
///
/// Twin of `tom_d4rt/test/environment_lazy_bridge_test.dart`.
import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

/// A trivial native type used as a bridge target.
enum _ModeA { a }

enum _ModeB { b }

class _Widget {
  final String label;
  _Widget(this.label);
}

/// A second native type for the same-name collision case.
class _OtherWidget {
  const _OtherWidget();
}

void main() {
  group('IMP-OPT-3: thunk-capable bridge registry', () {
    test(
      'IMP-OPT-3-A: defineBridgeLazy defers construction until first lookup',
      () {
        final env = Environment();
        var builds = 0;
        env.defineBridgeLazy('Widget', _Widget, () {
          builds++;
          return BridgedClass(nativeType: _Widget, name: 'Widget');
        });

        // Registration alone must not build the class.
        expect(builds, 0, reason: 'thunk must not run at registration time');

        final resolved = env.findBridgedClassByName('Widget');
        expect(resolved, isNotNull);
        expect(resolved!.name, 'Widget');
        expect(builds, 1, reason: 'first lookup builds the class exactly once');
      },
    );

    test('IMP-OPT-3-B: lookup memoizes — the thunk runs at most once', () {
      final env = Environment();
      var builds = 0;
      env.defineBridgeLazy('Widget', _Widget, () {
        builds++;
        return BridgedClass(nativeType: _Widget, name: 'Widget');
      });

      final first = env.findBridgedClassByName('Widget');
      final second = env.findBridgedClassByName('Widget');
      final third = env.findBridgedClassByName('Widget');

      expect(builds, 1, reason: 'subsequent lookups serve the memoized class');
      expect(identical(first, second), isTrue);
      expect(identical(second, third), isTrue);
    });

    test('IMP-OPT-3-C: thunk resolves across the enclosing scope chain', () {
      final parent = Environment();
      final child = Environment(enclosing: parent);
      var builds = 0;
      parent.defineBridgeLazy('Widget', _Widget, () {
        builds++;
        return BridgedClass(nativeType: _Widget, name: 'Widget');
      });

      expect(builds, 0);
      final resolved = child.findBridgedClassByName('Widget');
      expect(resolved, isNotNull);
      expect(builds, 1, reason: 'child lookup walks up and builds once');
    });

    test(
      'IMP-OPT-3-D: defineBridge (eager API) routes through the thunk + memo',
      () {
        final env = Environment();
        final built = BridgedClass(nativeType: _Widget, name: 'Widget');
        env.defineBridge(built);

        final first = env.findBridgedClassByName('Widget');
        final second = env.findBridgedClassByName('Widget');
        expect(
          identical(first, built),
          isTrue,
          reason: 'eager registration serves the same instance',
        );
        expect(identical(first, second), isTrue);
      },
    );

    test('IMP-OPT-3-E: same-name collision preserves the displaced bridge', () {
      final env = Environment();
      final first = BridgedClass(nativeType: _Widget, name: 'Widget');
      final second = BridgedClass(nativeType: _OtherWidget, name: 'Widget');
      env.defineBridge(first);
      env.defineBridge(second);

      // Last registration wins as the primary.
      expect(identical(env.findBridgedClassByName('Widget'), second), isTrue);
      // The displaced bridge is still reachable for static/constructor fallback.
      final all = env.findAllBridgedClassesByName('Widget');
      expect(all, containsAll(<BridgedClass>[first, second]));
    });
  });

  group('AMBIG: same simple name declared by two libraries', () {
    // The bridge corpus imports every package barrel unprefixed, so two
    // packages that each declare a `MarkdownParser` put one name on two
    // classes. Dart's answer is to reject the bare name and demand a prefix;
    // these tests pin that answer down for the bridge registry.
    const scannerUri = 'package:tom_doc_scanner/src/markdown_parser.dart';
    const latexUri = 'package:tom_md2latex/src/markdown_parser.dart';

    Environment envWithBothParsers() {
      final env = Environment();
      env.defineBridge(
        BridgedClass(nativeType: _Widget, name: 'MarkdownParser'),
        sourceUri: scannerUri,
      );
      env.defineBridge(
        BridgedClass(nativeType: _OtherWidget, name: 'MarkdownParser'),
        sourceUri: latexUri,
      );
      return env;
    }

    test(
      'AMBIG-1: both classes stay reachable, each under its package name',
      () {
        final env = envWithBothParsers();

        final scanner = env.get('tom_doc_scanner.MarkdownParser');
        final latex = env.get('tom_md2latex.MarkdownParser');

        expect(scanner, isA<BridgedClass>());
        expect(latex, isA<BridgedClass>());
        expect((scanner as BridgedClass).nativeType, _Widget);
        expect((latex as BridgedClass).nativeType, _OtherWidget);
      },
    );

    test('AMBIG-2: the bare name is an error, not an arbitrary pick', () {
      final env = envWithBothParsers();

      expect(
        () => env.get('MarkdownParser'),
        throwsA(
          isA<AmbiguousBridgedNameException>().having(
            (e) => e.candidatesByQualifier.keys,
            'qualifiers',
            containsAll(<String>['tom_doc_scanner', 'tom_md2latex']),
          ),
        ),
      );
    });

    test('AMBIG-3: the error names both candidates and how to qualify', () {
      final env = envWithBothParsers();

      expect(
        () => env.get('MarkdownParser'),
        throwsA(
          isA<AmbiguousBridgedNameException>()
              .having((e) => e.message, 'message', contains(scannerUri))
              .having((e) => e.message, 'message', contains(latexUri))
              .having(
                (e) => e.message,
                'message',
                contains('tom_md2latex.MarkdownParser'),
              ),
        ),
      );
    });

    test('AMBIG-4: the same class re-registered via a second barrel is not '
        'ambiguous', () {
      // A re-export delivers one class twice. Same nativeType ⇒ one class ⇒
      // the bare name still designates exactly what the author expects.
      final env = Environment();
      env.defineBridge(
        BridgedClass(nativeType: _Widget, name: 'Widget'),
        sourceUri: 'package:tom_basics/src/widget.dart',
      );
      env.defineBridge(
        BridgedClass(nativeType: _Widget, name: 'Widget'),
        sourceUri: 'package:tom_basics/src/widget.dart',
      );

      expect(env.get('Widget'), isA<BridgedClass>());
    });

    test('AMBIG-5: a collision that cannot be qualified keeps last-wins', () {
      // No source URIs ⇒ no qualifier ⇒ no remedy. Rejecting the name here
      // would strand the script, so the legacy behaviour stands.
      final env = Environment();
      final first = BridgedClass(nativeType: _Widget, name: 'Widget');
      final second = BridgedClass(nativeType: _OtherWidget, name: 'Widget');
      env.defineBridge(first);
      env.defineBridge(second);

      expect(identical(env.get('Widget'), second), isTrue);
    });

    test('AMBIG-6: ambiguity survives an import into another environment', () {
      final target = Environment()..importEnvironment(envWithBothParsers());

      expect(
        () => target.get('MarkdownParser'),
        throwsA(isA<AmbiguousBridgedNameException>()),
      );
      expect(target.get('tom_doc_scanner.MarkdownParser'), isA<BridgedClass>());
    });
  });

  group('AMBIG-PLATFORM: a dart: declaration loses to a package: one', () {
    // Dart's platform-library precedence: when one library is a platform
    // (`dart:*`) library and the other is not, the non-platform declaration
    // shadows it silently — the bare name is NOT ambiguous. `dart:ui.TextStyle`
    // and `package:flutter/src/painting/text_style.dart`'s `TextStyle` are two
    // different classes, yet this is legal Dart and means painting's:
    //
    //   import 'dart:ui';
    //   import 'package:flutter/widgets.dart';
    //   const TextStyle(fontSize: 24.0).copyWith(fontSize: 2.0);
    //
    // `copyWith` exists only on painting's TextStyle, and `dart analyze`
    // accepts the snippet while calling the `dart:ui` import *unnecessary*.
    // Treating the pair as ambiguous rejects every Flutter script that names a
    // type dart:ui also declares.
    const uiUri = 'dart:ui';
    const paintingUri = 'package:flutter/src/painting/text_style.dart';

    test('AMBIG-P1: the package declaration wins when it registers second', () {
      final env = Environment();
      final ui = BridgedClass(nativeType: _Widget, name: 'TextStyle');
      final painting = BridgedClass(
        nativeType: _OtherWidget,
        name: 'TextStyle',
      );
      env.defineBridge(ui, sourceUri: uiUri);
      env.defineBridge(painting, sourceUri: paintingUri);

      expect(
        identical(env.get('TextStyle'), painting),
        isTrue,
        reason: 'the non-platform declaration holds the bare name',
      );
    });

    test('AMBIG-P2: the package declaration wins when it registers FIRST', () {
      // Registration order is an accident of how the bridge modules are
      // enumerated, so precedence must not depend on it.
      final env = Environment();
      final painting = BridgedClass(
        nativeType: _OtherWidget,
        name: 'TextStyle',
      );
      final ui = BridgedClass(nativeType: _Widget, name: 'TextStyle');
      env.defineBridge(painting, sourceUri: paintingUri);
      env.defineBridge(ui, sourceUri: uiUri);

      expect(
        identical(env.get('TextStyle'), painting),
        isTrue,
        reason: 'a later dart: registration must not steal the bare name',
      );
    });

    test('AMBIG-P3: the shadowed dart: class stays reachable by qualifier', () {
      // Nothing is lost by preferring the package declaration — the platform
      // one is still addressable, exactly as `ui.TextStyle` addresses it in
      // real Dart.
      final env = Environment();
      final ui = BridgedClass(nativeType: _Widget, name: 'TextStyle');
      final painting = BridgedClass(
        nativeType: _OtherWidget,
        name: 'TextStyle',
      );
      env.defineBridge(ui, sourceUri: uiUri);
      env.defineBridge(painting, sourceUri: paintingUri);

      final qualified = env.get('ui.TextStyle');
      expect(qualified, isA<BridgedClass>());
      expect((qualified as BridgedClass).nativeType, _Widget);
    });

    test('AMBIG-P4: two dart: libraries remain ambiguous with each other', () {
      // The rule is platform-vs-non-platform. Two platform libraries are peers,
      // so the bare name has no winner and must still be rejected.
      final env = Environment();
      env.defineBridge(
        BridgedClass(nativeType: _Widget, name: 'Codec'),
        sourceUri: 'dart:convert',
      );
      env.defineBridge(
        BridgedClass(nativeType: _OtherWidget, name: 'Codec'),
        sourceUri: 'dart:ui',
      );

      expect(
        () => env.get('Codec'),
        throwsA(isA<AmbiguousBridgedNameException>()),
      );
    });

    test('AMBIG-P5: platform precedence survives an import', () {
      final source = Environment();
      final ui = BridgedClass(nativeType: _Widget, name: 'TextStyle');
      final painting = BridgedClass(
        nativeType: _OtherWidget,
        name: 'TextStyle',
      );
      source.defineBridge(ui, sourceUri: uiUri);
      source.defineBridge(painting, sourceUri: paintingUri);

      final target = Environment()..importEnvironment(source);

      expect(identical(target.get('TextStyle'), painting), isTrue);
    });
  });

  group('AMBIG-SCOPE: ambiguity is decided over what the reading script '
      'imports', () {
    // A registry that holds every bridge the host registered — the AST
    // runner's name baseline is one — marks a name ambiguous as soon as two
    // libraries declare it. Dart decides ambiguity over the READER's imports:
    // a script that imports only one of the two libraries means that one.
    // So the verdict belongs to the lookup, narrowed by the imports of the
    // module the lookup started in. AMBIG-2 / AMBIG-P4 above still hold — a
    // lookup with no import record is judged over the whole registry.
    const scannerUri = 'package:tom_doc_scanner/src/markdown_parser.dart';
    const latexUri = 'package:tom_md2latex/src/markdown_parser.dart';

    ({Environment registry, Environment script}) scopes() {
      final registry = Environment();
      registry.defineBridge(
        BridgedClass(nativeType: _Widget, name: 'MarkdownParser'),
        sourceUri: scannerUri,
      );
      registry.defineBridge(
        BridgedClass(nativeType: _OtherWidget, name: 'MarkdownParser'),
        sourceUri: latexUri,
      );
      return (registry: registry, script: Environment(enclosing: registry));
    }

    /// The surface a barrel import brings in — here without `MarkdownParser`,
    /// which is the shape that reaches the registry at all: a name the import
    /// DID bring would be found in the script's own scope first.
    Environment barrel(String sourceUri) => Environment()
      ..defineBridge(
        BridgedClass(nativeType: Object, name: 'Marker'),
        sourceUri: sourceUri,
      );

    test('AMBIG-S1: importing one of the two libraries picks its class '
        '[2026-09-11] (PASS)', () {
      final s = scopes();
      s.script.recordUnprefixedImport(
        'package:tom_doc_scanner/tom_doc_scanner.dart',
        barrel('package:tom_doc_scanner/tom_doc_scanner.dart'),
      );

      final resolved = s.script.get('MarkdownParser');
      expect((resolved as BridgedClass).nativeType, _Widget);
    });

    test('AMBIG-S2: importing both leaves the name ambiguous, reporting the '
        'two it is torn between [2026-09-11] (PASS)', () {
      final s = scopes();
      s.script
        ..recordUnprefixedImport(
          'package:tom_doc_scanner/tom_doc_scanner.dart',
          barrel('package:tom_doc_scanner/tom_doc_scanner.dart'),
        )
        ..recordUnprefixedImport(
          'package:tom_md2latex/tom_md2latex.dart',
          barrel('package:tom_md2latex/tom_md2latex.dart'),
        );

      expect(
        () => s.script.get('MarkdownParser'),
        throwsA(
          isA<AmbiguousBridgedNameException>().having(
            (e) => e.candidatesByQualifier.keys,
            'qualifiers',
            unorderedEquals(<String>['tom_doc_scanner', 'tom_md2latex']),
          ),
        ),
      );
    });

    test('AMBIG-S3: importing neither leaves the registry verdict standing '
        '[2026-09-11] (PASS)', () {
      final s = scopes();
      s.script.recordUnprefixedImport(
        'package:unrelated/unrelated.dart',
        barrel('package:unrelated/unrelated.dart'),
      );

      expect(
        () => s.script.get('MarkdownParser'),
        throwsA(isA<AmbiguousBridgedNameException>()),
      );
    });

    test('AMBIG-S4: the narrowing reaches a lookup from a scope nested '
        'inside the importing module [2026-09-11] (PASS)', () {
      final s = scopes();
      s.script.recordUnprefixedImport(
        'package:tom_md2latex/tom_md2latex.dart',
        barrel('package:tom_md2latex/tom_md2latex.dart'),
      );
      final functionScope = Environment(
        enclosing: Environment(enclosing: s.script),
      );

      final resolved = functionScope.get('MarkdownParser');
      expect((resolved as BridgedClass).nativeType, _OtherWidget);
    });

    test('AMBIG-S5: a package counts when the import made one of its '
        'declarations visible — a barrel that re-exports it '
        '[2026-09-11] (PASS)', () {
      final s = scopes();
      // The script imports some other package's barrel, which re-exports a
      // class declared in tom_md2latex.
      s.script.recordUnprefixedImport(
        'package:aggregator/aggregator.dart',
        barrel('package:tom_md2latex/src/other.dart'),
      );

      final resolved = s.script.get('MarkdownParser');
      expect((resolved as BridgedClass).nativeType, _OtherWidget);
    });

    test('AMBIG-S6: an import that shows other names does not put the '
        'package in scope for this one [2026-09-11] (PASS)', () {
      final s = scopes();
      s.script
        ..recordUnprefixedImport(
          'package:tom_doc_scanner/tom_doc_scanner.dart',
          barrel('package:tom_doc_scanner/tom_doc_scanner.dart'),
          show: {'Marker'},
        )
        ..recordUnprefixedImport(
          'package:tom_md2latex/tom_md2latex.dart',
          barrel('package:tom_md2latex/tom_md2latex.dart'),
          hide: {'Marker'},
        );

      final resolved = s.script.get('MarkdownParser');
      expect((resolved as BridgedClass).nativeType, _OtherWidget);
    });

    test('AMBIG-S7: two dart: libraries — only the imported one counts '
        '[2026-09-11] (PASS)', () {
      final registry = Environment()
        ..defineBridge(
          BridgedClass(nativeType: _Widget, name: 'Codec'),
          sourceUri: 'dart:convert',
        )
        ..defineBridge(
          BridgedClass(nativeType: _OtherWidget, name: 'Codec'),
          sourceUri: 'dart:ui',
        );
      final script = Environment(enclosing: registry)
        ..recordUnprefixedImport('dart:convert', Environment());

      final resolved = script.get('Codec');
      expect((resolved as BridgedClass).nativeType, _Widget);
    });
  });

  group('IMP-OPT-17: N-of-M lazy materialization (build counter)', () {
    test('IMP-OPT-17-A: resolving N of M registered thunks builds exactly N', () {
      // Models the generator's lazy emission: M classes registered as deferred
      // factory thunks, each incrementing a shared build counter when built.
      const total = 2064; // mirrors the flutter-material corpus size
      const used = 7;
      final env = Environment();
      var builds = 0;
      for (var i = 0; i < total; i++) {
        final name = 'Cls$i';
        env.defineBridgeLazy(name, Object, () {
          builds++;
          return BridgedClass(nativeType: Object, name: name);
        });
      }

      // Registration of all M classes must not build a single one.
      expect(builds, 0, reason: 'registering thunks must not build classes');

      // A "script" resolves only `used` of them, by name.
      for (var i = 0; i < used; i++) {
        final resolved = env.findBridgedClassByName('Cls$i');
        expect(resolved, isNotNull);
      }

      expect(
        builds,
        used,
        reason: 'only the resolved classes are materialized (≈N of M)',
      );
    });
  });

  group('SCE25: enums, functions and variables get the class rule too', () {
    // SCE25 — the ambiguity machinery (source URIs, `qualifier.Name` aliases,
    // AmbiguousBridgedNameException, platform precedence, import narrowing)
    // existed for bridged CLASSES only. Two packages that each bridged an enum
    // `Mode` or a top-level `parse()` left the bare name silently bound to
    // whichever registered LAST, and the displaced declaration had no qualifier
    // to be reached by — it was simply gone. Measured before the fix: bare
    // `Mode` returned the second enum and `pkg_b.Mode` threw
    // UndefinedNameD4rtException.
    //
    // These pin the three kinds against the same rule AMBIG-1/2/3 pin for
    // classes, so the four namespaces cannot drift apart again.
    const uriA = 'package:pkg_a/src/mode.dart';
    const uriB = 'package:pkg_b/src/mode.dart';

    BridgedEnum enumA() => BridgedEnumDefinition<_ModeA>(
      name: 'Mode',
      values: _ModeA.values,
    ).buildBridgedEnum();
    BridgedEnum enumB() => BridgedEnumDefinition<_ModeB>(
      name: 'Mode',
      values: _ModeB.values,
    ).buildBridgedEnum();

    test('SCE25-1: an ambiguous enum stays reachable under each package', () {
      final env = Environment();
      final a = enumA();
      final b = enumB();
      env.defineBridgedEnum(a, sourceUri: uriA);
      env.defineBridgedEnum(b, sourceUri: uriB);

      expect(env.get('pkg_a.Mode'), same(a));
      expect(env.get('pkg_b.Mode'), same(b));
    });

    test('SCE25-2: the bare enum name is an error, not an arbitrary pick', () {
      final env = Environment();
      env.defineBridgedEnum(enumA(), sourceUri: uriA);
      env.defineBridgedEnum(enumB(), sourceUri: uriB);

      expect(
        () => env.get('Mode'),
        throwsA(
          isA<AmbiguousBridgedNameException>().having(
            (e) => e.candidatesByQualifier.keys,
            'qualifiers',
            containsAll(<String>['pkg_a', 'pkg_b']),
          ),
        ),
      );
    });

    test('SCE25-3: an ambiguous top-level value behaves the same way', () {
      // `define` is what the runner uses for library functions, variables and
      // getters, so one test covers all three kinds.
      final env = Environment();
      env.define('parse', 'FROM_A', sourceUri: 'package:pkg_a/src/p.dart');
      env.define('parse', 'FROM_B', sourceUri: 'package:pkg_b/src/p.dart');

      expect(env.get('pkg_a.parse'), equals('FROM_A'));
      expect(env.get('pkg_b.parse'), equals('FROM_B'));
      expect(
        () => env.get('parse'),
        throwsA(isA<AmbiguousBridgedNameException>()),
      );
    });

    test('SCE25-6: importing one package settles an ambiguous enum', () {
      // The third clause of the rule, and the one the raw-environment cases
      // above cannot reach: ambiguity is judged over the READER's imports
      // (scd4_aicv), not over the whole registry. The class equivalent is
      // AMBIG-S1; this is the same narrowing one namespace over, and it shares
      // `_resolveAmbiguityInImportScope` with it — which is exactly why it is
      // worth pinning rather than assuming.
      final registry = Environment();
      final a = enumA();
      final b = enumB();
      registry.defineBridgedEnum(a, sourceUri: uriA);
      registry.defineBridgedEnum(b, sourceUri: uriB);
      final script = Environment(enclosing: registry);

      // A barrel that does NOT itself carry `Mode` — a name the import did
      // bring would be found in the script's own scope first and never reach
      // the ambiguous registry entry.
      script.recordUnprefixedImport(
        'package:pkg_b/pkg_b.dart',
        Environment()..defineBridge(
          BridgedClass(nativeType: Object, name: 'Marker'),
          sourceUri: uriB,
        ),
      );

      expect(script.get('Mode'), same(b));
    });

    test('SCE25-4: without source URIs the legacy overwrite is kept', () {
      // The deliberate limit, and the same one the class rule has: an error
      // whose remedy does not exist is worse than the arbitrary pick it
      // replaces. An embedder registering directly supplies no URI, so there is
      // no qualifier to escape with and the name must stay usable.
      final env = Environment();
      env.defineBridgedEnum(enumA());
      final b = enumB();
      env.defineBridgedEnum(b);
      expect(env.get('Mode'), same(b), reason: 'last registration still wins');

      env.define('parse', 'FROM_A');
      env.define('parse', 'FROM_B');
      expect(env.get('parse'), equals('FROM_B'));
    });

    test('SCE25-5: a script redefining its own variable is not ambiguous', () {
      // `define` is also ordinary assignment. Only a cross-package collision
      // with source URIs is a bridge ambiguity; a script rebinding its own name
      // must keep working, which is why the URI is what gates the rule.
      final env = Environment();
      env.define('x', 1);
      env.define('x', 2);
      expect(env.get('x'), equals(2));
    });
  });
}
