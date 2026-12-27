// RUNNER BUCKET: web-build — the web-build profile (buildkit.yaml)
/// Does an app that imports tom_d4rt_flutter_ast compile for the web? Only a real build
/// decides: `test/web_build_app` creates a `FlutterD4rt`, so
/// `flutter build web` (dart2js) compiles every generated bridge. The bridges
/// are generated against the VM's `dart:ui`, and the web engine's `dart:ui`
/// differs in a few members (`SemanticsFlags.none` has no setter there,
/// `SceneBuilder.pushOpacity` takes a non-nullable `offset`), so a newly
/// bridged member can break the web build while every VM test passes. Such a
/// member is excluded in buildkit.yaml or patched by a user bridge (see the
/// `dart_ui` module there and `SceneBuilderUserBridge`).
///
/// It takes minutes, so it runs in the `web-build` test profile
/// (`testkit :test --profile web-build`) and in the full suite;
/// `TOM_SKIP_WEB_BUILD=1` skips it.
///
/// Test IDs: WEBBUILD-1.
@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  const appDirectory = 'test/web_build_app';
  final flutterRoot = Platform.environment['FLUTTER_ROOT'];
  final skip = Platform.environment['TOM_SKIP_WEB_BUILD'] == '1'
      ? 'TOM_SKIP_WEB_BUILD=1 is set; unset it to build for the web'
      : flutterRoot == null
      ? 'FLUTTER_ROOT is not set: run it with flutter test, which sets it'
      : null;

  test('WEBBUILD-1: an app importing tom_d4rt_flutter_ast compiles with flutter build '
      'web (dart2js) [2026-12-27]', () async {
    final app = Directory(appDirectory).absolute.path;
    final flutter = p.join(
      flutterRoot!,
      'bin',
      Platform.isWindows ? 'flutter.bat' : 'flutter',
    );
    final pubGet = await Process.run(flutter, const [
      'pub',
      'get',
    ], workingDirectory: app);
    expect(pubGet.exitCode, 0, reason: '${pubGet.stdout}\n${pubGet.stderr}');
    final mainJs = File(p.join(app, 'build', 'web', 'main.dart.js'));
    if (mainJs.existsSync()) mainJs.deleteSync();

    final build = await Process.run(flutter, const [
      'build',
      'web',
    ], workingDirectory: app);
    // The whole output on failure: dart2js names the bridge file and line of
    // each member whose web signature differs.
    expect(
      build.exitCode,
      0,
      reason:
          'flutter build web failed: a bridged member does not compile for '
          'the web. Exclude it in buildkit.yaml (d4rtgen modules) or patch it '
          'with a user bridge, then regenerate.\n'
          'stdout:\n${build.stdout}\nstderr:\n${build.stderr}',
    );
    // A zero exit code from a build that compiled nothing would pass above.
    expect(
      mainJs.existsSync(),
      isTrue,
      reason: 'flutter build web reported success but wrote no main.dart.js',
    );
  }, skip: skip, timeout: const Timeout(Duration(minutes: 30)));
}
