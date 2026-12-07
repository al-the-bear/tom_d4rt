// ghissues91 — GitHub #32: an extension is applied implicitly only where Dart
// has it in scope. A follow-up of #14 (ghissues47, ghissues53).
//
// Measured 2026-12-02 on tom_d4rt 1.280.0 / tom_d4rt_ast 0.261.0, each case an
// implicit `<int>[2].countValue()` from the importing library. Dart rejects
// four calls the interpreters answered with 1:
//
//   1. a named BRIDGED extension hidden by a prefixed import
//      (`import ext as p hide Count`);
//   2. a named BRIDGED extension imported by a barrel that only imports it
//      and never exports it;
//   3. a private member (`_countValue`) of a public INTERPRETED extension of
//      another library;
//   4. a member of an UNNAMED interpreted extension of another library (an
//      unnamed extension is never exported).
//
// Causes: a bridged module registers a named extension in its unnamed list as
// well (so the lookup walk finds it), and `show` / `hide` filtered only the
// name; a library's exported environment copied its whole unnamed list, its
// own unnamed extensions and every one it imported; library privacy was
// applied to an extension's name but never to a member name. The same in
// tom_d4rt_ast (test/runtime/ghissues91_extension_visibility_test.dart).
//
// The cases are `fixtures/ghissues91/cases.dart`, shared with the AST tree;
// their expected answers are native Dart's, checked against the analyzer by
// tom_ast_generator's `tool/write_ghissues91_fixtures.dart`. Before the fix
// 02, 04, 09, 10, 11a, 12a, 13a and 14 failed here.
//
// Name resolution: yes — which extension is visible.

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues91/cases.dart';

BridgedExtensionDefinition _bridged(String name, String member) =>
    BridgedExtensionDefinition(
      name: name,
      onTypeName: 'List',
      methods: {
        member: (visitor, target, positional, named, typeArgs) =>
            (target as List).length,
      },
    );

Object? _run(Gh91Case c) {
  final d4rt = D4rt();
  if (c.bridged) {
    d4rt
      ..registerBridgedExtension(_bridged('Count', 'countValue'), gh91Lib)
      ..registerBridgedExtension(_bridged('Other', 'otherValue'), gh91Lib);
  }
  return d4rt.execute(library: gh91Entry, sources: c.sources);
}

Matcher _noMember(String name) => throwsA(
  predicate(
    (Object e) =>
        e.toString().contains("no instance method named '$name'") ||
        e.toString().contains("has no method named '$name'"),
    "no member '$name'",
  ),
);

void main() {
  group('ghissues91: implicit extension visibility (GitHub #32)', () {
    test('GH91-00: the table holds the ten cases of the issue and the further '
        'shapes [2026-12-07]', () {
      expect(gh91Cases.map((c) => c.id), [
        '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', //
        '11a', '11b', '12a', '12b', '13a', '13b', '14', '15', '16',
      ]);
    });

    for (final c in gh91Cases) {
      final expected = c.expected;
      test('GH91-${c.id}: ${c.description} - '
          '${expected == null ? 'not visible' : 'answers $expected'} '
          '[2026-12-07]', () {
        if (expected == null) {
          expect(() => _run(c), _noMember(c.member));
        } else {
          expect(_run(c), expected);
        }
      });
    }
  });
}
