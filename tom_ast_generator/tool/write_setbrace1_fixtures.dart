// Writes tom_d4rt_ast's setbrace1 bundle fixtures:
//
//   dart run tool/write_setbrace1_fixtures.dart
//
// Bundles tom_d4rt's `test/fixtures/setbrace1/cases.dart` (`{}` bound to a
// declared Set at top level, in static fields, late variables and parameter
// defaults) parse-only and in resolving mode. Writes
// `setbrace1_parse_only.bundle.json` and `setbrace1_resolved.bundle.json` to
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
      'setbrace1',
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
      final out = File(p.join(fixtures, 'setbrace1_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
