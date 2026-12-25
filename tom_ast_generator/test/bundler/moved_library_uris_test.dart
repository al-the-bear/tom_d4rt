/// The bundler accepts Flutter 3.50's moved library URIs: an import of
/// `package:flutter/material.dart` or `package:flutter/cupertino.dart` is
/// kept as a bridged import when the library that replaced it is among the
/// bridged libraries, with one warning per bundle naming both URIs. The
/// runtimes load the new library for it (tom_d4rt and tom_d4rt_ast's
/// `moved_library_uris_test.dart`).
library;

import 'package:test/test.dart';
import 'package:tom_ast_generator/src/bundler/ast_bundler.dart';

void main() {
  const oldMaterial = 'package:flutter/material.dart';
  const newMaterial = 'package:material_ui/material_ui.dart';
  const oldCupertino = 'package:flutter/cupertino.dart';
  const newCupertino = 'package:cupertino_ui/cupertino_ui.dart';

  group('AstBundler: moved library URIs', () {
    test('MOVED-BUNDLE-1: the old URIs are kept as bridged imports when the '
        'new ones are bridged, one warning per URI [2026-12-25]', () async {
      final warnings = <String>[];
      final bundler = AstBundler(
        bridgedLibraries: {newMaterial, newCupertino},
        onWarning: warnings.add,
      );
      final bundle = await bundler.createFromSource('''
import '$oldMaterial';
import '$oldMaterial' as m;
import '$oldCupertino';

void main() {}
''');

      expect(bundle.modules, hasLength(1));
      expect(warnings, hasLength(2));
      expect(warnings[0], contains("'$oldMaterial'"));
      expect(warnings[0], contains("'$newMaterial'"));
      expect(warnings[1], contains("'$newCupertino'"));
    });

    test('MOVED-BUNDLE-2: a bridged old URI is kept as it is, without a '
        'warning [2026-12-25]', () async {
      final warnings = <String>[];
      final bundler = AstBundler(
        bridgedLibraries: {oldMaterial, newMaterial},
        onWarning: warnings.add,
      );
      await bundler.createFromSource("import '$oldMaterial';\nvoid main() {}");
      expect(warnings, isEmpty);
    });

    test('MOVED-BUNDLE-3: without the new URI bridged the old one is an '
        'unbridged import, as before [2026-12-25]', () async {
      final warnings = <String>[];
      final bundler = AstBundler(onWarning: warnings.add);
      await expectLater(
        () =>
            bundler.createFromSource("import '$oldMaterial';\nvoid main() {}"),
        throwsA(
          isA<StateError>().having(
            (e) => e.message,
            'message',
            contains('not bridged'),
          ),
        ),
      );
      expect(warnings, isEmpty);
    });

    test('MOVED-BUNDLE-4: each bundle warns afresh [2026-12-25]', () async {
      final warnings = <String>[];
      final bundler = AstBundler(
        bridgedLibraries: {newMaterial},
        onWarning: warnings.add,
      );
      const source = "import '$oldMaterial';\nvoid main() {}";
      await bundler.createFromSource(source);
      await bundler.createFromSource(source);
      expect(warnings, hasLength(2));
    });
  });
}
