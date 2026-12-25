// REPO-WIDE GUARD (tom_d4rt_exec) — the Dart 3.13 members, read through tom_d4rt_ast's stdlib member audit.
//
// Exec's copy only: its `tool/stdlib_member_diff.dart` re-exports the runtime
// package's audit (`../tom_d4rt_ast/tool/stdlib_member_audit.dart`), so this
// port reads a sibling tree, and SCD129 asks it to say so.
// DART313B1: the members Dart 3.13 added to bridged classes, and the rule for
// SDK members newer than the floor.
//
// The packages declare `sdk: ^3.14.0`, so `int.oneBitCount`,
// `int.trailingZeroBitCount`, `Future.pause`, `List.unmodifiableOf` and
// `Map.unmodifiableOf` (added in Dart 3.13) are bridged directly to the native
// members. The isolate-embedding members Dart 3.13 also added to `Isolate` were
// removed again in Dart 3.14, so there is nothing to bridge or decline
// (F-DART313B1-3 in `stdlib/intentionally_unbridged_test.dart`).
//
// The stdlib member audit measures only the surface the floor SDK has
// (`auditSdkFloor` in `tool/stdlib_member_diff.dart`), so its baseline and
// figures are the same on every supported SDK. F-DART313B1-5 holds what it
// leaves out to the same rule: every SDK member newer than the floor, on every
// bridged class, is bridged or declined.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/src/runtime/unbridged_reasons.dart';

import '../tool/stdlib_member_diff.dart';
import 'interpreter_test.dart';

void main() {
  group('DART313B1: the Dart 3.13 members, on every SDK', () {
    test('F-DART313B1-1: int.oneBitCount and int.trailingZeroBitCount give '
        'the 64-bit answers the SDK documents [2026-11-09]', () {
      // (value, oneBitCount, trailingZeroBitCount) on a native platform.
      const cases = [
        ('0', 0, 64),
        ('1', 1, 0),
        ('2', 1, 1),
        ('7', 3, 0),
        ('8', 1, 3),
        ('-1', 64, 0),
        ('-8', 61, 3),
        ('1 << 40', 1, 40),
        ('0x7FFFFFFFFFFFFFFF', 63, 0),
        ('-0x8000000000000000', 1, 63),
      ];
      final list = cases.map((c) => '(${c.$1})').join(', ');
      expect(
        execute(
          'main() => [$list].map((v) => [v.oneBitCount, '
          'v.trailingZeroBitCount]).toList();',
        ),
        [
          for (final c in cases) [c.$2, c.$3],
        ],
      );
    });

    test("F-DART313B1-2: the bit counts equal the native int's "
        '[2026-11-09]', () {
      final values = <int>[
        for (var i = -300; i <= 300; i++) i,
        for (var s = 0; s < 64; s++) ...[1 << s, (1 << s) - 1, -(1 << s)],
        0x7FFFFFFFFFFFFFFF,
        -0x8000000000000000,
        0x0123456789ABCDEF,
      ];
      // The minimum has no decimal literal; it is written in hex.
      String literal(int v) =>
          v == -0x8000000000000000 ? '-0x8000000000000000' : '$v';
      final list = values.map((v) => '(${literal(v)})').join(', ');
      expect(
        execute(
          'main() => [$list].map((v) => [v.oneBitCount, '
          'v.trailingZeroBitCount]).toList();',
        ),
        [
          for (final v in values) [v.oneBitCount, v.trailingZeroBitCount],
        ],
      );
    });

    test('F-DART313B1-4: Future.pause completes with no value after its '
        'duration [2026-11-09]', () async {
      final result =
          await (execute('''
        main() async {
          final start = DateTime.now();
          final paused = await Future.pause(const Duration(milliseconds: 20));
          final waited = DateTime.now().difference(start).inMilliseconds;
          await Future.pause();
          return [paused, waited >= 15];
        }
      ''')
              as Future<Object?>);
      expect(result, [null, true]);
    });

    test('F-DART313B1-7: List.unmodifiableOf and Map.unmodifiableOf build '
        'unmodifiable copies [2026-11-09]', () {
      expect(
        execute('''
        main() {
          final list = List.unmodifiableOf([1, 2]);
          final map = Map.unmodifiableOf({'a': 1});
          var listRefused = false;
          var mapRefused = false;
          try { list.add(3); } catch (e) { listRefused = e is UnsupportedError; }
          try { map['b'] = 2; } catch (e) { mapRefused = e is UnsupportedError; }
          return [list, map, listRefused, mapRefused];
        }
      '''),
        [
          [1, 2],
          {'a': 1},
          true,
          true,
        ],
      );
    });

    test('F-DART313B1-5: every SDK member newer than the audit floor, on every '
        'bridged class, is bridged or declined [2026-11-09]', () {
      final env = buildFullyRegisteredEnvironment();
      final unaccounted = <String>[];
      var newer = 0;
      var examined = 0;
      for (final name in env.bridgedClassNames) {
        final bc = env.findBridgedClassByName(name);
        if (bc == null || bc.nativeType == Function) continue;
        examined++;
        final members = sdkMembersNewerThanFloor(bc.nativeType);
        bool declined(String m) =>
            kUnbridgedMemberReasons.containsKey('$name.$m');
        for (final m in members.instance) {
          newer++;
          final bridged =
              bc.methods.containsKey(m) ||
              bc.getters.containsKey(m) ||
              bc.setters.containsKey(m);
          if (!bridged && !declined(m)) unaccounted.add('$name.$m');
        }
        for (final m in members.statics) {
          newer++;
          final bridged =
              bc.staticMethods.containsKey(m) ||
              bc.staticGetters.containsKey(m) ||
              bc.staticSetters.containsKey(m);
          if (!bridged && !declined(m)) unaccounted.add('$name.$m');
        }
        for (final c in members.constructors) {
          newer++;
          if (!bc.constructors.containsKey(c) && !declined(c)) {
            unaccounted.add('$name.${c.isEmpty ? '<unnamed>' : c}');
          }
        }
      }
      // No lower bound on `newer`: it is zero on the floor SDK, and a newer SDK
      // adds what it adds. The walk over the bridged classes is the
      // anti-vacuity check.
      expect(examined, greaterThan(100));
      expect(
        unaccounted,
        isEmpty,
        reason:
            'Of the $newer SDK members newer than the SDK floor the packages '
            'declare, these are not accounted for. They are newer than the '
            'floor, so the member audit leaves them out, and nothing else '
            'accounts for them:\n  ${unaccounted.join('\n  ')}\n\n'
            'Bridge each one with an equivalent every supported SDK has, or '
            'decline it in kUnbridgedMemberReasons with a limitations-doc row.',
      );
    });

    test('F-DART313B1-6: the audit floor is the SDK floor the pubspec '
        'declares [2026-11-09]', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      final match = RegExp(
        r'^\s+sdk:\s*\^(\d+)\.(\d+)\.',
        multiLine: true,
      ).firstMatch(pubspec);
      expect(match, isNotNull, reason: 'no `sdk: ^x.y.z` in pubspec.yaml');
      expect(
        (major: int.parse(match!.group(1)!), minor: int.parse(match.group(2)!)),
        auditSdkFloor,
        reason:
            'raise auditSdkFloor (both audit tools) together with the '
            "pubspecs' SDK floor",
      );
    });
  });
}
