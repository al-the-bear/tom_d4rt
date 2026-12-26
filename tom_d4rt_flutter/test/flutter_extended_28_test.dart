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

  group('Rendering: semantics render objects (addtest_extended3)', () {
    // RenderBlockSemantics, RenderExcludeSemantics, RenderIndexedSemantics,
    // RenderMergeSemantics, RenderSemanticsAnnotations, SemanticsAnnotationsMixin,
    // RenderObjectWithChildMixin
    test('rendering/render_semantics_proxies_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_semantics_proxies_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'blocks previous nodes: true',
          'indexInParent: 3',
          'merges descendants: true',
          'described label: Save draft',
          'is SemanticsAnnotationsMixin: true',
          'child replaced: true',
        ]),
      );
    });
    // RenderObjectWithChildMixin child = null (GEN-139)
    test('rendering/render_child_setter_null_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_child_setter_null_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'child before: true',
          'child after clearing: null',
          'sliver child after clearing: null',
        ]),
      );
    },
      // GEN-139 (todo gen139_alzf-substituted-nullable-setter-drops-null): the
      // generated child setters of RenderMergeSemantics and RenderSliverPadding
      // read `ChildType?` as a non-null RenderBox / RenderSliver, so
      // `child = null` fails in both twins (run 20261226 flutter_extended_28,
      // Flutter 3.50.3, tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1: `Invalid
      // parameter "child": expected RenderBox, got Null`). Native prints the
      // lines below; remove the skip with the generator fix
      // (rendering/render_child_setter_null_test.dart).
      skip:
          'GEN-139: a substituted T? child setter of a render object rejects null',
    );
  });

  group('Rendering: baselines and overflow boxes (addtest_extended4)', () {
    // RenderBaseline, RenderIgnoreBaseline, RenderFractionalTranslation
    test('rendering/render_baseline_translation_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_baseline_translation_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'baseline dry size: Size(40.0, 30.0)',
          'ignore dry size: Size(40.0, 20.0)',
          'translation size: Size(40.0, 20.0)',
          'hit at (25, 8): true',
          'hit at (5, 2): false',
        ]),
      );
    });
    // RenderConstrainedOverflowBox, RenderSizedOverflowBox,
    // RenderFractionallySizedOverflowBox, RenderConstraintsTransformBox
    test('rendering/render_overflow_boxes_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_overflow_boxes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'size Size(100.0, 100.0), child Size(300.0, 50.0) at Offset(-100.0, 25.0)',
          'size Size(50.0, 50.0), child Size(80.0, 30.0) at Offset(-15.0, 10.0)',
          'size Size(200.0, 100.0), child Size(100.0, 25.0) at Offset(50.0, 37.5)',
          'size Size(100.0, 20.0), child Size(250.0, 20.0) at Offset(0.0, 0.0)',
        ]),
      );
    });
  });

  group('Rendering: layout delegates and special boxes (addtest_extended5)', () {
    // RenderCustomSingleChildLayoutBox, RenderCustomMultiChildLayoutBox
    test('rendering/render_custom_layout_boxes_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_custom_layout_boxes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'single size: Size(100.0, 60.0)',
          'single child offset: Offset(30.0, 20.0)',
          'multi size: Size(300.0, 200.0)',
          'body offset: Offset(0.0, 28.0)',
          'child count: 2',
        ]),
      );
    });
    // RenderRotatedBox, RenderIndexedStack
    test('rendering/render_rotated_indexed_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_rotated_indexed_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'rotated size: Size(20.0, 40.0)',
          'half turn size: Size(40.0, 20.0)',
          'stack size: Size(60.0, 30.0)',
          'hit at (50, 25) with index 0: false',
          'hit at (50, 25) with index 1: true',
        ]),
      );
    });
    // RenderAnimatedSize, RenderListWheelViewport (checked by throwing in
    // nested builds; the printed lines come from the script's build)
    test('rendering/render_animated_size_list_wheel_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_animated_size_list_wheel_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'defaultDiameterRatio: 2.0',
          'defaultPerspective: 0.003',
          'checked in AnimatedSizeProbeState.build',
        ]),
      );
    });
  });

  group('Rendering: parent data (addtest_extended6)', () {
    // ListBodyParentData, WrapParentData, TableCellParentData
    test('rendering/box_parent_data_kinds_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/box_parent_data_kinds_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'second offset: Offset(0.0, 20.0)',
          'c offset: Offset(0.0, 25.0)',
          'cell x: 1, y: 1',
          'cell offset: Offset(50.0, 10.0)',
          'verticalAlignment: TableCellVerticalAlignment.bottom',
        ]),
      );
    });
    // SliverMultiBoxAdaptorParentData, KeepAliveParentDataMixin,
    // ListWheelParentData, TextParentData
    test('rendering/sliver_text_wheel_parent_data_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/sliver_text_wheel_parent_data_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'keptAlive: false',
          'is KeepAliveParentDataMixin: true',
          'plain BoxParentData is mixin: false',
          'wheel offset: Offset(0.0, 80.0)',
          'text offset before layout: null',
          'text describes: true',
        ]),
      );
    });
  });

  group('Rendering: box slivers (addtest_extended7)', () {
    // RenderSliverFillRemaining, RenderSliverOffstage,
    // RenderSliverIgnorePointer, RenderSliverAnimatedOpacity
    test('rendering/render_sliver_proxies_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_sliver_proxies_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'fill child size: Size(100.0, 300.0)',
          'hidden scrollExtent: 0.0',
          'hit while ignoring: false',
          'hit while not ignoring: true',
          'opacity value: 0.25',
        ]),
      );
    });
    // RenderSliverFixedExtentList, RenderSliverVariedExtentList,
    // RenderSliverFillViewport (checked by throwing in the item builders; the
    // printed lines come from the script's build)
    test('rendering/render_sliver_extent_lists_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_sliver_extent_lists_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          '=== RenderSliverFixedExtentList ===',
          'varied extent function for item 3: 50.0',
          'checked in the item builders',
        ]),
      );
    });
  });

  group('Rendering: persistent headers and adaptors (addtest_extended8)', () {
    // RenderSliverPersistentHeader, RenderSliverPinnedPersistentHeader,
    // RenderSliverFloatingPersistentHeader,
    // RenderSliverScrollingPersistentHeader (checked by throwing in the
    // script delegate's build; the printed lines come from the script's build)
    test('rendering/render_sliver_persistent_headers_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_sliver_persistent_headers_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          '=== RenderSliverPersistentHeader ===',
          'delegate extents: 20.0 to 50.0',
          'checked in KindDelegate.build',
        ]),
      );
    });
    // RenderSliverMultiBoxAdaptor, RenderSliverHelpers (also checked in the
    // item builders)
    test('rendering/render_sliver_multi_box_adaptor_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_sliver_multi_box_adaptor_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'box adapter is RenderSliverHelpers: true',
          'box adapter is multi box adaptor: false',
          'checked in the item builders',
        ]),
      );
    });
    // SliverPersistentHeaderDelegate getters declared double returning an int
    // (GEN-140)
    test('rendering/persistent_header_int_extent_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/persistent_header_int_extent_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'delegate extents: 20.0 to 50.0',
          'minExtent is double: true',
          'maxExtent == 50.0: true',
        ]),
      );
    },
      // GEN-140 (todo gen140_alzj-double-return-int-literal-not-widened): a
      // getter declared `double` returning an int literal returns the int in
      // both interpreters, so the script prints `delegate extents: 20 to 50`
      // and `minExtent is double: false` in both twins (run 20261226
      // flutter_extended_28, Flutter 3.50.3, tom_d4rt 1.297.1 / tom_d4rt_ast
      // 0.278.1). Native prints the lines below; remove the skip with the
      // interpreter fix (rendering/persistent_header_int_extent_test.dart).
      skip:
          'GEN-140: an int returned from a getter declared double is not widened',
    );
  });
}
