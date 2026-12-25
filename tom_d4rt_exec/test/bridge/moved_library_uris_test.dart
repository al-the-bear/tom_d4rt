/// Flutter 3.50 moved the Material and Cupertino libraries into
/// `package:material_ui` and `package:cupertino_ui`. A script that still
/// imports `package:flutter/material.dart` or `package:flutter/cupertino.dart`
/// loads the library that replaced it, when no bridge declares the old URI,
/// with one warning per script naming both URIs.
///
/// Asserted from a SCRIPT, as `scd5a_script_level_ambiguity_test.dart` does:
/// bridges are registered on a `D4rt` under the NEW URI and the script imports
/// the OLD one.
library;

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

class _MaterialProbe {}

class _CupertinoProbe {}

class _OldMaterialProbe {}

void main() {
  const oldMaterial = 'package:flutter/material.dart';
  const newMaterial = 'package:material_ui/material_ui.dart';
  const oldCupertino = 'package:flutter/cupertino.dart';
  const newCupertino = 'package:cupertino_ui/cupertino_ui.dart';

  /// A bridged class whose static `origin()` names which declaration it is.
  BridgedClass declaring(String name, Type nativeType, String origin) =>
      BridgedClass(
        nativeType: nativeType,
        name: name,
        staticMethods: {
          'origin': (visitor, positional, named, typeArgs) => origin,
        },
      );

  /// An interpreter with `Probe` bridged in the new Material library and
  /// `CupertinoProbe` in the new Cupertino library; [warnings] collects what
  /// it warns.
  D4rt interpreter(List<String> warnings) => D4rt()
    ..onWarning = warnings.add
    ..registerBridgedClass(
      declaring('Probe', _MaterialProbe, 'material_ui'),
      newMaterial,
      sourceUri: newMaterial,
    )
    ..registerBridgedClass(
      declaring('CupertinoProbe', _CupertinoProbe, 'cupertino_ui'),
      newCupertino,
      sourceUri: newCupertino,
    );

  group('Moved Material / Cupertino URIs', () {
    test('MOVED-1: the old Material URI loads package:material_ui, with one '
        'warning naming both URIs [2026-12-25]', () {
      final warnings = <String>[];
      expect(
        interpreter(warnings).execute(
          source: "import '$oldMaterial';\nString main() => Probe.origin();",
        ),
        'material_ui',
      );
      expect(warnings, hasLength(1));
      expect(warnings.single, contains("'$oldMaterial'"));
      expect(warnings.single, contains("'$newMaterial'"));
      expect(warnings.single, contains('deprecated'));
    });

    test('MOVED-2: the old Cupertino URI loads package:cupertino_ui '
        '[2026-12-25]', () {
      final warnings = <String>[];
      expect(
        interpreter(warnings).execute(
          source:
              "import '$oldCupertino';\n"
              'String main() => CupertinoProbe.origin();',
        ),
        'cupertino_ui',
      );
      expect(warnings.single, contains("'$newCupertino'"));
    });

    test('MOVED-3: a prefixed import of the old URI binds the new library; '
        'two imports of it warn once [2026-12-25]', () {
      final warnings = <String>[];
      expect(
        interpreter(warnings).execute(
          source:
              "import '$oldMaterial';\n"
              "import '$oldMaterial' as m;\n"
              "String main() => '\${Probe.origin()} \${m.Probe.origin()}';",
        ),
        'material_ui material_ui',
      );
      expect(warnings, hasLength(1));
    });

    test('MOVED-4: a module the script imports may import the old URI too; '
        'the warning stays one per script [2026-12-25]', () {
      final warnings = <String>[];
      expect(
        interpreter(warnings).execute(
          source:
              "import 'package:app/widgets.dart';\n"
              "import '$oldMaterial';\n"
              "String main() => '\${probe()} \${Probe.origin()}';",
          sources: {
            'package:app/widgets.dart':
                "import '$oldMaterial';\n"
                'String probe() => Probe.origin();',
          },
        ),
        'material_ui material_ui',
      );
      expect(warnings, hasLength(1));
    });

    test('MOVED-5: a bridge that declares the old URI is used as it is, '
        'without a warning [2026-12-25]', () {
      final warnings = <String>[];
      final d4rt = interpreter(warnings)
        ..registerBridgedClass(
          declaring('Probe', _OldMaterialProbe, 'flutter'),
          oldMaterial,
          sourceUri: oldMaterial,
        );
      expect(
        d4rt.execute(
          source: "import '$oldMaterial';\nString main() => Probe.origin();",
        ),
        'flutter',
      );
      expect(warnings, isEmpty);
    });

    test('MOVED-6: without a bridge at the new URI the old one is not '
        'redirected [2026-12-25]', () {
      final warnings = <String>[];
      final d4rt = D4rt()..onWarning = warnings.add;
      expect(
        () => d4rt.execute(
          source: "import '$oldMaterial';\nString main() => 'x';",
        ),
        throwsA(
          isA<Object>().having(
            (e) => e.toString(),
            'toString',
            contains('flutter/material.dart'),
          ),
        ),
      );
      expect(warnings, isEmpty);
    });
  });
}
