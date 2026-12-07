// Writes tom_d4rt_ast's ghissues92 bundle fixtures:
//
//   dart run tool/write_ghissues92_fixtures.dart
//
// Bundles GitHub #13's setter follow-up - tom_d4rt's
// `test/fixtures/ghissues92/cases.dart` (interface and abstract setters a
// class answers by noSuchMethod) - parse-only and in resolving mode. Its
// `sentinel.dart` is a bridged library (`package:p/sentinel.dart`): it is
// left out of the bundle and given to the analyzer as a declaration stub.
// Also writes a parse-only bundle of a class relying on Object's noSuchMethod
// (Dart rejects it, so it cannot be resolved). Writes
// `ghissues92_parse_only.bundle.json`, `ghissues92_resolved.bundle.json` and
// `ghissues92_object_only.bundle.json` to
// `../tom_d4rt_ast/test/runtime/fixtures/`. tom_d4rt_ast cannot depend on this
// package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';
import 'package:tom_d4rt_ast/runtime.dart' show AstBundle;

const _entry = 'package:p/cases.dart';
const _sentinel = 'package:p/sentinel.dart';

const _objectOnly =
    'abstract class Contract { set amount(int value); }\n'
    'class Plain implements Contract {}\n'
    'Object main() => Plain();\n';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  String fixture(String name) => File(
    p.join(here, '..', '..', 'tom_d4rt', 'test', 'fixtures', 'ghissues92', name),
  ).readAsStringSync();
  final source = fixture('cases.dart');
  final stubs = {_sentinel: fixture('sentinel.dart')};
  final fixtures = p.normalize(
    p.join(here, '..', '..', 'tom_d4rt_ast', 'test', 'runtime', 'fixtures'),
  );
  void write(String name, AstBundle bundle) {
    final out = File(p.join(fixtures, 'ghissues92_$name.bundle.json'));
    out.writeAsStringSync('${jsonEncode(bundle.toJson())}\n');
    print('Wrote ${out.path}: ${bundle.modules.length} module(s)');
  }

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
      write(name, bundle);
    }
  } finally {
    await resolver.dispose();
  }
  write(
    'object_only',
    await AstBundler(
      explicitSources: {_entry: _objectOnly},
      fileAccessValidator: (_) => false,
    ).createFromSource(_objectOnly, sourcePath: _entry),
  );
}
