/// Extended bridge tests (file 28): Secondary classes no script exercised.
///
/// One script per class or small class group of the Secondary classes the
/// testplans showed unexercised (the addtest_extended todos). Each test checks
/// lines the script prints, every one taken from the same script run natively
/// on Flutter 3.50.3, so a script that runs but computes the wrong value fails.
/// Own test app.
@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import 'send_test_runner.dart';

const String _kTestFileName = 'flutter_extended_28_test.dart';

void main() {
  setUpAll(() async {
    await SendTestRunner.setUp(suite: _kTestFileName);
  });

  tearDownAll(() async {
    await SendTestRunner.tearDown();
  });

  group('Test App Health', () {
    test('app is running', () async {
      final isRunning = await SendTestRunner.isAppRunning();
      expect(
        isRunning,
        isTrue,
        reason: 'Test app should be running (managed by setUpAll).',
      );
    });
  });

  group('Rendering: pointer and hit-test proxies (addtest_extended2)', () {
    // RenderPointerListener, RenderProxyBoxWithHitTestBehavior, RenderProxyBoxMixin,
    // RenderIgnorePointer, RenderMouseRegion
    test('rendering/render_pointer_proxies_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_pointer_proxies_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'listener hit: true',
          'pointer downs delivered: 1',
          'is RenderProxyBoxMixin: true',
          'ignoring: true, hit: false',
          'passing: false, hit: true',
          'region cursor: SystemMouseCursor(click)',
        ]),
      );
    });
    // RenderMetaData, RenderAnnotatedRegion
    test('rendering/render_meta_annotated_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_meta_annotated_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'metaData: row-7',
          'meta hit: true',
          'metadata on the hit path: [row-7]',
          'missed outside: false',
          'region value is the style: true',
          'region sized: true',
        ]),
      );
    });
  });
}
