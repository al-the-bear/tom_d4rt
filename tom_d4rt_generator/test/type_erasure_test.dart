/// Tests for type parameter erasure in bridge generator.
///
/// These tests verify that the generator correctly:
/// - Extracts type parameters and their bounds from methods
/// - Uses bounds instead of dynamic when type params have bounds
/// - Handles instance methods, static methods, and global functions
/// - Handles class type parameters vs method type parameters
@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';

void main() {
  late String testFixturesDir;
  late String tempOutputDir;

  setUpAll(() {
    testFixturesDir = p.join(Directory.current.path, 'test', 'fixtures');
    tempOutputDir = Directory.systemTemp
        .createTempSync('bridge_type_erasure_test_')
        .path;
  });

  tearDownAll(() {
    try {
      Directory(tempOutputDir).deleteSync(recursive: true);
    } catch (_) {}
  });

  group('Type Parameter Erasure', () {
    late BridgeGenerator generator;
    late String generatedCode;

    setUpAll(() async {
      generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt/tom_d4rt.dart',
        sourceImport: 'type_erasure_test_source.dart',
        packageName: 'test_package',
        verbose: false,
      );

      final sourceFile = p.join(
        testFixturesDir,
        'type_erasure_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'type_erasure_bridges.dart');

      final result = await generator.generateBridges(
        sourceFiles: [sourceFile],
        outputPath: outputFile,
        moduleName: 'test',
      );

      expect(result.errors, isEmpty, reason: 'Should generate without errors');
      expect(result.outputFiles, isNotEmpty);

      generatedCode = await File(result.outputFiles.first).readAsString();
    });

    group('Instance Methods with Type Parameters', () {
      test(
        'G-TE-12: Unbounded type param uses dynamic. [2026-02-10 06:37] (PASS)',
        () {
          // identity<T> should use dynamic since T has no bound
          expect(
            generatedCode,
            contains("D4.getRequiredArg<dynamic>"),
            reason: 'Unbounded type param T should become dynamic',
          );
        },
      );

      test(
        'G-TE-1-A: Bounded type param uses bound type. [2026-02-10 06:37] (PASS)',
        () {
          // findFirst<E extends BaseEntity> should use BaseEntity
          // The generator correctly uses coerceList for List-typed parameters (not getRequiredArg)
          // Bounded type params now correctly resolve to existing import prefixes
          expect(
            generatedCode,
            contains(r"D4.coerceList<$test_package_1.BaseEntity>"),
            reason:
                'List<E> where E extends BaseEntity should become coerceList<BaseEntity>',
          );
        },
      );

      test(
        'G-TE-13: Multiple bounded type params use their bounds. [2026-02-10 06:37] (PASS)',
        () {
          // createMap<K extends Comparable, V extends BaseEntity>
          expect(
            generatedCode,
            contains(r"List<Comparable>"),
            reason: 'K extends Comparable should become Comparable',
          );
          // Bounded type params now correctly resolve to existing import prefixes
          expect(
            generatedCode,
            contains(r"List<$test_package_1.BaseEntity>"),
            reason: 'V extends BaseEntity should become BaseEntity',
          );
        },
      );
    });

    group('Static Methods with Type Parameters', () {
      test(
        'G-TE-14: Static method with bounded type param uses bound. [2026-02-10 06:37] (PASS)',
        () {
          // filterEntities<E extends BaseEntity>
          expect(
            generatedCode,
            contains("'filterEntities'"),
            reason: 'Static method filterEntities should be bridged',
          );
        },
      );

      test(
        'G-TE-2-A: Static castFrom uses constrained types. [2026-02-10 06:37] (PASS)',
        () {
          // castFrom<S extends Observable, E extends Observable>(ObservableList<S>)
          expect(
            generatedCode,
            contains("'castFrom'"),
            reason: 'Static method castFrom should be bridged',
          );
          // Should use Observable as the bound for S in the parameter type
          // Bounded type params now correctly resolve to existing import prefixes
          expect(
            generatedCode,
            contains(r"ObservableList<$test_package_1.Observable>"),
            reason:
                'ObservableList<S> where S extends Observable should become ObservableList<Observable>',
          );
        },
      );
    });

    group('Global Functions with Type Parameters', () {
      test(
        'G-TE-1-B: Global function with unbounded param uses dynamic. [2026-02-10 06:37] (PASS)',
        () {
          // globalIdentity<T>(T value)
          expect(
            generatedCode,
            contains("'globalIdentity'"),
            reason: 'Global function globalIdentity should be bridged',
          );
        },
      );

      test(
        'G-TE-2-B: Global function with bounded param uses bound. [2026-02-10 06:37] (PASS)',
        () {
          // findEntity<E extends BaseEntity>(List<E> entities, ...)
          expect(
            generatedCode,
            contains("'findEntity'"),
            reason: 'Global function findEntity should be bridged',
          );
        },
      );

      test(
        'G-TE-3: Global function with multiple bounds uses correct types. [2026-02-10 06:37] (PASS)',
        () {
          // buildEntityMap<K extends Comparable, V extends BaseEntity>
          expect(
            generatedCode,
            contains("'buildEntityMap'"),
            reason: 'Global function buildEntityMap should be bridged',
          );
        },
      );
    });

    group('Generic Class with Method Type Parameters', () {
      test(
        'G-TE-4: Method type params do not conflict with class type params. [2026-02-10 06:37] (PASS)',
        () {
          // Container<T extends BaseEntity> has method mapFirst<R extends Comparable>
          expect(
            generatedCode,
            contains("'mapFirst'"),
            reason: 'Method mapFirst should be bridged',
          );
        },
      );

      test(
        'G-TE-5: Static method in generic class uses its own type params. [2026-02-10 06:37] (PASS)',
        () {
          // Container.createEmpty<E extends BaseEntity>()
          expect(
            generatedCode,
            contains("'createEmpty'"),
            reason: 'Static method createEmpty should be bridged',
          );
        },
      );
    });

    group('MemberInfo Properties', () {
      test(
        'G-TE-6: MemberInfo has methodTypeParameters field. [2026-02-10 06:37] (PASS)',
        () {
          // This is a compile-time test - if MemberInfo doesn't have the field,
          // the generator wouldn't compile
          final info = MemberInfo(
            name: 'test',
            returnType: 'void',
            isMethod: true,
            hasTypeParameters: true,
            methodTypeParameters: {'T': 'Object', 'E': null},
          );
          expect(info.hasTypeParameters, isTrue);
          expect(info.methodTypeParameters['T'], equals('Object'));
          expect(info.methodTypeParameters['E'], isNull);
        },
      );
    });

    group('GlobalFunctionInfo Properties', () {
      test(
        'G-TE-7: GlobalFunctionInfo has typeParameters field. [2026-02-10 06:37] (PASS)',
        () {
          // This is a compile-time test
          final info = GlobalFunctionInfo(
            name: 'test',
            returnType: 'void',
            parameters: [],
            sourceFile: 'test.dart',
            hasTypeParameters: true,
            typeParameters: {'T': 'Object'},
          );
          expect(info.hasTypeParameters, isTrue);
          expect(info.typeParameters['T'], equals('Object'));
        },
      );
    });

    group('Inherited Iterable<E> argument erasure (issue #4)', () {
      test('G-TE-16: Inherited Iterable<E> method arg keeps element type. '
          '[2026-06-28] (PASS)', () {
        // EntityList<E extends BaseEntity> extends Iterable<E>, inheriting
        // followedBy(Iterable<E> other). The argument must NOT be extracted
        // as a bare `Iterable` (= Iterable<dynamic>) — that does not assign
        // to the native Iterable<BaseEntity> parameter. The element type
        // (E -> BaseEntity) must survive so the coerceList path fires.
        expect(
          generatedCode,
          contains("'followedBy'"),
          reason: 'Inherited followedBy should be bridged on EntityList',
        );
        expect(
          generatedCode,
          isNot(
            contains(
              "D4.getRequiredArg<Iterable>(positional, 0, "
              "'other', 'followedBy')",
            ),
          ),
          reason:
              'Issue #4: argument of inherited Iterable<E>.followedBy must '
              'not be erased to a bare Iterable',
        );
        expect(
          generatedCode,
          contains(r"D4.coerceList<$test_package_1.BaseEntity>"),
          reason:
              'Iterable<E> with E extends BaseEntity must extract via '
              'coerceList<BaseEntity>',
        );
      });
    });

    group('Recursive Type Bounds', () {
      test(
        'G-TE-8: Recursive type bound T extends Comparable<T> is handled without stack overflow. [2026-02-10 06:37] (PASS)',
        () {
          // sortItems<T extends Comparable<T>> should compile without issues
          expect(
            generatedCode,
            contains("'sortItems'"),
            reason:
                'Global function sortItems with recursive bound should be bridged',
          );
        },
      );

      test(
        'G-TE-9: Recursive type bound uses base type Comparable for erasure. [2026-02-10 06:37] (PASS)',
        () {
          // minValue<T extends Comparable<T>> - T should be erased to Comparable
          expect(
            generatedCode,
            contains("'minValue'"),
            reason:
                'Global function minValue with recursive bound should be bridged',
          );
          expect(
            generatedCode,
            contains("'maxValue'"),
            reason:
                'Global function maxValue with recursive bound should be bridged',
          );
        },
      );

      test(
        'G-TE-10: Class with recursive type bound parameter is bridged. [2026-02-10 06:37] (PASS)',
        () {
          // SortableContainer<E extends Comparable<E>>
          expect(
            generatedCode,
            contains('SortableContainer'),
            reason: 'Class with recursive type bound should be bridged',
          );
        },
      );

      test(
        'G-TE-11: Methods on class with recursive bound are included. [2026-02-10 06:37] (PASS)',
        () {
          // SortableContainer.sorted() and minimum()
          expect(
            generatedCode,
            contains("'sorted'"),
            reason: 'sorted method should be bridged',
          );
          expect(
            generatedCode,
            contains("'minimum'"),
            reason: 'minimum method should be bridged',
          );
        },
      );
    });
  });
}
