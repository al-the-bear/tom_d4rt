/// The replay suite: every `test/replay/*.dcli` file run by the dclie binary in
/// test mode (`-run-replay <file> -test -output=<report>`), which exits 0 when
/// all of the file's verifications pass and writes a report naming the failures
/// otherwise. The binary is the package's `dclie` (`ensureDclieBinary`,
/// test/support/dclie_binary.dart); the reports go to a scratch folder under
/// the package's gitignored `.dart_tool/`, and a failing file's report is the
/// failure reason.
///
/// Test IDs: DCLIE-RPL-0, DCLIE-RPL (one per replay file).
@Timeout(Duration(minutes: 10))
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

import '../support/dclie_binary.dart';

/// The replay files that fail on purpose: a deliberate limitation, each
/// explained here and in `doc/testing.md`. Their tests end with `(FAIL)`, so
/// testkit counts them as expected failures. Every replay file passes today.
const Set<String> _knownFailing = {};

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
    binary = await ensureDclieBinary(Directory.current.path);
  });
  tearDownAll(() => scratch.deleteSync(recursive: true));

  test('DCLIE-RPL-0: the replay folder holds replay files, and every known '
      'failure names one of them [2026-12-27]', () {
    expect(replays, isNotEmpty);
    final names = {for (final r in replays) p.basenameWithoutExtension(r)};
    expect(_knownFailing.difference(names), isEmpty);
  });

  for (final replay in replays) {
    final name = p.basenameWithoutExtension(replay);
    final expectation = _knownFailing.contains(name) ? ' (FAIL)' : '';
    test('DCLIE-RPL: $name passes its verifications '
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
