// Writes the AST bundle fixtures of tom_d4rt_ast's runtime tests from the
// manifest tool/bundle_fixtures.yaml (what each bundle is made of: its
// entry, its sources, its bridged stubs, parse-only and resolved variants).
// tom_d4rt_ast cannot bundle them itself: it does not depend on the
// analyzer.
//
//   dart run tool/write_bundle_fixtures.dart [<name>...]     write them
//   dart run tool/write_bundle_fixtures.dart --check [<name>...]
//
// Registered as `write-bundle-fixtures` (buildkit.yaml `tools:`), run by the
// `bundle-fixtures` entry of `regenerate:` and checked by the rule
// `ast-generator.bundle-fixtures`. `--check` bundles in memory and compares
// with the files, writing nothing: exit 1 names each fixture that is stale
// or missing. The generator's version a bundle records
// (`"generator":"tom_ast_generator <version>"`) is left out of the
// comparison, so a release of this package does not make every fixture
// stale. A name narrows the run to those bundles (the manifest's keys).
//
// Exit codes: 0 written / current, 1 a fixture stale, missing or not
// bundled as the manifest demands (a bridged library carried, no static
// facts, a ghissues91 case Dart disagrees with), 2 a usage or manifest
// error.

import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:tom_ast_generator/tom_ast_generator.dart';
import 'package:yaml/yaml.dart';

import '../../tom_d4rt/test/fixtures/ghissues91/cases.dart';

/// The manifest, relative to this package.
const manifestPath = 'tool/bundle_fixtures.yaml';

/// ghissues91's bridged extension library, as the analyzer sees it.
const _gh91BridgedStub =
    'extension Count on List<int> { int countValue() => length; }\n'
    'extension Other on List<int> { int otherValue() => length; }\n';

/// The generator field a bundle records, left out of `--check`.
final _generatorField = RegExp(r'"generator":"tom_ast_generator [^"]*"');

/// One bundle of the manifest.
class BundleSpec {
  BundleSpec({
    required this.name,
    this.kind = 'bundle',
    this.entry = '',
    this.sources = const {},
    this.stubs = const {},
    this.variants = const [],
    this.resolve = false,
    this.requireFacts = false,
  });

  final String name;

  /// `bundle`, or `gh91-cases`.
  final String kind;
  final String entry;

  /// URI -> file relative to the package.
  final Map<String, String> sources;

  /// Bridged library URI -> stub file relative to the package.
  final Map<String, String> stubs;
  final List<String> variants;
  final bool resolve;
  final bool requireFacts;

  /// The file names it writes, beside each other in the output folder.
  List<String> get outputs => switch (kind) {
    'gh91-cases' => ['$name.bundles.json'],
    _ when variants.isEmpty => ['$name.bundle.json'],
    _ => [for (final v in variants) '${name}_$v.bundle.json'],
  };
}

/// The manifest at [path]: the output folder and the bundles in order.
({String output, List<BundleSpec> bundles}) readManifest(String path) {
  final doc = loadYaml(File(path).readAsStringSync());
  if (doc is! YamlMap || doc['output'] is! String || doc['bundles'] is! YamlMap) {
    throw FormatException('$path: needs `output:` and `bundles:`');
  }
  Map<String, String> uris(Object? raw) => {
    if (raw is YamlMap)
      for (final e in raw.entries) '${e.key}': '${e.value}',
  };
  const known = {
    'kind',
    'entry',
    'sources',
    'stubs',
    'variants',
    'resolve',
    'requireFacts',
  };
  final bundles = <BundleSpec>[];
  for (final e in (doc['bundles'] as YamlMap).entries) {
    final name = '${e.key}';
    final raw = e.value;
    if (raw is! YamlMap) throw FormatException('$path: $name is no mapping');
    for (final k in raw.keys) {
      if (!known.contains(k)) {
        throw FormatException('$path: $name has the unknown key `$k`');
      }
    }
    final kind = '${raw['kind'] ?? 'bundle'}';
    if (kind != 'bundle' && kind != 'gh91-cases') {
      throw FormatException('$path: $name has the unknown kind `$kind`');
    }
    final variants = [for (final v in (raw['variants'] as YamlList?) ?? []) '$v'];
    for (final v in variants) {
      if (v != 'parse_only' && v != 'resolved') {
        throw FormatException('$path: $name has the unknown variant `$v`');
      }
    }
    final spec = BundleSpec(
      name: name,
      kind: kind,
      entry: '${raw['entry'] ?? ''}',
      sources: uris(raw['sources']),
      stubs: uris(raw['stubs']),
      variants: variants,
      resolve: raw['resolve'] == true,
      requireFacts: raw['requireFacts'] == true,
    );
    if (kind == 'bundle' &&
        (spec.entry.isEmpty || !spec.sources.containsKey(spec.entry))) {
      throw FormatException('$path: $name has no source for its entry');
    }
    bundles.add(spec);
  }
  return (output: '${doc['output']}', bundles: bundles);
}

