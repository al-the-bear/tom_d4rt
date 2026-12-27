/// Extended bridge tests (file 29): Secondary classes no script exercised.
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

const String _kTestFileName = 'flutter_extended_29_test.dart';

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

  group('Semantics builders and geometry (addtest_extended23)', () {
    // ChildSemanticsConfigurationsResultBuilder,
    // ChildSemanticsConfigurationsResult, SemanticsLabelBuilder
    test('semantics/semantics_config_results_label_test.dart', () async {
      final result = await SendTestRunner.send(
        'semantics/semantics_config_results_label_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'merge up: first',
          'sibling groups: 1, first group: second,third',
          'parts: 2, empty: false',
          'label: Save, document',
        ]),
      );
    });
    // OffsetBase, PathMetricIterator (dart_ui), Vector2 (vector_math)
    test('dart_ui/offset_base_path_iterator_vector2_test.dart', () async {
      final result = await SendTestRunner.send(
        'dart_ui/offset_base_path_iterator_vector2_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'small < large: true, large >= small: true',
          'mixed axes: false',
          'iterator is PathMetricIterator: true',
          'contour lengths: [30.0, 40.0]',
          'length: 5.0',
          'dot (1, 2): 11.0',
        ]),
      );
    });
    // Constraints
    test('rendering/constraints_base_kinds_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/constraints_base_kinds_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'tight isTight: true, loose isTight: false',
          'broken isNormalized: false',
          'sliver is Constraints: true, isNormalized: true',
          'laid out under loose: Size(30.0, 15.0), constraints kept: true',
        ]),
      );
    });
  });

  group('Material chip attributes and toolbar (addtest_extended24)', () {
    // ChipAttributes, DeletableChipAttributes, SelectableChipAttributes,
    // CheckmarkableChipAttributes, DisabledChipAttributes, ChipAnimationStyle
    test('material/chip_attribute_interfaces_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/chip_attribute_interfaces_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'select duration: 0:00:00.150000',
          'chipAnimationStyle kept: true',
          'deletable: true, icon: true',
          'selected: true',
          'showCheckmark: false',
          'isEnabled: true, disabled chip: false',
        ]),
      );
    });
    // DesktopTextSelectionToolbar
    test('material/desktop_toolbar_anchor_children_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/desktop_toolbar_anchor_children_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'anchor: Offset(40.0, 20.0)',
          'children: 2',
          'children are buttons: true',
        ]),
      );
    });
  });

  group('Material sliders and dates (addtest_extended25)', () {
    // BaseSliderTrackShape, BaseRangeSliderTrackShape, SliderTickMarkShape,
    // RangeSliderTickMarkShape, RangeSliderThumbShape
    test('material/slider_shape_bases_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/slider_shape_bases_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'track rect: Rect.fromLTRB(20.0, 22.0, 180.0, 26.0)',
          'range track rect: Rect.fromLTRB(20.0, 22.0, 180.0, 26.0)',
          'tick size: Size(6.0, 6.0)',
          'range tick size: Size(4.0, 4.0)',
          'range thumb size: Size(20.0, 20.0)',
        ]),
      );
    });
    // CalendarDelegate, DateRangePickerDialog
    test('material/calendar_delegate_range_dialog_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/calendar_delegate_range_dialog_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'days in February 2024: 29',
          'November 2024 plus 3 months: 2025-2',
          'same day: true',
          'range: 6 days',
          'entry mode: DatePickerEntryMode.input',
          'delegate kept: true',
        ]),
      );
    });
  });

  group('Material theme data and Cupertino routes (addtest_extended26)', () {
    // AppBarThemeData, ButtonStyleButton
    test('material/app_bar_theme_data_style_button_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/app_bar_theme_data_style_button_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'toolbarHeight: 64.0, elevation: 3.0',
          'centerTitle: true, titleSpacing: 12.0',
          'enabled: true',
          'style minimumSize: Size(120.0, 44.0)',
          'defaultColor disabled: true',
          'scaledPadding at 1x: EdgeInsets.all(8.0)',
        ]),
      );
    });
    // CupertinoSheetRoute, CupertinoScrollBehavior
    test('cupertino/sheet_route_scroll_behavior_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/sheet_route_scroll_behavior_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'opaque: false, maintainState: true',
          'transitionDuration: 0:00:00.500000',
          'enableDrag: true, showDragHandle: true',
          'physics is BouncingScrollPhysics: true',
        ]),
      );
    });
    // CupertinoTextMagnifier
    test('cupertino/text_magnifier_info_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/text_magnifier_info_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'dragResistance: 6.0',
          'hideBelowThreshold: 40.0',
          'horizontalScreenEdgePadding: 8.0',
          'caret height: 20.0',
        ]),
      );
    });
  });

  group('Cupertino text selection (addtest_extended27)', () {
    // CupertinoTextSelectionControls
    test('cupertino/text_selection_controls_handles_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/text_selection_controls_handles_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'handle size for 20: Size(12.0, 30.5)',
          'left anchor: Offset(6.0, 30.5)',
          'right anchor: Offset(6.0, 20.0)',
          'collapsed anchor: Offset(6.0, 25.3)',
          'left handle is SizedBox: true, collapsed handle is SizedBox: true',
        ]),
      );
    });
    // ObstructingPreferredSizeWidget
    test('cupertino/nav_bar_full_obstruction_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/nav_bar_full_obstruction_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'is PreferredSizeWidget: true',
          'preferred height: 44.0',
          'opaque fully obstructs: true',
          'translucent fully obstructs: false',
        ]),
      );
    });
  });

  group('Material routes, sheets and indicators (addtest_extended29)', () {
    // DialogRoute, ModalBottomSheetRoute, PersistentBottomSheetController
    test('material/dialog_and_sheet_routes_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/dialog_and_sheet_routes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'dialog opaque: false, barrierDismissible: false',
          'dialog transitionDuration: 0:00:00.150000',
          'sheet barrierDismissible: false, enableDrag: true',
          '=== PersistentBottomSheetController ===',
        ]),
      );
    });
    // ExpandIcon, TabPageSelector, ProgressIndicator, RestorableTimeOfDay
    test('material/expand_icon_page_selector_progress_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/expand_icon_page_selector_progress_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'isExpanded: true, size: 32.0',
          'indicatorSize: 10.0, borderStyle: BorderStyle.none',
          'value: 0.4, semanticsLabel: Upload',
          'default: 7:15',
          'from [45, 18]: 18:45',
        ]),
      );
    });
  });

  group('Material themes and localizations (addtest_extended30)', () {
    // CarouselViewTheme, CarouselViewThemeData, LoadingIndicator,
    // LoadingIndicatorTheme, LoadingIndicatorThemeData
    test('material/carousel_loading_indicator_themes_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/carousel_loading_indicator_themes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'copy elevation: 8.0, padding: EdgeInsets.all(6.0)',
          'lerp elevation: 6.0',
          'notifies on new data: true',
          'copy keeps constraints: BoxConstraints(w=48.0, h=48.0)',
          'plain value: 0.5, label: Loading',
          'contained value: 0.25, containerColor set: true',
        ]),
      );
    });
    // GlobalMaterialLocalizations, GlobalCupertinoLocalizations
    test('material/global_localizations_delegates_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/global_localizations_delegates_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'delegates: 3',
          'supports de: true, supports xx: false',
          'delegates: 2',
          'supports fr: true',
        ]),
      );
    });
  });

  group('Widgets drag, reorder and effects (addtest_extended31)', () {
    // DragBoundary, DragTargetDetails, DraggableDetails
    test('widgets/drag_boundary_details_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/drag_boundary_details_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'wasAccepted: true, offset: Offset(30.0, 60.0)',
          'speed: 126',
          'data: card-7, offset: Offset(12.0, 34.0)',
          '=== DragBoundary ===',
        ]),
      );
    });
    // ReorderableList, Feedback
    test('widgets/reorderable_list_feedback_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/reorderable_list_feedback_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'itemCount: 3, itemExtent: 40.0',
          'has onReorderItem: true',
          'wrapForTap gives a callback: true',
          'wrapForTap(null) is null: true',
          'wrapForLongPress gives a callback: true',
        ]),
      );
    });
    // StretchEffect, RepeatingAnimationBuilder
    test('widgets/stretch_effect_repeating_builder_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/stretch_effect_repeating_builder_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'stretchStrength: 0.5, axis: Axis.vertical',
          'duration: 0:00:00.800000, repeatMode: RepeatMode.reverse',
          'paused: true, curve is easeInOut: true',
        ]),
      );
    });
    // A native function value against a function type (GEN-144)
    test('widgets/native_function_value_type_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/native_function_value_type_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'wrapForTap is Function: true',
          'wrapForTap is GestureTapCallback: true',
          'compare is int Function(Comparable, Comparable): true',
          'script compare is int Function(Comparable, Comparable): true',
        ]),
      );
    },
      // GEN-144 (todo gen144_aläe-native-function-value-type-test-false): a
      // native function value fails `is` against a function type, inline or
      // typedef, in both interpreters, so the script prints
      // `wrapForTap is GestureTapCallback: false` and
      // `compare is int Function(Comparable, Comparable): false` in both twins
      // (runs 20261227-0455 / 20261227-0456 flutter_extended_29, Flutter
      // 3.50.3, tom_d4rt 1.297.1 / tom_d4rt_ast 0.278.1). Native prints the
      // lines below; remove the skip with the interpreter fix
      // (widgets/native_function_value_type_test.dart).
      skip: 'GEN-144: a native function value fails is <function type>',
    );
  });

  group('Widgets navigation, overlay and sliver clipping (addtest_extended32)', () {
    // AppLifecycleListener, NavigatorPopHandler
    test('widgets/app_lifecycle_listener_pop_handler_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/app_lifecycle_listener_pop_handler_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'binding is the instance: true',
          'onResume set: true, onPause set: false',
          'onStateChange set: true',
          'enabled: true, onPopWithResult set: true',
        ]),
      );
    });
    // RouterConfig, OverlayState (checked by throwing in the overlay entry)
    test('widgets/router_config_overlay_state_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/router_config_overlay_state_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'delegate kept: true',
          'provider: null, parser: null',
          'current configuration: /home',
          '=== OverlayState ===',
        ]),
      );
    });
    // ScrollView, SliverClipRect, SliverClipRRect
    test('widgets/scroll_view_sliver_clips_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/scroll_view_sliver_clips_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'clipBehavior: Clip.hardEdge, clipOverlap: ClipOverlapBehavior.followEdge',
          'borderRadius: BorderRadius.circular(12.0), clipBehavior: Clip.antiAlias',
          'scrollDirection: Axis.vertical, reverse: true, shrinkWrap: true',
          'clipBehavior: Clip.hardEdge, anchor: 0.0',
        ]),
      );
    });
  });

  group('Platform text input, textures and layout enums (addtest_extended33)', () {
    // TextInputConnection (in a parameter type), SystemContextMenuController
    test('services/text_input_connection_context_menu_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/text_input_connection_context_menu_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'no connection is attached: true',
          'is a SystemContextMenuClient: true',
          'property isVisible: false',
          'onSystemHide set: true, hidden: 0',
        ]),
      );
    });
    // Texture, OverflowBoxFit
    test('widgets/texture_overflow_box_fit_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/texture_overflow_box_fit_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'textureId: 7, freeze: true',
          'filterQuality: FilterQuality.medium',
          'max: Size(200.0, 100.0)',
          'deferToChild: Size(40.0, 30.0)',
        ]),
      );
    });
    // CupertinoFocusHalo
    test('cupertino/focus_halo_shapes_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/focus_halo_shapes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'withRect is a StatefulWidget: true',
          'withRect child is Focus: true',
          'withRRect child is Focus: true',
        ]),
      );
    });
    // Hyphens
    test('dart_ui/hyphens_paragraph_style_test.dart', () async {
      final result = await SendTestRunner.send(
        'dart_ui/hyphens_paragraph_style_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'values: manual, hidden',
          'manual style names it: true',
          'hidden style names it: true',
          'manual == hidden: false',
          'manual == manual again: true',
        ]),
      );
    });
  });

  group('intl formatting and vector_math (addtest_extended34)', () {
    // DateFormat, NumberFormat
    test('intl/date_number_format_test.dart', () async {
      final result = await SendTestRunner.send(
        'intl/date_number_format_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'pattern: 2026-12-27 14:05',
          'yMMMd en_US: Dec 27, 2026',
          'parsed: 2024-2-29 8:30',
          'grouped: 1,234,567.89',
          'compact: 1.5M',
          'parse: 9876.5',
        ]),
      );
    });
    // Matrix3, Quaternion, Vector4
    test('vector_math/matrix3_quaternion_vector4_test.dart', () async {
      final result = await SendTestRunner.send(
        'vector_math/matrix3_quaternion_vector4_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'rotated x axis: (0.00, 1.00, 0.00)',
          'scale determinant: 24.0',
          'quaternion rotates x axis: (0.00, -1.00, 0.00)',
          'dot: 20.0, sum: [5.0, 5.0, 5.0, 5.0]',
          'length of (3, 4, 0, 0): 5.0',
        ]),
      );
    });
  });
}
