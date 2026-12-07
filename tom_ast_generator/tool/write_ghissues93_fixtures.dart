// Writes tom_d4rt_ast's ghissues93 bundle fixtures:
//
//   dart run tool/write_ghissues93_fixtures.dart
//
// Bundles GitHub #18's follow-up - tom_d4rt's
// `test/fixtures/ghissues93/cases.dart` (the receivers a bridged extension
// adapter binds its type parameters for) - parse-only and in resolving mode.
// Its `kind.dart` is a bridged library (`package:p/kind.dart`): it is left
// out of the bundle and given to the analyzer as a declaration stub. Writes
// `ghissues93_parse_only.bundle.json` and `ghissues93_resolved.bundle.json`
// to `../tom_d4rt_ast/test/runtime/fixtures/`. tom_d4rt_ast cannot depend on
// this package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';

const _entry = 'package:p/cases.dart';
const _kind = 'package:p/kind.dart';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  String fixture(String name) => File(
    p.join(here, '..', '..', 'tom_d4rt', 'test', 'fixtures', 'ghissues93', name),
  ).readAsStringSync();
  final source = fixture('cases.dart');
  final stubs = {_kind: fixture('kind.dart')};
  final fixtures = p.normalize(
    p.join(here, '..', '..', 'tom_d4rt_ast', 'test', 'runtime', 'fixtures'),
  );
  final resolver = AstResolver();
  try {
    for (final (name, config) in [
      ('parse_only', const AstBundlerConfig()),
      ('resolved', const AstBundlerConfig(resolve: true)),
    ]) {
      final bundle = await AstBundler(
        bridgedLibraries: const {_kind},
        declarationStubs: stubs,
        explicitSources: {_entry: source},
        fileAccessValidator: (_) => false,
        config: config,
        resolver: resolver,
      ).createFromSource(source, sourcePath: _entry);
      if (bundle.modules.keys.any((uri) => uri == _kind)) {
        throw StateError('$name bundle carries the bridged $_kind');
      }
      if (config.resolve && bundle.facts == null) {
        throw StateError('the resolved bundle carries no static facts');
      }
      final out = File(p.join(fixtures, 'ghissues93_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
