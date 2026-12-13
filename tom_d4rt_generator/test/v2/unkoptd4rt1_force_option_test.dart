// d4rtgen declares the `--force` it reads.
//
// The executor rewrites generated files whose code is unchanged when
// `args.force` is set (`runForcingGeneratedWrites`). From tom_build_base 2.61.0
// a tool refuses every option its definition does not list, and a host
// (buildkit) forwards its own `--force` only to a nested tool whose
// `--dump-definitions` declares `force`. An undeclared `force` therefore made
// `d4rtgen --force` an argument error and `buildkit --force :d4rtgen` a
// silent non-forced run.

library;

import 'package:test/test.dart';
import 'package:tom_build_base/tom_build_base_v2.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_tool.dart';

void main() {
  group('unkoptd4rt1: d4rtgen declares --force', () {
    test('D4FORCE-1: --force parses without an argument error and sets force '
        '[2026-12-13] (PASS)', () {
      final args = CliArgParser(toolDefinition: d4rtgenTool).parse(['--force']);
      expect(args.argumentErrors, isEmpty);
      expect(args.force, isTrue);
    });

    test('D4FORCE-2: -f is its abbreviation [2026-12-13] (PASS)', () {
      final args = CliArgParser(toolDefinition: d4rtgenTool).parse(['-f']);
      expect(args.argumentErrors, isEmpty);
      expect(args.force, isTrue);
    });

    test('D4FORCE-3: the definition declares force, which a host reads to '
        'forward its own --force [2026-12-13] (PASS)', () {
      expect(d4rtgenOptions.map((o) => o.name), contains('force'));
    });

    test('D4FORCE-4: an option the definition does not list is refused '
        '[2026-12-13] (PASS)', () {
      final args = CliArgParser(toolDefinition: d4rtgenTool).parse(['--bogus']);
      expect(args.argumentErrors, isNotEmpty);
      expect(args.argumentErrors.join('\n'), contains('bogus'));
    });
  });
}
