// Writes tom_d4rt_ast's nsmset1 bundle fixtures:
//
//   dart run tool/write_nsmset1_fixtures.dart
//
// Bundles tom_d4rt's `test/fixtures/nsmset1/cases.dart` (assignments through
// `dynamic` to a name nothing declares, which call noSuchMethod) parse-only
// and in resolving mode. Its `sentinel.dart` is a bridged library
// (`package:p/sentinel.dart`): it is left out of the bundle and given to the
// analyzer as a declaration stub. Writes `nsmset1_parse_only.bundle.json` and
// `nsmset1_resolved.bundle.json` to `../tom_d4rt_ast/test/runtime/fixtures/`.
// tom_d4rt_ast cannot depend on this package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';
import 'package:tom_d4rt_ast/runtime.dart' show AstBundle;

const _entry = 'package:p/cases.dart';
const _sentinel = 'package:p/sentinel.dart';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  String fixture(String name) => File(
    p.join(here, '..', '..', 'tom_d4rt', 'test', 'fixtures', 'nsmset1', name),
  ).readAsStringSync();
  final source = fixture('cases.dart');
  final stubs = {_sentinel: fixture('sentinel.dart')};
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
        bridgedLibraries: const {_sentinel},
        declarationStubs: stubs,
        explicitSources: {_entry: source},
        fileAccessValidator: (_) => false,
        config: config,
        resolver: resolver,
      ).createFromSource(source, sourcePath: _entry);
      if (bundle.modules.keys.any((uri) => uri == _sentinel)) {
        throw StateError('$name bundle carries the bridged $_sentinel');
      }
      final out = File(p.join(fixtures, 'nsmset1_$name.bundle.json'));
      out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
      print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
    }
  } finally {
    await resolver.dispose();
  }
}
