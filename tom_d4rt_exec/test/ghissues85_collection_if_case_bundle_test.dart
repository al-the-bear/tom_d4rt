/// GitHub al-the-bear/tom_d4rt#27 on the BUNDLE PATH: collection `if`
/// elements with a case clause (`[if (x case final y) y]`), the cases of
/// `test/fixtures/ghissues85/cases.dart` bundled parse-only and resolving by
/// `AstBundler` (tom_ast_generator 0.2.12 carries the element's case clause),
/// sent through `toBytes` / `fromBytes` as an app receives a bundle, and run
/// by `D4rtRunner`.
///
/// `ghissues85_collection_if_case_test.dart` next door is the verbatim port of
/// the analyzer-based suite and runs the same file through `execute(sources:)`.
/// This file is its bundle half, which has no counterpart in `tom_d4rt` and
/// so can only be pinned here. Expected values are native Dart's.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstResolver;
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues85/cases.dart' as native;

const _entry = 'package:p/cases.dart';

final _resolver = AstResolver();

Future<AstBundle> _bundle({required bool resolve}) async {
  final source = File('test/fixtures/ghissues85/cases.dart').readAsStringSync();
  final bundle = await AstBundler(
    explicitSources: {_entry: source},
    fileAccessValidator: (_) => false,
    config: AstBundlerConfig(resolve: resolve),
    resolver: _resolver,
  ).createFromSource(source, sourcePath: _entry);
  return AstBundle.fromBytes(bundle.toBytes());
}

Future<List<String>> _run(AstBundle bundle, String name) async {
  final result = D4rtRunner().executeBundle(bundle, name: name);
  return [
    for (final e in (result is Future ? await result : result) as List) '$e',
  ];
}

void main() {
  tearDownAll(_resolver.dispose);

  for (final resolve in [false, true]) {
    final mode = resolve ? 'resolved' : 'parse-only';
    group('ghissues85 on the bundle path ($mode): collection if-case '
        'elements', () {
      late AstBundle bundle;
      setUpAll(() async => bundle = await _bundle(resolve: resolve));

      test('GHI85B-1: the sync cases (guards, else elements, for elements, '
          'records, sets, maps, scoping, nesting, spreads) answer native '
          "Dart's results [2026-12-07]", () async {
        expect(await _run(bundle, 'syncCases'), native.syncCases());
      });

      test('GHI85B-2: in an async function, with an await in the scrutinee, '
          "the guard and the element, answer native Dart's results "
          '[2026-12-07]', () async {
        expect(await _run(bundle, 'asyncCases'), await native.asyncCases());
      });

      test('GHI85B-3: an if-case statement whose binding shadows a local '
          "answers native Dart's results [2026-12-07]", () async {
        expect(await _run(bundle, 'statementCases'), native.statementCases());
      });
    });
  }
}
