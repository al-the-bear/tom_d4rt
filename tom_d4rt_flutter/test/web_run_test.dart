// RUNNER BUCKET: web-run — the web-run profile, in Chrome (buildkit.yaml)
@TestOn('browser')
library;

/// Does FlutterD4rt run a script in a browser? `web_build_test.dart` only
/// compiles an app with dart2js; this test runs in Chrome and builds a widget
/// from source there (`testkit :test --profile web-run
/// --test-args="--platform chrome"`). It imports no `dart:io`, so it compiles
/// for the browser. tom_d4rt read `dart:io`'s `Platform.environment` on every
/// execute until 1.298.2, which a browser refuses (`Unsupported operation:
/// Platform._environment`).
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tom_d4rt_flutter/tom_d4rt_flutter.dart';

const _source = '''
import 'package:flutter/widgets.dart';

Widget build(BuildContext context) =>
    const Text('built in the browser', textDirection: TextDirection.ltr);
''';

void main() {
  testWidgets('WEBRUN-1: FlutterD4rt builds a widget from source in a '
      'browser [2026-12-28]', (tester) async {
    Object? failure;
    await tester.pumpWidget(
      Builder(
        builder: (context) {
          try {
            return FlutterD4rt().build<Widget>(_source, context);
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
