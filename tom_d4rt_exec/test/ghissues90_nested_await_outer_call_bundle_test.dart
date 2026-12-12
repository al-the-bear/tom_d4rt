/// GitHub al-the-bear/tom_d4rt#33 on the BUNDLE PATH: an awaited call with an
/// await in its arguments (`await f(await g())`) calls `f`, the cases of
/// `test/fixtures/ghissues90/cases.dart` bundled parse-only and resolving by
/// `AstBundler`, sent through `toBytes` / `fromBytes` as an app receives a
/// bundle, and run by `D4rtRunner`.
///
/// `ghissues90_nested_await_outer_call_test.dart` next door is the verbatim
/// port of the analyzer-based suite and runs the same file through
/// `execute(sources:)`. This file is its bundle half, which has no counterpart
/// in `tom_d4rt` and so can only be pinned here. Expected values are native
/// Dart's.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstResolver;
import 'package:tom_d4rt_exec/d4rt.dart';

import 'fixtures/ghissues90/cases.dart' as native;

const _entry = 'package:p/cases.dart';

final _resolver = AstResolver();

Future<AstBundle> _bundle({required bool resolve}) async {
  final source = File('test/fixtures/ghissues90/cases.dart').readAsStringSync();
  final bundle = await AstBundler(
    explicitSources: {_entry: source},
    fileAccessValidator: (_) => false,
    config: AstBundlerConfig(resolve: resolve),
    resolver: _resolver,
  ).createFromSource(source, sourcePath: _entry);
  return AstBundle.fromBytes(bundle.toBytes());
}

void main() {
  tearDownAll(_resolver.dispose);

  for (final resolve in [false, true]) {
    final mode = resolve ? 'resolved' : 'parse-only';
    group('ghissues90 on the bundle path ($mode): an awaited call with an '
        'await in its arguments', () {
      late AstBundle bundle;
      setUpAll(() async => bundle = await _bundle(resolve: resolve));

      var n = 0;
      for (final MapEntry(key: name, value: nativeCase)
          in native.cases.entries) {
        n++;
        test('GH90B-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-07]", () async {
          final expected = await nativeCase();
          final result = D4rtRunner().executeBundle(bundle, name: name);
          expect(result is Future ? await result : result, expected);
        });
      }
    });
  }
}
