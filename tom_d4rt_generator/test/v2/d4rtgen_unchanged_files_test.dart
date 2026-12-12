// d4rtgen leaves a generated file alone when only its `// Generated:` line
// would change, and rewrites it with `--force` (build_tom binstamps1).
//
// The binaries build regenerates every consumer when the generator's version
// changes; a release producing the same code used to rewrite every bridge
// with a new timestamp, a working tree full of changes nobody made, which
// tom_d4rt's release-hygiene guard read as library changes.

@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import 'd4rtgen_fixture.dart';

void main() {
  late Directory scanRoot;
  late Directory package;

  setUp(() {
    scanRoot = Directory.current.createTempSync('d4rtgen_keep_');
    package = Directory(p.join(scanRoot.path, 'dryfix'));
    writeD4rtgenFixture(package);
  });

  tearDown(() => scanRoot.deleteSync(recursive: true));

  group('D4GEN-KEEP-G1: a second run over fresh bridges', () {
    test('D4GEN-KEEP-1: writes nothing, the stamps of the first run stay '
        '[2026-12-10] (PASS)', () async {
      final first = await runD4rtgen(scanRoot, const ['--no-verify-output']);
      expect(first.success, isTrue, reason: first.printed);
      expect(generatedFiles(package), hasLength(4));
      final before = treeSnapshot(package);

      final second = await runD4rtgen(scanRoot, const ['--no-verify-output']);

      expect(second.success, isTrue, reason: second.printed);
      expect(treeSnapshot(package), before);
    }, timeout: const Timeout(Duration(minutes: 5)));

    test('D4GEN-KEEP-2: --force rewrites every generated file with a new '
        'stamp, and the code stays the same [2026-12-10] (PASS)', () async {
      final first = await runD4rtgen(scanRoot, const ['--no-verify-output']);
      expect(first.success, isTrue, reason: first.printed);
      final paths = generatedFiles(package);
      String read(String rel) =>
          File(p.join(package.path, rel)).readAsStringSync();
      final before = {for (final rel in paths) rel: read(rel)};
      // The stamp carries microseconds; make sure the clock moved.
      await Future<void>.delayed(const Duration(milliseconds: 5));

      final forced = await runD4rtgen(scanRoot, const [
        '--no-verify-output',
        '--force',
      ]);

      expect(forced.success, isTrue, reason: forced.printed);
      for (final rel in paths) {
        expect(read(rel), isNot(before[rel]), reason: '$rel not rewritten');
        String code(String s) => s
            .split('\n')
            .where((l) => !l.trimLeft().startsWith('// Generated:'))
            .join('\n');
        expect(code(read(rel)), code(before[rel]!), reason: rel);
      }
    }, timeout: const Timeout(Duration(minutes: 5)));
  });
}
