/// Tests for bridge generator global function and variable handling.
///
/// These tests verify that the generator correctly:
/// - Detects global functions from source files
/// - Detects global variables (const, final, mutable)
/// - Generates globalFunctionNames and globalVariableNames lists
/// - Handles various parameter patterns

@Tags(['generation'])
library;

import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';
import 'package:tom_d4rt_generator/tom_d4rt_generator.dart';
import 'support/generated_code.dart';

void main() {
  late String testFixturesDir;
  late String tempOutputDir;

  setUpAll(() {
    testFixturesDir = p.join(
      Directory.current.path,
      'test',
      'generator_tests',
      'fixtures',
    );
    tempOutputDir = Directory.systemTemp
        .createTempSync('bridge_global_test_')
        .path;
  });

  tearDownAll(() {
    try {
      Directory(tempOutputDir).deleteSync(recursive: true);
    } catch (_) {}
  });

  group('Global Function Detection', () {
    late String generatedCode;
    late BridgeGeneratorResult result;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt_exec/tom_d4rt.dart',
        d4rtImport: 'package:tom_d4rt_exec/d4rt.dart',
        sourceImport: 'global_test_source.dart',
        packageName: 'test_package',
        verbose: false,
      );

      // Need to include a class source for the generator to produce output
      // The global functions/variables are included alongside classes
      final classSourceFile = p.join(testFixturesDir, 'class_test_source.dart');
      final globalSourceFile = p.join(
        testFixturesDir,
        'global_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'global_bridges_test.dart');

      result = await generator.generateBridges(
        sourceFiles: [classSourceFile, globalSourceFile],
        outputPath: outputFile,
        moduleName: 'test',
      );

      expect(result.errors, isEmpty, reason: 'Should generate without errors');
      expect(
        result.outputFiles,
        isNotEmpty,
        reason: 'Generator should produce output files',
      );

      generatedCode = await readGeneratedCode(result.outputFiles.first);
    });

    group('Simple Functions', () {
      test(
        'G-GB-29: Detects void function with no parameters. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'resetState'"));
        },
      );

      test(
        'G-GB-30: Detects function returning value. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'getRequestCount'"));
        },
      );

      test(
        'G-GB-31: Detects function with single parameter. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'greet'"));
        },
      );

      test(
        'G-GB-32: Detects function with multiple parameters. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'add'"));
        },
      );

      test(
        'G-GB-33: Detects function returning boolean. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'isValidName'"));
        },
      );
    });

    group('Functions with Optional Parameters', () {
      test(
        'G-GB-34: Detects function with optional positional parameter. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'formatMessage'"));
        },
      );

      test(
        'G-GB-35: Detects function with optional parameters and defaults. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'buildUrl'"));
        },
      );

      test(
        'G-GB-36: Detects function with named parameters. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'formatRecord'"));
        },
      );

      test(
        'G-GB-37: Detects function with mixed parameters. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'createEntry'"));
        },
      );
    });

    group('Functions with Complex Types', () {
      test(
        'G-GB-1-B: Detects function returning list. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'range'"));
        },
      );

      test(
        'G-GB-2-B: Detects function taking list parameter. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'sumList'"));
        },
      );

      test(
        'G-GB-3-B: Detects function returning map. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'createConfig'"));
        },
      );

      test(
        'G-GB-4-B: Detects function with nullable return. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'findMatch'"));
        },
      );
    });

    group('Async Functions', () {
      test('G-GB-5-B: Detects async function. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'fetchData'"));
      });

      test(
        'G-GB-6-B: Detects async function with parameters. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'computeAsync'"));
        },
      );
    });

    group('Private Functions', () {
      test('G-GB-7-B: Skips private functions. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, isNot(contains("'_internalHelper'")));
        expect(generatedCode, isNot(contains("'_calculateInternal'")));
      });
    });

    group('Error Handling Functions', () {
      test(
        'G-GB-8-A: Detects function that may throw. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'divideStrict'"));
        },
      );

      test(
        'G-GB-9-B: Detects function with try-catch. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'divideSafe'"));
        },
      );
    });
  });

  group('Global Variable Detection', () {
    late String generatedCode;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt_exec/tom_d4rt.dart',
        d4rtImport: 'package:tom_d4rt_exec/d4rt.dart',
        sourceImport: 'global_test_source.dart',
        packageName: 'test_package',
      );

      // Include class source to ensure output is generated
      final classSourceFile = p.join(testFixturesDir, 'class_test_source.dart');
      final globalSourceFile = p.join(
        testFixturesDir,
        'global_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'global_vars_test.dart');

      await generator.generateBridges(
        sourceFiles: [classSourceFile, globalSourceFile],
        outputPath: outputFile,
        moduleName: 'globals',
      );

      generatedCode = await readGeneratedCode(outputFile);
    });

    group('Constants', () {
      test('G-GB-10-A: Detects string constant. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'appName'"));
      });

      test('G-GB-11-A: Detects int constant. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'maxRetries'"));
      });

      test('G-GB-12-A: Detects double constant. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'defaultTimeout'"));
      });

      test('G-GB-13: Detects bool constant. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'debugMode'"));
      });
    });

    group('Final Variables', () {
      test('G-GB-14: Detects final string. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'version'"));
      });

      test('G-GB-15: Detects final list. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'supportedFormats'"));
      });

      test('G-GB-16: Detects final map. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'errorCodes'"));
      });
    });

    group('Mutable Variables', () {
      test('G-GB-17: Detects mutable int. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'requestCount'"));
      });

      test('G-GB-18: Detects mutable string. [2026-02-10 06:37] (PASS)', () {
        expect(generatedCode, contains("'lastError'"));
      });

      test(
        'G-GB-19: Detects nullable mutable variable. [2026-02-10 06:37] (PASS)',
        () {
          expect(generatedCode, contains("'lastRunTime'"));
        },
      );
    });
  });

  group('Global Bridge Structure', () {
    late String generatedCode;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt_exec/tom_d4rt.dart',
        d4rtImport: 'package:tom_d4rt_exec/d4rt.dart',
        sourceImport: 'global_test_source.dart',
        packageName: 'test_package',
      );

      // Include class source to ensure output is generated
      final classSourceFile = p.join(testFixturesDir, 'class_test_source.dart');
      final globalSourceFile = p.join(
        testFixturesDir,
        'global_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'global_struct_test.dart');

      await generator.generateBridges(
        sourceFiles: [classSourceFile, globalSourceFile],
        outputPath: outputFile,
        moduleName: 'test',
      );

      generatedCode = await readGeneratedCode(outputFile);
    });

    test(
      'G-GB-1-A: Generates globalFunctions map. [2026-02-10 06:37] (PASS)',
      () {
        expect(
          generatedCode,
          contains('static Map<String, NativeFunctionImpl> globalFunctions()'),
        );
      },
    );

    test(
      'G-GB-2-A: Generates registerGlobalVariables method. [2026-02-10 06:37] (PASS)',
      () {
        expect(
          generatedCode,
          // The generator adds named parameters after these two
          // (`onlyOwnPackage`, `include`, generator 1.66.0) and the
          // formatter may wrap the line, so the two are matched.
          matches(
            RegExp(
              r'static void registerGlobalVariables\(\s*D4rt interpreter,\s*String importPath\b',
            ),
          ),
        );
      },
    );

    test(
      'G-GB-3-A: Generates registerBridges entry point. [2026-02-10 06:37] (PASS)',
      () {
        expect(
          generatedCode,
          // The generator adds named parameters after these two
          // (`onlyOwnPackage`, `include`, generator 1.66.0) and the
          // formatter may wrap the line, so the two are matched.
          matches(
            RegExp(
              r'static void registerBridges\(\s*D4rt interpreter,\s*String importPath\b',
            ),
          ),
        );
      },
    );
  });

  group('Function Signature Verification', () {
    late String generatedCode;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt_exec/tom_d4rt.dart',
        d4rtImport: 'package:tom_d4rt_exec/d4rt.dart',
        sourceImport: 'global_test_source.dart',
        packageName: 'test_package',
      );

      // Include class source to ensure output is generated
      final classSourceFile = p.join(testFixturesDir, 'class_test_source.dart');
      final globalSourceFile = p.join(
        testFixturesDir,
        'global_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'func_sig_test.dart');

      await generator.generateBridges(
        sourceFiles: [classSourceFile, globalSourceFile],
        outputPath: outputFile,
        moduleName: 'funcs',
      );

      generatedCode = await readGeneratedCode(outputFile);
    });

    test(
      'G-GB-20: Function names are in globalFunctionNames list. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, contains("'greet'"));
        expect(generatedCode, contains("'add'"));
        expect(generatedCode, contains("'resetState'"));
      },
    );

    test(
      'G-GB-21: Async functions are included. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, contains("'fetchData'"));
        expect(generatedCode, contains("'computeAsync'"));
      },
    );

    test(
      'G-GB-22: Functions with named params are included. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, contains("'formatRecord'"));
        expect(generatedCode, contains("'createEntry'"));
      },
    );

    test(
      'G-GB-23: Private functions are excluded. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, isNot(contains("'_internalHelper'")));
        expect(generatedCode, isNot(contains("'_calculateInternal'")));
      },
    );
  });

  group('Variable Signature Verification', () {
    late String generatedCode;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt_exec/tom_d4rt.dart',
        d4rtImport: 'package:tom_d4rt_exec/d4rt.dart',
        sourceImport: 'global_test_source.dart',
        packageName: 'test_package',
      );

      // Include class source to ensure output is generated
      final classSourceFile = p.join(testFixturesDir, 'class_test_source.dart');
      final globalSourceFile = p.join(
        testFixturesDir,
        'global_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'var_sig_test.dart');

      await generator.generateBridges(
        sourceFiles: [classSourceFile, globalSourceFile],
        outputPath: outputFile,
        moduleName: 'vars',
      );

      generatedCode = await readGeneratedCode(outputFile);
    });

    test(
      'G-GB-24: Constant names are in globalVariableNames list. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, contains("'appName'"));
        expect(generatedCode, contains("'maxRetries'"));
        expect(generatedCode, contains("'debugMode'"));
      },
    );

    test(
      'G-GB-25: Final variables are included. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, contains("'version'"));
        expect(generatedCode, contains("'supportedFormats'"));
      },
    );

    test(
      'G-GB-26: Mutable variables are included. [2026-02-10 06:37] (PASS)',
      () {
        expect(generatedCode, contains("'requestCount'"));
        expect(generatedCode, contains("'lastError'"));
      },
    );

    test(
      'G-GB-4-A: registerGlobalVariables registers variables. [2026-02-10 06:37] (PASS)',
      () {
        // The registerGlobalVariables method should contain variable registrations
        expect(generatedCode, contains('registerGlobalVariables'));
      },
    );
  });

  group('Global Getter vs Variable Registration', () {
    late String generatedCode;

    setUpAll(() async {
      final generator = BridgeGenerator(
        workspacePath: testFixturesDir,
        skipPrivate: true,
        helpersImport: 'package:tom_d4rt_exec/tom_d4rt.dart',
        d4rtImport: 'package:tom_d4rt_exec/d4rt.dart',
        sourceImport: 'global_test_source.dart',
        packageName: 'test_package',
      );

      final classSourceFile = p.join(testFixturesDir, 'class_test_source.dart');
      final globalSourceFile = p.join(
        testFixturesDir,
        'global_test_source.dart',
      );
      final outputFile = p.join(tempOutputDir, 'getter_vs_var_test.dart');

      await generator.generateBridges(
        sourceFiles: [classSourceFile, globalSourceFile],
        outputPath: outputFile,
        moduleName: 'getters',
      );

      generatedCode = await readGeneratedCode(outputFile);
    });

    group('Regular Variables use registerGlobalVariable', () {
      test(
        'G-GB-5-A: Const vars use registerGlobalVariable. [2026-02-10 06:37] (PASS)',
        () {
          // Variable values are prefixed with $<pkgname>_<N> since source imports use direct import aliases
          // registerGlobalVariable now includes importPath and sourceUri parameters
          // globals come from global_test_source.dart which is the 2nd import → $test_package_2
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('appName', $test_package_2.appName, importPath",
            ),
          );
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('maxRetries', $test_package_2.maxRetries, importPath",
            ),
          );
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('debugMode', $test_package_2.debugMode, importPath",
            ),
          );
        },
      );

      test(
        'G-GB-6-A: Final vars use registerGlobalVariable. [2026-02-10 06:37] (PASS)',
        () {
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('version', $test_package_2.version, importPath",
            ),
          );
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('supportedFormats', $test_package_2.supportedFormats, importPath",
            ),
          );
        },
      );

      test(
        'G-GB-7-A: Mutable vars use registerGlobalVariable. [2026-02-10 06:37] (PASS)',
        () {
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('requestCount', $test_package_2.requestCount, importPath",
            ),
          );
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalVariable('lastError', $test_package_2.lastError, importPath",
            ),
          );
        },
      );
    });

    group('Top-level Getters use registerGlobalGetter', () {
      test(
        'G-GB-8-B: Getter singleton uses registerGlobalGetter. [2026-02-10 06:37] (PASS)',
        () {
          // Getter values are prefixed with $<pkgname>_<N> since source imports use direct import aliases
          // registerGlobalGetter now includes importPath and sourceUri parameters
          // getters come from global_test_source.dart which is the 2nd import → $test_package_2
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalGetter('globalService', () => $test_package_2.globalService, importPath",
            ),
          );
        },
      );

      test(
        'G-GB-9-A: Getter computed uses registerGlobalGetter. [2026-02-10 06:37] (PASS)',
        () {
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalGetter('currentTime', () => $test_package_2.currentTime, importPath",
            ),
          );
        },
      );

      test(
        'G-GB-10-B: Nullable getter uses registerGlobalGetter. [2026-02-10 06:37] (PASS)',
        () {
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalGetter('lastLogMessage', () => $test_package_2.lastLogMessage, importPath",
            ),
          );
        },
      );

      test(
        'G-GB-11-B: Mutable state getter registerGlobalGetter. [2026-02-10 06:37] (PASS)',
        () {
          expect(
            generatedCode,
            contains(
              r"interpreter.registerGlobalGetter('doubleRequestCount', () => $test_package_2.doubleRequestCount, importPath",
            ),
          );
        },
      );
    });

    group('Getter vs Variable Separation', () {
      test(
        'G-GB-12-B: RegisterGlobalVariables contains both. [2026-02-10 06:37] (PASS)',
        () {
          expect(
            generatedCode,
            matches(
              RegExp(
                r'static void registerGlobalVariables\(\s*D4rt interpreter,\s*String importPath\b',
              ),
            ),
          );
        },
      );

      test(
        'G-GB-27: Getters are NOT registered with registerGlobalVariable. [2026-02-10 06:37] (PASS)',
        () {
          // These should NOT be registered as regular variables
          expect(
            generatedCode,
            isNot(
              contains("interpreter.registerGlobalVariable('globalService'"),
            ),
          );
          expect(
            generatedCode,
            isNot(contains("interpreter.registerGlobalVariable('currentTime'")),
          );
          expect(
            generatedCode,
            isNot(
              contains(
                "interpreter.registerGlobalVariable('doubleRequestCount'",
              ),
            ),
          );
        },
      );

      test(
        'G-GB-28: Regular variables are NOT registered with registerGlobalGetter. [2026-02-10 06:37] (PASS)',
        () {
          // These should NOT be registered as getters
          expect(
            generatedCode,
            isNot(contains("interpreter.registerGlobalGetter('appName'")),
          );
          expect(
            generatedCode,
            isNot(contains("interpreter.registerGlobalGetter('version'")),
          );
          expect(
            generatedCode,
            isNot(contains("interpreter.registerGlobalGetter('requestCount'")),
          );
        },
      );
    });
  });
}
