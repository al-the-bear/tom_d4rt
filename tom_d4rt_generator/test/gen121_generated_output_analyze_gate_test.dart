// GEN-121: analyse the generated bridge file for real, instead of asserting a
// property that stands in for analysing it.
//
// scc69 asked for a gate that "regenerates one small consumer into a temp dir
// and runs `dart analyze` on the *output file itself* (bypassing the project's
// exclude)". What shipped in `gen119_auxiliary_import_uri_test.dart` was a
// PROXY: every emitted import URI must be absolute. That proxy catches the one
// defect that shipped, and it is cheap enough to run over the whole fixture
// corpus — so it stays. What it cannot catch is everything else the analyzer
// would find, and GEN-120 proved that gap was not hypothetical: a duplicate key
// in `extensionSourceUris()` sailed past it.
//
// WHY THE STANDALONE ANALYSE WAS THOUGHT UNVIABLE, AND WHAT ACTUALLY FIXES IT
//
// Analysing an emitted file on its own really is all noise — measured, not
// assumed: a bridge generated from `test/fixtures/` and analysed where it lands
// reports 38 issues, every one of them a missing `package:` target or an
// identifier that the missing import would have defined. Two things are needed
// to turn that into signal, and only the first is obvious:
//
//   1. A `.dart_tool/package_config.json` next to the output, naming every
//      package the emitted file imports. This one is synthesised by copying the
//      generator's OWN resolved config — its entries are absolute `file://`
//      roots, so they resolve from anywhere — and appending the fixture package.
//
//   2. The fixture must be a real package whose types the generator can address
//      by `package:` URI. The corpus under `test/fixtures/` is not: those files
//      live outside any package `lib/`, so the generator cannot emit an import
//      for the very types it bridges, and the output is undefined-identifier
//      noise no package_config can fix. Hence the purpose-built package below.
//
// WHY THE FIXTURE LIVES IN `Directory.systemTemp` AND NOT UNDER THE REPO
//
// Not merely convention. An ancestor `pubspec.yaml`/package config in the
// workspace tree hijacks resolution for anything nested inside it: the same
// fixture, byte-identical, reports four `URI_DOES_NOT_EXIST` errors under
// `<ws-root>/ztmp/` and zero in `Directory.systemTemp`. A gate placed inside the
// tree would have been permanently, invisibly red.
//
// WARNINGS ARE FATAL UNLESS ALLOWLISTED
//
// scc72 asked for "zero errors; warnings as a reviewable allowlist rather than a
// hard failure". The allowlist is what makes warnings reviewable — but an
// unlisted warning must still fail, because `equal_keys_in_map` (the GEN-120
// defect) is a WARNING, not an error. A gate that only failed on errors would
// have been blind to the very defect that motivated it. The allowlist is
// currently empty: this fixture analyses completely clean.
//
// NOTE ON TEST DESIGN: like the GEN-119 and GEN-120 suites, this file
// deliberately does NOT chdir. `dart test` runs test files as isolates inside
// one process and `Directory.current` is process-wide.

@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/src/bridge_api.dart' as api;
import 'package:tom_d4rt_generator/src/generated_stamp.dart' show generatedFileIgnoreLine;
import 'package:tom_d4rt_generator/src/bridge_config.dart';
import 'package:tom_d4rt_generator/src/bridge_generator.dart';
import 'package:tom_d4rt_generator/src/verification/generated_output_analysis.dart';

import 'synthesised_package.dart';

/// A generated-bridge package that can be analysed standalone.
class GatePackage {
  GatePackage(this.root);

  final Directory root;

  String get generatedFilePath =>
      p.join(root.path, 'lib', 'zom_analyzegate_bridges.dart');

  String readGenerated() => File(generatedFilePath).readAsStringSync();

  void writeGenerated(String source) =>
      File(generatedFilePath).writeAsStringSync(source);
}

