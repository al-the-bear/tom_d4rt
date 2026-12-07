// ghissues88 (GitHub al-the-bear/tom_d4rt#30): the opt-in `strictNamedArgs`
// option makes generated adapters refuse named arguments their declaration
// does not have.
//
// Generated adapters read the named arguments they know and ignored every
// other key, so the reporter's `Entry.create(key: 'k', title: 't', typo: 1)`
// ran as `Entry.create(key: 'k', title: 't')`. With the option on, each
// adapter that takes named arguments starts with
// `D4.rejectUnknownNamedArgs(named, const {...}, 'Entry.create')`, listing
// every named parameter of the declaration.
//
// The option is off by default and then changes nothing: the consumers'
// freshness tests (the Flutter twins, exec, dcli, the samples, this package's
// examples) hold their committed bridges byte for byte.
//
// The helper is new in tom_d4rt 1.284.0, so the end-to-end group resolves
// tom_d4rt from the working tree beside this package; the gate group checks
// that a project resolving an older interpreter gets a warning and no check.
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/bridge_api.dart' as api;
import 'package:tom_d4rt_generator/src/bridge_config.dart';
import 'package:tom_d4rt_generator/src/verification/generated_output_analysis.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart'
    show ParameterInfo, rejectUnknownNamedArgsStatement;

import 'synthesised_package.dart';

const _package = 'zom_gh88strict';

const _library = r'''
/// The reporter's shape: a factory with named parameters.
class Entry {
  Entry._(this.key, this.title, this.tags);

  final String key;
  final String title;
  final List<String> tags;

  factory Entry.create({
    required String key,
    String title = '',
    List<String> tags = const [],
  }) => Entry._(key, title, tags);

  /// Positional only: no named arguments, no check.
  Entry.plain(String key) : this._(key, '', const []);

  String describe({String sep = ':'}) => '$key$sep$title';

  static String join(String a, {String with$ = '+'}) => '$a${with$}';
}

String greet(String name, {bool loud = false}) =>
    loud ? 'HELLO $name' : 'hello $name';

extension EntryText on Entry {
  String shout({String suffix = '!'}) => '${key.toUpperCase()}$suffix';
}

/// A generic class: its RC-2 factory in the relaxer file takes `Box<T>(...)`.
class Box<T> {
  Box({required this.value, this.label = ''});

  final T value;
  final String label;
}

/// A generic extraction site, so the relaxer file has Box's RC-2 factory.
int unbox(Box<int> box) => box.value;
''';

const _script = r'''
import 'package:zom_gh88strict/zom_gh88strict.dart';

String attempt(String label, Object? Function() body) {
  try {
    return '$label=OK:${body()}';
  } catch (e) {
    return '$label=ERR:$e';
  }
}

main() {
  return [
    attempt('known', () => Entry.create(key: 'k', title: 't').describe()),
    attempt('typo', () => Entry.create(key: 'k', title: 't', typo: 1).key),
    attempt('forward', () => Entry.create(key: 'k', futureField: 'zzz').key),
    attempt('plain', () => Entry.plain('p').key),
    attempt('method', () => Entry.plain('m').describe(sepp: '-')),
    attempt('static', () => Entry.join('a', with$: '-')),
    attempt('function', () => greet('x', lowd: true)),
    attempt('extension', () => Entry.plain('e').shout(sufix: '?')),
    attempt('generic', () => Box<int>(value: 1, labell: 'x').value),
    attempt('genericOk', () => Box<int>(value: 2, label: 'y').value),
  ].join('\n');
}
''';

const _runner =
    '''
import 'package:tom_d4rt/d4rt.dart';
import 'package:$_package/src/bridges/all_bridges.b.dart';
import 'package:$_package/src/relaxers.b.dart' as relaxers;

void main(List<String> args) {
  final d4rt = D4rt();
  AllBridge.registerBridges(d4rt, 'package:$_package/$_package.dart');
  relaxers.registerGenericConstructors();
  print(d4rt.execute(source: args.single, name: 'main'));
}
''';

/// Creates the fixture package and returns its root.
Directory _createFixture(
  String prefix, {
  Map<String, String> roots = const {},
}) {
  final root = Directory.systemTemp.createTempSync(prefix);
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
    packageRoots: roots,
  );
  return root;
}

