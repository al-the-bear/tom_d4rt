// gen139 - an inherited member typed `T?` keeps its `?` when a subclass
// fixes T.
//
// `RenderObjectWithChildMixin<ChildType extends RenderObject>` declares
// `set child(ChildType? value)`. The mixin's own bridge read the value with
// `extractBridgedArgOrNull<RenderObject>`, but every concrete render object
// that fixes ChildType (`RenderMergeSemantics`, ChildType := RenderBox) got
// `extractBridgedArg<RenderBox>`: the substitution dropped the `?`, so a
// script's `render.child = null` failed where Dart accepts it (GEN-139 in
// tom_d4rt_flutter_ast/doc/interpreter_issues.md). The same held for every
// inherited `T?` field, setter and parameter, and for `List<T>?`.
//
// A synthesised package with a generic mixin and a generic class, each
// subclassed with T fixed, is generated: the subclasses' `T?` members must
// read their value as nullable, the `T` members must stay required, and the
// output must analyze clean.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/bridge_api.dart' as api;
import 'package:tom_d4rt_generator/src/bridge_config.dart';
import 'package:tom_d4rt_generator/src/verification/generated_output_analysis.dart';

import 'synthesised_package.dart';

const _package = 'zom_gen139';

const _library = r'''
class Node {}

class Leaf extends Node {}

mixin WithChild<C extends Node> {
  C? _child;
  C? get child => _child;
  set child(C? value) => _child = value;
  void adopt(C? node) => _child = node;
  void require(C node) => _child = node;
  List<C>? siblings;
}

class Holder<C extends Node> {
  C? slot;
  void put(C? node) => slot = node;
}

class LeafBox with WithChild<Leaf> {}

class LeafHolder extends Holder<Leaf> {}
''';

/// The bridge of class [owner] in [bridges]: from its `_create...Bridge()`
/// to the next class's.
String _bridgeOf(String bridges, String owner) {
  final start = bridges.indexOf('BridgedClass _create${owner}Bridge()');
  expect(start, isNonNegative, reason: 'no bridge for $owner');
  final end = bridges.indexOf('BridgedClass _create', start + 1);
  return bridges.substring(start, end < 0 ? bridges.length : end);
}

void main() {
  group(
    'gen139: an inherited T? member keeps its ? when a subclass fixes T',
    () {
      late Directory root;
      late String bridges;

      setUpAll(() async {
        root = Directory.systemTemp.createTempSync('gen139_');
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
        bridges = File(
          p.join(root.path, 'lib', 'src', 'bridges', 'all_bridges.b.dart'),
        ).readAsStringSync();
      });

      tearDownAll(() {
        try {
          root.deleteSync(recursive: true);
        } catch (_) {}
      });

      test('G139-01: a substituted T? setter reads a nullable value, and its '
          'signature keeps the ? [2026-12-28]', () {
        final leafBox = _bridgeOf(bridges, 'LeafBox');
        expect(
          leafBox,
          contains(
            "D4.extractBridgedArgOrNull<\$zom_gen139_1.Leaf>(value, 'child')",
          ),
        );
        expect(leafBox, contains("'Leaf? get child'"));
        expect(leafBox, contains("'set child(Leaf? value)'"));
        final leafHolder = _bridgeOf(bridges, 'LeafHolder');
        expect(
          leafHolder,
          contains(
            "D4.extractBridgedArgOrNull<\$zom_gen139_1.Leaf>(value, 'slot')",
          ),
        );
        expect(leafHolder, contains("'set slot(Leaf? value)'"));
      });

      test('G139-02: a substituted T? parameter stays nullable and a T '
          'parameter stays required [2026-12-28]', () {
        final leafBox = _bridgeOf(bridges, 'LeafBox');
        expect(
          leafBox,
          contains(
            "D4.getRequiredArg<\$zom_gen139_1.Leaf?>(positional, 0, 'node', "
            "'adopt')",
          ),
        );
        expect(
          leafBox,
          contains(
            "D4.getRequiredArg<\$zom_gen139_1.Leaf>(positional, 0, 'node', "
            "'require')",
          ),
        );
        expect(
          _bridgeOf(bridges, 'LeafHolder'),
          contains(
            "D4.getRequiredArg<\$zom_gen139_1.Leaf?>(positional, 0, 'node', "
            "'put')",
          ),
        );
      });

      test('G139-03: a substituted List<T>? stays nullable [2026-12-28]', () {
        final leafBox = _bridgeOf(bridges, 'LeafBox');
        expect(
          leafBox,
          contains(
            "value == null ? null : "
            "D4.coerceList<\$zom_gen139_1.Leaf>(value, 'siblings')",
          ),
        );
        expect(leafBox, contains("'List<Leaf>? get siblings'"));
      });

      test(
        'G139-04: the generated bridges analyze clean [2026-12-28]',
        () async {
          final fatal = fatalDiagnostics(await analyzeDirectory(root.path));
          expect(fatal, isEmpty, reason: fatal.join('\n'));
        },
        timeout: const Timeout.factor(6),
      );
    },
  );
}
