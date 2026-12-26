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
    test('rendering/render_sliver_multi_box_adaptor_helpers_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_sliver_multi_box_adaptor_helpers_test.dart',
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

  group('Rendering: viewports and grid layout (addtest_extended9)', () {
    // SliverGridRegularTileLayout, SliverGridLayout, SliverPhysicalParentData
    test('rendering/sliver_grid_regular_layout_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/sliver_grid_regular_layout_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'tile 4 crossAxisOffset: 40.0',
          'first index at 120: 6',
          'max scroll offset for 7: 145.0',
          'delegate tile 5 crossAxisOffset: 50.0',
          'paintOffset: Offset(0.0, 75.0)',
        ]),
      );
    });
    // RenderShrinkWrappingViewport, RenderViewportBase,
    // RenderSliverWithKeepAliveMixin, RenderTreeSliver (the last two checked
    // by throwing in the item and node builders)
    test('rendering/viewports_keepalive_tree_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/viewports_keepalive_tree_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'shrink-wrapped size: Size(100.0, 75.0)',
          'shrink is RenderViewportBase: true',
          'viewport size: Size(100.0, 200.0)',
          'second sliver paintOffset: Offset(0.0, 30.0)',
          'checked in the item and node builders',
        ]),
      );
    });
    // TreeSliver<String> with its defaulted builders left out (GEN-141)
    test('widgets/tree_sliver_default_builders_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/tree_sliver_default_builders_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'root expanded: true',
          'root children: 1',
          'default row extent: 40.0',
        ]),
      );
    },
      // GEN-141 (todo gen141_alzl-relaxer-wraps-omitted-defaulted-callback):
      // TreeSliver<String> goes through a generated relaxer that wraps the
      // omitted defaulted treeRowExtentBuilder and semanticIndexCallback
      // anyway; the wrapper calls null when the tree lays out, `Argument Error:
      // Expected a callable function, got null`, in both twins (runs
      // 20261226-1116 / 20261226-1120 flutter_extended_28, Flutter 3.50.3,
      // tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1, generator 1.85.0). Native
      // prints the lines below; remove the skip with the generator fix
      // (widgets/tree_sliver_default_builders_test.dart).
      skip:
          'GEN-141: a relaxer calls an omitted defaulted function parameter as null',
    );
  });

  group('Rendering: layers (addtest_extended10)', () {
    // ClipRSuperellipseLayer, TextureLayer, PlatformViewLayer,
    // PerformanceOverlayLayer, LayerHandle
    test('rendering/layer_kinds_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/layer_kinds_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'clip bounds: Rect.fromLTRB(0.0, 0.0, 80.0, 40.0)',
          'texture: 7 Rect.fromLTRB(0.0, 0.0, 64.0, 32.0) freeze true FilterQuality.medium',
          'platform view: 3 Rect.fromLTRB(10.0, 10.0, 110.0, 60.0)',
          'overlay options: 1',
          'handle holds OffsetLayer: true',
          'released: null',
        ]),
      );
    });
    // RenderLeaderLayer, RenderFollowerLayer
    test('rendering/render_leader_follower_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_leader_follower_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'link leaderSize: Size(60.0, 30.0)',
          'follower size: Size(40.0, 20.0)',
          'follower offset: Offset(10.0, 5.0)',
          'unlinked hit: false',
        ]),
      );
    });
  });

  group('Rendering: hit testing, selection, binding (addtest_extended11)', () {
    // SliverHitTestEntry, RendererBinding, MouseTracker
    test('rendering/sliver_hit_entry_binding_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/sliver_hit_entry_binding_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'entry target is the sliver: true',
          'entry positions: 20.0, 30.0',
          'box entries before it: 1',
          'has render views: true',
          'root pipeline owner: true',
        ]),
      );
    });
    // SelectedContent, Selectable, SelectionRegistrar (the registrar checked
    // by throwing in a Builder below a SelectableRegion)
    test('rendering/selection_registrar_content_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/selection_registrar_content_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'plainText: hello world',
          'selectables before registration: 0',
          'value without selectables: false',
          'checked in the Builder below the SelectableRegion',
        ]),
      );
    });
  });

  group('Widgets: component elements (addtest_extended12)', () {
    // ComponentElement, StatefulElement, StatelessElement, BuildScope (the
    // Builder and the script State also check their elements by throwing)
    test('widgets/component_elements_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/component_elements_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'context is ComponentElement: true',
          'StatefulElement above: true',
          'buildScope is BuildScope: true',
          'new scope has no scheduleRebuild: true',
          'parent shares the scope: true',
        ]),
      );
    });
    // InheritedElement, ProxyElement, ParentDataElement (the last checked by
    // throwing in a Builder below Positioned)
    test('widgets/proxy_elements_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/proxy_elements_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'Directionality element is InheritedElement: true',
          'InheritedElement is ProxyElement: true',
          'proxy widget is ProxyWidget: true',
          'checked in the Builder below Positioned',
        ]),
      );
    });
  });

  group('Widgets: render-object elements (addtest_extended13)', () {
    // RootElement, RenderObjectElement, RenderObjectWidget,
    // MultiChildRenderObjectElement, LeafRenderObjectElement,
    // SingleChildRenderObjectElement (the last three checked by throwing in
    // the Builders below)
    test('widgets/render_object_elements_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/render_object_elements_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'top is RootElement: true',
          'render element owns a render object: true',
          'its widget is RenderObjectWidget: true',
          'Text is RenderObjectWidget: false',
          'checked in the Builders below',
        ]),
      );
    });
    // ListWheelElement (checked by throwing in the wheel builder)
    test('widgets/list_wheel_element_builder_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/list_wheel_element_builder_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'delegate estimatedChildCount: 5',
          'delegate trueIndexOf(7): 7',
          'checked in the wheel builder',
        ]),
      );
    });
  });

  group('Widgets: base widgets and the app (addtest_extended14)', () {
    // ImplicitlyAnimatedWidget, ImplicitlyAnimatedWidgetState, TickerMode (the
    // last two checked by throwing in the Builders below)
    test('widgets/implicit_animation_ticker_mode_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/implicit_animation_ticker_mode_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'AnimatedOpacity is ImplicitlyAnimatedWidget: true',
          'duration: 0:00:00.300000',
          'curve: Cubic(0.42, 0.00, 1.00, 1.00)',
          'checked in the Builders below',
        ]),
      );
    });
    // Title, WidgetsApp, SharedAppData (checked by throwing in the WidgetsApp
    // builder)
    test('widgets/widgets_app_title_shared_data_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/widgets_app_title_shared_data_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'title: corpus',
          'default shortcuts: true',
          'default actions: true',
          'checked in the WidgetsApp builder',
        ]),
      );
    });
  });

  group('Widgets: views and viewports (addtest_extended15)', () {
    // RawView, ViewCollection, ViewAnchor
    test('widgets/views_anchor_collection_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/views_anchor_collection_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'raw view keeps the view: true',
          'the app renders through a RawView: true',
          'collection holds the RawView: true',
          'anchor view: null',
        ]),
      );
    });
    // SliverSemantics, Viewport, ShrinkWrappingViewport, FixedExtentMetrics
    test('widgets/viewports_semantics_metrics_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/viewports_semantics_metrics_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'label: first rows',
          'viewport anchor: 0.25',
          'viewport slivers: 2',
          'shrink axisDirection: AxisDirection.right',
          'extentBefore: 120.0',
          'copied itemIndex: 5',
        ]),
      );
    });
  });

  group('Widgets: text selection and platform views (addtest_extended16)', () {
    // TextFieldTapRegion, TextSelectionGestureDetector,
    // ContentInsertionConfiguration, SelectionOverlay, TextSelectionOverlay
    // (the last checked by throwing in the Builder after the field)
    test('widgets/text_selection_overlays_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/text_selection_overlays_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'groupId is EditableText: true',
          'behavior: HitTestBehavior.opaque',
          'accepts image/png: true',
          'fadeDuration: 0:00:00.150000',
          'checked in the Builder after the field',
        ]),
      );
    });
    // PlatformViewLink, PlatformViewSurface (built, not mounted: a native view
    // needs the platform)
    test('widgets/platform_view_link_surface_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/platform_view_link_surface_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'viewType: corpus/native-view',
          'is StatefulWidget: true',
          'surface factory kept: true',
          'hit test behaviors: 3',
        ]),
      );
    });
  });

  group('Services: platform-view controllers (addtest_extended17)', () {
    // TextureAndroidViewController, SurfaceAndroidViewController,
    // ExpensiveAndroidViewController, HybridAndroidViewController,
    // DarwinPlatformViewController, UiKitViewController, AppKitViewController
    // (the Darwin ones in type positions: they need the platform)
    test('services/platform_view_controllers_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/platform_view_controllers_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'initAndroidView gives a texture controller: true',
          'texture viewId: 1, created: false',
          'expensive requiresViewComposition: true',
          'hybrid viewId: 4, requiresViewComposition: true',
          'texture is DarwinPlatformViewController: false',
          'darwin factory is a Function: true',
        ]),
      );
    });
    // PlatformViewsService.initAndroidView without creationParams (GEN-142)
    test('services/android_view_default_creation_params_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/android_view_default_creation_params_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'viewId: 11',
          'created: false',
          'is texture controller: true',
        ]),
      );
    },
      // GEN-142 (todo gen142_alzq-dynamic-optional-param-treated-required):
      // the generated bridge of PlatformViewsService.initAndroidView reads the
      // optional `dynamic creationParams` as required, `Argument Error:
      // initAndroidView: Parameter "creationParams" has non-wrappable default
      // (<default unavailable>)`, in both twins (runs 20261226-1638 /
      // 20261226-1642 flutter_extended_28, Flutter 3.50.3, tom_d4rt 1.297.1 /
      // tom_d4rt_ast 0.278.1, generator 1.85.0). Native prints the lines
      // below; remove the skip with the generator fix
      // (services/android_view_default_creation_params_test.dart).
      skip:
          'GEN-142: an optional dynamic parameter without a default is generated as required',
    );
    // An async function against a Future-returning function type (GEN-143)
    test('services/async_controller_factory_type_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/async_controller_factory_type_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'darwin factory type: true',
          'script async factory type: true',
          'script sync factory type: true',
        ]),
      );
    },
      // GEN-143 (todo gen143_alzq-async-function-type-test-false): an async
      // function declared `Future<T>` fails `is Future<T> Function(...)` in
      // both interpreters, so the script prints `darwin factory type: false`
      // and `script async factory type: false` in both twins (runs
      // 20261226-1638 / 20261226-1642 flutter_extended_28, Flutter 3.50.3,
      // tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1). Native prints the lines
      // below; remove the skip with the interpreter fix
      // (services/async_controller_factory_type_test.dart).
      skip:
          'GEN-143: an async function fails is Future<T> Function(...)',
    );
  });

  group('Services: view registry, assets, version (addtest_extended18)', () {
    // PlatformViewsRegistry, PlatformAssetBundle, CachingAssetBundle,
    // AssetMetadata, FlutterVersion, AssetManifest (the manifest checked by
    // throwing in the FutureBuilder)
    test('services/assets_view_registry_version_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/assets_view_registry_version_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'ids are consecutive: true',
          'rootBundle is PlatformAssetBundle: true',
          'PlatformAssetBundle is CachingAssetBundle: true',
          'variant: images/2.0x/logo.png at 2.0x, main false',
          'version known: true',
          'checked when the manifest loads',
        ]),
      );
    });
  });

  group('Services: text input and undo (addtest_extended19)', () {
    // TextLayoutMetrics, BrowserContextMenu, LiveText, Scribe, UndoManager,
    // UndoManagerClient, AutofillScope (the last two, and RenderEditable as
    // TextLayoutMetrics, checked by throwing in the Builders below)
    test('services/text_input_undo_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/text_input_undo_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'space is whitespace: true',
          'newline is line terminator: true',
          'live text check kept: true',
          'scribe check kept: true',
          'undo client is absent or a client: true',
          'checked in the Builders below',
        ]),
      );
    });
  });

  group('Gestures: drag recognizers (addtest_extended20)', () {
    // DragGestureRecognizer, BaseTapAndDragGestureRecognizer,
    // MultiDragGestureRecognizer, MultiDragPointerState, Drag,
    // PositionedGestureDetails
    test('gestures/drag_recognizers_test.dart', () async {
      final result = await SendTestRunner.send(
        'gestures/drag_recognizers_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'dragStartBehavior: DragStartBehavior.down',
          'minFlingDistance: 30.0',
          'maxConsecutiveTap: 2',
          'multi delay: 0:00:00.300000',
          'startDrag gives Drag? from Offset: true',
          'details global: Offset(40.0, 50.0), local: Offset(4.0, 5.0)',
        ]),
      );
    });
    // PredictiveBackEvent (services)
    test('services/predictive_back_event_decode_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/predictive_back_event_decode_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'swipe touchOffset: Offset(12.0, 300.0)',
          'swipe progress: 0.25, edge: SwipeEdge.left',
          'swipe isButtonEvent: false',
          'button isButtonEvent: true',
        ]),
      );
    });
  });

  group('Painting: image cache and text spans (addtest_extended21)', () {
    // ImageCache, ImageCacheStatus, ImageStreamCompleter, ResizeImageKey
    test('painting/image_cache_completer_key_test.dart', () async {
      final result = await SendTestRunner.send(
        'painting/image_cache_completer_key_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'before: untracked true, pending false',
          'cache returns the completer: true',
          'after: pending true, tracked true',
          'pending count: 1',
          'keys equal: true, hash equal: true',
        ]),
      );
    });
    // DecorationImagePainter, PlaceholderSpan, WordBoundary
    test('painting/decoration_painter_placeholder_word_test.dart', () async {
      final result = await SendTestRunner.send(
        'painting/decoration_painter_placeholder_word_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'painter describes its image: true',
          'alignment: PlaceholderAlignment.middle',
          'plain text code unit: fffc',
          'word at 8: TextRange(start: 6, end: 11)',
          'leading at 8: 6, trailing at 8: 11',
        ]),
      );
    });
  });

  group('Frames, performance, debug aids (addtest_extended22)', () {
    // FrameTiming, FrameData (dart_ui), PerformanceModeRequestHandle
    test('scheduler/frame_timing_performance_mode_test.dart', () async {
      final result = await SendTestRunner.send(
        'scheduler/frame_timing_performance_mode_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'buildDuration: 3000 us',
          'rasterDuration: 5000 us',
          'totalSpan: 8500 us',
          'frame number is an int: true',
          '=== PerformanceModeRequestHandle ===',
        ]),
      );
    });
    // RenderingFlutterBinding, DebugOverflowIndicatorMixin
    test('rendering/rendering_binding_overflow_mixin_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/rendering_binding_overflow_mixin_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'ensureInitialized gives the running binding: true',
          'running binding is a RenderingFlutterBinding: false',
          'RenderFlex has the mixin: true',
          'RenderPadding has the mixin: false',
        ]),
      );
    });
    // GridPaper, AnimationWithParentMixin
    test('widgets/grid_paper_animation_parent_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/grid_paper_animation_parent_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'interval: 50.0, divisions: 2, subdivisions: 4',
          'curved is AnimationWithParentMixin: true',
          'parent kept: true',
        ]),
      );
    });
  });
}
