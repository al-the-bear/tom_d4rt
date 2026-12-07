// ghissues85 (GitHub #27) - collection `if` elements with a case clause.
//
// `[if (text case final candidate) candidate]` failed with `Undefined
// variable: candidate`, and `[if (text case _) 'matched']` with `Condition in
// collection 'if' must be a boolean, but got String`: the collection-element
// path ignored the case clause and tested the scrutinee as a boolean, and the
// static name report knew no binding for the element. The element now matches
// its pattern into a scope of its own (`matchCaseClause`, shared with
// if-case statements), builds the then element there, else the else element,
// and hands an await in the scrutinee, the guard or the element up.
//
// The cases are `test/fixtures/ghissues85/cases.dart`, imported here to give
// native Dart's answers and run from source by the interpreter. The AST twin
// runs the same file as bundles:
// `tom_d4rt_ast/test/runtime/ghissues85_collection_if_case_test.dart`.

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues85/cases.dart' as native;

Object? _run(String name) => D4rt().execute(
  library: 'package:p/cases.dart',
  sources: {
    'package:p/cases.dart': File(
      'test/fixtures/ghissues85/cases.dart',
    ).readAsStringSync(),
  },
  name: name,
);

Future<List<String>> _strings(Object? result) async => [
  for (final e in (result is Future ? await result : result) as List) '$e',
];

void main() {
  group('ghissues85: collection if-case elements', () {
    test('GHI85-1: the issue\'s two shapes, guards, else elements, for '
        'elements, records, sets, maps, scoping, nesting, null-check and '
        'spreads answer as native Dart [2026-12-02]', () async {
      final expected = native.syncCases();
      expect(expected.first, '[abc]', reason: 'native control');
      expect(await _strings(_run('syncCases')), expected);
    });

    test('GHI85-2: in an async function, with an await in the scrutinee, the '
        'guard and the element [2026-12-02]', () async {
      final expected = await native.asyncCases();
      expect(await _strings(_run('asyncCases')), expected);
    });

    test('GHI85-3: an if-case statement whose binding shadows a local, with '
        'and without a block, reads its own binding [2026-12-02]', () async {
      final expected = native.statementCases();
      expect(expected, ['2', '3', 'else 1', 'guard 1', 'after 1']);
      expect(await _strings(_run('statementCases')), expected);
    });
  });
}