BridgeConfig _config({bool? global, bool? module}) => BridgeConfig(
  name: _package,
  helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
  d4rtImport: 'package:tom_d4rt/d4rt.dart',
  strictNamedArgs: global ?? false,
  modules: [
    ModuleConfig(
      name: 'all',
      barrelFiles: ['lib/$_package.dart'],
      outputPath: 'lib/src/bridges/all_bridges.b.dart',
      barrelImport: 'package:$_package/$_package.dart',
      strictNamedArgs: module,
    ),
  ],
);

String _read(Directory root, String name) =>
    File(p.join(root.path, 'lib', 'src', name)).readAsStringSync();

/// The generated content without its provenance line.
String _unstamped(String code) =>
    code.split('\n').where((l) => !l.startsWith('// Generated:')).join('\n');

/// [code] with every run of whitespace collapsed to one space and none after
/// an opening or before a closing bracket, so a statement the formatter wrapped
/// reads as one line.
String _flat(String code) => code
    .replaceAll(RegExp(r'\s+'), ' ')
    .replaceAllMapped(RegExp(r'([({]) '), (m) => m[1]!)
    .replaceAllMapped(RegExp(r',? ([)}])'), (m) => m[1]!);

/// The working tree's tom_d4rt, which has `D4.rejectUnknownNamedArgs`.
final _treeInterpreter = p.normalize(
  p.join(Directory.current.path, '..', 'tom_d4rt'),
);

