// D4rt Bridge - Generated file, do not edit
// Test runner for tom_dcli_exec
// Generated: 2026-12-05T03:35:34.328100 by tom_d4rt_generator 1.71.0

// ignore_for_file: avoid_print

//
// Usage:
//   dart run bin/d4rtrun.b.dart <script.dart|.d4rt>  Run a D4rt script file
//   dart run bin/d4rtrun.b.dart "<expression>"      Evaluate an expression
//   dart run bin/d4rtrun.b.dart --eval-file <file>  Evaluate file content with eval()
//   dart run bin/d4rtrun.b.dart --init-eval         Validate bridge registrations
//   dart run bin/d4rtrun.b.dart --test <file>       Test script (structured JSON output)
//   dart run bin/d4rtrun.b.dart --test-eval <init> <expr>  Test eval (structured JSON output)

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:tom_d4rt_exec/d4rt.dart';
import 'package:tom_dcli_exec/src/bridges/cli_api_bridges.b.dart'
    as cli_api_bridges;
import 'package:tom_dcli_exec/src/bridges/tom_vscode_scripting_api_bridges.b.dart'
    as tom_vscode_scripting_api_bridges;
import 'package:tom_dcli_exec/src/bridges/dcli_bridges.b.dart' as dcli_bridges;
import 'package:tom_dcli_exec/src/bridges/path_bridges.b.dart' as path_bridges;

/// Init script source that imports all bridged modules.
const String _initSource = '''
import 'package:tom_dcli_exec/tom_d4rt_cli_api.dart';
import 'package:tom_vscode_scripting_api/script_globals.dart';
import 'package:tom_dcli/dcli.dart';
import 'package:path/path.dart';

void main() {}
''';

/// Registers all bridges with the given D4rt interpreter.
void _registerBridges(D4rt d4rt) {
  cli_api_bridges.CliApiBridge.registerBridges(
    d4rt,
    'package:tom_dcli_exec/tom_d4rt_cli_api.dart',
  );
  // Register under sub-package barrels for direct imports
  for (final barrel in cli_api_bridges.CliApiBridge.subPackageBarrels()) {
    cli_api_bridges.CliApiBridge.registerBridges(
      d4rt,
      barrel,
      onlyOwnPackage: true,
    );
  }
  tom_vscode_scripting_api_bridges.TomVscodeScriptingApiBridge.registerBridges(
    d4rt,
    'package:tom_vscode_scripting_api/script_globals.dart',
  );
  // Register under sub-package barrels for direct imports
  for (final barrel
      in tom_vscode_scripting_api_bridges
          .TomVscodeScriptingApiBridge.subPackageBarrels()) {
    tom_vscode_scripting_api_bridges
        .TomVscodeScriptingApiBridge.registerBridges(
      d4rt,
      barrel,
      onlyOwnPackage: true,
    );
  }
  dcli_bridges.DcliBridge.registerBridges(d4rt, 'package:tom_dcli/dcli.dart');
  // Register under sub-package barrels for direct imports
  for (final barrel in dcli_bridges.DcliBridge.subPackageBarrels()) {
    dcli_bridges.DcliBridge.registerBridges(d4rt, barrel, onlyOwnPackage: true);
  }
  path_bridges.PathBridge.registerBridges(d4rt, 'package:path/path.dart');
  // Register under sub-package barrels for direct imports
  for (final barrel in path_bridges.PathBridge.subPackageBarrels()) {
    path_bridges.PathBridge.registerBridges(d4rt, barrel, onlyOwnPackage: true);
  }
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('Usage:');
    stderr.writeln(
      '  dart run bin/d4rtrun.b.dart <script.dart|.d4rt>  Run a D4rt script file',
    );
    stderr.writeln(
      '  dart run bin/d4rtrun.b.dart "<expression>"      Evaluate an expression',
    );
    stderr.writeln(
      '  dart run bin/d4rtrun.b.dart --eval-file <file>  Evaluate file content with eval()',
    );
    stderr.writeln(
      '  dart run bin/d4rtrun.b.dart --init-eval         Validate bridge registrations',
    );
    stderr.writeln(
      '  dart run bin/d4rtrun.b.dart --test <file>       Test script (structured JSON output)',
    );
    stderr.writeln(
      '  dart run bin/d4rtrun.b.dart --test-eval <init> <expr>  Test eval (structured JSON)',
    );
    exit(1);
  }

  if (args.first == '--test') {
    if (args.length < 2) {
      stderr.writeln('Error: --test requires a script file path argument.');
      exit(1);
    }
    await _runTestScript(args[1]);
    return;
  }

  if (args.first == '--test-eval') {
    if (args.length < 3) {
      stderr.writeln(
        'Error: --test-eval requires <init-file> and <expression-file> arguments.',
      );
      exit(1);
    }
    await _runTestEval(args[1], args[2]);
    return;
  }

  if (args.first == '--init-eval') {
    _runInitEval();
    return;
  }

  if (args.first == '--eval-file') {
    if (args.length < 2) {
      stderr.writeln('Error: --eval-file requires a file path argument.');
      exit(1);
    }
    _runEvalFile(args[1]);
    return;
  }

  final input = args.first;
  if (input.endsWith('.dart') ||
      input.endsWith('.d4rt') ||
      File(input).existsSync()) {
    _runFile(input);
  } else {
    _runExpression(input);
  }
}