/// Thrown when a bundle is not what the manifest demands.
class FixtureException implements Exception {
  FixtureException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// The files [spec] writes, file name -> content, bundled now. Files are
/// read relative to [packageDir].
Future<Map<String, String>> bundleFixture(
  BundleSpec spec,
  String packageDir,
  AstResolver resolver,
) async {
  String read(String rel) =>
      File(p.normalize(p.join(packageDir, rel))).readAsStringSync();
  if (spec.kind == 'gh91-cases') return _gh91(spec, resolver);
  final sources = {for (final e in spec.sources.entries) e.key: read(e.value)};
  final stubs = {for (final e in spec.stubs.entries) e.key: read(e.value)};
  final entrySource = sources[spec.entry]!;

  Future<String> bundle(AstBundlerConfig? config, String label) async {
    final b = await AstBundler(
      bridgedLibraries: stubs.keys.toSet(),
      declarationStubs: stubs,
      explicitSources: sources,
      fileAccessValidator: (_) => false,
      config: config ?? const AstBundlerConfig(),
      resolver: config == null ? null : resolver,
    ).createFromSource(entrySource, sourcePath: spec.entry);
    for (final uri in stubs.keys) {
      if (b.modules.containsKey(uri)) {
        throw FixtureException('$label carries the bridged $uri');
      }
    }
    if (spec.requireFacts && (config?.resolve ?? false) && b.facts == null) {
      throw FixtureException('$label carries no static facts');
    }
    return '${jsonEncode(b.toJson())}\n';
  }

  if (spec.variants.isEmpty) {
    return {
      spec.outputs.single: await bundle(
        spec.resolve || spec.stubs.isNotEmpty
            ? AstBundlerConfig(resolve: spec.resolve)
            : null,
        spec.name,
      ),
    };
  }
  return {
    for (final v in spec.variants)
      '${spec.name}_$v.bundle.json': await bundle(
        AstBundlerConfig(resolve: v == 'resolved'),
        '${spec.name}_$v',
      ),
  };
}

/// ghissues91: every case checked against Dart's analyzer, then bundled.
Future<Map<String, String>> _gh91(BundleSpec spec, AstResolver resolver) async {
  final cases = <Map<String, Object?>>[];
  final disagreements = <String>[];
  for (final c in gh91Cases) {
    final report = await resolver.checkModules(
      modules: c.sources,
      stubs: c.bridged ? const {gh91Lib: _gh91BridgedStub} : const {},
    );
    final codes = {for (final e in report.errors) e.code}.toList()..sort();
    // The code names the undefined member (`undefined_method` in older
    // analyzers, `undefined_instance_member_read` in the current one).
    final dartRejects = codes.any((code) => code.startsWith('undefined_'));
    final agrees = c.expected == null ? dartRejects : report.errors.isEmpty;
    if (!agrees) {
      disagreements.add(
        'GH91-${c.id}: expected ${c.expected ?? 'a rejection'}, the '
        'analyzer reports $codes',
      );
    }
    final bundle = await AstBundler(
      bridgedLibraries: c.bridged ? const {gh91Lib} : const {},
      explicitSources: c.sources,
      fileAccessValidator: (_) => false,
    ).createFromSource(c.entrySource, sourcePath: gh91Entry);
    cases.add({
      'id': c.id,
      'description': c.description,
      'bridged': c.bridged,
      'member': c.member,
      'expected': c.expected,
      'analyzerErrors': codes,
      'bundle': bundle.toJson(),
    });
  }
  if (disagreements.isNotEmpty) {
    throw FixtureException(
      '${disagreements.length} case(s) disagree with Dart:\n  '
      '${disagreements.join('\n  ')}',
    );
  }
  return {spec.outputs.single: '${jsonEncode({'cases': cases})}\n'};
}

/// [text] without the generator's version.
String withoutGenerator(String text) =>
    text.replaceAll(_generatorField, '"generator":"tom_ast_generator"');

Future<void> main(List<String> args) async {
  final check = args.contains('--check');
  final names = [for (final a in args) if (!a.startsWith('-')) a];
  final unknownFlags = [
    for (final a in args) if (a.startsWith('-') && a != '--check') a,
  ];
  if (unknownFlags.isNotEmpty) {
    stderr.writeln(
      'usage: write_bundle_fixtures.dart [--check] [<name>...]; unknown '
      '${unknownFlags.join(', ')}',
    );
    exit(2);
  }
  // The package folder: buildkit runs a tool in its project's folder, and
  // `dart run tool/...` runs there too (a compiled tool's script is the
  // cached binary, so it cannot locate the package itself).
  final packageDir = Directory.current.path;
  if (!File(p.join(packageDir, manifestPath)).existsSync()) {
    stderr.writeln(
      'write_bundle_fixtures: run it in tom_ast_generator ($manifestPath '
      'is not in ${Directory.current.path})',
    );
    exit(2);
  }
  final ({String output, List<BundleSpec> bundles}) manifest;
  try {
    manifest = readManifest(p.join(packageDir, manifestPath));
  } on Object catch (e) {
    stderr.writeln('write_bundle_fixtures: $e');
    exit(2);
  }
  final unknown = names
      .where((n) => !manifest.bundles.any((b) => b.name == n))
      .toList();
  if (unknown.isNotEmpty) {
    stderr.writeln(
      'write_bundle_fixtures: no bundle ${unknown.join(', ')} in '
      '$manifestPath',
    );
    exit(2);
  }
  final selected = [
    for (final b in manifest.bundles)
      if (names.isEmpty || names.contains(b.name)) b,
  ];
  final output = p.normalize(p.join(packageDir, manifest.output));
  final resolver = AstResolver();
  var problems = 0;
  try {
    for (final spec in selected) {
      final Map<String, String> files;
      try {
        files = await bundleFixture(spec, packageDir, resolver);
      } on FixtureException catch (e) {
        problems++;
        stderr.writeln('${spec.name}: $e');
        continue;
      }
      for (final e in files.entries) {
        final file = File(p.join(output, e.key));
        if (check) {
          final current = file.existsSync() ? file.readAsStringSync() : null;
          if (current == null) {
            problems++;
            print('missing  ${e.key}');
          } else if (withoutGenerator(current) != withoutGenerator(e.value)) {
            problems++;
            print('stale    ${e.key}');
          }
        } else {
          file.writeAsStringSync(e.value);
          print('wrote    ${e.key}');
        }
      }
    }
  } finally {
    await resolver.dispose();
  }
  if (check) {
    print(
      problems == 0
          ? '${selected.length} bundle fixture(s) current'
          : '$problems bundle fixture file(s) not current: '
                'buildkit :tool write-bundle-fixtures',
    );
  }
  if (problems > 0) exitCode = 1;
}