void main() {
  group('ghissues88: the check statement and the option', () {
    test('GH88G-01: the statement lists every named parameter, escaped, and '
        'is null without one [2026-12-06]', () {
      const params = [
        ParameterInfo(name: 'a', type: 'int'),
        ParameterInfo(name: 'key', type: 'String', isNamed: true),
        ParameterInfo(
          name: 'with\$',
          type: 'Object',
          isNamed: true,
          isRequired: false,
        ),
      ];
      expect(
        rejectUnknownNamedArgsStatement(params, 'Entry.create'),
        r"D4.rejectUnknownNamedArgs(named, const {'key', 'with\$'}, "
        "'Entry.create');",
      );
      expect(
        rejectUnknownNamedArgsStatement(const [
          ParameterInfo(name: 'a', type: 'int'),
        ], 'f'),
        isNull,
      );
    });

    test('GH88G-02: off by default; a module setting overrides the global '
        'one; JSON round trip [2026-12-06]', () {
      final plain = BridgeConfig.fromJson({
        'name': 'x',
        'modules': [
          {'name': 'm', 'barrelFiles': <String>[], 'outputPath': 'o.dart'},
        ],
      });
      expect(plain.strictNamedArgs, isFalse);
      expect(plain.strictNamedArgsInAnyModule, isFalse);
      expect(plain.toJson().containsKey('strictNamedArgs'), isFalse);

      final config = BridgeConfig.fromJson({
        'name': 'x',
        'strictNamedArgs': true,
        'modules': [
          {'name': 'a', 'barrelFiles': <String>[], 'outputPath': 'a.dart'},
          {
            'name': 'b',
            'barrelFiles': <String>[],
            'outputPath': 'b.dart',
            'strictNamedArgs': false,
          },
        ],
      });
      expect(config.strictNamedArgsFor(config.modules[0]), isTrue);
      expect(config.strictNamedArgsFor(config.modules[1]), isFalse);
      expect(config.strictNamedArgsInAnyModule, isTrue);
      final back = BridgeConfig.fromJson(config.toJson());
      expect(back.strictNamedArgs, isTrue);
      expect(back.modules[1].strictNamedArgs, isFalse);

      final off = config.withoutStrictNamedArgs();
      expect(off.strictNamedArgsInAnyModule, isFalse);
      expect(off.modules.map((m) => m.strictNamedArgs), [null, null]);

      final moduleOnly = BridgeConfig.fromJson({
        'name': 'x',
        'modules': [
          {
            'name': 'a',
            'barrelFiles': <String>[],
            'outputPath': 'a.dart',
            'strictNamedArgs': true,
          },
        ],
      });
      expect(moduleOnly.strictNamedArgsInAnyModule, isTrue);
    });
  });

  group('ghissues88: strictNamedArgs on, against the working-tree '
      'interpreter', () {
    late Directory strictRoot;
    late Directory offRoot;
    late String strict;
    late String strictRelaxers;
    late api.GenerationResult strictResult;

    setUpAll(() async {
      final roots = {'tom_d4rt': _treeInterpreter};
      strictRoot = _createFixture('gh88strict_', roots: roots);
      offRoot = _createFixture('gh88off_', roots: roots);
      strictResult = await api.generateBridges(
        projectPath: strictRoot.path,
        config: _config(module: true),
      );
      final offResult = await api.generateBridges(
        projectPath: offRoot.path,
        config: _config(),
      );
      expect(strictResult.errors, isEmpty);
      expect(offResult.errors, isEmpty);
      strict = _read(strictRoot, 'bridges/all_bridges.b.dart');
      strictRelaxers = _read(strictRoot, 'relaxers.b.dart');
    });

    tearDownAll(() {
      for (final root in [strictRoot, offRoot]) {
        try {
          root.deleteSync(recursive: true);
        } catch (_) {}
      }
    });

    test('GH88G-03: every adapter with named parameters starts with the '
        'check; a positional-only one has none [2026-12-06]', () {
      for (final expected in [
        "D4.rejectUnknownNamedArgs(named, const {'key', 'title', 'tags'}, "
            "'Entry.create');",
        "D4.rejectUnknownNamedArgs(named, const {'sep'}, 'Entry.describe');",
        r"D4.rejectUnknownNamedArgs(named, const {'with\$'}, 'Entry.join');",
        "D4.rejectUnknownNamedArgs(named, const {'loud'}, 'greet');",
        "D4.rejectUnknownNamedArgs(named, const {'suffix'}, "
            "'EntryText.shout');",
        "D4.rejectUnknownNamedArgs(named, const {'value', 'label'}, 'Box');",
      ]) {
        expect(_flat(strict), contains(expected), reason: strict);
      }
      expect(strict, isNot(contains("'Entry.plain')")));
      expect(
        _flat(strictRelaxers),
        contains(
          "D4.rejectUnknownNamedArgs(named, const {'value', 'label'}, 'Box');",
        ),
        reason: strictRelaxers,
      );
      expect(strictResult.warnings.join('\n'), isNot(contains('strictNamed')));
    });

    test('GH88G-04: off, the output is the strict output without the check '
        'lines [2026-12-06]', () {
      final off = _read(offRoot, 'bridges/all_bridges.b.dart');
      final offRelaxers = _read(offRoot, 'relaxers.b.dart');
      expect(off, isNot(contains('rejectUnknownNamedArgs')));
      expect(offRelaxers, isNot(contains('rejectUnknownNamedArgs')));
      // The formatter may wrap a long check over several lines.
      String withoutChecks(String code) => _unstamped(
        code,
      ).replaceAll(RegExp(r' *D4\.rejectUnknownNamedArgs\([^;]*\);\n'), '');
      expect(withoutChecks(strict), _unstamped(off));
      expect(withoutChecks(strictRelaxers), _unstamped(offRelaxers));
    });

    test('GH88G-05: the strict bridges compile [2026-12-06]', () async {
      final fatal = fatalDiagnostics(await analyzeDirectory(strictRoot.path));
      expect(fatal, isEmpty, reason: fatal.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 3)));

    test('GH88G-06: a script\'s unknown named arguments are refused by name; '
        'valid calls pass [2026-12-06]', () async {
      final bin = Directory(p.join(strictRoot.path, 'bin'))..createSync();
      File(p.join(bin.path, 'run.dart')).writeAsStringSync(_runner);
      // Not `dart run`: it re-resolves the package, whose pubspec names no
      // dependency, and drops the borrowed tom_d4rt from the config.
      final run = await Process.run(Platform.resolvedExecutable, [
        '--packages=${p.join('.dart_tool', 'package_config.json')}',
        p.join('bin', 'run.dart'),
        _script,
      ], workingDirectory: strictRoot.path);
      expect(run.exitCode, 0, reason: '${run.stdout}\n${run.stderr}');
      final lines = (run.stdout as String).trim().split('\n');
      final out = lines.join('\n');
      String line(String label) => lines.firstWhere(
        (l) => l.startsWith('$label='),
        orElse: () => fail('no $label line in:\n$out'),
      );
      expect(line('known'), 'known=OK:k:t');
      expect(
        line('typo'),
        allOf(
          startsWith('typo=ERR:'),
          contains(
            'Entry.create: unknown named argument "typo" '
            '(known: key, title, tags)',
          ),
        ),
      );
      expect(
        line('forward'),
        contains('Entry.create: unknown named argument "futureField"'),
      );
      expect(line('plain'), 'plain=OK:p');
      expect(
        line('method'),
        contains('Entry.describe: unknown named argument "sepp"'),
      );
      expect(line('static'), 'static=OK:a-');
      expect(
        line('function'),
        contains('greet: unknown named argument "lowd"'),
      );
      expect(
        line('extension'),
        contains('EntryText.shout: unknown named argument "sufix"'),
      );
      expect(line('generic'), contains('Box: unknown named argument "labell"'));
      expect(line('genericOk'), 'genericOk=OK:2');
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('ghissues88: an interpreter without the helper', () {
    late Directory root;

    String? preHelperRoot;

    setUpAll(() {
      // A tom_d4rt release before 1.284.0 (the first with the helper) from
      // the pub cache beside the generator's own resolution: since the
      // generator resolves a release with the helper (1.289.0, ghissues9990)
      // its own resolution can no longer show this path.
      preHelperRoot = _cachedInterpreterBefore(1, 284);
      root = _createFixture(
        'gh88gate_',
        roots: {if (preHelperRoot != null) 'tom_d4rt': preHelperRoot!},
      );
    });

    tearDownAll(() {
      try {
        root.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('GH88G-07: strictNamedArgs is not emitted, with a warning '
        '[2026-12-06]', () async {
      if (preHelperRoot == null) {
        markTestSkipped(
          'no tom_d4rt release before 1.284.0 in the pub cache: the '
          'interpreter without D4.rejectUnknownNamedArgs is unobservable '
          'here (run `dart pub cache add tom_d4rt --version 1.279.0`)',
        );
        return;
      }
      final result = await api.generateBridges(
        projectPath: root.path,
        config: _config(global: true),
      );
      expect(result.errors, isEmpty);
      final code = _read(root, 'bridges/all_bridges.b.dart');
      final hasHelper = File(
        p.join(
          _resolvedInterpreterRoot(root),
          'lib',
          'src',
          'generator',
          'd4.dart',
        ),
      ).readAsStringSync().contains('rejectUnknownNamedArgs');
      if (hasHelper) {
        markTestSkipped(
          'the resolved tom_d4rt already has D4.rejectUnknownNamedArgs; '
          'GH88G-03 covers the emitted check',
        );
        return;
      }
      expect(code, isNot(contains('rejectUnknownNamedArgs')));
      expect(
        result.warnings.join('\n'),
        contains('strictNamedArgs is on, but the project does not resolve'),
      );
    });
  });
}

/// The newest tom_d4rt release older than [major].[minor].0 in the pub cache
/// the generator resolves tom_d4rt from, or null when it holds none.
String? _cachedInterpreterBefore(int major, int minor) {
  final own = _resolvedInterpreterRoot(Directory.current);
  final hosted = Directory(own).parent;
  final releases = <(int, int, int), String>{};
  for (final dir in hosted.listSync().whereType<Directory>()) {
    final match = RegExp(
      r'^tom_d4rt-(\d+)\.(\d+)\.(\d+)$',
    ).firstMatch(p.basename(dir.path));
    if (match == null) continue;
    final v = (
      int.parse(match.group(1)!),
      int.parse(match.group(2)!),
      int.parse(match.group(3)!),
    );
    if (v.$1 < major || (v.$1 == major && v.$2 < minor)) {
      releases[v] = dir.path;
    }
  }
  if (releases.isEmpty) return null;
  int compare((int, int, int) a, (int, int, int) b) => a.$1 != b.$1
      ? a.$1 - b.$1
      : a.$2 != b.$2
      ? a.$2 - b.$2
      : a.$3 - b.$3;
  final newest = releases.keys.reduce((a, b) => compare(a, b) > 0 ? a : b);
  return releases[newest];
}

/// The root of the tom_d4rt the fixture at [root] resolves.
String _resolvedInterpreterRoot(Directory root) {
  final config = File(p.join(root.path, '.dart_tool', 'package_config.json'));
  final match = RegExp(
    r'"name": "tom_d4rt",\s*"rootUri": "([^"]+)"',
  ).firstMatch(config.readAsStringSync());
  return Uri.parse(match!.group(1)!).toFilePath();
}
