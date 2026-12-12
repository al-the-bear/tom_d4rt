// `d4rtgen --dry-run` / `-n`: report what a run would write, write nothing.
//
// The flag used to be parsed (tom_build_base accepts it for every tool) and
// then ignored: `d4rtgen -n` regenerated every `*.b.dart` in place, exactly
// like a normal run. An operator reaching for `-n` to inspect a package whose
// regeneration is deliberately frozen was the person it hurt most.
//
// These tests drive the real CLI path — `ToolRunner` with `d4rtgenTool` and
// its executor, as `bin/d4rtgen.dart` does — over a small package created in
// this package's directory (the scanner refuses scan roots outside the
// workspace), and assert on the tree itself: its snapshot before and after.

@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_build_base/tom_build_base_v2.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_executor.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_tool.dart';

import 'd4rtgen_fixture.dart';

void main() {
  late Directory scanRoot;
  late Directory package;

  setUp(() {
    scanRoot = Directory.current.createTempSync('d4rtgen_dry_');
    package = Directory(p.join(scanRoot.path, 'dryfix'));
    writeD4rtgenFixture(package);
  });

  tearDown(() => scanRoot.deleteSync(recursive: true));

  group('D4GEN-DRY: d4rtgen --dry-run writes nothing', () {
    test('D4GEN-DRY-1: -n on a package with no bridges creates none, and lists '
        'every file it would create [2026-09-11] (PASS)', () async {
      final before = treeSnapshot(package);

      final run = await runD4rtgen(scanRoot, ['-n']);

      expect(run.success, isTrue, reason: run.printed);
      expect(generatedFiles(package), isEmpty, reason: 'dry run wrote files');
      expect(treeSnapshot(package), before, reason: 'dry run changed the tree');
      for (final path in [
        'lib/src/d4rt_bridges/dryfix_bridges.b.dart',
        'lib/src/d4rt_bridges/relaxers.b.dart',
        'lib/d4rt_bridges.b.dart',
        'bin/d4rtrun.b.dart',
      ]) {
        expect(run.printed, contains(path));
      }
      expect(run.printed, contains('would create'));
      expect(run.printed, contains('nothing was written'));
    }, timeout: const Timeout(Duration(minutes: 5)));

    test(
      'D4GEN-DRY-2: --dry-run on a generated package leaves the committed '
      'bridges untouched and says which would change [2026-09-11] (PASS)',
      () async {
        // `--no-verify-output` (sce51 made verification the default): this
        // fixture is a synthetic package whose `package_config.json` names
        // only itself, so the generated test runner's `package:tom_d4rt`
        // import resolves nowhere and verification reports it — correctly,
        // and irrelevantly. What this test is about is what `--dry-run`
        // writes, which is nothing either way.
        final real = await runD4rtgen(scanRoot, const ['--no-verify-output']);
        expect(real.success, isTrue, reason: real.printed);
        expect(generatedFiles(package), hasLength(4));

        // A source change the committed bridges were not regenerated for.
        File(p.join(package.path, 'lib/src/greeter.dart')).writeAsStringSync(
          'class Greeter {\n'
          '  Greeter(this.name);\n'
          '  final String name;\n'
          "  String greet() => 'Hello, \$name';\n"
          "  String wave() => 'o/';\n"
          '}\n',
        );
        final before = treeSnapshot(package);

        final run = await runD4rtgen(scanRoot, ['--dry-run']);

        expect(run.success, isTrue, reason: run.printed);
        expect(
          treeSnapshot(package),
          before,
          reason: 'dry run changed the tree',
        );
        expect(
          run.printed,
          matches(
            RegExp(
              r'would change\s+lib/src/d4rt_bridges/dryfix_bridges\.b\.dart',
            ),
          ),
        );
        expect(
          run.printed,
          matches(RegExp(r'unchanged\s+lib/d4rt_bridges\.b\.dart')),
        );
      },
      timeout: const Timeout(Duration(minutes: 5)),
    );

    test(
      'D4GEN-DRY-3: d4rtgen advertises --dry-run [2026-09-11] (PASS)',
      () async {
        expect(d4rtgenTool.features.dryRun, isTrue);
        final help = StringBuffer();
        await ToolRunner(
          tool: d4rtgenTool,
          executors: createD4rtgenExecutors(),
          output: help,
        ).run(['--help']);
        expect(help.toString(), contains('--dry-run'));
      },
    );
  });
}
