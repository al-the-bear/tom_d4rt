// RUNNER BUCKET: web-run — the web-run profile, in Chrome (buildkit.yaml)
@TestOn('browser')
library;

/// Does FlutterD4rt run a script in a browser? `web_build_test.dart` only
/// compiles an app with dart2js; this test runs in Chrome (`testkit :test
/// --profile web-run --test-args="--platform chrome"`): it bundles a script
/// with `AstBundler` and builds its widget there. It imports no
/// `dart:io`, so it compiles for the browser. The source twin's copy builds
/// from source with tom_d4rt, which read `dart:io`'s `Platform.environment` on
/// every execute until 1.298.2; tom_d4rt_ast reads none.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstBundler;
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

const _source = '''
import 'package:flutter/widgets.dart';

Widget build(BuildContext context) =>
    const Text('built in the browser', textDirection: TextDirection.ltr);
''';

void main() {
  testWidgets('WEBRUN-1: FlutterD4rt builds a widget from a bundle in a '
      'browser [2026-12-28]', (tester) async {
    final d4rt = FlutterD4rt();
    final bundle = await tester.runAsync(
      () => AstBundler(
        bridgedLibraries: d4rt.interpreter.bridgedLibraryUris,
      ).createFromSource(_source),
    );
    Object? failure;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          try {
            return d4rt.build<Widget>(bundle!, context);
          } on Object catch (error) {
            failure = error;
            return const SizedBox();
          }
        },
      ),
    );
    expect(failure, isNull, reason: '$failure');
    expect(find.text('built in the browser'), findsOneWidget);
  });
}