/// Run a D4rt script file using execute().
void _runFile(String filePath) {
  final file = File(filePath);
  if (!file.existsSync()) {
    stderr.writeln('Error: File not found: $filePath');
    exit(1);
  }

  final source = file.readAsStringSync();
  final d4rt = D4rt();
  _registerBridges(d4rt);
  // Grant all permissions for full access
  d4rt.grant(FilesystemPermission.any);
  d4rt.grant(NetworkPermission.any);
  d4rt.grant(ProcessRunPermission.any);
  d4rt.grant(IsolatePermission.any);
  d4rt.grant(DangerousPermission.any);

  try {
    final result = d4rt.execute(
      source: source,
      basePath: File(filePath).parent.path,
      allowFileSystemImports: true,
    );
    if (result != null) {
      print('Result: $result');
    }
  } catch (e, st) {
    stderr.writeln('Error executing $filePath:');
    stderr.writeln('  $e');
    stderr.writeln(st);
    exit(2);
  }
}

/// Evaluate an expression using eval().
void _runExpression(String expression) {
  final d4rt = D4rt();
  _registerBridges(d4rt);
  // Grant all permissions for full access
  d4rt.grant(FilesystemPermission.any);
  d4rt.grant(NetworkPermission.any);
  d4rt.grant(ProcessRunPermission.any);
  d4rt.grant(IsolatePermission.any);
  d4rt.grant(DangerousPermission.any);

  // Initialize the interpreter with the import script
  d4rt.execute(source: _initSource);

  try {
    final result = d4rt.eval(expression);
    if (result != null) {
      print('Result: $result');
    }
  } catch (e, st) {
    stderr.writeln('Error evaluating expression:');
    stderr.writeln('  $e');
    stderr.writeln(st);
    exit(2);
  }
}

/// Evaluate file content using eval().
void _runEvalFile(String filePath) {
  final file = File(filePath);
  if (!file.existsSync()) {
    stderr.writeln('Error: File not found: $filePath');
    exit(1);
  }

  final source = file.readAsStringSync();
  final d4rt = D4rt();
  _registerBridges(d4rt);
  // Grant all permissions for full access
  d4rt.grant(FilesystemPermission.any);
  d4rt.grant(NetworkPermission.any);
  d4rt.grant(ProcessRunPermission.any);
  d4rt.grant(IsolatePermission.any);
  d4rt.grant(DangerousPermission.any);

  // Initialize the interpreter with the import script
  d4rt.execute(source: _initSource);

  try {
    final result = d4rt.eval(source);
    if (result != null) {
      print('Result: $result');
    }
  } catch (e, st) {
    stderr.writeln('Error evaluating $filePath:');
    stderr.writeln('  $e');
    stderr.writeln(st);
    exit(2);
  }
}

/// Validate bridge registrations by running the init script
/// and collecting all duplicate element errors.
void _runInitEval() {
  print('Validating bridge registrations for tom_dcli_exec...');
  print('');

  final d4rt = D4rt();
  _registerBridges(d4rt);

  final errors = d4rt.validateRegistrations(source: _initSource);

  if (errors.isEmpty) {
    print('✓ All bridge registrations are valid.');
    print('  No duplicate elements found.');
  } else {
    stderr.writeln('✗ Found ${errors.length} registration error(s):');
    stderr.writeln('');
    for (var i = 0; i < errors.length; i++) {
      stderr.writeln('  ${i + 1}. ${errors[i]}');
    }
    stderr.writeln('');
    stderr.writeln(
      'Fix these issues by using import show/hide clauses in your',
    );
    stderr.writeln('module configuration or by removing duplicate exports.');
    exit(2);
  }
}

