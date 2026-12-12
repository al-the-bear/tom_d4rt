// Writes tom_d4rt_ast's objext1 bundle fixtures:
//
//   dart run tool/write_objext1_fixtures.dart
//
// Bundles tom_d4rt's `test/fixtures/objext1/cases.dart` (extensions on
// Object, Object? and dynamic, and the most specific extension winning)
// parse-only and in resolving mode. Its `tagging.dart` is a bridged library
// (`package:p/tagging.dart`): it is left out of the bundle and given to the
// analyzer as a declaration stub. Writes `objext1_parse_only.bundle.json` and
// `objext1_resolved.bundle.json` to `../tom_d4rt_ast/test/runtime/fixtures/`.
// tom_d4rt_ast cannot depend on this package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';

const _entry = 'package:p/cases.dart';
const _tagging = 'package:p/tagging.dart';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  String fixture(String name) => File(
    p.join(here, '..', '..', 'tom_d4rt', 'test', 'fixtures', 'objext1', name),
  ).readAsStringSync();
  final source = fixture('cases.dart');
  final stubs = {_tagging: fixture('tagging.dart')};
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
        bridgedLibraries: const {_tagging},
        declarationStubs: stubs,
        explicitSources: {_entry: source},
        fileAccessValidator: (_) => false,
        config: config,
        resolver: resolver,
      ).createFromSource(source, sourcePath: _entry);
      if (bundle.modules.keys.any((uri) => uri == _tagging)) {
        throw StateError('$name bundle carries the bridged $_tagging');
      }
      final out = File(p.join(fixtures, 'objext1_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