/// Builds the fixture package and generates its bridge into `lib/`.
///
/// The sources are chosen so the emitted file exercises the code paths that have
/// actually shipped defects: cross-file `package:` imports (GEN-119), a
/// `part of`-declared extension feeding `extensionSourceUris()` (GEN-120), the
/// placeholder emitted for a list of function typedefs (scd7_ahcm), and two
/// same-named extensions from different libraries (scd8_ahcm).
Future<GatePackage> buildGatePackage(String generatorRoot) async {
  final root = Directory.systemTemp.createTempSync('gen121_gate_');

  File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
    'name: zom_analyzegate\n'
    'environment:\n'
    "  sdk: '>=3.0.0 <4.0.0'\n",
  );

  final libDir = Directory(p.join(root.path, 'lib'))..createSync();
  File(p.join(libDir.path, 'model.dart')).writeAsStringSync('''
library;

part 'level_part.dart';

class Counter {
  Counter(this.value);

  int value;

  int bump(int by) => value += by;

  String get label => 'c\$value';
}

/// gen_strict: a generic class (raw types and uninferred creations under the
/// strict modes) and a double-quoted default (prefer_single_quotes).
class ZomHolder<T> {
  ZomHolder();

  T? held;

  bool get isEmpty => held == null;

  String tag([String prefix = ""]) => '\$prefix\$held';
}
''');
  File(p.join(libDir.path, 'level_part.dart')).writeAsStringSync('''
part of 'model.dart';

enum ZomLevel { debug, info }

extension ZomLevelExtension on ZomLevel {
  String get label => name.toUpperCase();

  bool isAtLeast(ZomLevel other) => index >= other.index;
}
''');
  // Importing the parent library is what wakes GEN-049 import discovery, the
  // second of the two paths that collect a part-declared extension.
  File(p.join(libDir.path, 'consumer.dart')).writeAsStringSync('''
import 'model.dart';

class ZomUser {
  ZomUser(this.level);

  final ZomLevel level;

  String describe() => level.label;
}
''');

  // scd12: the proxy / relaxer emission path, which nothing in this fixture
  // drove before. `@D4rtUserProxy` / `@D4rtUserRelaxer` directives are how a
  // downstream package asks for generic instantiations it needs; the scanner
  // resolves them and the emitter writes the proxies and relaxer factories.
  // GEN-119 lived in this neighbourhood, so output that merely generates is
  // not enough — it has to analyse.
  File(p.join(libDir.path, 'forms.dart')).writeAsStringSync('''
class ZomCustomer {
  ZomCustomer(this.id);

  final int id;
}

class ZomCustomerForm {
  ZomCustomerForm(this.title);

  final String title;
}

class ZomBox<T> {
  ZomBox(this.items);

  final List<T> items;

  int get count => items.length;
}

class ZomConsumer {
  ZomConsumer();

  int total(ZomBox<ZomCustomer> box) => box.count;

  ZomBox<ZomCustomer> build(List<ZomCustomer> items) =>
      ZomBox<ZomCustomer>(items);
}
''');
  File(p.join(libDir.path, 'user_directives.dart')).writeAsStringSync('''
library;

import 'package:tom_d4rt/d4rt.dart';

@D4rtUserProxy(
  'package:zom_analyzegate/forms.dart',
  'ZomBox',
  variants: ['ZomCustomer'],
)
class ZomBoxUserProxy extends D4UserProxy {}

@D4rtUserRelaxer(
  'package:zom_analyzegate/forms.dart',
  'ZomBox',
  variants: ['ZomCustomer'],
)
class ZomBoxUserRelaxer extends D4UserRelaxer {
  @override
  String get baseTypeName => 'ZomBox';
}
''');

  // scd8: two libraries each declaring `extension Helpers`. Keyed by name
  // alone these collapsed to one entry in `extensionSourceUris()` — a
  // duplicate map key, which this gate treats as fatal — and one extension
  // registered against the other's URI. Keyed by name and on-type both
  // survive, and analysing the output is what proves the keys are well formed.
  File(p.join(libDir.path, 'alpha_ext.dart')).writeAsStringSync('''
class Alpha {}

extension Helpers on Alpha {
  String get tag => 'alpha';
}
''');
  File(p.join(libDir.path, 'beta_ext.dart')).writeAsStringSync('''
class Beta {}

extension Helpers on Beta {
  String get label => 'beta';
}
''');

  // A list of function typedefs is the one parameter shape the generator
  // declines to bridge. It emits a throw followed by a placeholder local so the
  // call below it still type-checks — and that placeholder once did not
  // (scd7_ahcm): `<dynamic>[]` is not assignable to `List<BridgeRegistrar>`.
  // The typedef is recognised by name, so the fixture uses one the generator
  // knows, in the shape tom_vscode_bridge has it. The named constructor
  // parameter and the positional method parameter reach the two separate emit
  // sites.
  File(p.join(libDir.path, 'handlers.dart')).writeAsStringSync('''
typedef BridgeRegistrar = void Function(int value);

// sce34: the same shapes under a typedef the generator's name list does NOT
// know, plus a class sharing a listed typedef's name. Whether these are
// classified correctly is asserted in
// `sce34_function_typedef_detection_test.dart`; what this gate adds is that
// whatever is emitted for them still compiles.
typedef ZomHandler = void Function(int value);

class ErrorHandler {
  const ErrorHandler(this.code);
  final int code;
}

class ZomDispatcher {
  ZomDispatcher({List<BridgeRegistrar>? registrars});

  void addAll(List<BridgeRegistrar> registrars) {}

  void addAllUnlisted(List<ZomHandler> registrars) {}
  void byName(Map<String, ZomHandler> registrars) {}
  void takeOne(ZomHandler registrar) {}
  void takeErrorHandler(ErrorHandler e) {}
}
''');

  writeSynthesisedPackageConfig(root: root, generatorRoot: generatorRoot);

  final generator = BridgeGenerator(
    workspacePath: root.path,
    skipPrivate: true,
    helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
    packageName: 'zom_analyzegate',
  );
  final result = await generator.generateBridges(
    sourceFiles: [
      p.join(libDir.path, 'model.dart'),
      p.join(libDir.path, 'consumer.dart'),
      p.join(libDir.path, 'handlers.dart'),
      p.join(libDir.path, 'alpha_ext.dart'),
      p.join(libDir.path, 'beta_ext.dart'),
      p.join(libDir.path, 'forms.dart'),
      p.join(libDir.path, 'user_directives.dart'),
    ],
    outputPath: p.join(libDir.path, 'zom_analyzegate_bridges.dart'),
    moduleName: 'gate',
  );

  expect(result.errors, isEmpty, reason: 'fixture must generate cleanly');
  return GatePackage(root);
}

