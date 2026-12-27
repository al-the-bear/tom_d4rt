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
}
