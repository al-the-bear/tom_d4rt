/// The astgen command line on its test project (test/astgen_test_project,
/// writing into the project test/astgen_test_output), run on a copy of both
/// in a scratch folder under the package's gitignored `.dart_tool/` (astgen
/// refuses a scan path outside the workspace, so not the system temp
/// folder) so nothing tracked is written: a dry run writes
/// nothing; a run converts the runner files flat and with their structure,
/// and the scripts beside it; sourcemaps where the configuration asks for
/// them and nowhere else.
///
/// Test IDs: AST-CLI-1..2.
@Timeout(Duration(minutes: 4))
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

void main() {
  late Directory tmp;

  setUp(() {
    final scratch = Directory('.dart_tool/astgen_cli_test')
      ..createSync(recursive: true);
    tmp = Directory(scratch.absolute.path).createTempSync('run_');
    void copy(String from, String to) {
      for (final e in Directory(from).listSync(recursive: true)) {
        if (e is! File) continue;
        final rel = p.relative(e.path, from: from);
        if (p.split(rel).first == '.dart_tool') continue;
        File(p.join(to, rel))
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(e.readAsBytesSync());
      }
    }

    copy('test/astgen_test_project', p.join(tmp.path, 'astgen_test_project'));
    File(p.join(tmp.path, 'astgen_test_output', 'pubspec.yaml'))
      ..parent.createSync(recursive: true)
      ..writeAsStringSync(
        File('test/astgen_test_output/pubspec.yaml').readAsStringSync(),
      );
  });
  tearDown(() => tmp.deleteSync(recursive: true));

  Future<ProcessResult> astgen(List<String> args) =>
      Process.run(Platform.resolvedExecutable, [
        'run',
        'bin/astgen.dart',
        '-s',
        tmp.path,
        '-p',
        'astgen_test_project',
        ...args,
      ]);

  List<String> converted() => [
    for (final e in Directory(
      p.join(tmp.path, 'astgen_test_output'),
    ).listSync(recursive: true))
      if (e is File && e.path.endsWith('.ast.yaml'))
        p.relative(e.path, from: p.join(tmp.path, 'astgen_test_output')),
  ]..sort();

  test('AST-CLI-1: a dry run names the conversions and writes nothing '
      '[2026-12-27]', () async {
    final r = await astgen(['--dry-run']);
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    expect('${r.stdout}', contains('[DRY RUN] lib/main.runner.dart ->'));
    expect(converted(), isEmpty);
  });

  test('AST-CLI-2: a run converts the runners flat and with their structure '
      'and the scripts beside them; sourcemaps only where configured '
      '[2026-12-27]', () async {
    final r = await astgen(['-v']);
    expect(r.exitCode, 0, reason: '${r.stdout}\n${r.stderr}');
    expect(converted(), [
      'assets/main.runner.ast.yaml',
      'assets/structured/main.runner.ast.yaml',
      'assets/structured/tools/tool.runner.ast.yaml',
      'assets/structured/utils/helper.runner.ast.yaml',
      'scripts/cleanup.ast.yaml',
    ]);
    // preserve_structure: false writes the runners flat.
    expect(
      Directory(p.join(tmp.path, 'astgen_test_output/assets/tools'))
          .existsSync(),
      isFalse,
    );
    String read(String rel) =>
        File(p.join(tmp.path, 'astgen_test_output', rel)).readAsStringSync();
    expect(read('assets/main.runner.ast.yaml'), contains('sourcemap:'));
    expect(read('scripts/cleanup.ast.yaml'), isNot(contains('sourcemap:')));
  });
}