/// Builds a package whose bridges are generated through the ORCHESTRATION
/// entry point — the one a consumer actually runs.
///
/// scd12: `BridgeGenerator.generateBridges` (the gate above) emits the module
/// file and nothing else. The proxy and relaxer emitters, and the barrel and
/// dartscript writers, live in `bridge_api.generateBridges`, so the gate could
/// not see their output at all — and GEN-119 lived in that neighbourhood.
/// `@D4rtUserProxy` / `@D4rtUserRelaxer` directives are what drive them.
Future<Directory> buildOrchestratedPackage(
  String generatorRoot, {
  // sce46: the two knobs that isolate the relaxer emitter's early exits.
  bool withExtractionSites = true,
  bool withUserRelaxer = true,
}) async {
  final root = Directory.systemTemp.createTempSync('gen121_orch_');
  File(p.join(root.path, 'pubspec.yaml')).writeAsStringSync(
    'name: zom_orchgate\n'
    'environment:\n'
    "  sdk: '>=3.0.0 <4.0.0'\n",
  );

  final libDir = Directory(p.join(root.path, 'lib'))..createSync();
  File(p.join(libDir.path, 'forms.dart')).writeAsStringSync('''
class ZomCustomer {
  ZomCustomer(this.id);

  final int id;
}

class ZomCustomerForm {
  ZomCustomerForm(this.title);

  final String title;
}

class ZomBox<T> {
  ZomBox(this.items);

  final List<T> items;

  int get count => items.length;
}

''');
  if (withExtractionSites) {
    // Extraction sites come from USAGE, not from declaring a generic class:
    // this consumer is what makes the generator collect a site for
    // `ZomBox<ZomCustomer>`. Omitting it leaves `ZomBox<T>` declared, so a
    // user relaxer still compiles, while no site is collected at all.
    File(p.join(libDir.path, 'forms.dart')).writeAsStringSync('''
class ZomConsumer {
  ZomConsumer();

  int total(ZomBox<ZomCustomer> box) => box.count;

  ZomBox<ZomCustomer> build(List<ZomCustomer> items) =>
      ZomBox<ZomCustomer>(items);
}
      ''', mode: FileMode.append);
  }
  File(p.join(libDir.path, 'user_directives.dart')).writeAsStringSync('''
library;

import 'package:tom_d4rt/d4rt.dart';

@D4rtUserProxy(
  'package:zom_orchgate/forms.dart',
  'ZomBox',
  variants: ['ZomCustomer'],
)
class ZomBoxUserProxy extends D4UserProxy {}

@D4rtUserRelaxer(
  'package:zom_orchgate/forms.dart',
  'ZomBox',
  variants: ['ZomCustomer'],
)
class ZomBoxUserRelaxer extends D4UserRelaxer {
  @override
  String get baseTypeName => 'ZomBox';
}
''');
  File(p.join(libDir.path, 'zom_orchgate.dart')).writeAsStringSync(
    "export 'forms.dart';\n"
    "export 'user_directives.dart';\n",
  );

  // A hand-written user relaxer, which is what the relaxer emitter actually
  // discovers: `<relaxer output dir>/user_relaxers/*_user_relaxer.dart`, any
  // top-level `Object? relax<Type>(...)`. (The `@D4rtUserRelaxer` annotation
  // above is scanned by `UserProxyRelaxerScanner`, which no generation path
  // calls — SCE46. The directives stay in the fixture because they still
  // exercise bridging of the directive classes themselves.)
  if (withUserRelaxer) {
    Directory(
      p.join(libDir.path, 'src', 'user_relaxers'),
    ).createSync(recursive: true);
    File(
      p.join(libDir.path, 'src', 'user_relaxers', 'zom_box_user_relaxer.dart'),
    ).writeAsStringSync('''
import 'package:zom_orchgate/forms.dart';

/// A hand-written relaxer, in the shape `GenericTypeWrapperFactory` requires:
/// the raw value plus the inner type argument the script asked for.
Object? relaxZomBox(Object value, String innerTypeArg) {
  if (innerTypeArg != 'ZomCustomer') return null;
  final items = value is ZomBox ? value.items : const <Object?>[];
  return ZomBox<ZomCustomer>(items.whereType<ZomCustomer>().toList());
}
''');
  }

  writeSynthesisedPackageConfig(
    root: root,
    generatorRoot: generatorRoot,
    packageName: 'zom_orchgate',
  );

  final result = await api.generateBridges(
    projectPath: root.path,
    config: BridgeConfig(
      name: 'zom_orchgate',
      helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
      modules: [
        ModuleConfig(
          name: 'all',
          barrelFiles: ['package:zom_orchgate/zom_orchgate.dart'],
          outputPath: 'lib/src/bridges/zom_orchgate_bridges.b.dart',
        ),
      ],
      barrelPath: 'lib/src/bridges/d4rt_bridges.b.dart',
      dartscriptPath: 'lib/src/bridges/dartscript.b.dart',
      registrationClass: 'ZomOrchBridges',
    ),
  );
  expect(result.errors, isEmpty, reason: 'orchestrated fixture must generate');
  return root;
}

