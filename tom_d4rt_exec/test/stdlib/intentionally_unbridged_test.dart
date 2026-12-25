// SC11: the "Intentionally-Unbridged SDK Classes" section of
// doc/d4rt_limitations.md makes a claim about the code — that these names are
// absent on purpose. Prose cannot hold that claim: the moment someone bridges
// one of them the doc starts lying, and a limitations doc that lies is worse
// than no limitations doc.
//
// So the section is pinned here. Each case asserts the name is unresolvable
// AND that the failure is the message the doc tells readers to search for.
//
// IF ONE OF THESE FAILS you have probably just bridged the class — which is
// allowed, and for the "deferred pending a concrete consumer" group it is the
// expected end state. The fix is not to loosen the test: move the row out of
// the doc's table and delete the case here, in the same change.

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/src/runtime/unbridged_reasons.dart';

import '../interpreter_test.dart';

void main() {
  /// Asserts that [expression] fails because [reported] is not defined.
  ///
  /// [reported] is the identifier the interpreter names — which is not always
  /// the class. A script reaches `Zone` by writing `runZoned`, and the
  /// `dart:io` compression codecs by writing the `gzip` / `zlib` globals, so
  /// those are the names a reader actually greps for.
  void expectUnbridged(String expression, String reported, {String? imports}) {
    final source =
        '''
      ${imports ?? ''}
      main() {
        return $expression;
      }
    ''';
    expect(
      () => execute(source),
      throwsRuntimeError(contains('Undefined variable: $reported')),
    );
  }

  group('SC11: cannot be honoured meaningfully', () {
    test(
      'F-SC11-1: Zone is unreachable, including via runZoned [2026-07-27]',
      () {
        // Three names, one decision: scripts almost never write `Zone` directly,
        // so the doc has to be findable from the runZoned* spellings too.
        expectUnbridged(
          'Zone.current',
          'Zone',
          imports: "import 'dart:async';",
        );
        expectUnbridged(
          'runZoned(() => 1)',
          'runZoned',
          imports: "import 'dart:async';",
        );
        expectUnbridged(
          'runZonedGuarded(() => 1, (e, s) {})',
          'runZonedGuarded',
          imports: "import 'dart:async';",
        );
        // Anchor: without this the three above would also pass if `dart:async`
        // were simply unreachable, and the claim would be vacuous.
        const anchor = '''
      import 'dart:async';
      main() => Completer<int>().isCompleted;
      ''';
        expect(execute(anchor), isFalse);
      },
    );

    test('F-SC11-2: the identity/GC trio is unreachable [2026-07-27]', () {
      // Expando, WeakReference and Finalizer all depend on native object
      // identity or GC timing, neither of which survives the bridge boundary.
      expectUnbridged('Expando()', 'Expando');
      expectUnbridged('WeakReference(Object())', 'WeakReference');
      expectUnbridged('Finalizer((v) {})', 'Finalizer');
    });
  });

  group('SC11: deferred pending a concrete consumer', () {
    test('F-SC11-3: the dart:io entries are unreachable [2026-07-27]', () {
      // `Link` is the last of them. `WebSocket` was asserted here until SCC63
      // bridged it, and the assertion went with it when the publish that
      // carries SCC63 landed (SCC75, `tom_d4rt_ast` 0.55.0) — this file pins
      // the set of names that are deliberately absent, and a name that has been
      // built is no longer in it. Removing the case is the mechanism working,
      // not a loosened test: the reference tree dropped the same assertion when
      // it bridged the class, and this copy lagged only because it reads a
      // published interpreter.
      expectUnbridged("Link('x')", 'Link', imports: "import 'dart:io';");
    });

    test('F-SC11-4: the compression codecs are unreachable under every '
        'spelling [2026-07-27]', () {
      // The globals matter more than the class names here — `gzip.encode(...)`
      // is what a script writes, and it is the message that sends a reader to
      // the doc. Unrelated to the gzip AstBundle uses internally, which is
      // below the bridge boundary and gives scripts nothing.
      expectUnbridged(
        'gzip.encode([1, 2, 3])',
        'gzip',
        imports: "import 'dart:io';",
      );
      expectUnbridged(
        'zlib.encode([1, 2, 3])',
        'zlib',
        imports: "import 'dart:io';",
      );
      expectUnbridged('GZipCodec()', 'GZipCodec', imports: "import 'dart:io';");
      expectUnbridged('ZLibCodec()', 'ZLibCodec', imports: "import 'dart:io';");
      expectUnbridged(
        'ZLibEncoder()',
        'ZLibEncoder',
        imports: "import 'dart:io';",
      );
      expectUnbridged(
        'ZLibDecoder()',
        'ZLibDecoder',
        imports: "import 'dart:io';",
      );
    });

    test('F-SC11-5: MutableRectangle is unreachable but Rectangle covers the '
        'common case [2026-07-27]', () {
      // The second half is the doc's stated justification for deferring the
      // mutable variant, so it has to hold for the row to stay honest.
      expectUnbridged(
        'MutableRectangle(0, 0, 1, 1)',
        'MutableRectangle',
        imports: "import 'dart:math';",
      );
      const source = '''
      import 'dart:math';
      main() {
        final r = Rectangle(0, 0, 4, 3);
        return [r.width, r.height, r.right, r.bottom];
      }
      ''';
      expect(execute(source), equals([4, 3, 4, 3]));
    });
  });

  group('DART313B1: the removed Isolate members', () {
    test('F-DART313B1-3: the isolate-embedding members Dart 3.14 removed '
        'are ordinary misses, and the rest of Isolate still works '
        '[2026-12-25]', () {
      // Dart 3.13 added eight members for embedding isolates by hand, and
      // Dart 3.14 removed them again. With the packages on `sdk: ^3.14.0`
      // there is nothing to decline: every spelling a script can write - a
      // static call, a method call, a getter read, a setter write - gets the
      // ordinary member miss, without a decision reason.
      const forms = {
        'create': 'Isolate.create()',
        'pinToCurrentThread': 'Isolate.pinToCurrentThread()',
        'isPinnedToCurrentThread': 'Isolate.current.isPinnedToCurrentThread',
        'runSync': 'Isolate.current.runSync(() => 1)',
        'runEventLoopSync': 'Isolate.current.runEventLoopSync()',
        'handleEvent': 'Isolate.current.handleEvent()',
        'onEvent': '(Isolate.current.onEvent = (i) {})',
        'shutdownSync': 'Isolate.current.shutdownSync()',
      };
      expect(
        kUnbridgedMemberReasons.keys.where((k) => k.startsWith('Isolate.')),
        isEmpty,
        reason: 'no Isolate member is declined',
      );
      for (final MapEntry(key: member, value: expression) in forms.entries) {
        expect(
          () => execute("import 'dart:isolate';\nmain() => $expression;"),
          throwsA(
            isA<Object>().having(
              (e) => e.toString(),
              'toString',
              allOf(contains("'$member'"), isNot(contains('not bridged:'))),
            ),
          ),
          reason: 'Isolate.$member should fail as an ordinary missing member',
        );
      }
      // The anchor: the misses are of eight members, not of the class.
      expect(
        execute(
          "import 'dart:isolate';\n"
          'main() => Isolate.current.debugName != null || true;',
        ),
        isTrue,
      );
    });
  });

  group('SC11: the section is reachable from the message', () {
    test('F-SC11-6: dart:io itself still works, so the absences above are '
        'per-class and not a dead library [2026-07-27]', () {
      // Without this the group above would also pass if `dart:io` were simply
      // unreachable, which would make every claim in the doc vacuous.
      const source = '''
      import 'dart:io';
      main() => File('x').path;
      ''';
      expect(execute(source), equals('x'));
    });
  });
}
