// ghissues85/AST (GitHub #27) - collection `if` elements with a case clause,
// in the analyzer-free tree.
//
// `[if (text case final candidate) candidate]` failed (`Undefined variable`),
// and `[if (text case _) 'matched']` tested the scrutinee as a boolean. The
// mirror's `SIfElement` had no case clause (tom_ast_model 0.3.4 adds it,
// tom_ast_generator copies it); the element now matches its pattern into a
// scope of its own (`matchCaseClause`), builds the then element there, else
// the else element, and hands an await up.
//
// The fixtures are tom_d4rt's `test/fixtures/ghissues85/cases.dart`, bundled
// by tom_ast_generator (`tool/write_ghissues85_fixtures.dart` there),
// parse-only and resolved. The expected values are native Dart's, which
// `tom_d4rt/test/ghissues85_collection_if_case_test.dart` checks by importing
// the same file.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/ghissues85_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

Future<List<String>> _run(String mode, String name) async {
  final result = D4rtRunner().executeBundle(_bundle(mode), name: name);
  return [
    for (final e in (result is Future ? await result : result) as List) '$e',
  ];
}

/// Native Dart's `syncCases()`.
const _sync = [
  '[abc]',
  '[matched]',
  '[end]',
  '[2, 4]',
  '[no]',
  '[3, 7]',
  '{5}',
  '{k: 1}',
  '{none: 0}',
  '[[in], outer]',
  '[8]',
  '[q]',
  '[1, 2]',
  '[1, 3]',
];

/// Native Dart's `asyncCases()`.
const _async = ['[x]', '[y]', '[1, 3]', '[x!]', '{k: 1}'];

/// Native Dart's `statementCases()`.
const _statements = ['2', '3', 'else 1', 'guard 1', 'after 1'];

void main() {
  for (final mode in ['parse_only', 'resolved']) {
    group('ghissues85/AST ($mode bundle): collection if-case elements', () {
      test('GHI85A-1: the issue\'s two shapes, guards, else elements, for '
          'elements, records, sets, maps, scoping, nesting, null-check and '
          'spreads answer as native Dart [2026-12-02]', () async {
        expect(await _run(mode, 'syncCases'), _sync);
      });

      test('GHI85A-2: in an async function, with an await in the scrutinee, '
          'the guard and the element [2026-12-02]', () async {
        expect(await _run(mode, 'asyncCases'), _async);
      });

      test('GHI85A-3: an if-case statement whose binding shadows a local, '
          'with and without a block [2026-12-02]', () async {
        expect(await _run(mode, 'statementCases'), _statements);
      });
    });
  }
}
