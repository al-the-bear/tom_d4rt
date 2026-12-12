// Writes tom_d4rt_ast's nullbrext1 bundle fixtures:
//
//   dart run tool/write_nullbrext1_fixtures.dart
//
// Bundles tom_d4rt's `test/fixtures/nullbrext1/cases.dart` (bridged
// extensions on nullable on-types called on null) parse-only and in resolving
// mode. Its `nullable_tags.dart` is a bridged library
// (`package:p/nullable_tags.dart`): it is left out of the bundle and given to
// the analyzer as a declaration stub. Writes
// `nullbrext1_parse_only.bundle.json` and `nullbrext1_resolved.bundle.json`
// to `../tom_d4rt_ast/test/runtime/fixtures/`.
// tom_d4rt_ast cannot depend on this package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';

const _entry = 'package:p/cases.dart';
const _tags = 'package:p/nullable_tags.dart';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  String fixture(String name) => File(
    p.join(
      here,
      '..',
      '..',
      'tom_d4rt',
      'test',
      'fixtures',
      'nullbrext1',
      name,
    ),
  ).readAsStringSync();
  final source = fixture('cases.dart');
  final stubs = {_tags: fixture('nullable_tags.dart')};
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
        bridgedLibraries: const {_tags},
        declarationStubs: stubs,
        explicitSources: {_entry: source},
        fileAccessValidator: (_) => false,
        config: config,
        resolver: resolver,
      ).createFromSource(source, sourcePath: _entry);
      if (bundle.modules.keys.any((uri) => uri == _tags)) {
        throw StateError('$name bundle carries the bridged $_tags');
      }
      final out = File(p.join(fixtures, 'nullbrext1_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
