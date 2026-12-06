// ghissues91 — GitHub #32: an extension is applied implicitly only where Dart
// has it in scope. A follow-up of #14 (ghissues47, ghissues53); the reporter
// found it in this tree, through AstBundler + D4rtRunner.
//
// Measured 2026-12-02 on tom_d4rt_ast 0.261.0, each case an implicit
// `<int>[2].countValue()` from the importing library. Dart rejects four calls
// the runner answered with 1:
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
// tom_d4rt (test/ghissues91_extension_visibility_test.dart).
//
// The cases are tom_d4rt's `test/fixtures/ghissues91/cases.dart`, bundled
// parse-only (as the issue does) by tom_ast_generator's
// `tool/write_ghissues91_fixtures.dart`, which checks each expected answer
// against the analyzer before writing the fixture. Before the fix 02, 04, 09,
// 10, 11a, 12a, 13a and 14 failed here as in tom_d4rt.
//
// Name resolution: yes — which extension is visible.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _lib = 'package:repro/ext.dart';
const _fixture = 'test/runtime/fixtures/ghissues91_cases.bundles.json';

List<Map<String, dynamic>> _cases() =>
    ((jsonDecode(File(_fixture).readAsStringSync())
                as Map<String, dynamic>)['cases']
            as List)
        .cast<Map<String, dynamic>>();

BridgedExtensionDefinition _bridged(String name, String member) =>
    BridgedExtensionDefinition(
      name: name,
      onTypeName: 'List',
      methods: {
        member: (visitor, target, positional, named, typeArgs) =>
            (target as List).length,
      },
    );

Future<Object?> _run(Map<String, dynamic> c) async {
  final runner = D4rtRunner();
  try {
    if (c['bridged'] as bool) {
      runner
        ..registerBridgedExtension(_bridged('Count', 'countValue'), _lib)
        ..registerBridgedExtension(_bridged('Other', 'otherValue'), _lib);
    }
    final bundle = AstBundle.fromBytes(
      AstBundle.fromJson(c['bundle'] as Map<String, dynamic>).toBytes(),
    );
    return await runner.executeBundle(bundle);
  } finally {
    runner.dispose();
  }
}

void main() {
  final cases = _cases();

  test('GH91A-00: the fixture holds the ten cases of the issue and the '
      'further shapes, each agreeing with the analyzer [2026-12-07]', () {
    expect(cases.map((c) => c['id']), [
      '01', '02', '03', '04', '05', '06', '07', '08', '09', '10', //
      '11a', '11b', '12a', '12b', '13a', '13b', '14', '15', '16',
    ]);
    for (final c in cases) {
      final errors = (c['analyzerErrors'] as List).cast<String>();
      expect(
        c['expected'] == null
            ? errors.any((code) => code.startsWith('undefined_'))
            : errors.isEmpty,
        isTrue,
        reason: 'GH91-${c['id']}: analyzer reports $errors',
      );
    }
  });

  for (final c in cases) {
    final expected = c['expected'] as int?;
    final member = c['member'] as String;
    test('GH91A-${c['id']}: ${c['description']} - '
        '${expected == null ? 'not visible' : 'answers $expected'} '
        '[2026-12-07]', () async {
      if (expected == null) {
        await expectLater(
          _run(c),
          throwsA(
            isA<D4rtNoSuchMethodError>().having(
              (e) => e.toString(),
              'message',
              contains(member),
            ),
          ),
        );
      } else {
        expect(await _run(c), expected);
      }
    });
  }
}
