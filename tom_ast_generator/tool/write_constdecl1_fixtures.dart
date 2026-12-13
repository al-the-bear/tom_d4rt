// Writes tom_d4rt_ast's constdecl1 bundle fixtures:
//
//   dart run tool/write_constdecl1_fixtures.dart
//
// Bundles tom_d4rt's `test/fixtures/constdecl1/cases.dart` (collection
// literals in const declarations and other constant contexts) parse-only and
// in resolving mode. Writes
// `constdecl1_parse_only.bundle.json` and `constdecl1_resolved.bundle.json` to
// `../tom_d4rt_ast/test/runtime/fixtures/`. tom_d4rt_ast cannot depend on
// this package, so its test reads the JSON.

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
      'constdecl1',
      'cases.dart',
    ),
  ).readAsStringSync();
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
        explicitSources: {_entry: source},
        fileAccessValidator: (_) => false,
        config: config,
        resolver: resolver,
      ).createFromSource(source, sourcePath: _entry);
      final out = File(p.join(fixtures, 'constdecl1_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
