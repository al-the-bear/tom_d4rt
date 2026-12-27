// The corpus check (ghissues68, GitHub #18 option 3): resolves every corpus
// script with the analyzer and reports the errors Dart would report - a name
// a script never imported, a type mismatch, a missing member - which the
// interpreter, parsing without resolution, runs anyway.
//
//   buildkit :tool corpus-check                 # every corpus folder
//   buildkit :tool corpus-check -- <path>...    # some folders or files
//
// Run it by hand before a corpus verification run; nothing schedules it.
// Paths are relative to this package (buildkit runs a tool in its project
// folder) or absolute. It needs the companion app's packages (`flutter pub
// get` in test/tom_d4rt_flutter_ast_app) and finds the Dart SDK from
// DART_SDK or the dart / flutter on PATH.
//
// The checker is tom_ast_generator's resolve-check (tool/resolve_check.dart),
// run from the working tree beside this package (the twins resolve the
// published tom_ast_generator; the checker does not need to). It resolves the
// scripts in the companion app's package configuration, sharing one analysis
// context, and leaves the app's `analyzer: exclude` of the corpus out of its
// view only.
//
// Exit: 0 when no error is left, 1 when some script has one, 2 on a usage
// error. The last line is the summary (files, errors, filtered, seconds).

import 'dart:io';

Future<void> main(List<String> args) async {
  final here = Directory.current.absolute.path;
  final app = '$here/test/tom_d4rt_flutter_ast_app';
  final generator = Directory('$here/../tom_ast_generator').absolute.path;
  if (!File('$app/.dart_tool/package_config.json').existsSync()) {
    stderr.writeln("corpus-check: run 'flutter pub get' in $app first");
    exit(2);
  }
  final targets = <String>[];
  for (final target in args) {
    final path = target.startsWith('/') ? target : '$here/$target';
    if (FileSystemEntity.typeSync(path) == FileSystemEntityType.notFound) {
      stderr.writeln('corpus-check: no such file or folder: $target');
      exit(2);
    }
    targets.add(path);
  }
  if (targets.isEmpty) targets.add('$app/test/send_ast_via_http_scripts');
  final process = await Process.start(
    Platform.isWindows ? 'dart.bat' : 'dart',
    ['run', 'tool/resolve_check.dart', '--project', app, ...targets],
    workingDirectory: generator,
    mode: ProcessStartMode.inheritStdio,
  );
  exit(await process.exitCode);
}
