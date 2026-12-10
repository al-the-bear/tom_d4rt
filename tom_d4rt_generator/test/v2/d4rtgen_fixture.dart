// The small package the d4rtgen CLI tests generate into, and how they run
// the real CLI path over it (`ToolRunner` with `d4rtgenTool` and its
// executor, as `bin/d4rtgen.dart` does).

import 'dart:async';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_build_base/tom_build_base_v2.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_executor.dart';
import 'package:tom_d4rt_generator/src/v2/d4rtgen_tool.dart';

/// Writes a resolvable package `dryfix` under [root] whose d4rtgen config
/// produces a module bridge, its relaxers, a barrel and a test runner.
///
/// Not `zom_`-prefixed, although it is a test project: the workspace's
/// traversal filters drop `zom_*` projects, so the scan would find nothing and
/// every assertion below would hold vacuously.
void writeD4rtgenFixture(Directory root) {
  String at(String rel) => p.join(root.path, rel);
  File(at('pubspec.yaml'))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      "name: dryfix\nenvironment:\n  sdk: '>=3.0.0 <4.0.0'\n",
    );
  File(at('.dart_tool/package_config.json'))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      '{"configVersion": 2, "packages": [{"name": "dryfix", '
      '"rootUri": "../", "packageUri": "lib/", "languageVersion": "3.0"}]}',
    );
  File(at('lib/dryfix.dart'))
    ..createSync(recursive: true)
    ..writeAsStringSync("export 'src/greeter.dart';\n");
  File(at('lib/src/greeter.dart'))
    ..createSync(recursive: true)
    ..writeAsStringSync(
      'class Greeter {\n'
      '  Greeter(this.name);\n'
      '  final String name;\n'
      "  String greet() => 'Hello, \$name';\n"
      '}\n',
    );
  File(at('buildkit.yaml')).writeAsStringSync(
    'd4rtgen:\n'
    '  name: dryfix\n'
    '  modules:\n'
    '    - name: dryfix\n'
    '      barrelFiles:\n'
    '        - lib/dryfix.dart\n'
    '      outputPath: lib/src/d4rt_bridges/dryfix_bridges.b.dart\n'
    '  generateBarrel: true\n'
    '  barrelPath: lib/d4rt_bridges.b.dart\n'
    '  generateTestRunner: true\n'
    '  testRunnerPath: bin/d4rtrun.b.dart\n',
  );
}

/// Every file and directory under [root] outside `.dart_tool/`, with file
/// contents — so any write, new file or new directory changes it. Relative
/// paths keep the filter from matching the fixture's own location.
String treeSnapshot(Directory root) {
  final entries =
      root
          .listSync(recursive: true)
          .where(
            (e) => !p
                .split(p.relative(e.path, from: root.path))
                .contains('.dart_tool'),
          )
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));
  return entries
      .map(
        (e) => e is File
            ? 'F ${p.relative(e.path, from: root.path)}\n${e.readAsStringSync()}'
            : 'D ${p.relative(e.path, from: root.path)}',
      )
      .join('\n');
}

List<String> generatedFiles(Directory root) =>
    root
        .listSync(recursive: true)
        .whereType<File>()
        .map((f) => p.relative(f.path, from: root.path))
        .where((rel) => rel.endsWith('.b.dart'))
        .where((rel) => !p.split(rel).contains('.dart_tool'))
        .toList()
      ..sort();

/// Runs d4rtgen over [scanRoot] with [flags], returning the run's success and
/// everything it printed.
Future<({bool success, String printed})> runD4rtgen(
  Directory scanRoot,
  List<String> flags,
) async {
  final printed = StringBuffer();
  final result = await runZoned(
    () => ToolRunner(
      tool: d4rtgenTool,
      executors: createD4rtgenExecutors(),
      output: printed,
    ).run([...flags, '--scan', scanRoot.path]),
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) => printed.writeln(line),
    ),
  );
  return (success: result.success, printed: printed.toString());
}