/// Run a D4rt script in test mode with structured output capture.
/// Uses runZonedGuarded with ZoneSpecification to capture all print()
/// output and unhandled exceptions. Results are output as JSON.
/// Properly awaits async main() functions.
Future<void> _runTestScript(String filePath) async {
  final file = File(filePath);
  if (!file.existsSync()) {
    _emitTestResult('', ['File not found: $filePath']);
    exit(2);
  }

  final source = file.readAsStringSync();
  final capturedOutput = StringBuffer();
  final capturedExceptions = <String>[];
  final completer = Completer<void>();

  runZonedGuarded(
    () async {
      try {
        final d4rt = D4rt();
        _registerBridges(d4rt);
        // Grant all permissions for full access
        d4rt.grant(FilesystemPermission.any);
        d4rt.grant(NetworkPermission.any);
        d4rt.grant(ProcessRunPermission.any);
        d4rt.grant(IsolatePermission.any);
        d4rt.grant(DangerousPermission.any);
        final result = d4rt.execute(
          source: source,
          basePath: File(filePath).parent.path,
          allowFileSystemImports: true,
        );
        // Await if result is a Future (async main)
        if (result is Future) {
          await result;
        }
        completer.complete();
      } catch (e, st) {
        capturedExceptions.add('$e\n$st');
        completer.complete();
      }
    },
    (error, stackTrace) {
      capturedExceptions.add('$error\n$stackTrace');
      if (!completer.isCompleted) completer.complete();
    },
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        capturedOutput.writeln(line);
      },
    ),
  );

  await completer.future;
  _emitTestResult(capturedOutput.toString(), capturedExceptions);
  if (capturedExceptions.isNotEmpty) exit(2);
}

/// Evaluate file content in test mode with structured output capture.
/// Initializes with [initFilePath], then evaluates [evalFilePath].
/// Properly awaits async init scripts.
Future<void> _runTestEval(String initFilePath, String evalFilePath) async {
  final initFile = File(initFilePath);
  final evalFile = File(evalFilePath);
  if (!initFile.existsSync()) {
    _emitTestResult('', ['Init file not found: $initFilePath']);
    exit(2);
  }
  if (!evalFile.existsSync()) {
    _emitTestResult('', ['Eval file not found: $evalFilePath']);
    exit(2);
  }

  final initSource = initFile.readAsStringSync();
  final evalSource = evalFile.readAsStringSync();
  final capturedOutput = StringBuffer();
  final capturedExceptions = <String>[];
  final completer = Completer<void>();

  runZonedGuarded(
    () async {
      try {
        final d4rt = D4rt();
        _registerBridges(d4rt);
        // Grant all permissions for full access
        d4rt.grant(FilesystemPermission.any);
        d4rt.grant(NetworkPermission.any);
        d4rt.grant(ProcessRunPermission.any);
        d4rt.grant(IsolatePermission.any);
        d4rt.grant(DangerousPermission.any);
        // Initialize with the init script
        final initResult = d4rt.execute(
          source: initSource,
          basePath: File(initFilePath).parent.path,
          allowFileSystemImports: true,
        );
        // Await if init result is a Future (async main)
        if (initResult is Future) {
          await initResult;
        }
        // Evaluate the expression file
        d4rt.eval(evalSource);
        completer.complete();
      } catch (e, st) {
        capturedExceptions.add('$e\n$st');
        completer.complete();
      }
    },
    (error, stackTrace) {
      capturedExceptions.add('$error\n$stackTrace');
      if (!completer.isCompleted) completer.complete();
    },
    zoneSpecification: ZoneSpecification(
      print: (self, parent, zone, line) {
        capturedOutput.writeln(line);
      },
    ),
  );

  await completer.future;
  _emitTestResult(capturedOutput.toString(), capturedExceptions);
  if (capturedExceptions.isNotEmpty) exit(2);
}

/// Emit structured test result as JSON for D4rtTester to parse.
/// Uses stdout.writeln directly to bypass any zone print overrides.
void _emitTestResult(String output, List<String> exceptions) {
  final result = jsonEncode({'output': output, 'exceptions': exceptions});
  stdout.writeln('###D4RT_TEST_RESULT###$result');
}