void main() {
  late GatePackage gate;
  late String pristineSource;

  setUpAll(() async {
    gate = await buildGatePackage(Directory.current.path);
    pristineSource = gate.readGenerated();
  });

  // Every injection test mutates the one generated file in place. Tests within
  // a file run sequentially, so restoring here is enough to keep them isolated
  // — and it is far cheaper than giving each test its own analysed package.
  tearDown(() => gate.writeGenerated(pristineSource));

  tearDownAll(() {
    try {
      gate.root.deleteSync(recursive: true);
    } catch (_) {}
  });

  group('GEN-121: the generated bridge analyses clean', () {
    test('G-GEN121-01: dart analyze reports no fatal diagnostic for the '
        'generated output [2026-08-03] (PASS)', () async {
      final fatal = fatalDiagnostics(await analyzeDirectory(gate.root.path));
      expect(
        fatal,
        isEmpty,
        reason:
            'The generated file must analyse clean when it is analysed '
            'directly, with no analysis_options.yaml able to exclude it. '
            'Offenders:\n${fatal.join('\n')}',
      );
    }, timeout: const Timeout.factor(10));

    test('G-GEN121-02: the fixture exercises the emission paths that have '
        'shipped defects [2026-08-03] (PASS)', () {
      // Anti-vacuity guard. G-GEN121-01 passes just as happily over a file
      // that emitted nothing at all, so pin the payload it is meant to be
      // covering.
      expect(
        pristineSource,
        contains('extensionSourceUris'),
        reason: 'the GEN-120 defect lived in this map',
      );
      expect(
        pristineSource,
        contains("'ZomLevelExtension'"),
        reason: 'the part-declared extension must reach the output',
      );
      expect(
        pristineSource,
        contains('package:zom_analyzegate/model.dart'),
        reason:
            'cross-file package imports are the GEN-119 emission path; '
            'without one, G-GEN121-03 would prove nothing',
      );
      expect(
        pristineSource,
        contains("name: 'Counter'"),
        reason: 'a class bridge must be emitted',
      );
      expect(
        pristineSource,
        contains("'ZomLevel'"),
        reason: 'an enum bridge must be emitted',
      );
      expect(
        pristineSource,
        contains("'Helpers@Alpha': 'package:zom_analyzegate/alpha_ext.dart'"),
        reason: 'scd8: same-named extensions must each keep their own URI',
      );
      expect(
        pristineSource,
        contains("'Helpers@Beta': 'package:zom_analyzegate/beta_ext.dart'"),
        reason: 'scd8: the second must not be lost to the first',
      );
      // sce35 CHANGED THIS CONTRACT. A `List<Callback>` parameter used to emit
      // a throw; it is now converted element by element, as a
      // `Map<K, Callback>` already was. What this assertion is for is
      // unchanged — both emitters must be exercised, because the named
      // (constructor) and positional (method) paths are separate code — so it
      // now counts conversions rather than refusals.
      expect(
        'Convert list with function elements inline'
            .allMatches(pristineSource)
            .length,
        3,
        reason:
            'every list-of-callbacks parameter in the fixture must be '
            'converted, and they are emitted by three different code paths: '
            "ZomDispatcher's constructor (named), addAll (positional) and "
            'addAllUnlisted (positional, an unlisted typedef)',
      );
    });
  });

  // scd12: the orchestration path — proxies, relaxers, barrel, dartscript —
  // which the gate above never reached.
  group('GEN-121-B: the orchestrated output analyses clean too', () {
    late Directory orchRoot;
    late String relaxerSource;

    setUpAll(() async {
      orchRoot = await buildOrchestratedPackage(Directory.current.path);
      relaxerSource = File(
        p.join(orchRoot.path, 'lib', 'src', 'relaxers.b.dart'),
      ).readAsStringSync();
    });

    tearDownAll(() {
      try {
        orchRoot.deleteSync(recursive: true);
      } catch (_) {}
    });

    test('G-GEN121-05: dart analyze reports no fatal diagnostic for the '
        'orchestrated package [2026-09-12] (PASS)', () async {
      final fatal = fatalDiagnostics(await analyzeDirectory(orchRoot.path));
      expect(
        fatal,
        isEmpty,
        reason:
            'The relaxer, proxy, barrel and dartscript writers emit code '
            'no test analysed before this one. Offenders:\n'
            '${fatal.join('\n')}',
      );
    }, timeout: const Timeout.factor(10));

    test('G-GEN121-06: the relaxer writer actually emitted the directive\'s '
        'instantiation [2026-09-12] (PASS)', () {
      // Anti-vacuity, in the style of G-GEN119-05: G-GEN121-05 passes just
      // as happily over a relaxers file that is an empty stub, which is what
      // the generator writes when nothing reaches the emitter — and a
      // directive that silently reaches nothing is the failure this fixture
      // exists to notice.
      expect(
        relaxerSource,
        contains('relaxZomBox'),
        reason:
            'the fixture ships a user relaxer the emitter must pick up '
            'and register; without it the file is a no-op stub and '
            'G-GEN121-05 would pass while analysing nothing of substance',
      );
      expect(
        relaxerSource,
        contains('user_relaxers/zom_box_user_relaxer.dart'),
        reason:
            'the writer must import it, and that import is emitted as a '
            'package: URI — the GEN-119 failure mode was a bare path',
      );
    });
  });

  // sce46: the relaxer emitter's two EARLY exits ran before it had looked for
  // user relaxers, so a package whose only relaxer content is hand-written was
  // handed an empty stub and its relaxers were dropped silently — nothing had
  // scanned for them, so no warning could name them. The GEN-095 exit at Step
  // 4 already honoured `userRelaxers.isEmpty`, which is what makes this an
  // inconsistency with the generator's own intent rather than a design
  // question.
  //
  // The variant below is the same fixture with `ZomConsumer` dropped: no
  // USAGE of `ZomBox<ZomCustomer>` means no extraction site is collected,
  // which is exactly the state the first exit fired on.
  group('SCE46: a user relaxer alone keeps the relaxer file non-stub', () {
    late Directory withRelaxer;
    late Directory withoutRelaxer;

    setUpAll(() async {
      withRelaxer = await buildOrchestratedPackage(
        Directory.current.path,
        withExtractionSites: false,
      );
      withoutRelaxer = await buildOrchestratedPackage(
        Directory.current.path,
        withExtractionSites: false,
        withUserRelaxer: false,
      );
    });

    tearDownAll(() {
      for (final dir in [withRelaxer, withoutRelaxer]) {
        try {
          dir.deleteSync(recursive: true);
        } catch (_) {}
      }
    });

    String relaxerSourceIn(Directory root) => File(
      p.join(root.path, 'lib', 'src', 'relaxers.b.dart'),
    ).readAsStringSync();

    test('G-SCE46-1: with NO extraction sites and no user relaxer the file is '
        'still a stub [2026-09-18] (PASS)', () {
      // Two things at once, and the second is why it comes first. It pins that
      // the early exit still works — the fix narrows it, it does not remove
      // it — AND it establishes that this fixture really collects no
      // extraction sites, without which G-SCE46-2 would prove nothing.
      final source = relaxerSourceIn(withoutRelaxer);
      expect(
        source,
        contains('void registerRelaxers() {}'),
        reason:
            'nothing to register and nothing hand-written, so the stub is the '
            'correct output — and its presence is what proves the variant is '
            'genuinely extraction-site-free',
      );
      expect(source, isNot(contains('relaxZomBox')));
    });

    test('G-SCE46-2: with NO extraction sites, a user relaxer is still '
        'registered [2026-09-18] (PASS)', () {
      final source = relaxerSourceIn(withRelaxer);

      expect(
        source,
        isNot(contains('void registerRelaxers() {}')),
        reason:
            'this is the defect: both early exits returned a stub before '
            '`scanUserRelaxers` had run, so the hand-written relaxer was '
            'dropped and no warning could name it',
      );
      expect(
        source,
        contains("D4.registerGenericTypeWrapper('ZomBox', relaxZomBox)"),
        reason: 'the relaxer must be REGISTERED, not merely imported',
      );
      expect(
        source,
        contains('user_relaxers/zom_box_user_relaxer.dart'),
        reason:
            'and imported, or the registration names a function the file '
            'never brought into scope — the scd12 failure mode',
      );
    });

    test('G-SCE46-3: the target-less package with a user relaxer analyses '
        'clean [2026-09-18] (PASS)', () async {
      // The emitted file now takes a path it never took before: imports and a
      // registration body with zero wrapper classes above them. Analysing it
      // is what distinguishes "emitted something" from "emitted something
      // that compiles".
      final fatal = fatalDiagnostics(await analyzeDirectory(withRelaxer.path));
      expect(fatal, isEmpty, reason: 'Offenders:\n${fatal.join('\n')}');
    }, timeout: const Timeout.factor(10));
  });

  // These two tests are the reason the gate is worth its runtime. They assert
  // the gate DETECTS, by feeding it output that is known-bad. Without them a
  // silently-neutered gate — a package config that stopped resolving, a parse
  // change in the machine format — would keep reporting green forever.
  group('GEN-121-C: the gate detects the defects it exists to catch', () {
    test('G-GEN121-03: a bare-path import is reported as an error [2026-08-03] '
        '(PASS)', () async {
      final broken = pristineSource.replaceFirst(
        RegExp(r"import 'package:zom_analyzegate/model\.dart'( as \$\w+)?;"),
        r"import 'lib/model.dart' as $aux_aux;",
      );
      expect(
        broken,
        isNot(equals(pristineSource)),
        reason:
            'the injection must actually apply — a no-op mutation would '
            'make this test assert nothing',
      );
      gate.writeGenerated(broken);

      final fatal = fatalDiagnostics(await analyzeDirectory(gate.root.path));
      expect(
        fatal.map((d) => d.code),
        contains('URI_DOES_NOT_EXIST'),
        reason:
            'This is the GEN-119 defect exactly: a project-relative path '
            "resolving against the generated file's own directory. The "
            'import-URI property assertions in the GEN-119 suite catch it '
            'too — this pins that the analyze gate independently does.',
      );
    }, timeout: const Timeout.factor(10));

    test('G-GEN121-04: a duplicate map key is reported, proving warnings are '
        'fatal by default [2026-08-03] (PASS)', () async {
      const anchor = "'ZomLevelExtension@ZomLevel':";
      final at = pristineSource.indexOf(anchor);
      expect(
        at,
        isNot(-1),
        reason: 'fixture must emit the extension source URI map',
      );
      final broken =
          '${pristineSource.substring(0, at)}'
          "'ZomLevelExtension@ZomLevel': "
          "'package:zom_analyzegate/level_part.dart',\n      "
          '${pristineSource.substring(at)}';
      gate.writeGenerated(broken);

      final all = await analyzeDirectory(gate.root.path);
      final fatal = fatalDiagnostics(all);
      expect(
        fatal.map((d) => d.code),
        contains('EQUAL_KEYS_IN_MAP'),
        reason:
            'This is the GEN-120 defect, and the analyzer classes it as a '
            'WARNING rather than an error. If the gate ever stops failing '
            'on unallowlisted warnings it goes blind to the exact defect '
            'class that motivated it. All diagnostics:\n${all.join('\n')}',
      );
    }, timeout: const Timeout.factor(10));

    // gen_strict: a consumer's own `dart analyze` reads the generated files
    // under ITS options. Strict modes and lints are its choice for its own
    // code; the generated header silences what only they report
    // (`generatedFileIgnoreLine`), so such a consumer sees nothing in them.
    const strictConsumerOptions =
        'analyzer:\n'
        '  language:\n'
        '    strict-inference: true\n'
        '    strict-raw-types: true\n'
        '  errors:\n'
        '    prefer_single_quotes: warning\n'
        'linter:\n'
        '  rules:\n'
        '    - prefer_single_quotes\n';

    Future<List<Diagnostic>> analyseAsStrictConsumer() async {
      final options = File(p.join(gate.root.path, 'analysis_options.yaml'))
        ..writeAsStringSync(strictConsumerOptions);
      try {
        final generated = File(gate.generatedFilePath).resolveSymbolicLinksSync();
        return (await analyzeDirectory(gate.root.path))
            .where((d) => File(d.file).resolveSymbolicLinksSync() == generated)
            .toList();
      } finally {
        options.deleteSync();
      }
    }

    test('G-GEN121-07: a consumer with strict-inference, strict-raw-types and '
        'a lint raised to warning sees nothing in the generated file '
        '[2026-12-22] (PASS)', () async {
      final diagnostics = await analyseAsStrictConsumer();
      expect(diagnostics, isEmpty, reason: diagnostics.join('\n'));
    }, timeout: const Timeout.factor(10));

    test('G-GEN121-08: without the generated ignore line the same consumer '
        'sees the strict findings [2026-12-22] (PASS)', () async {
      // Anti-vacuity for G-GEN121-07: the fixture really emits what the
      // strict modes and the lint report.
      expect(gate.readGenerated(), contains(generatedFileIgnoreLine));
      gate.writeGenerated(
        gate.readGenerated().replaceFirst(generatedFileIgnoreLine, ''),
      );
      final codes = (await analyseAsStrictConsumer()).map((d) => d.code).toSet();
      expect(codes, contains('STRICT_RAW_TYPE'), reason: '$codes');
    }, timeout: const Timeout.factor(10));

    test('G-GEN121-09: a double-quoted default is written single-quoted '
        '[2026-12-22] (PASS)', () {
      final source = gate.readGenerated();
      expect(source, contains("'prefix', '')"));
      expect(source, isNot(contains('""')));
    });
  });
}
