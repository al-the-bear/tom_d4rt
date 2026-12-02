// ghissues83 (GitHub #25) - a `$` in a bridged name is escaped in every
// string literal the generator writes it into.
//
// A Freezed v3 union gives its classes a private `_$X` mixin. The generator
// wrote supertype names into `classSupertypes()` unescaped, so the table read
// `'Child': ['_$Base']`, which Dart reads as an interpolation of `Base`: the
// generated file did not analyze (`Undefined name 'Base'`) and
// `d4rtgen --verify-output` failed for every package with a Freezed union.
// `classAliases()` wrote both sides the same way, and so did the tables of
// global function, variable, enum and extension names. Every one now goes
// through `_escapeString`, which leaves a name without `$`, `'` or `\` as it
// was, so existing bridges are byte-identical.
@Tags(['generation'])
library;

import 'package:test/test.dart';
import 'package:tom_d4rt_generator/testing.dart';

const _sources = {
  'lib/src/models.dart': r'''
mixin _$Base {
  String get label => 'base';
}

class Child with _$Base {
  Child(this.value);
  final int value;
}

typedef $ChildAlias = Child;

int $twice(int x) => x * 2;

int $counter = 0;

enum $Mode { a, b }

extension $ChildLabel on Child {
  String get shout => label.toUpperCase();
}
''',
};

void main() {
  group('ghissues83: `\$` in bridged names', () {
    late String code;

    setUpAll(() async {
      final result = await runGenerationTest(
        issueId: 'GHI83',
        sourceFiles: _sources,
        barrelContent: "export 'src/models.dart';",
      );
      expect(
        result.generationSucceeded,
        isTrue,
        reason: result.generationErrors.join('\n'),
      );
      code = result.generatedCode!;
    });

    test('GHI83-1: the issue - a private `_\$X` supertype is kept and escaped '
        'in classSupertypes() [2026-12-02]', () {
      expect(code, contains(r"'Child': ['_\$Base']"));
      expect(code, isNot(contains(r"'_$Base'")));
    });

    test('GHI83-2: both sides of classAliases() are escaped [2026-12-02]', () {
      expect(code, contains(r"'\$ChildAlias': 'Child'"));
      expect(code, isNot(contains(r"'$ChildAlias'")));
    });

    test('GHI83-3: global function, variable, enum and extension names are '
        'escaped in every table [2026-12-02]', () {
      for (final name in [r'$twice', r'$counter', r'$Mode', r'$ChildLabel']) {
        final escaped = name.replaceFirst(r'$', r'\$');
        expect(code, contains("'$escaped'"), reason: name);
        expect(code, isNot(contains("'$name'")), reason: name);
      }
    });
  });
}
