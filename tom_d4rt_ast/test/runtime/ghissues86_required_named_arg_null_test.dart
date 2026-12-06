// GH86/AST — an explicit null for a non-nullable required argument of a
// bridge raises ArgumentD4rtException naming the method and the parameter, in
// the analyzer-free tree (ghissues86, GitHub #28).
//
// The mirror of `tom_d4rt/test/ghissues86_required_named_arg_null_test.dart`.
// `D4.getRequiredNamedArg<T>` returned `null as T` for a named argument that
// was present but null; for a non-nullable `T` the cast threw a bare
// `_TypeError` naming neither the parameter nor the bridged member.
// `D4.getRequiredArg<T>` reported the same null as a missing bridge
// resolution, without the member.

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

Matcher _argumentError(String message) => isA<ArgumentD4rtException>().having(
  (e) => e.message,
  'message',
  message,
);

void main() {
  group('D4.getRequiredNamedArg - explicit null (GitHub #28)', () {
    test(
      'GH86A-01: explicit null for a non-nullable T names method and '
      'parameter. [2026-12-06] (PASS)',
      () {
        expect(
          () => D4.getRequiredNamedArg<String>({'name': null}, 'name', 'Widget'),
          throwsA(
            _argumentError('Widget: Required named argument "name" was null'),
          ),
        );
      },
    );

    test('GH86A-02: explicit null for a nullable T is returned. '
        '[2026-12-06] (PASS)', () {
      final result = D4.getRequiredNamedArg<String?>(
        {'name': null},
        'name',
        'Widget',
      );
      expect(result, isNull);
    });

    test('GH86A-03: a missing argument keeps its message. '
        '[2026-12-06] (PASS)', () {
      expect(
        () => D4.getRequiredNamedArg<String>({}, 'name', 'Widget'),
        throwsA(
          _argumentError('Widget: Missing required named argument "name"'),
        ),
      );
    });

    test('GH86A-04: a present value is still extracted. '
        '[2026-12-06] (PASS)', () {
      expect(
        D4.getRequiredNamedArg<String>({'name': 'w'}, 'name', 'Widget'),
        'w',
      );
    });
  });

  group('D4.getRequiredArg - explicit null', () {
    test(
      'GH86A-05: explicit null for a non-nullable T names method, parameter '
      'and position. [2026-12-06] (PASS)',
      () {
        expect(
          () => D4.getRequiredArg<String>([null], 0, 'name', 'Widget'),
          throwsA(
            _argumentError(
              'Widget: Required argument "name" at position 0 was null',
            ),
          ),
        );
      },
    );

    test('GH86A-06: explicit null for a nullable T is returned. '
        '[2026-12-06] (PASS)', () {
      final result = D4.getRequiredArg<String?>([null], 0, 'name', 'Widget');
      expect(result, isNull);
    });
  });

  group('D4.getNamedArgWithDefault - explicit null (unchanged)', () {
    test(
      'GH86A-07: explicit null for a non-nullable T still takes the default. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          D4.getNamedArgWithDefault<String>({'name': null}, 'name', 'd'),
          'd',
        );
      },
    );
  });
}
