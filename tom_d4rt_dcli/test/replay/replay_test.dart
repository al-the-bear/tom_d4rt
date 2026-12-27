/// The replay suite: every `test/replay/*.dcli` file run by the dcli binary in
/// test mode (`-run-replay <file> -test -output=<report>`), which exits 0 when
/// all of the file's verifications pass and writes a report naming the failures
/// otherwise. The binary is compiled once from `bin/dcli.dart`; the reports go
/// to a scratch folder under the package's gitignored `.dart_tool/`, and a
/// failing file's report is the failure reason.
///
/// Test IDs: DCLI-RPL-0, DCLI-RPL (one per replay file).
@Timeout(Duration(minutes: 10))
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// The replay files that fail today (measured 2026-12-27): their `import` lines
/// do not parse. Their tests end with `(FAIL)`, so testkit counts them as
/// expected failures; the fix is
/// `replayfix1_aläs-dcli-replay-imports-and-declarations` (quest d4rt), which
/// empties this set as each file passes.
const Set<String> _knownFailing = {
  'test_dcli_classes',
  'test_dcli_collections',
  'test_dcli_core',
  'test_dcli_datetime',
  'test_dcli_filesystem',
  'test_dcli_functions',
  'test_dcli_io',
  'test_dcli_json',
  'test_dcli_math',
  'test_dcli_platform',
  'test_dcli_strings',
};

void main() {
  final replays = [
    for (final e in Directory('test/replay').listSync())
      if (e is File && e.path.endsWith('.dcli')) e.absolute.path,
  ]..sort();
  late Directory scratch;
  late String binary;

  setUpAll(() async {
    Directory('.dart_tool').createSync(recursive: true);
    scratch = Directory('.dart_tool').absolute.createTempSync('replay_test_');
    binary = p.join(scratch.path, 'dcli');
    final compiled = await Process.run('dart', [
      'compile',
      'exe',
      'bin/dcli.dart',
      '-o',
      binary,
    ]);
    if (compiled.exitCode != 0) {
      fail('bin/dcli.dart does not compile:\n${compiled.stderr}');
    }
  });
  tearDownAll(() => scratch.deleteSync(recursive: true));

  test('DCLI-RPL-0: the replay folder holds replay files, and every known '
      'failure names one of them [2026-12-27]', () {
    expect(replays, isNotEmpty);
    final names = {for (final r in replays) p.basenameWithoutExtension(r)};
    expect(_knownFailing.difference(names), isEmpty);
  });

  for (final replay in replays) {
    final name = p.basenameWithoutExtension(replay);
    final expectation = _knownFailing.contains(name) ? ' (FAIL)' : '';
    test('DCLI-RPL: $name passes its verifications '
        '[2026-12-27]$expectation', () async {
      final report = p.join(scratch.path, '$name.result.txt');
      final r = await Process.run(binary, [
        '-run-replay',
        replay,
        '-test',
        '-output=$report',
      ]);
      final details = File(report).existsSync()
          ? File(report).readAsStringSync()
          : '${r.stdout}\n${r.stderr}';
      expect(r.exitCode, 0, reason: details);
    });
  }
}
