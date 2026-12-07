// GH86 — an explicit null for a non-nullable required argument of a bridge
// raises ArgumentD4rtException naming the method and the parameter
// (ghissues86, GitHub #28).
//
// `D4.getRequiredNamedArg<T>` returned `null as T` for a named argument that
// was present but null. For a non-nullable `T` the cast threw a bare
// `_TypeError` (`type 'Null' is not a subtype of type 'String' in type cast`)
// that named neither the parameter nor the bridged member, while a MISSING
// argument already gave `ArgumentD4rtException`. `D4.getRequiredArg<T>`, its
// positional sibling, reported the same null as a missing bridge resolution
// (`Invalid parameter "name": expected String, got Null` followed by relaxer
// advice), without the member.
//
// Mirrored by `tom_d4rt_ast/test/runtime/ghissues86_required_named_arg_null_test.dart`.

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

Matcher _argumentError(String message) => isA<ArgumentD4rtException>().having(
  (e) => e.message,
  'message',
  message,
);

void main() {
  group('D4.getRequiredNamedArg - explicit null (GitHub #28)', () {
    test(
      'GH86-01: explicit null for a non-nullable T names method and parameter. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          () => D4.getRequiredNamedArg<String>({'name': null}, 'name', 'Widget'),
          throwsA(
            _argumentError('Widget: Required named argument "name" was null'),
          ),
        );
      },
    );

    test('GH86-02: explicit null for a nullable T is returned. '
        '[2026-12-06] (PASS)', () {
      final result = D4.getRequiredNamedArg<String?>(
        {'name': null},
        'name',
        'Widget',
      );
      expect(result, isNull);
    });

    test('GH86-03: a missing argument keeps its message. '
        '[2026-12-06] (PASS)', () {
      expect(
        () => D4.getRequiredNamedArg<String>({}, 'name', 'Widget'),
        throwsA(
          _argumentError('Widget: Missing required named argument "name"'),
        ),
      );
    });

    test('GH86-04: a present value is still extracted. '
        '[2026-12-06] (PASS)', () {
      expect(
        D4.getRequiredNamedArg<String>({'name': 'w'}, 'name', 'Widget'),
        'w',
      );
    });
  });

  group('D4.getRequiredArg - explicit null', () {
    test(
      'GH86-05: explicit null for a non-nullable T names method, parameter '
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

    test('GH86-06: explicit null for a nullable T is returned. '
        '[2026-12-06] (PASS)', () {
      final result = D4.getRequiredArg<String?>([null], 0, 'name', 'Widget');
      expect(result, isNull);
    });
  });

  group('D4.getNamedArgWithDefault - explicit null (unchanged)', () {
    test(
      'GH86-07: explicit null for a non-nullable T still takes the default. '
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
