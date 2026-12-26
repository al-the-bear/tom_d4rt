/// Extended bridge tests (file 27): material classes no script exercised.
///
/// One script per small group of the Essential and Important material
/// classes the testplans showed unexercised (addtests2). Each test checks
/// lines the script prints, every one taken from the same script run
/// natively on Flutter 3.47.9, so a script that runs but computes the wrong
/// value fails. Own test app.
@TestOn('vm')
library;

import 'package:flutter_test/flutter_test.dart';

import 'send_test_runner.dart';

const String _kTestFileName = 'flutter_extended_27_test.dart';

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

  group('Material classes (addtests2)', () {
    // ActionIconTheme, ElevatedButtonTheme, TextButtonTheme, FloatingActionButtonTheme, CheckboxTheme, RadioTheme, SwitchTheme, ButtonThemeData
    test('material/component_themes_buttons_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/component_themes_buttons_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'action has back builder: true',
          'action of: true',
          'elevated has style: true',
          'elevated of: ElevatedButtonThemeData',
          'text has style: true',
          'fab elevation: 9.0',
          'checkbox splashRadius: 12.0',
          'radio splashRadius: 14.0',
          'switch splashRadius: 16.0',
          'button theme: 120.0 x 44.0',
          'button theme copy height: 50.0',
          'button theme textTheme: ButtonTextTheme.normal',
        ]),
      );
    });
    // NavigationBarTheme, NavigationRailTheme, TabBarTheme, DrawerTheme, BottomAppBarTheme, BadgeTheme, SnackBarTheme, MaterialBannerTheme
    test('material/component_themes_navigation_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/component_themes_navigation_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'navigation bar height: 70.0',
          'navigation bar of: NavigationBarThemeData',
          'rail minWidth: 64.0',
          'tab bar dividerHeight: 2.0',
          'tab bar of: TabBarThemeData',
          'drawer width: 280.0',
          'bottom app bar height: 60.0',
          'badge smallSize: 8.0',
          'snack bar elevation: 3.0',
          'banner elevation: 2.0',
        ]),
      );
    });
    // MenuTheme, MenuBarTheme, PopupMenuTheme, DropdownMenuTheme, SearchBarTheme, SearchViewTheme, RadioMenuButton
    test('material/component_themes_menus_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/component_themes_menus_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'menu alignment: Alignment.bottomLeft',
          'menu bar alignment: Alignment.topRight',
          'popup elevation: 6.0',
          'dropdown font size: 13.0',
          'search bar minHeight: 48.0',
          'search view elevation: 4.0',
          'radio menu value: 2 group: 2',
        ]),
      );
    });
    // BottomSheet, MaterialRouteTransitionMixin, PredictiveBackPageTransitionsBuilder
    test('material/bottom_sheet_routes_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/bottom_sheet_routes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'sheet enableDrag: false',
          'sheet closed: 1',
          'route content: page',
          'route can transition to page route: true',
          'route maintainState: true',
          'route opaque: true',
          'builder registered: true',
          'builder type: PredictiveBackPageTransitionsBuilder',
        ]),
      );
    });
    // InkFeature, InkHighlight, InteractiveInkFeature, MaterialInkController
    test('material/ink_features_test.dart', () async {
      final result = await SendTestRunner.send(
        'material/ink_features_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(result.output, containsAll(<String>['ink feature types: 4']));
    });
    // RadioMenuButton.onChanged read back
    test(
      'material/radio_menu_button_on_changed_test.dart',
      () async {
        final result = await SendTestRunner.send(
          'material/radio_menu_button_on_changed_test.dart',
        );
        SendTestRunner.expectSuccess(result);
        expect(
          result.output,
          containsAll(<String>['radio menu changed to: 3']),
        );
      },
    );
    // MaterialInkController members
    test(
      'material/material_ink_controller_test.dart',
      () async {
        final result = await SendTestRunner.send(
          'material/material_ink_controller_test.dart',
        );
        SendTestRunner.expectSuccess(result);
        // The nested builder checks the controller's `color` and `vsync`
        // and throws on a wrong answer, which expectSuccess reports.
        expect(result.output, containsAll(<String>['controller types: 1']));
      },
    );
  });

  group('Gesture arena, pointer router and system cursor (addtest_base7)', () {
    // GestureArenaManager, GestureArenaEntry, GestureArenaMember
    test('gestures/gesture_arena_manager_test.dart', () async {
      final result = await SendTestRunner.send(
        'gestures/gesture_arena_manager_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          '=== GestureArenaManager ===',
          'members: 2, all GestureArenaMember: true',
          'sweep: drag down, tap down, tap',
          'entry rejected: drag down',
        ]),
      );
    });
    // GestureArenaTeam
    test('gestures/gesture_arena_team_test.dart', () async {
      final result = await SendTestRunner.send(
        'gestures/gesture_arena_team_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          '=== GestureArenaTeam ===',
          'captain is the drag: true',
          'tap team is the team: true',
          'team sweep: drag down, drag end',
        ]),
      );
    });
    // PointerRouter
    test('gestures/pointer_router_test.dart', () async {
      final result = await SendTestRunner.send(
        'gestures/pointer_router_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          '=== PointerRouter ===',
          'routed: route 7 PointerDownEvent, global 7, global 8',
          'after removal: 0 calls',
          'debugGlobalRouteCount: 0',
        ]),
      );
    },
      // GEN-136 (todo gen136_alza-callback-wrapper-identity-remove): every
      // generated adapter wraps a script function in a new native closure, so
      // `removeRoute(7, pointerRoute)` passes a different function than
      // `addRoute` registered and PointerRouter asserts
      // (`'routes.containsKey(route)': is not true`, both twins, run
      // 20261226 flutter_extended_27, Flutter 3.50.3, tom_d4rt 1.297.1 /
      // tom_d4rt_ast 0.278.1). Native prints the lines below; remove the skip
      // with the fix (gestures/pointer_router_test.dart).
      skip:
          'GEN-136: a bridged remove*(callback) gets a new wrapper and never matches add*',
    );
    // ForcePressGestureRecognizer
    test('gestures/force_press_gesture_recognizer_test.dart', () async {
      final result = await SendTestRunner.send(
        'gestures/force_press_gesture_recognizer_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'startPressure: 0.3',
          'peakPressure: 0.9',
          'interpolation(0, 1, 0.25): 0.25',
          'debugDescription: force press',
          'is OneSequenceGestureRecognizer: true',
        ]),
      );
    },
      // GEN-137 (todo gen137_alza-int-arg-native-function-double): the
      // interpreter calls the native `interpolation` function value through
      // Function.apply with the int literals as written, and the native
      // `double Function(double, double, double)` refuses them (`type 'int'
      // is not a subtype of type 'double' of 'min'`, both twins, run 20261226
      // flutter_extended_27; interpreter_visitor.dart `calleeValue is
      // Function` branch). Native prints the lines below; remove the skip with
      // the fix (gestures/force_press_gesture_recognizer_test.dart).
      skip:
          'GEN-137: an int argument to a native double-typed function value is not widened',
    );
    // SystemMouseCursor
    test('services/system_mouse_cursor_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/system_mouse_cursor_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'kind: click',
          'kind: forbidden',
          'debugDescription: SystemMouseCursor(grab)',
          'click == text: false',
          'is MouseCursor: true',
        ]),
      );
    });
  });

  group('Semantics and bindings (addtest_base8)', () {
    // SemanticsNode, SemanticsData
    test('semantics/semantics_node_data_test.dart', () async {
      final result = await SendTestRunner.send(
        'semantics/semantics_node_data_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'child label: Save',
          'parent children: 1',
          'child parent is parent: true',
          'data rect: Rect.fromLTRB(0.0, 0.0, 80.0, 24.0)',
          'same data twice: true',
        ]),
      );
    });
    // SemanticsOwner
    test('semantics/semantics_owner_test.dart', () async {
      final result = await SendTestRunner.send(
        'semantics/semantics_owner_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'root is rootSemanticsNode: true',
          'item owner is owner: true',
          'lookup by id: Item',
          'updates sent: 1',
        ]),
      );
    });
    // SemanticsSortKey, SemanticsService
    test('semantics/semantics_sort_key_service_test.dart', () async {
      final result = await SendTestRunner.send(
        'semantics/semantics_sort_key_service_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'first is SemanticsSortKey: true',
          'first vs second: -1',
          'second vs first: 1',
          'announcement is a Future: true',
        ]),
      );
    });
    // BindingBase, ServicesBinding
    test('services/services_binding_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/services_binding_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'widgets binding is BindingBase: true',
          'is ServicesBinding: true',
          'same instance: true',
          'keyboard is HardwareKeyboard: true',
          'restorationManager is RestorationManager: true',
        ]),
      );
    });
  });

  group('Services: system and text editing (addtest_base9)', () {
    // SystemChrome, SystemNavigator, SystemSound
    test('services/system_chrome_navigator_sound_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/system_chrome_navigator_sound_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'latestStyle readable: true',
          'restoreSystemUIOverlays returns a Future: true',
          'play returns a Future: true',
          'routeInformationUpdated returns a Future: true',
        ]),
      );
    });
    // KeyboardInsertedContent
    test('services/keyboard_inserted_content_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/keyboard_inserted_content_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'hasData: true',
          'data length: 4',
          'bare hasData: false',
          'fromJson == bare: true',
          'fromJson == content: false',
        ]),
      );
    });
    // TextEditingDelta
    test('services/text_editing_delta_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/text_editing_delta_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'insertion: hello world @ 4',
          'deletion: "hello"',
          'decoded is replacement: true',
          'decoded applied: Hi',
        ]),
      );
    });
    // TextBoundary, LineBoundary (LineBoundary is checked after the first
    // frame; the script throws on a wrong answer)
    test('services/text_boundary_test.dart', () async {
      final result = await SendTestRunner.send(
        'services/text_boundary_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'character at 13: 13..14',
          'paragraph at 13: 11..23',
          'document at 13: 0..28',
          'paragraph leading at 13: 11',
        ]),
      );
    });
  });

  group('Widgets: animation, keep-alive, localizations (addtest_base10)', () {
    // AnimatedWidget
    test('widgets/animated_widget_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/animated_widget_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'slide: Offset(0.5, 0.0)',
          'rotation: 0.125',
          'size: 1.0',
          'all AnimatedWidget: true',
        ]),
      );
    });
    // AnimatedWidget subclassed by a script
    test('widgets/animated_widget_subclass_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/animated_widget_subclass_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'is AnimatedWidget: true',
          'listenable is the controller: true',
          'progress value: 0.25',
          'after update: 0.75',
        ]),
      );
    },
      // GEN-138 (todo gen138_alzb-script-subclass-abstract-widget): a script
      // class extending AnimatedWidget fails in both twins (run 20261226
      // flutter_extended_27, Flutter 3.50.3, tom_d4rt 1.297.1 / tom_d4rt_ast
      // 0.278.1): `Bridged superclass 'AnimatedWidget' does not have a
      // constructor named ''`; the bridges carry no constructor for the
      // abstract base (generator issue C.1). Native prints the lines below;
      // remove the skip with the fix (widgets/animated_widget_subclass_test.dart).
      skip:
          'GEN-138: a script cannot extend the abstract bridged AnimatedWidget',
    );
    // CompoundAnimation
    test('animation/compound_animation_test.dart', () async {
      final result = await SendTestRunner.send(
        'animation/compound_animation_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'max: 0.8',
          'min: 0.2',
          'mean: 0.5',
          'mean first is low: true',
          'mean status: AnimationStatus.forward',
        ]),
      );
    });
    // KeepAlive, AutomaticKeepAlive
    test('widgets/keep_alive_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/keep_alive_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'kept.keepAlive: true',
          'dropped.keepAlive: false',
          'typical ancestors: SliverWithKeepAliveWidget or TwoDimensionalViewport',
          'automatic child is Text: true',
        ]),
      );
    });
    // LocalKey
    test('foundation/local_key_test.dart', () async {
      final result = await SendTestRunner.send(
        'foundation/local_key_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'all LocalKey: true',
          'ValueKey types differ: false',
          'UniqueKey equal: false',
          'GlobalKey is LocalKey: false',
          'lookup: four',
        ]),
      );
    });
    // DefaultWidgetsLocalizations, LocalizationsDelegate
    test('widgets/widgets_localizations_delegate_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/widgets_localizations_delegate_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'type: WidgetsLocalizations',
          'supports en: true',
          'shouldReload: false',
          'textDirection: TextDirection.ltr',
          'reorderItemUp: Move up',
        ]),
      );
    });
  });

  group('Widgets: routes and transitions (addtest_base11)', () {
    // PopupRoute, LocalHistoryRoute
    test('widgets/popup_local_history_route_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/popup_local_history_route_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'opaque: false',
          'barrierLabel: Dismiss',
          'transitionDuration: 150 ms',
          'is LocalHistoryRoute: true',
          'willHandlePopInternally: false',
        ]),
      );
    });
    // PageTransitionsBuilder
    test('widgets/page_transitions_builder_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/page_transitions_builder_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'fadeUpwards: 300 ms / 300 ms',
          'openUpwards: 300 ms / 300 ms',
          'all PageTransitionsBuilder: true',
          'transition is Widget: true',
        ]),
      );
    });
    // RouteInformationProvider
    test('widgets/route_information_provider_test.dart', () async {
      final result = await SendTestRunner.send(
        'widgets/route_information_provider_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'is RouteInformationProvider: true',
          'initial path: /inbox',
          'initial query id: 3',
          'reported path: /inbox/settings',
        ]),
      );
    });
    // FlippedTweenSequence
    test('animation/flipped_tween_sequence_test.dart', () async {
      final result = await SendTestRunner.send(
        'animation/flipped_tween_sequence_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          't=0.125 plain=0.5 flipped=0.0',
          't=0.5 plain=1.0 flipped=0.0',
          't=1.0 plain=1.0 flipped=1.0',
          'is TweenSequence: true',
          'animated at 0.9: 0.6000000000000001',
        ]),
      );
    });
    // ViewPadding, RSTransform
    test('dart_ui/view_padding_rs_transform_test.dart', () async {
      final result = await SendTestRunner.send(
        'dart_ui/view_padding_rs_transform_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'zero: 0.0 0.0 0.0 0.0',
          'view padding is ViewPadding: true',
          'plain: 1.0 0.0 10.0 20.0',
          'rotated ssin: 2.000',
          'rotated tx/ty: 110.0 40.0',
        ]),
      );
    });
  });

  group('Foundation diagnostics, licenses, painting values (addtest_base12)', () {
    // ErrorSummary, ErrorHint
    test('foundation/error_hint_summary_test.dart', () async {
      final result = await SendTestRunner.send(
        'foundation/error_hint_summary_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'summary level: DiagnosticLevel.summary',
          'hint level: DiagnosticLevel.hint',
          'parts: 3',
          'message first line: The box overflowed by 12 pixels.',
          'hints: 1',
        ]),
      );
    });
    // LicenseEntry, LicenseRegistry
    test('foundation/license_entry_registry_test.dart', () async {
      final result = await SendTestRunner.send(
        'foundation/license_entry_registry_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'packages: corpus_pkg, corpus_tool',
          'paragraphs: 3',
          'paragraph indent=0: Permission is granted.',
          'licenses is a Stream: true',
        ]),
      );
    });
    // ColorSwatch
    test('painting/color_swatch_test.dart', () async {
      final result = await SendTestRunner.send(
        'painting/color_swatch_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'shade 50: ffe3f2fd',
          'missing shade: null',
          'keys: [50, 500, 900]',
          'equal swatches: true',
        ]),
      );
    });
    // GlyphInfo
    test('dart_ui/glyph_info_test.dart', () async {
      final result = await SendTestRunner.send(
        'dart_ui/glyph_info_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'made range: TextRange(start: 2, end: 3)',
          'made direction: TextDirection.rtl',
          'first glyph range: TextRange(start: 0, end: 1)',
          'last glyph range: TextRange(start: 2, end: 3)',
        ]),
      );
    });
    // ImageShader
    test('dart_ui/image_shader_test.dart', () async {
      final result = await SendTestRunner.send(
        'dart_ui/image_shader_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'image: 4 x 4',
          'is Shader: true',
          'is ImageShader: true',
        ]),
      );
    });
  });

  group('Cupertino routes, localizations, interface level (addtest_base17)', () {
    // CupertinoDialogRoute, CupertinoModalPopupRoute, CupertinoRouteTransitionMixin
    test('cupertino/cupertino_routes_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/cupertino_routes_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'dialog is PopupRoute: true',
          'popup barrierLabel: Close sheet',
          'popup transitionDuration: 335 ms',
          'page is CupertinoRouteTransitionMixin: true',
          'page transitionDuration: 500 ms',
        ]),
      );
    });
    // CupertinoLocalizations
    test('cupertino/cupertino_localizations_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/cupertino_localizations_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'datePickerMonth(3): March',
          'timerPickerHour(2): 2',
          'todayLabel: Today',
          'alertDialogLabel: Alert',
        ]),
      );
    });
    // CupertinoUserInterfaceLevel, CupertinoUserInterfaceLevelData (the level
    // read back in a nested Builder throws on a wrong answer)
    test('cupertino/cupertino_user_interface_level_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/cupertino_user_interface_level_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'elevated name: elevated',
          'base index: 0',
          'notifies base -> elevated: true',
          'notifies elevated -> elevated: false',
        ]),
      );
    });
    // CupertinoIconThemeData
    test('cupertino/cupertino_icon_theme_data_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/cupertino_icon_theme_data_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'size: 28.0',
          'color: ff007aff',
          'copyWith size: 36.0',
          'copyWith is CupertinoIconThemeData: true',
          'equal to itself copied: true',
        ]),
      );
    });
  });

  group('Cupertino scaffold background and refresh (addtest_base18)', () {
    // CupertinoPageScaffoldBackgroundColor (the color read back in a nested
    // Builder throws on a wrong answer)
    test('cupertino/cupertino_page_scaffold_background_color_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/cupertino_page_scaffold_background_color_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'sky color: ff87ceeb',
          'notifies sky -> sand: true',
          'notifies sky -> sky: false',
          'is InheritedWidget: true',
        ]),
      );
    });
    // RefreshIndicatorMode
    test('cupertino/refresh_indicator_mode_test.dart', () async {
      final result = await SendTestRunner.send(
        'cupertino/refresh_indicator_mode_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'values: [inactive, drag, armed, refresh, done]',
          'armed index: 2',
          'labels: idle / pulling / release to refresh / refreshing / done',
          'drag indicator is Widget: true',
        ]),
      );
    });
  });

  group('Rendering: paint-effect proxies (addtest_extended1)', () {
    // RenderAnimatedOpacity, RenderBackdropFilter, RenderShaderMask, RenderCustomPaint
    test('rendering/render_paint_effect_proxies_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_paint_effect_proxies_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'opacity value: 0.4',
          'backdrop blendMode: BlendMode.srcOver',
          'mask blendMode: BlendMode.modulate',
          'preferredSize: Size(60.0, 30.0)',
          'custom size without child: 60.0 x 30.0',
        ]),
      );
    });
    // RenderPhysicalModel, RenderPhysicalShape, RenderOffstage
    test('rendering/render_physical_offstage_test.dart', () async {
      final result = await SendTestRunner.send(
        'rendering/render_physical_offstage_test.dart',
      );
      SendTestRunner.expectSuccess(result);
      expect(
        result.output,
        containsAll(<String>[
          'model elevation: 4.0',
          'model borderRadius: BorderRadius.circular(6.0)',
          'shape clipper is ShapeBorderClipper: true',
          'offstage size: 0.0 x 0.0',
          'onstage size: 40.0 x 20.0',
        ]),
      );
    });
  });
}
