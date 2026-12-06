// GH88/AST — `D4.rejectUnknownNamedArgs` refuses every named argument an
// adapter does not declare, naming the method and each unknown key, in the
// analyzer-free tree (ghissues88, GitHub #30).
//
// The mirror of `tom_d4rt/test/ghissues88_reject_unknown_named_args_test.dart`.
// Generated bridge adapters ignored every named argument they did not read;
// the bridge generator's opt-in `strictNamedArgs` option emits a call to this
// helper at the top of every adapter that takes named arguments.

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

Matcher _argumentError(String message) => isA<ArgumentD4rtException>().having(
  (e) => e.message,
  'message',
  message,
);

void main() {
  group('D4.rejectUnknownNamedArgs (GitHub #30)', () {
    test('GH88A-01: only known names pass. [2026-12-06] (PASS)', () {
      expect(
        () => D4.rejectUnknownNamedArgs(
          <String, Object?>{'key': 'k', 'title': 't'},
          const {'key', 'title', 'tags'},
          'Entry.create',
        ),
        returnsNormally,
      );
    });

    test('GH88A-02: no named arguments at all pass. [2026-12-06] (PASS)', () {
      expect(
        () => D4.rejectUnknownNamedArgs(
          <String, Object?>{},
          const {'key'},
          'Entry.create',
        ),
        returnsNormally,
      );
    });

    test(
      'GH88A-03: one unknown name is refused, naming the method, the name '
      'and the known names. [2026-12-06] (PASS)',
      () {
        expect(
          () => D4.rejectUnknownNamedArgs(
            <String, Object?>{'key': 'k', 'title': 't', 'typo': 1},
            const {'key', 'title', 'tags'},
            'Entry.create',
          ),
          throwsA(
            _argumentError(
              'Entry.create: unknown named argument "typo" '
              '(known: key, title, tags)',
            ),
          ),
        );
      },
    );

    test(
      'GH88A-04: several unknown names are all named, in call order. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          () => D4.rejectUnknownNamedArgs(
            <String, Object?>{'futureField': 'zzz', 'key': 'k', 'typo': 1},
            const {'key', 'title'},
            'Entry.create',
          ),
          throwsA(
            _argumentError(
              'Entry.create: unknown named arguments "futureField", "typo" '
              '(known: key, title)',
            ),
          ),
        );
      },
    );

    test(
      'GH88A-05: a null value under an unknown name is refused too. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          () => D4.rejectUnknownNamedArgs(
            <String, Object?>{'typo': null},
            const {'key'},
            'f',
          ),
          throwsA(
            _argumentError('f: unknown named argument "typo" (known: key)'),
          ),
        );
      },
    );
  });
}
