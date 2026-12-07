// GH87 — a null element of a non-nullable element type raises
// ArgumentD4rtException naming the parameter and where the null sits, in
// lists, sets and maps alike (ghissues87, GitHub #29).
//
// `D4.coerceList<T>` dropped null elements for a non-nullable `T` (GEN-080:
// `[1, null, 3]` became `[1, 3]`), `D4.coerceSet<T>` failed with a bare cast
// error, and `D4.coerceMap<K, V>` threw on a null value with a cast message
// naming no key. GEN-080 dropped the nulls a collection `if` produced at the
// time; neither interpreter produces any now (a collection `if` without a
// match adds no element: ghissues85's fixture cases 3, 4 and 14, run by
// `ghissues85_collection_if_case_test.dart` in both trees), so dropping only
// lost data a script really passed. Dart refuses `<int>[1, null]`; the
// coercions now refuse it by name, and a nullable element type keeps its
// nulls.
//
// Mirrored by `tom_d4rt_ast/test/runtime/ghissues87_coerce_null_elements_test.dart`.

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

Matcher _argumentError(String message) => isA<ArgumentD4rtException>().having(
  (e) => e.message,
  'message',
  message,
);

void main() {
  group('D4.coerceList - null elements (GitHub #29)', () {
    test(
      'GH87-01: a null element of a non-nullable T names parameter and '
      'index. [2026-12-06] (PASS)',
      () {
        expect(
          () => D4.coerceList<int>(<Object?>[1, null, 3], 'items'),
          throwsA(
            _argumentError(
              'Invalid parameter "items": element at index 1 is null, '
              'but List<int> does not allow null',
            ),
          ),
        );
      },
    );

    test('GH87-02: a nullable T keeps its null elements. '
        '[2026-12-06] (PASS)', () {
      final result = D4.coerceList<int?>(<Object?>[1, null, 3], 'items');
      expect(result, [1, null, 3]);
      expect(result, isA<List<int?>>());
    });

    test(
      'GH87-03: coerceListOrNull and coerceNestedList refuse the null '
      'element too. [2026-12-06] (PASS)',
      () {
        expect(
          () => D4.coerceListOrNull<int>(<Object?>[null], 'items'),
          throwsA(
            _argumentError(
              'Invalid parameter "items": element at index 0 is null, '
              'but List<int> does not allow null',
            ),
          ),
        );
        expect(
          () => D4.coerceNestedList<int>(<Object?>[
            <Object?>[1],
            <Object?>[2, null],
          ], 'rows'),
          throwsA(
            isA<ArgumentD4rtException>().having(
              (e) => e.message,
              'message',
              contains('element at index 1 is null'),
            ),
          ),
        );
      },
    );
  });

  group('D4.coerceSet - null elements (GitHub #29)', () {
    test(
      'GH87-04: a null element of a non-nullable T names the parameter. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          () => D4.coerceSet<int>(<Object?>{1, null}, 'tags'),
          throwsA(
            _argumentError(
              'Invalid parameter "tags": an element is null, '
              'but Set<int> does not allow null',
            ),
          ),
        );
      },
    );

    test('GH87-05: a nullable T keeps its null element. '
        '[2026-12-06] (PASS)', () {
      final result = D4.coerceSet<int?>(<Object?>{1, null}, 'tags');
      expect(result, {1, null});
      expect(result, isA<Set<int?>>());
    });
  });

  group('D4.coerceMap - null keys and values (GitHub #29)', () {
    test(
      'GH87-06: a null value of a non-nullable V names parameter and key. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          () => D4.coerceMap<String, int>(<Object?, Object?>{
            'a': 1,
            'b': null,
          }, 'counts'),
          throwsA(
            _argumentError(
              'Invalid parameter "counts": the value of key "b" is null, '
              'but Map<String, int> does not allow null',
            ),
          ),
        );
      },
    );

    test(
      'GH87-07: a null key of a non-nullable K names the parameter. '
      '[2026-12-06] (PASS)',
      () {
        expect(
          () => D4.coerceMap<int, int>(<Object?, Object?>{null: 1}, 'counts'),
          throwsA(
            _argumentError(
              'Invalid parameter "counts": a key is null, '
              'but Map<int, int> does not allow null',
            ),
          ),
        );
      },
    );

    test('GH87-08: a nullable V keeps its null value. '
        '[2026-12-06] (PASS)', () {
      final result = D4.coerceMap<String, int?>(<Object?, Object?>{
        'a': null,
      }, 'counts');
      expect(result, {'a': null});
      expect(result, isA<Map<String, int?>>());
    });
  });
}
