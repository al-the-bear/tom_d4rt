// gendeflist1: a collection parameter's bare empty default (`const []`,
// `const {}`, `[]`) is emitted with its element types.
//
// The bridge passes an absent argument as the parameter's default, written as
// the source wrote it. A bare `const []` in a conditional whose other branch is
// `D4.coerceList<Foo>(...)` gives the conditional the type `List<dynamic>`, and
// the generated call did not compile (`argument_type_not_assignable`): seen in
// tom_spec_engine for `createReleaseFolder(model,
// {List<SpecRelease> releases = const []})`. The empty default is now emitted
// as `const <Foo>[]` (and `const <K, V>{}`, `const <E>{}`) in every adapter.
@Tags(['generation'])
@TestOn('vm')
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/bridge_api.dart' as api;
import 'package:tom_d4rt_generator/src/bridge_config.dart';
import 'package:tom_d4rt_generator/src/verification/generated_output_analysis.dart';

import 'synthesised_package.dart';

const _package = 'zom_gendeflist';

const _library = r'''
class Foo {
  const Foo(this.n);
  final int n;
}

/// The reported shape: a named List<Foo> with a bare `const []`.
int f({List<Foo> xs = const []}) => xs.length;

/// Set and Map, named; a positional optional list; a non-const `[]`.
int g({
  Set<Foo> s = const {},
  Map<String, Foo> m = const {},
  List<int> plain = const [],
}) => s.length + m.length + plain.length;

int h([List<Foo> xs = const []]) => xs.length;

class Holder {
  Holder({this.items = const []});
  Holder.positional([this.items = const []]);
  final List<Foo> items;

  int count({List<Foo> extra = const [], Map<String, Foo> byName = const {}}) =>
      items.length + extra.length + byName.length;

  static int total({Set<Foo> all = const {}}) => all.length;
}
''';

const _script = r'''
import 'package:zom_gendeflist/zom_gendeflist.dart';

String attempt(Object? Function() body) {
  try {
    return '${body()}';
  } catch (e) {
    return 'ERR:$e';
  }
}

main() {
  return [
    attempt(() => f()),
    attempt(() => f(xs: [Foo(1), Foo(2)])),
    attempt(() => g()),
    attempt(() => g(s: {Foo(1)}, m: {'a': Foo(2)}, plain: [1, 2])),
    attempt(() => h()),
    attempt(() => h([Foo(1)])),
    attempt(() => Holder().items.length),
    attempt(() => Holder(items: [Foo(1)]).items.length),
    attempt(() => Holder.positional().items.length),
    attempt(() => Holder().count()),
    attempt(() => Holder().count(extra: [Foo(1)], byName: {'b': Foo(2)})),
    attempt(() => Holder.total()),
    attempt(() => Holder.total(all: {Foo(1), Foo(2)})),
  ].join(',');
}
''';

const _runner =
    '''
import 'package:tom_d4rt/d4rt.dart';
import 'package:$_package/src/bridges/all_bridges.b.dart';

void main(List<String> args) {
  final d4rt = D4rt();
  AllBridge.registerBridges(d4rt, 'package:$_package/$_package.dart');
  print(d4rt.execute(source: args.single, name: 'main'));
}
''';

void main() {
  group('gendeflist1: typed empty collection defaults', () {
    late Directory root;
    late String code;

    setUpAll(() async {
      root = Directory.systemTemp.createTempSync('gendeflist1_');
      File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
        'name: $_package\n'
        'environment:\n'
        "  sdk: '>=3.0.0 <4.0.0'\n",
      );
      final lib = Directory(p.join(root.path, 'lib'))..createSync();
      File(p.join(lib.path, '$_package.dart')).writeAsStringSync(_library);
      writeSynthesisedPackageConfig(
        root: root,
        generatorRoot: Directory.current.path,
        packageName: _package,
      );
      final result = await api.generateBridges(
        projectPath: root.path,
        config: BridgeConfig(
          name: _package,
          helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
          d4rtImport: 'package:tom_d4rt/d4rt.dart',
          modules: [
            ModuleConfig(
              name: 'all',
              barrelFiles: ['lib/$_package.dart'],
              outputPath: 'lib/src/bridges/all_bridges.b.dart',
              barrelImport: 'package:$_package/$_package.dart',
            ),
          ],
        ),
      );
      expect(result.errors, isEmpty);
      code = File(
        p.join(root.path, 'lib', 'src', 'bridges', 'all_bridges.b.dart'),
      ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
    });

    tearDownAll(() {
      try {
        root.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('GDL-1: no untyped empty collection is emitted as a default '
        '[2026-12-09]', () {
      for (final untyped in [': const []', ': const {}', ': []', ': {}']) {
        expect(code, isNot(contains(untyped)), reason: untyped);
      }
      expect(code, contains('const <\$zom_gendeflist_1.Foo>[]'));
    });

    test('GDL-2: the generated bridges analyze clean [2026-12-09]', () async {
      final fatal = fatalDiagnostics(await analyzeDirectory(root.path));
      expect(fatal, isEmpty, reason: fatal.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('GDL-3: a script calls each with and without the argument '
        '[2026-12-09]', () async {
      final bin = Directory(p.join(root.path, 'bin'))..createSync();
      File(p.join(bin.path, 'run.dart')).writeAsStringSync(_runner);
      // Not `dart run`: it re-resolves the package, whose pubspec names no
      // dependency, and drops the borrowed tom_d4rt from the config.
      final run = await Process.run(Platform.resolvedExecutable, [
        '--packages=${p.join('.dart_tool', 'package_config.json')}',
        p.join('bin', 'run.dart'),
        _script,
      ], workingDirectory: root.path);
      expect(run.exitCode, 0, reason: '${run.stdout}\n${run.stderr}');
      expect((run.stdout as String).trim(), '0,2,0,4,0,1,0,1,0,0,2,0,2');
    }, timeout: const Timeout(Duration(minutes: 3)));
  });
}
