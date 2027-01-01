// d4io1 - a script writes bytes to a started process's stdin, closes it, and
// the child finishes with the bytes written.
//
// A buildkit D4rt step ran
// `pr.stdin.add(bytes); await pr.stdin.close(); await pr.stdout.drain();
// await pr.stderr.drain(); await pr.exitCode;` and never finished, where the
// Dart VM ends at once. The close and the bytes reach the child; what failed
// was `Stream.drain()` without an argument: the bridge called
// `drain(futureValue)` with an `Object?` variable, so `E` was inferred as
// `Object` and the SDK's `null as E` threw. The script stopped there while
// the started process's pipes stayed open, which kept the host alive. The
// bridges of `Stream.drain` and `Socket.drain` now call `drain<Object?>`.
@TestOn('vm')
library;

import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

Future<Object?> _run(String source) async {
  final d4rt = D4rt()..grant(ProcessRunPermission.any);
  final Object? result = d4rt.execute(source: source);
  return result is Future ? await result : result;
}

void main() {
  group('d4io1: a started process\'s stdin', () {
    test('D4IO1-1: Stream.drain() without an argument completes with null '
        '[2027-01-01]', () async {
      final result = await _run('''
import 'dart:async';
Future<String> main() async {
  final v = await Stream.fromIterable([1, 2, 3]).drain();
  final w = await Stream.fromIterable([1]).drain('done');
  return '\$v \$w';
}
''');
      expect(result, 'null done');
    });

    test('D4IO1-2: bytes written to a started process\'s stdin reach it, the '
        'close ends its input, and drained stdout and stderr let it finish '
        '[2027-01-01]', () async {
      final result = await _run(r'''
import 'dart:io';
import 'dart:convert';
Future<String> main() async {
  // Bytes as the reported step had them: Process.run with no decoding.
  final made = await Process.run('printf', ['hello world'], stdoutEncoding: null);
  final bytes = made.stdout as List<int>;
  final pr = await Process.start('wc', ['-c']);
  pr.stdin.add(bytes);
  await pr.stdin.close();
  final out = pr.stdout.transform(utf8.decoder).join();
  await pr.stderr.drain();
  final code = await pr.exitCode;
  return '$code ${(await out).trim()} ${bytes.length}';
}
''').timeout(const Duration(seconds: 30));
      expect(result, '0 11 11');
    });

    test('D4IO1-3: the reported shape — add, close, drain stdout, drain '
        'stderr, exitCode — finishes [2027-01-01]', () async {
      final result = await _run(r'''
import 'dart:io';
Future<int> main() async {
  final pr = await Process.start('cat', []);
  pr.stdin.add([104, 105, 10]);
  await pr.stdin.close();
  await pr.stdout.drain();
  await pr.stderr.drain();
  return await pr.exitCode;
}
''').timeout(const Duration(seconds: 30));
      expect(result, 0);
    });
  }, skip: Platform.isWindows ? 'uses wc, cat and printf' : false);
}
