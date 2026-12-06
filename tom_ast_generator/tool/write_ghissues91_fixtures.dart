// Writes tom_d4rt_ast's ghissues91 bundle fixture:
//
//   dart run tool/write_ghissues91_fixtures.dart
//
// Bundles GitHub #32's cases - tom_d4rt's `test/fixtures/ghissues91/cases.dart`
// (which extension a library may apply implicitly) - parse-only, as the issue
// does, with the bridged library declared for the bridged cases. Before
// writing, it checks every case's expected answer against the analyzer: a case
// Dart rejects must report an undefined member, an accepted one no error (the
// bridged library resolved through a stub declaring the same extensions).
// Writes `ghissues91_cases.bundles.json` to
// `../tom_d4rt_ast/test/runtime/fixtures/`. tom_d4rt_ast cannot depend on this
// package, so its test reads the JSON.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';

import '../../tom_d4rt/test/fixtures/ghissues91/cases.dart';

/// The bridged library as Dart source, for the analyzer only.
const _bridgedStub =
    'extension Count on List<int> { int countValue() => length; }\n'
    'extension Other on List<int> { int otherValue() => length; }\n';

Future<void> main() async {
  final here = p.dirname(Platform.script.toFilePath());
  final fixtures = p.normalize(
    p.join(here, '..', '..', 'tom_d4rt_ast', 'test', 'runtime', 'fixtures'),
  );
  final resolver = AstResolver();
  final cases = <Map<String, Object?>>[];
  var mismatches = 0;
  try {
    for (final c in gh91Cases) {
      final report = await resolver.checkModules(
        modules: c.sources,
        stubs: c.bridged ? const {gh91Lib: _bridgedStub} : const {},
      );
      final codes = {for (final e in report.errors) e.code}.toList()..sort();
      // The code names the undefined member (`undefined_method` in older
      // analyzers, `undefined_instance_member_read` in the current one).
      final dartRejects = codes.any((code) => code.startsWith('undefined_'));
      final agrees = c.expected == null ? dartRejects : report.errors.isEmpty;
      if (!agrees) {
        mismatches++;
        stderr.writeln(
          'GH91-${c.id}: expected ${c.expected ?? 'a rejection'}, '
          'the analyzer reports $codes',
        );
      }
      final bundle = await AstBundler(
        bridgedLibraries: c.bridged ? const {gh91Lib} : const {},
        explicitSources: c.sources,
        fileAccessValidator: (_) => false,
      ).createFromSource(c.entrySource, sourcePath: gh91Entry);
      cases.add({
        'id': c.id,
        'description': c.description,
        'bridged': c.bridged,
        'member': c.member,
        'expected': c.expected,
        'analyzerErrors': codes,
        'bundle': bundle.toJson(),
      });
    }
  } finally {
    await resolver.dispose();
  }
  if (mismatches > 0) {
    stderr.writeln('$mismatches case(s) disagree with Dart; nothing written.');
    exitCode = 1;
    return;
  }
  final out = File(p.join(fixtures, 'ghissues91_cases.bundles.json'));
  out.writeAsStringSync('${jsonEncode({'cases': cases})}\n');
  print('Wrote ${out.path}: ${cases.length} case(s), each agreeing with Dart');
}
