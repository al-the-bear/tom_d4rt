// Writes tom_d4rt_ast's ghissues90 bundle fixtures:
//
//   dart run tool/write_ghissues90_fixtures.dart
//
// Bundles GitHub #33's cases - tom_d4rt's
// `test/fixtures/ghissues90/cases.dart` (an awaited call with an await in its
// arguments, in every statement position) - parse-only and in resolving mode.
// Writes `ghissues90_parse_only.bundle.json` and
// `ghissues90_resolved.bundle.json` to `../tom_d4rt_ast/test/runtime/fixtures/`.
// tom_d4rt_ast cannot depend on this package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';

const _entry = 'package:p/cases.dart';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  final source = File(
    p.join(
      here,
      '..',
      '..',
      'tom_d4rt',
      'test',
      'fixtures',
      'ghissues90',
      'cases.dart',
    ),
  ).readAsStringSync();
  final sources = {_entry: source};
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
        explicitSources: sources,
        fileAccessValidator: (_) => false,
        config: config,
        resolver: resolver,
      ).createFromSource(source, sourcePath: _entry);
      final out = File(p.join(fixtures, 'ghissues90_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
