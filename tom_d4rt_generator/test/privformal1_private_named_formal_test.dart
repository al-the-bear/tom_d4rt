/// Dart 3.14 lets a constructor initialize a private field with a NAMED
/// initializing formal, `Paint({this._color})`, which a caller passes under the
/// public name: `Paint(color: c)`. A bridge that wrote the field's name
/// (`_color:`) would not compile, and a script passing `color:` would not
/// reach the parameter.
///
/// The fixture is a synthesised package on language version 3.14; its bridge
/// is generated, its named-argument extraction and constructor calls are read,
/// and the package is analyzed.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/bridge_config.dart';
import 'package:tom_d4rt_generator/src/bridge_generator.dart';
import 'package:tom_d4rt_generator/src/imported_names.dart';
import 'package:tom_d4rt_generator/src/relaxer_generator.dart';

import 'synthesised_package.dart';

const _source = '''
class Color {
  const Color(this.value);

  final int value;
}

class Paint {
  Paint({this._color, required this._width});

  Color? _color;
  double _width;

  Color? get color => _color;
  double get width => _width;
}

class Holder<T> {
  Holder({required this._value, this._label = ''});

  final T _value;
  final String _label;

  T get value => _value;
  String get label => _label;
}

class Point {
  Point(this._x, {this._y = 0});

  final int _x;
  final int _y;

  int get x => _x;
  int get y => _y;
}
''';

void main() {
  late Directory root;
  late String generated;
  late Map<String, ClassInfo> classes;

  setUpAll(() async {
    root = Directory.systemTemp.createTempSync('privformal1_');
    File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
      'name: zom_privformal\n'
      'environment:\n'
      "  sdk: '>=3.14.0 <4.0.0'\n",
    );
    final lib = Directory(p.join(root.path, 'lib'))..createSync();
    File(p.join(lib.path, 'paint.dart')).writeAsStringSync(_source);
    writeSynthesisedPackageConfig(
      root: root,
      generatorRoot: Directory.current.path,
      packageName: 'zom_privformal',
      languageVersion: '3.14',
    );

    final generator = BridgeGenerator(
      workspacePath: root.path,
      skipPrivate: true,
      helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
      packageName: 'zom_privformal',
    );
    classes = {
      for (final c in await generator.parseFile(p.join(lib.path, 'paint.dart')))
        c.name: c,
    };
    final result = await generator.generateBridges(
      sourceFiles: [p.join(lib.path, 'paint.dart')],
      outputPath: p.join(lib.path, 'zom_privformal_bridges.dart'),
      moduleName: 'privformal',
    );
    expect(result.errors, isEmpty, reason: 'the fixture must generate');
    generated = File(p.join(lib.path, 'zom_privformal_bridges.dart'))
        .readAsStringSync();
  });

  tearDownAll(() {
    try {
      root.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('PRIVFORMAL: private named initializing formals', () {
    test('PRIVFORMAL-1: extraction names each such parameter by its public '
        'name - the name the bridge, the relaxers and the proxies are built '
        'from [2026-12-25]', () {
      Map<String, bool> named(String cls) => {
        for (final param in classes[cls]!.constructors.single.parameters)
          param.name: param.isNamed,
      };
      expect(named('Paint'), {'color': true, 'width': true});
      expect(named('Holder'), {'value': true, 'label': true});
      // A positional private formal keeps its own name: no caller names it.
      expect(named('Point'), {'_x': false, 'y': true});
    });

    test('PRIVFORMAL-2: the bridge reads the named arguments under their '
        'public names [2026-12-25]', () {
      expect(
        generated,
        contains(
          "getOptionalNamedArg<\$zom_privformal_1.Color?>(named, 'color')",
        ),
      );
      expect(
        generated,
        contains("getRequiredNamedArg<double>(named, 'width', 'Paint')"),
      );
      expect(generated, contains("getNamedArgWithDefault<int>(named, 'y', 0)"));
      for (final private in ["'_color'", "'_width'", "'_y'", "'_value'"]) {
        expect(generated, isNot(contains(private)));
      }
    });

    test('PRIVFORMAL-3: the bridge calls the constructors with the public '
        'names [2026-12-25]', () {
      expect(generated, contains(r'Paint(color: color, width: width)'));
      expect(generated, contains(r'Point(x, y: y)'));
      expect(generated, isNot(contains('_color:')));
      expect(generated, isNot(contains('_y:')));
    });

    test('PRIVFORMAL-4: a relaxer passes them to the super constructor under '
        'their public names [2026-12-25]', () async {
      final result = await generateRelaxers(
        config: BridgeConfig(
          name: 'zom_privformal',
          modules: const [
            ModuleConfig(
              name: 'privformal',
              barrelFiles: ['lib/paint.dart'],
              outputPath: 'lib/zom_privformal_bridges.dart',
              barrelImport: 'package:zom_privformal/paint.dart',
            ),
          ],
          relaxerOutputPath: p.join(root.path, 'lib', 'relaxers.b.dart'),
        ),
        projectPath: root.path,
        globalClassLookup: classes,
        genericExtractionSites: const [
          GenericExtractionSite(
            baseTypeName: 'Holder',
            typeArg: 'Color',
            moduleName: 'privformal',
          ),
        ],
        bridgedClassNames: classes.keys.toSet(),
        // What the relaxer file's import of the fixture's library makes
        // nameable; it decides reachability instead of the path rules, which
        // want a `package:` source file the parsed fixture does not carry.
        importedNames: ImportedNames(
          nameable: classes.keys.toSet(),
          ambiguous: const {},
        ),
      );
      final relaxers = File(result.outputFile!).readAsStringSync();
      expect(relaxers, contains(r'class $RelaxedHolder<'));
      expect(relaxers, contains(r'super(value: _inner.value as V)'));
      expect(
        relaxers,
        contains("Holder<String>(value: value as String, label: "),
      );
      expect(relaxers, isNot(contains('_value:')));
      expect(relaxers, isNot(contains('_label:')));
    });

    // Runs after PRIVFORMAL-4 (tests run in order), so the package it
    // analyzes holds the relaxer file too.
    test('PRIVFORMAL-5: the generated bridge and relaxers analyze without '
        'errors [2026-12-25]', () async {
      final diagnostics = await analyzeDirectory(root.path);
      final errors = [
        for (final d in diagnostics)
          if (d.severity == 'ERROR') d,
      ];
      expect(errors, isEmpty, reason: errors.join('\n'));
    });
  });
}
