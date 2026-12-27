// genopts1: `generateBridges` (the d4rtgen CLI path) honours
// `yieldVoidCallbacks`, `generateDeprecatedElements` and `deprecatedAllowlist`.
//
// It built one BridgeGenerator per module without setting the three, so only
// the build_runner path (PerPackageBridgeOrchestrator) and the relaxer file
// honoured them: both Flutter twins set `yieldVoidCallbacks: true`, yet their
// module bridges held no yield wrapper. `generateBridges` now forwards them as
// the orchestrator does: the deprecated options per module, the yield
// globally.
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

const _package = 'zom_genopts';

const _library = r'''
class Button {
  Button({this.onPressed});
  final void Function()? onPressed;
  void press() => onPressed?.call();
}

void runCallback(void Function() callback) => callback();

@Deprecated('use NewThing')
class OldThing {
  int get n => 1;
}

@Deprecated('use newFn')
int oldFn() => 1;

int newFn() => 2;
''';

const _yieldWrapper = 'await Future<void>.value()';

/// Generates the fixture into a fresh package and returns the module bridge,
/// whitespace collapsed.
Future<String> _generate(
  Directory root, {
  bool yieldVoidCallbacks = false,
  bool stableCallbackWrappers = false,
  bool generateDeprecatedElements = false,
  List<String> deprecatedAllowlist = const [],
}) async {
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
      yieldVoidCallbacks: yieldVoidCallbacks,
      stableCallbackWrappers: stableCallbackWrappers,
      modules: [
        ModuleConfig(
          name: 'all',
          barrelFiles: ['lib/$_package.dart'],
          outputPath: 'lib/src/bridges/all_bridges.b.dart',
          barrelImport: 'package:$_package/$_package.dart',
          generateDeprecatedElements: generateDeprecatedElements,
          deprecatedAllowlist: deprecatedAllowlist,
        ),
      ],
    ),
  );
  expect(result.errors, isEmpty);
  return File(
    p.join(root.path, 'lib', 'src', 'bridges', 'all_bridges.b.dart'),
  ).readAsStringSync().replaceAll(RegExp(r'\s+'), ' ');
}

void main() {
  group('genopts1: generateBridges forwards the module options', () {
    final roots = <Directory>[];
    late String plain;
    late String withOptions;
    late String allowlisted;
    late String stable;

    setUpAll(() async {
      Directory root(String prefix) {
        final dir = Directory.systemTemp.createTempSync(prefix);
        roots.add(dir);
        return dir;
      }

      plain = await _generate(root('genopts1_plain_'));
      withOptions = await _generate(
        root('genopts1_on_'),
        yieldVoidCallbacks: true,
        generateDeprecatedElements: true,
      );
      allowlisted = await _generate(
        root('genopts1_allow_'),
        deprecatedAllowlist: const ['oldFn'],
      );
      // Its D4.stableCallback needs tom_d4rt 1.298.0, the floor this package
      // resolves (the synthesised config points at it).
      stable = await _generate(
        root('genopts1_stable_'),
        stableCallbackWrappers: true,
      );
    });

    tearDownAll(() {
      for (final dir in roots) {
        try {
          dir.deleteSync(recursive: true);
        } catch (_) {}
      }
    });

    test('GOPT-1: off by default: no yield wrapper, no deprecated symbol '
        '[2026-12-09]', () {
      expect(plain, isNot(contains(_yieldWrapper)));
      expect(plain, isNot(contains("'OldThing'")));
      expect(plain, isNot(contains("'oldFn'")));
      expect(plain, contains("'newFn'"), reason: 'control');
    });

    test('GOPT-2: yieldVoidCallbacks wraps the void callbacks of the module '
        'bridge [2026-12-09]', () {
      expect(withOptions, contains(_yieldWrapper));
    });

    test('GOPT-3: generateDeprecatedElements bridges the deprecated class and '
        'function [2026-12-09]', () {
      expect(withOptions, contains("'OldThing'"));
      expect(withOptions, contains("'oldFn'"));
    });

    test('GOPT-4: deprecatedAllowlist bridges the listed symbol only '
        '[2026-12-09]', () {
      expect(allowlisted, contains("'oldFn'"));
      expect(allowlisted, isNot(contains("'OldThing'")));
      expect(allowlisted, isNot(contains(_yieldWrapper)));
    });

    test('GOPT-6: stableCallbackWrappers routes the callback wrappers of the '
        'module bridge through D4.stableCallback (GEN-136), off by default '
        '[2026-12-27]', () {
      expect(stable, contains('D4.stableCallback('));
      expect(plain, isNot(contains('D4.stableCallback(')));
      expect(withOptions, isNot(contains('D4.stableCallback(')));
    });

    test('GOPT-5: the bridges with the options on analyze clean, '
        'stableCallbackWrappers included [2026-12-28]', () async {
      for (final root in [roots[1], roots[3]]) {
        final fatal = fatalDiagnostics(await analyzeDirectory(root.path));
        expect(fatal, isEmpty, reason: '${root.path}\n${fatal.join('\n')}');
      }
    }, timeout: const Timeout.factor(8));
  });
}
