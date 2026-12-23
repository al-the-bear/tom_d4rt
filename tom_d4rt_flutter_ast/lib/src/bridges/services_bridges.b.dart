// D4rt Bridge - Generated file, do not edit
// Sources: 44 files
// Generated: 2026-12-23T07:39:05.350689 by tom_d4rt_generator 1.81.0

// ignore_for_file: unused_import, deprecated_member_use, prefer_function_declarations_over_variables, implementation_imports, sort_child_properties_last, non_constant_identifier_names, avoid_function_literals_in_foreach_calls, invalid_use_of_protected_member, unnecessary_non_null_assertion, invalid_use_of_visible_for_testing_member, unnecessary_cast, unused_local_variable, no_leading_underscores_for_local_identifiers, prefer_is_empty, unnecessary_question_mark, unreachable_switch_case, unintended_html_in_doc_comment, empty_constructor_bodies, prefer_const_constructors_in_immutables, prefer_final_fields, unused_field, must_call_super, no_logic_in_create_state, use_key_in_widget_constructors, annotate_overrides, non_const_argument_for_const_parameter, unnecessary_import
// ignore_for_file: type=lint, strict_raw_type, inference_failure_on_instance_creation, inference_failure_on_function_invocation

import 'package:tom_d4rt_ast/d4rt.dart';
import 'package:tom_d4rt_ast/tom_d4rt_ast.dart';
import 'dart:async';
import 'dart:developer';
import 'dart:typed_data';
import 'dart:ui' as $dart_ui;
import 'dart:ui';

import 'package:flutter/foundation.dart' as $flutter_1;
import 'package:flutter/foundation.dart' as $flutter_2;
import 'package:flutter/foundation.dart' as $flutter_3;
import 'package:flutter/foundation.dart' as $flutter_4;
import 'package:flutter/foundation.dart' as $flutter_5;
import 'package:flutter/foundation.dart' as $flutter_6;
import 'package:flutter/gestures.dart' as $flutter_7;
import 'package:flutter/scheduler.dart' as $flutter_8;
import 'package:flutter/scheduler.dart' as $flutter_9;
import 'package:flutter/services.dart' as $flutter_10;
import 'package:flutter/services.dart' as $flutter_11;
import 'package:flutter/services.dart' as $flutter_12;
import 'package:flutter/services.dart' as $flutter_13;
import 'package:flutter/services.dart' as $flutter_14;
import 'package:flutter/services.dart' as $flutter_15;
import 'package:flutter/services.dart' as $flutter_16;
import 'package:flutter/services.dart' as $flutter_17;
import 'package:flutter/services.dart' as $flutter_18;
import 'package:flutter/services.dart' as $flutter_19;
import 'package:flutter/services.dart' as $flutter_20;
import 'package:flutter/services.dart' as $flutter_21;
import 'package:flutter/services.dart' as $flutter_22;
import 'package:flutter/services.dart' as $flutter_23;
import 'package:flutter/services.dart' as $flutter_24;
import 'package:flutter/services.dart' as $flutter_25;
import 'package:flutter/services.dart' as $flutter_26;
import 'package:flutter/services.dart' as $flutter_27;
import 'package:flutter/services.dart' as $flutter_28;
import 'package:flutter/services.dart' as $flutter_29;
import 'package:flutter/services.dart' as $flutter_30;
import 'package:flutter/services.dart' as $flutter_31;
import 'package:flutter/services.dart' as $flutter_32;
import 'package:flutter/services.dart' as $flutter_33;
import 'package:flutter/services.dart' as $flutter_34;
import 'package:flutter/services.dart' as $flutter_35;
import 'package:flutter/services.dart' as $flutter_36;
import 'package:flutter/services.dart' as $flutter_37;
import 'package:flutter/services.dart' as $flutter_38;
import 'package:flutter/services.dart' as $flutter_39;
import 'package:flutter/services.dart' as $flutter_40;
import 'package:flutter/services.dart' as $flutter_41;
import 'package:flutter/services.dart' as $flutter_42;
import 'package:flutter/services.dart' as $flutter_43;
import 'package:flutter/services.dart' as $flutter_44;
import 'package:flutter/services.dart' as $flutter_45;
import 'package:flutter/services.dart' as $flutter_46;
import 'package:flutter/services.dart' as $flutter_47;
import 'package:flutter/semantics.dart' as $flutter_48;
import 'package:flutter/services.dart' as $flutter_49;
import 'package:flutter/services.dart' as $flutter_50;
import 'package:flutter/services.dart' as $flutter_51;
import 'package:flutter/services.dart' as $flutter_52;
import 'package:flutter/services.dart' as $flutter_53;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/basic_message_channel_user_bridge.dart' as $tom_d4rt_flutter_ast_1;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/scene_builder_user_bridge.dart' as $tom_d4rt_flutter_ast_2;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/state_user_bridge.dart' as $tom_d4rt_flutter_ast_3;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/strut_style_user_bridge.dart' as $tom_d4rt_flutter_ast_4;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/text_user_bridge.dart' as $tom_d4rt_flutter_ast_5;
import 'package:vector_math/vector_math_64.dart' as $vector_math_1;

/// Bridge class for flutter_services module.
class FlutterServicesBridge {
  /// Returns all bridge class definitions.
  ///
  /// Eager — building every class. Prefer [bridgeClassThunks] +
  /// [bridgeClassTypes] for lazy registration (Step #17); this remains
  /// for diagnostics and callers that need the full list.
  static List<BridgedClass> bridgeClasses() {
    return [
      _createAssetBundleBridge(),
      _createNetworkAssetBundleBridge(),
      _createCachingAssetBundleBridge(),
      _createPlatformAssetBundleBridge(),
      _createAssetManifestBridge(),
      _createAssetMetadataBridge(),
      _createAutofillHintsBridge(),
      _createAutofillConfigurationBridge(),
      _createAutofillClientBridge(),
      _createAutofillScopeBridge(),
      _createAutofillScopeMixinBridge(),
      _createTextInputTypeBridge(),
      _createTextInputConfigurationBridge(),
      _createRawFloatingCursorPointBridge(),
      _createTextEditingValueBridge(),
      _createScribbleClientBridge(),
      _createSelectionRectBridge(),
      _createTextInputStyleBridge(),
      _createTextInputConnectionBridge(),
      _createTextInputBridge(),
      _createSystemContextMenuControllerBridge(),
      _createIOSSystemContextMenuItemDataBridge(),
      _createIOSSystemContextMenuItemDataCopyBridge(),
      _createIOSSystemContextMenuItemDataCutBridge(),
      _createIOSSystemContextMenuItemDataPasteBridge(),
      _createIOSSystemContextMenuItemDataSelectAllBridge(),
      _createIOSSystemContextMenuItemDataLookUpBridge(),
      _createIOSSystemContextMenuItemDataSearchWebBridge(),
      _createIOSSystemContextMenuItemDataShareBridge(),
      _createIOSSystemContextMenuItemDataLiveTextBridge(),
      _createIOSSystemContextMenuItemDataCustomBridge(),
      _createTextSelectionDelegateBridge(),
      _createTextInputClientBridge(),
      _createDeltaTextInputClientBridge(),
      _createTextInputControlBridge(),
      _createTextEditingDeltaBridge(),
      _createTextEditingDeltaInsertionBridge(),
      _createTextEditingDeltaDeletionBridge(),
      _createTextEditingDeltaReplacementBridge(),
      _createTextEditingDeltaNonTextUpdateBridge(),
      _createBinaryMessengerBridge(),
      _createKeyboardKeyBridge(),
      _createLogicalKeyboardKeyBridge(),
      _createPhysicalKeyboardKeyBridge(),
      _createKeyEventBridge(),
      _createKeyDownEventBridge(),
      _createKeyUpEventBridge(),
      _createKeyRepeatEventBridge(),
      _createHardwareKeyboardBridge(),
      _createRestorationManagerBridge(),
      _createRestorationBucketBridge(),
      _createServicesBindingBridge(),
      _createSystemContextMenuClientBridge(),
      _createBrowserContextMenuBridge(),
      _createClipboardDataBridge(),
      _createClipboardBridge(),
      _createDeferredComponentBridge(),
      _createFlutterVersionBridge(),
      _createFontLoaderBridge(),
      _createHapticFeedbackBridge(),
      _createKeyboardInsertedContentBridge(),
      _createLiveTextBridge(),
      _createMessageCodecBridge(),
      _createMethodCallBridge(),
      _createMethodCodecBridge(),
      _createPlatformExceptionBridge(),
      _createMissingPluginExceptionBridge(),
      _createBinaryCodecBridge(),
      _createStringCodecBridge(),
      _createJSONMessageCodecBridge(),
      _createJSONMethodCodecBridge(),
      _createStandardMessageCodecBridge(),
      _createStandardMethodCodecBridge(),
      _createPointerEventBridge(),
      _createMouseCursorManagerBridge(),
      _createMouseCursorSessionBridge(),
      _createMouseCursorBridge(),
      _createSystemMouseCursorBridge(),
      _createSystemMouseCursorsBridge(),
      _createMouseTrackerAnnotationBridge(),
      _createBasicMessageChannelBridge(),
      _createMethodChannelBridge(),
      _createOptionalMethodChannelBridge(),
      _createEventChannelBridge(),
      _createPlatformViewsRegistryBridge(),
      _createPlatformViewsServiceBridge(),
      _createAndroidPointerPropertiesBridge(),
      _createAndroidPointerCoordsBridge(),
      _createAndroidMotionEventBridge(),
      _createAndroidViewControllerBridge(),
      _createSurfaceAndroidViewControllerBridge(),
      _createExpensiveAndroidViewControllerBridge(),
      _createHybridAndroidViewControllerBridge(),
      _createTextureAndroidViewControllerBridge(),
      _createDarwinPlatformViewControllerBridge(),
      _createUiKitViewControllerBridge(),
      _createAppKitViewControllerBridge(),
      _createPlatformViewControllerBridge(),
      _createPredictiveBackEventBridge(),
      _createProcessTextActionBridge(),
      _createProcessTextServiceBridge(),
      _createDefaultProcessTextServiceBridge(),
      _createScribeBridge(),
      _createSensitiveContentServiceBridge(),
      _createSuggestionSpanBridge(),
      _createSpellCheckResultsBridge(),
      _createSpellCheckServiceBridge(),
      _createDefaultSpellCheckServiceBridge(),
      _createSystemChannelsBridge(),
      _createApplicationSwitcherDescriptionBridge(),
      _createSystemUiOverlayStyleBridge(),
      _createSystemChromeBridge(),
      _createSystemNavigatorBridge(),
      _createSystemSoundBridge(),
      _createTextBoundaryBridge(),
      _createCharacterBoundaryBridge(),
      _createLineBoundaryBridge(),
      _createParagraphBoundaryBridge(),
      _createDocumentBoundaryBridge(),
      _createTextInputFormatterBridge(),
      _createFilteringTextInputFormatterBridge(),
      _createLengthLimitingTextInputFormatterBridge(),
      _createTextLayoutMetricsBridge(),
      _createUndoManagerBridge(),
      _createUndoManagerClientBridge(),
    ];
  }

  /// Returns deferred factory thunks keyed by class name.
  ///
  /// Each thunk builds one class's [BridgedClass] on demand. Plugs into
  /// the interpreter's lazy registry via [registerBridges] (Step #17).
  static Map<String, BridgedClass Function()> bridgeClassThunks() {
    return {
      'AssetBundle': _createAssetBundleBridge,
      'NetworkAssetBundle': _createNetworkAssetBundleBridge,
      'CachingAssetBundle': _createCachingAssetBundleBridge,
      'PlatformAssetBundle': _createPlatformAssetBundleBridge,
      'AssetManifest': _createAssetManifestBridge,
      'AssetMetadata': _createAssetMetadataBridge,
      'AutofillHints': _createAutofillHintsBridge,
      'AutofillConfiguration': _createAutofillConfigurationBridge,
      'AutofillClient': _createAutofillClientBridge,
      'AutofillScope': _createAutofillScopeBridge,
      'AutofillScopeMixin': _createAutofillScopeMixinBridge,
      'TextInputType': _createTextInputTypeBridge,
      'TextInputConfiguration': _createTextInputConfigurationBridge,
      'RawFloatingCursorPoint': _createRawFloatingCursorPointBridge,
      'TextEditingValue': _createTextEditingValueBridge,
      'ScribbleClient': _createScribbleClientBridge,
      'SelectionRect': _createSelectionRectBridge,
      'TextInputStyle': _createTextInputStyleBridge,
      'TextInputConnection': _createTextInputConnectionBridge,
      'TextInput': _createTextInputBridge,
      'SystemContextMenuController': _createSystemContextMenuControllerBridge,
      'IOSSystemContextMenuItemData': _createIOSSystemContextMenuItemDataBridge,
      'IOSSystemContextMenuItemDataCopy': _createIOSSystemContextMenuItemDataCopyBridge,
      'IOSSystemContextMenuItemDataCut': _createIOSSystemContextMenuItemDataCutBridge,
      'IOSSystemContextMenuItemDataPaste': _createIOSSystemContextMenuItemDataPasteBridge,
      'IOSSystemContextMenuItemDataSelectAll': _createIOSSystemContextMenuItemDataSelectAllBridge,
      'IOSSystemContextMenuItemDataLookUp': _createIOSSystemContextMenuItemDataLookUpBridge,
      'IOSSystemContextMenuItemDataSearchWeb': _createIOSSystemContextMenuItemDataSearchWebBridge,
      'IOSSystemContextMenuItemDataShare': _createIOSSystemContextMenuItemDataShareBridge,
      'IOSSystemContextMenuItemDataLiveText': _createIOSSystemContextMenuItemDataLiveTextBridge,
      'IOSSystemContextMenuItemDataCustom': _createIOSSystemContextMenuItemDataCustomBridge,
      'TextSelectionDelegate': _createTextSelectionDelegateBridge,
      'TextInputClient': _createTextInputClientBridge,
      'DeltaTextInputClient': _createDeltaTextInputClientBridge,
      'TextInputControl': _createTextInputControlBridge,
      'TextEditingDelta': _createTextEditingDeltaBridge,
      'TextEditingDeltaInsertion': _createTextEditingDeltaInsertionBridge,
      'TextEditingDeltaDeletion': _createTextEditingDeltaDeletionBridge,
      'TextEditingDeltaReplacement': _createTextEditingDeltaReplacementBridge,
      'TextEditingDeltaNonTextUpdate': _createTextEditingDeltaNonTextUpdateBridge,
      'BinaryMessenger': _createBinaryMessengerBridge,
      'KeyboardKey': _createKeyboardKeyBridge,
      'LogicalKeyboardKey': _createLogicalKeyboardKeyBridge,
      'PhysicalKeyboardKey': _createPhysicalKeyboardKeyBridge,
      'KeyEvent': _createKeyEventBridge,
      'KeyDownEvent': _createKeyDownEventBridge,
      'KeyUpEvent': _createKeyUpEventBridge,
      'KeyRepeatEvent': _createKeyRepeatEventBridge,
      'HardwareKeyboard': _createHardwareKeyboardBridge,
      'RestorationManager': _createRestorationManagerBridge,
      'RestorationBucket': _createRestorationBucketBridge,
      'ServicesBinding': _createServicesBindingBridge,
      'SystemContextMenuClient': _createSystemContextMenuClientBridge,
      'BrowserContextMenu': _createBrowserContextMenuBridge,
      'ClipboardData': _createClipboardDataBridge,
      'Clipboard': _createClipboardBridge,
      'DeferredComponent': _createDeferredComponentBridge,
      'FlutterVersion': _createFlutterVersionBridge,
      'FontLoader': _createFontLoaderBridge,
      'HapticFeedback': _createHapticFeedbackBridge,
      'KeyboardInsertedContent': _createKeyboardInsertedContentBridge,
      'LiveText': _createLiveTextBridge,
      'MessageCodec': _createMessageCodecBridge,
      'MethodCall': _createMethodCallBridge,
      'MethodCodec': _createMethodCodecBridge,
      'PlatformException': _createPlatformExceptionBridge,
      'MissingPluginException': _createMissingPluginExceptionBridge,
      'BinaryCodec': _createBinaryCodecBridge,
      'StringCodec': _createStringCodecBridge,
      'JSONMessageCodec': _createJSONMessageCodecBridge,
      'JSONMethodCodec': _createJSONMethodCodecBridge,
      'StandardMessageCodec': _createStandardMessageCodecBridge,
      'StandardMethodCodec': _createStandardMethodCodecBridge,
      'PointerEvent': _createPointerEventBridge,
      'MouseCursorManager': _createMouseCursorManagerBridge,
      'MouseCursorSession': _createMouseCursorSessionBridge,
      'MouseCursor': _createMouseCursorBridge,
      'SystemMouseCursor': _createSystemMouseCursorBridge,
      'SystemMouseCursors': _createSystemMouseCursorsBridge,
      'MouseTrackerAnnotation': _createMouseTrackerAnnotationBridge,
      'BasicMessageChannel': _createBasicMessageChannelBridge,
      'MethodChannel': _createMethodChannelBridge,
      'OptionalMethodChannel': _createOptionalMethodChannelBridge,
      'EventChannel': _createEventChannelBridge,
      'PlatformViewsRegistry': _createPlatformViewsRegistryBridge,
      'PlatformViewsService': _createPlatformViewsServiceBridge,
      'AndroidPointerProperties': _createAndroidPointerPropertiesBridge,
      'AndroidPointerCoords': _createAndroidPointerCoordsBridge,
      'AndroidMotionEvent': _createAndroidMotionEventBridge,
      'AndroidViewController': _createAndroidViewControllerBridge,
      'SurfaceAndroidViewController': _createSurfaceAndroidViewControllerBridge,
      'ExpensiveAndroidViewController': _createExpensiveAndroidViewControllerBridge,
      'HybridAndroidViewController': _createHybridAndroidViewControllerBridge,
      'TextureAndroidViewController': _createTextureAndroidViewControllerBridge,
      'DarwinPlatformViewController': _createDarwinPlatformViewControllerBridge,
      'UiKitViewController': _createUiKitViewControllerBridge,
      'AppKitViewController': _createAppKitViewControllerBridge,
      'PlatformViewController': _createPlatformViewControllerBridge,
      'PredictiveBackEvent': _createPredictiveBackEventBridge,
      'ProcessTextAction': _createProcessTextActionBridge,
      'ProcessTextService': _createProcessTextServiceBridge,
      'DefaultProcessTextService': _createDefaultProcessTextServiceBridge,
      'Scribe': _createScribeBridge,
      'SensitiveContentService': _createSensitiveContentServiceBridge,
      'SuggestionSpan': _createSuggestionSpanBridge,
      'SpellCheckResults': _createSpellCheckResultsBridge,
      'SpellCheckService': _createSpellCheckServiceBridge,
      'DefaultSpellCheckService': _createDefaultSpellCheckServiceBridge,
      'SystemChannels': _createSystemChannelsBridge,
      'ApplicationSwitcherDescription': _createApplicationSwitcherDescriptionBridge,
      'SystemUiOverlayStyle': _createSystemUiOverlayStyleBridge,
      'SystemChrome': _createSystemChromeBridge,
      'SystemNavigator': _createSystemNavigatorBridge,
      'SystemSound': _createSystemSoundBridge,
      'TextBoundary': _createTextBoundaryBridge,
      'CharacterBoundary': _createCharacterBoundaryBridge,
      'LineBoundary': _createLineBoundaryBridge,
      'ParagraphBoundary': _createParagraphBoundaryBridge,
      'DocumentBoundary': _createDocumentBoundaryBridge,
      'TextInputFormatter': _createTextInputFormatterBridge,
      'FilteringTextInputFormatter': _createFilteringTextInputFormatterBridge,
      'LengthLimitingTextInputFormatter': _createLengthLimitingTextInputFormatterBridge,
      'TextLayoutMetrics': _createTextLayoutMetricsBridge,
      'UndoManager': _createUndoManagerBridge,
      'UndoManagerClient': _createUndoManagerClientBridge,
    };
  }

  /// Returns native [Type]s keyed by class name, parallel to
  /// [bridgeClassThunks] (Step #17). Used to register the native-type
  /// lookup thunk without building the BridgedClass.
  static Map<String, Type> bridgeClassTypes() {
    return {
      'AssetBundle': $flutter_11.AssetBundle,
      'NetworkAssetBundle': $flutter_11.NetworkAssetBundle,
      'CachingAssetBundle': $flutter_11.CachingAssetBundle,
      'PlatformAssetBundle': $flutter_11.PlatformAssetBundle,
      'AssetManifest': $flutter_12.AssetManifest,
      'AssetMetadata': $flutter_12.AssetMetadata,
      'AutofillHints': $flutter_13.AutofillHints,
      'AutofillConfiguration': $flutter_13.AutofillConfiguration,
      'AutofillClient': $flutter_13.AutofillClient,
      'AutofillScope': $flutter_13.AutofillScope,
      'AutofillScopeMixin': $flutter_13.AutofillScopeMixin,
      'TextInputType': $flutter_51.TextInputType,
      'TextInputConfiguration': $flutter_51.TextInputConfiguration,
      'RawFloatingCursorPoint': $flutter_51.RawFloatingCursorPoint,
      'TextEditingValue': $flutter_51.TextEditingValue,
      'ScribbleClient': $flutter_51.ScribbleClient,
      'SelectionRect': $flutter_51.SelectionRect,
      'TextInputStyle': $flutter_51.TextInputStyle,
      'TextInputConnection': $flutter_51.TextInputConnection,
      'TextInput': $flutter_51.TextInput,
      'SystemContextMenuController': $flutter_51.SystemContextMenuController,
      'IOSSystemContextMenuItemData': $flutter_51.IOSSystemContextMenuItemData,
      'IOSSystemContextMenuItemDataCopy': $flutter_51.IOSSystemContextMenuItemDataCopy,
      'IOSSystemContextMenuItemDataCut': $flutter_51.IOSSystemContextMenuItemDataCut,
      'IOSSystemContextMenuItemDataPaste': $flutter_51.IOSSystemContextMenuItemDataPaste,
      'IOSSystemContextMenuItemDataSelectAll': $flutter_51.IOSSystemContextMenuItemDataSelectAll,
      'IOSSystemContextMenuItemDataLookUp': $flutter_51.IOSSystemContextMenuItemDataLookUp,
      'IOSSystemContextMenuItemDataSearchWeb': $flutter_51.IOSSystemContextMenuItemDataSearchWeb,
      'IOSSystemContextMenuItemDataShare': $flutter_51.IOSSystemContextMenuItemDataShare,
      'IOSSystemContextMenuItemDataLiveText': $flutter_51.IOSSystemContextMenuItemDataLiveText,
      'IOSSystemContextMenuItemDataCustom': $flutter_51.IOSSystemContextMenuItemDataCustom,
      'TextSelectionDelegate': $flutter_51.TextSelectionDelegate,
      'TextInputClient': $flutter_51.TextInputClient,
      'DeltaTextInputClient': $flutter_51.DeltaTextInputClient,
      'TextInputControl': $flutter_51.TextInputControl,
      'TextEditingDelta': $flutter_49.TextEditingDelta,
      'TextEditingDeltaInsertion': $flutter_49.TextEditingDeltaInsertion,
      'TextEditingDeltaDeletion': $flutter_49.TextEditingDeltaDeletion,
      'TextEditingDeltaReplacement': $flutter_49.TextEditingDeltaReplacement,
      'TextEditingDeltaNonTextUpdate': $flutter_49.TextEditingDeltaNonTextUpdate,
      'BinaryMessenger': $flutter_14.BinaryMessenger,
      'KeyboardKey': $flutter_26.KeyboardKey,
      'LogicalKeyboardKey': $flutter_26.LogicalKeyboardKey,
      'PhysicalKeyboardKey': $flutter_26.PhysicalKeyboardKey,
      'KeyEvent': $flutter_24.KeyEvent,
      'KeyDownEvent': $flutter_24.KeyDownEvent,
      'KeyUpEvent': $flutter_24.KeyUpEvent,
      'KeyRepeatEvent': $flutter_24.KeyRepeatEvent,
      'HardwareKeyboard': $flutter_24.HardwareKeyboard,
      'RestorationManager': $flutter_38.RestorationManager,
      'RestorationBucket': $flutter_38.RestorationBucket,
      'ServicesBinding': $flutter_15.ServicesBinding,
      'SystemContextMenuClient': $flutter_15.SystemContextMenuClient,
      'BrowserContextMenu': $flutter_16.BrowserContextMenu,
      'ClipboardData': $flutter_17.ClipboardData,
      'Clipboard': $flutter_17.Clipboard,
      'DeferredComponent': $flutter_19.DeferredComponent,
      'FlutterVersion': $flutter_21.FlutterVersion,
      'FontLoader': $flutter_22.FontLoader,
      'HapticFeedback': $flutter_23.HapticFeedback,
      'KeyboardInsertedContent': $flutter_25.KeyboardInsertedContent,
      'LiveText': $flutter_28.LiveText,
      'MessageCodec': $flutter_29.MessageCodec,
      'MethodCall': $flutter_29.MethodCall,
      'MethodCodec': $flutter_29.MethodCodec,
      'PlatformException': $flutter_29.PlatformException,
      'MissingPluginException': $flutter_29.MissingPluginException,
      'BinaryCodec': $flutter_30.BinaryCodec,
      'StringCodec': $flutter_30.StringCodec,
      'JSONMessageCodec': $flutter_30.JSONMessageCodec,
      'JSONMethodCodec': $flutter_30.JSONMethodCodec,
      'StandardMessageCodec': $flutter_30.StandardMessageCodec,
      'StandardMethodCodec': $flutter_30.StandardMethodCodec,
      'PointerEvent': $flutter_7.PointerEvent,
      'MouseCursorManager': $flutter_31.MouseCursorManager,
      'MouseCursorSession': $flutter_31.MouseCursorSession,
      'MouseCursor': $flutter_31.MouseCursor,
      'SystemMouseCursor': $flutter_31.SystemMouseCursor,
      'SystemMouseCursors': $flutter_31.SystemMouseCursors,
      'MouseTrackerAnnotation': $flutter_32.MouseTrackerAnnotation,
      'BasicMessageChannel': $flutter_33.BasicMessageChannel,
      'MethodChannel': $flutter_33.MethodChannel,
      'OptionalMethodChannel': $flutter_33.OptionalMethodChannel,
      'EventChannel': $flutter_33.EventChannel,
      'PlatformViewsRegistry': $flutter_34.PlatformViewsRegistry,
      'PlatformViewsService': $flutter_34.PlatformViewsService,
      'AndroidPointerProperties': $flutter_34.AndroidPointerProperties,
      'AndroidPointerCoords': $flutter_34.AndroidPointerCoords,
      'AndroidMotionEvent': $flutter_34.AndroidMotionEvent,
      'AndroidViewController': $flutter_34.AndroidViewController,
      'SurfaceAndroidViewController': $flutter_34.SurfaceAndroidViewController,
      'ExpensiveAndroidViewController': $flutter_34.ExpensiveAndroidViewController,
      'HybridAndroidViewController': $flutter_34.HybridAndroidViewController,
      'TextureAndroidViewController': $flutter_34.TextureAndroidViewController,
      'DarwinPlatformViewController': $flutter_34.DarwinPlatformViewController,
      'UiKitViewController': $flutter_34.UiKitViewController,
      'AppKitViewController': $flutter_34.AppKitViewController,
      'PlatformViewController': $flutter_34.PlatformViewController,
      'PredictiveBackEvent': $flutter_35.PredictiveBackEvent,
      'ProcessTextAction': $flutter_36.ProcessTextAction,
      'ProcessTextService': $flutter_36.ProcessTextService,
      'DefaultProcessTextService': $flutter_36.DefaultProcessTextService,
      'Scribe': $flutter_39.Scribe,
      'SensitiveContentService': $flutter_40.SensitiveContentService,
      'SuggestionSpan': $flutter_42.SuggestionSpan,
      'SpellCheckResults': $flutter_42.SpellCheckResults,
      'SpellCheckService': $flutter_42.SpellCheckService,
      'DefaultSpellCheckService': $flutter_42.DefaultSpellCheckService,
      'SystemChannels': $flutter_43.SystemChannels,
      'ApplicationSwitcherDescription': $flutter_44.ApplicationSwitcherDescription,
      'SystemUiOverlayStyle': $flutter_44.SystemUiOverlayStyle,
      'SystemChrome': $flutter_44.SystemChrome,
      'SystemNavigator': $flutter_45.SystemNavigator,
      'SystemSound': $flutter_46.SystemSound,
      'TextBoundary': $flutter_47.TextBoundary,
      'CharacterBoundary': $flutter_47.CharacterBoundary,
      'LineBoundary': $flutter_47.LineBoundary,
      'ParagraphBoundary': $flutter_47.ParagraphBoundary,
      'DocumentBoundary': $flutter_47.DocumentBoundary,
      'TextInputFormatter': $flutter_50.TextInputFormatter,
      'FilteringTextInputFormatter': $flutter_50.FilteringTextInputFormatter,
      'LengthLimitingTextInputFormatter': $flutter_50.LengthLimitingTextInputFormatter,
      'TextLayoutMetrics': $flutter_52.TextLayoutMetrics,
      'UndoManager': $flutter_53.UndoManager,
      'UndoManagerClient': $flutter_53.UndoManagerClient,
    };
  }

  /// Returns a map of class names to their canonical source URIs.
  ///
  /// Used for deduplication when the same class is exported through
  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).
  static Map<String, String> classSourceUris() {
    return {
      'AssetBundle': 'package:flutter/src/services/asset_bundle.dart',
      'NetworkAssetBundle': 'package:flutter/src/services/asset_bundle.dart',
      'CachingAssetBundle': 'package:flutter/src/services/asset_bundle.dart',
      'PlatformAssetBundle': 'package:flutter/src/services/asset_bundle.dart',
      'AssetManifest': 'package:flutter/src/services/asset_manifest.dart',
      'AssetMetadata': 'package:flutter/src/services/asset_manifest.dart',
      'AutofillHints': 'package:flutter/src/services/autofill.dart',
      'AutofillConfiguration': 'package:flutter/src/services/autofill.dart',
      'AutofillClient': 'package:flutter/src/services/autofill.dart',
      'AutofillScope': 'package:flutter/src/services/autofill.dart',
      'AutofillScopeMixin': 'package:flutter/src/services/autofill.dart',
      'TextInputType': 'package:flutter/src/services/text_input.dart',
      'TextInputConfiguration': 'package:flutter/src/services/text_input.dart',
      'RawFloatingCursorPoint': 'package:flutter/src/services/text_input.dart',
      'TextEditingValue': 'package:flutter/src/services/text_input.dart',
      'ScribbleClient': 'package:flutter/src/services/text_input.dart',
      'SelectionRect': 'package:flutter/src/services/text_input.dart',
      'TextInputStyle': 'package:flutter/src/services/text_input.dart',
      'TextInputConnection': 'package:flutter/src/services/text_input.dart',
      'TextInput': 'package:flutter/src/services/text_input.dart',
      'SystemContextMenuController': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemData': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataCopy': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataCut': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataPaste': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataSelectAll': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataLookUp': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataSearchWeb': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataShare': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataLiveText': 'package:flutter/src/services/text_input.dart',
      'IOSSystemContextMenuItemDataCustom': 'package:flutter/src/services/text_input.dart',
      'TextSelectionDelegate': 'package:flutter/src/services/text_input.dart',
      'TextInputClient': 'package:flutter/src/services/text_input.dart',
      'DeltaTextInputClient': 'package:flutter/src/services/text_input.dart',
      'TextInputControl': 'package:flutter/src/services/text_input.dart',
      'TextEditingDelta': 'package:flutter/src/services/text_editing_delta.dart',
      'TextEditingDeltaInsertion': 'package:flutter/src/services/text_editing_delta.dart',
      'TextEditingDeltaDeletion': 'package:flutter/src/services/text_editing_delta.dart',
      'TextEditingDeltaReplacement': 'package:flutter/src/services/text_editing_delta.dart',
      'TextEditingDeltaNonTextUpdate': 'package:flutter/src/services/text_editing_delta.dart',
      'BinaryMessenger': 'package:flutter/src/services/binary_messenger.dart',
      'KeyboardKey': 'package:flutter/src/services/keyboard_key.g.dart',
      'LogicalKeyboardKey': 'package:flutter/src/services/keyboard_key.g.dart',
      'PhysicalKeyboardKey': 'package:flutter/src/services/keyboard_key.g.dart',
      'KeyEvent': 'package:flutter/src/services/hardware_keyboard.dart',
      'KeyDownEvent': 'package:flutter/src/services/hardware_keyboard.dart',
      'KeyUpEvent': 'package:flutter/src/services/hardware_keyboard.dart',
      'KeyRepeatEvent': 'package:flutter/src/services/hardware_keyboard.dart',
      'HardwareKeyboard': 'package:flutter/src/services/hardware_keyboard.dart',
      'RestorationManager': 'package:flutter/src/services/restoration.dart',
      'RestorationBucket': 'package:flutter/src/services/restoration.dart',
      'ServicesBinding': 'package:flutter/src/services/binding.dart',
      'SystemContextMenuClient': 'package:flutter/src/services/binding.dart',
      'BrowserContextMenu': 'package:flutter/src/services/browser_context_menu.dart',
      'ClipboardData': 'package:flutter/src/services/clipboard.dart',
      'Clipboard': 'package:flutter/src/services/clipboard.dart',
      'DeferredComponent': 'package:flutter/src/services/deferred_component.dart',
      'FlutterVersion': 'package:flutter/src/services/flutter_version.dart',
      'FontLoader': 'package:flutter/src/services/font_loader.dart',
      'HapticFeedback': 'package:flutter/src/services/haptic_feedback.dart',
      'KeyboardInsertedContent': 'package:flutter/src/services/keyboard_inserted_content.dart',
      'LiveText': 'package:flutter/src/services/live_text.dart',
      'MessageCodec': 'package:flutter/src/services/message_codec.dart',
      'MethodCall': 'package:flutter/src/services/message_codec.dart',
      'MethodCodec': 'package:flutter/src/services/message_codec.dart',
      'PlatformException': 'package:flutter/src/services/message_codec.dart',
      'MissingPluginException': 'package:flutter/src/services/message_codec.dart',
      'BinaryCodec': 'package:flutter/src/services/message_codecs.dart',
      'StringCodec': 'package:flutter/src/services/message_codecs.dart',
      'JSONMessageCodec': 'package:flutter/src/services/message_codecs.dart',
      'JSONMethodCodec': 'package:flutter/src/services/message_codecs.dart',
      'StandardMessageCodec': 'package:flutter/src/services/message_codecs.dart',
      'StandardMethodCodec': 'package:flutter/src/services/message_codecs.dart',
      'PointerEvent': 'package:flutter/src/gestures/events.dart',
      'MouseCursorManager': 'package:flutter/src/services/mouse_cursor.dart',
      'MouseCursorSession': 'package:flutter/src/services/mouse_cursor.dart',
      'MouseCursor': 'package:flutter/src/services/mouse_cursor.dart',
      'SystemMouseCursor': 'package:flutter/src/services/mouse_cursor.dart',
      'SystemMouseCursors': 'package:flutter/src/services/mouse_cursor.dart',
      'MouseTrackerAnnotation': 'package:flutter/src/services/mouse_tracking.dart',
      'BasicMessageChannel': 'package:flutter/src/services/platform_channel.dart',
      'MethodChannel': 'package:flutter/src/services/platform_channel.dart',
      'OptionalMethodChannel': 'package:flutter/src/services/platform_channel.dart',
      'EventChannel': 'package:flutter/src/services/platform_channel.dart',
      'PlatformViewsRegistry': 'package:flutter/src/services/platform_views.dart',
      'PlatformViewsService': 'package:flutter/src/services/platform_views.dart',
      'AndroidPointerProperties': 'package:flutter/src/services/platform_views.dart',
      'AndroidPointerCoords': 'package:flutter/src/services/platform_views.dart',
      'AndroidMotionEvent': 'package:flutter/src/services/platform_views.dart',
      'AndroidViewController': 'package:flutter/src/services/platform_views.dart',
      'SurfaceAndroidViewController': 'package:flutter/src/services/platform_views.dart',
      'ExpensiveAndroidViewController': 'package:flutter/src/services/platform_views.dart',
      'HybridAndroidViewController': 'package:flutter/src/services/platform_views.dart',
      'TextureAndroidViewController': 'package:flutter/src/services/platform_views.dart',
      'DarwinPlatformViewController': 'package:flutter/src/services/platform_views.dart',
      'UiKitViewController': 'package:flutter/src/services/platform_views.dart',
      'AppKitViewController': 'package:flutter/src/services/platform_views.dart',
      'PlatformViewController': 'package:flutter/src/services/platform_views.dart',
      'PredictiveBackEvent': 'package:flutter/src/services/predictive_back_event.dart',
      'ProcessTextAction': 'package:flutter/src/services/process_text.dart',
      'ProcessTextService': 'package:flutter/src/services/process_text.dart',
      'DefaultProcessTextService': 'package:flutter/src/services/process_text.dart',
      'Scribe': 'package:flutter/src/services/scribe.dart',
      'SensitiveContentService': 'package:flutter/src/services/sensitive_content.dart',
      'SuggestionSpan': 'package:flutter/src/services/spell_check.dart',
      'SpellCheckResults': 'package:flutter/src/services/spell_check.dart',
      'SpellCheckService': 'package:flutter/src/services/spell_check.dart',
      'DefaultSpellCheckService': 'package:flutter/src/services/spell_check.dart',
      'SystemChannels': 'package:flutter/src/services/system_channels.dart',
      'ApplicationSwitcherDescription': 'package:flutter/src/services/system_chrome.dart',
      'SystemUiOverlayStyle': 'package:flutter/src/services/system_chrome.dart',
      'SystemChrome': 'package:flutter/src/services/system_chrome.dart',
      'SystemNavigator': 'package:flutter/src/services/system_navigator.dart',
      'SystemSound': 'package:flutter/src/services/system_sound.dart',
      'TextBoundary': 'package:flutter/src/services/text_boundary.dart',
      'CharacterBoundary': 'package:flutter/src/services/text_boundary.dart',
      'LineBoundary': 'package:flutter/src/services/text_boundary.dart',
      'ParagraphBoundary': 'package:flutter/src/services/text_boundary.dart',
      'DocumentBoundary': 'package:flutter/src/services/text_boundary.dart',
      'TextInputFormatter': 'package:flutter/src/services/text_formatter.dart',
      'FilteringTextInputFormatter': 'package:flutter/src/services/text_formatter.dart',
      'LengthLimitingTextInputFormatter': 'package:flutter/src/services/text_formatter.dart',
      'TextLayoutMetrics': 'package:flutter/src/services/text_layout_metrics.dart',
      'UndoManager': 'package:flutter/src/services/undo_manager.dart',
      'UndoManagerClient': 'package:flutter/src/services/undo_manager.dart',
    };
  }

  /// Returns a map of class names to their flattened (transitive)
  /// native supertype names (superclasses, interfaces and mixins).
  ///
  /// Fed to `BridgedClass.registerSupertypes` so interpreted subclasses
  /// of bridged classes pass `is`/subtype checks against bridged
  /// ancestors and the interface-proxy supertype walk resolves up the
  /// chain.
  static Map<String, List<String>> classSupertypes() {
    return {
      'NetworkAssetBundle': ['AssetBundle'],
      'CachingAssetBundle': ['AssetBundle'],
      'PlatformAssetBundle': ['CachingAssetBundle', 'AssetBundle'],
      'AutofillScopeMixin': ['AutofillScope'],
      'TextInputStyle': ['Diagnosticable'],
      'SystemContextMenuController': ['SystemContextMenuClient', 'Diagnosticable'],
      'IOSSystemContextMenuItemDataCopy': ['IOSSystemContextMenuItemData'],
      'IOSSystemContextMenuItemDataCut': ['IOSSystemContextMenuItemData'],
      'IOSSystemContextMenuItemDataPaste': ['IOSSystemContextMenuItemData'],
      'IOSSystemContextMenuItemDataSelectAll': ['IOSSystemContextMenuItemData'],
      'IOSSystemContextMenuItemDataLookUp': ['IOSSystemContextMenuItemData', 'Diagnosticable'],
      'IOSSystemContextMenuItemDataSearchWeb': ['IOSSystemContextMenuItemData', 'Diagnosticable'],
      'IOSSystemContextMenuItemDataShare': ['IOSSystemContextMenuItemData', 'Diagnosticable'],
      'IOSSystemContextMenuItemDataLiveText': ['IOSSystemContextMenuItemData'],
      'IOSSystemContextMenuItemDataCustom': ['IOSSystemContextMenuItemData', 'Diagnosticable'],
      'DeltaTextInputClient': ['TextInputClient'],
      'TextEditingDelta': ['Diagnosticable'],
      'TextEditingDeltaInsertion': ['TextEditingDelta', 'Diagnosticable'],
      'TextEditingDeltaDeletion': ['TextEditingDelta', 'Diagnosticable'],
      'TextEditingDeltaReplacement': ['TextEditingDelta', 'Diagnosticable'],
      'TextEditingDeltaNonTextUpdate': ['TextEditingDelta', 'Diagnosticable'],
      'KeyboardKey': ['Diagnosticable'],
      'LogicalKeyboardKey': ['KeyboardKey', 'Diagnosticable'],
      'PhysicalKeyboardKey': ['KeyboardKey', 'Diagnosticable'],
      'KeyEvent': ['Diagnosticable'],
      'KeyDownEvent': ['KeyEvent', 'Diagnosticable'],
      'KeyUpEvent': ['KeyEvent', 'Diagnosticable'],
      'KeyRepeatEvent': ['KeyEvent', 'Diagnosticable'],
      'RestorationManager': ['ChangeNotifier', 'Listenable'],
      'ServicesBinding': ['BindingBase', 'SchedulerBinding'],
      'PlatformException': ['Exception'],
      'MissingPluginException': ['Exception'],
      'BinaryCodec': ['MessageCodec'],
      'StringCodec': ['MessageCodec'],
      'JSONMessageCodec': ['MessageCodec'],
      'JSONMethodCodec': ['MethodCodec'],
      'StandardMessageCodec': ['MessageCodec'],
      'StandardMethodCodec': ['MethodCodec'],
      'PointerEvent': ['Diagnosticable'],
      'MouseCursor': ['Diagnosticable'],
      'SystemMouseCursor': ['MouseCursor', 'Diagnosticable'],
      'MouseTrackerAnnotation': ['Diagnosticable'],
      'OptionalMethodChannel': ['MethodChannel'],
      'AndroidViewController': ['PlatformViewController'],
      'SurfaceAndroidViewController': ['AndroidViewController', 'PlatformViewController'],
      'ExpensiveAndroidViewController': ['AndroidViewController', 'PlatformViewController'],
      'HybridAndroidViewController': ['AndroidViewController', 'PlatformViewController'],
      'TextureAndroidViewController': ['AndroidViewController', 'PlatformViewController'],
      'UiKitViewController': ['DarwinPlatformViewController'],
      'AppKitViewController': ['DarwinPlatformViewController'],
      'DefaultProcessTextService': ['ProcessTextService'],
      'DefaultSpellCheckService': ['SpellCheckService'],
      'SystemUiOverlayStyle': ['Diagnosticable'],
      'CharacterBoundary': ['TextBoundary'],
      'LineBoundary': ['TextBoundary'],
      'ParagraphBoundary': ['TextBoundary'],
      'DocumentBoundary': ['TextBoundary'],
      'FilteringTextInputFormatter': ['TextInputFormatter'],
      'LengthLimitingTextInputFormatter': ['TextInputFormatter'],
    };
  }

  /// Returns a map of type alias names to their target class names.
  ///
  /// Type aliases like `typedef MaterialStateProperty<T> = WidgetStateProperty<T>`
  /// are registered so that code using the alias name can resolve to the
  /// bridged class under its canonical name.
  static Map<String, String> classAliases() {
    return {
    };
  }

  /// Returns the list of function typedef names declared in this library.
  ///
  /// Function typedefs like `typedef VoidCallback = void Function()` are
  /// registered so that they can be used as type arguments in D4rt scripts.
  static List<String> functionTypedefs() {
    return [
      'MessageHandler',
      'KeyEventCallback',
      'SystemUiChangeCallback',
      'AsyncCallback',
      'AsyncValueGetter',
      'AsyncValueSetter',
      'ServiceExtensionCallback',
      'SchedulingStrategy',
      'TaskCallback',
      'FrameCallback',
      'RespondPointerEventCallback',
      'PointerRoute',
      'PointerSignalResolvedCallback',
      'InformationCollector',
      'IterableFilter',
      'DevicePixelRatioGetter',
      'GestureDragDownCallback',
      'GestureDragStartCallback',
      'GestureDragUpdateCallback',
      'AllowedButtonsFilter',
      'RecognizerCallback',
      'GestureForcePressStartCallback',
      'GestureForcePressPeakCallback',
      'GestureForcePressUpdateCallback',
      'GestureForcePressEndCallback',
      'GestureForceInterpolation',
      'GestureLongPressDownCallback',
      'GestureLongPressCancelCallback',
      'GestureLongPressCallback',
      'GestureLongPressUpCallback',
      'GestureLongPressStartCallback',
      'GestureLongPressMoveUpdateCallback',
      'GestureLongPressEndCallback',
      'GestureDragEndCallback',
      'GestureDragCancelCallback',
      'GestureVelocityTrackerBuilder',
      'GestureMultiDragStartCallback',
      'GestureTapDownCallback',
      'GestureTapUpCallback',
      'GestureTapCallback',
      'GestureTapMoveCallback',
      'GestureTapCancelCallback',
      'GestureDoubleTapCallback',
      'GestureMultiTapDownCallback',
      'GestureMultiTapUpCallback',
      'GestureMultiTapCallback',
      'GestureMultiTapCancelCallback',
      'GestureSerialTapDownCallback',
      'GestureSerialTapCancelCallback',
      'GestureSerialTapUpCallback',
      'HandleEventCallback',
      'GestureScaleStartCallback',
      'GestureScaleUpdateCallback',
      'GestureScaleEndCallback',
      'GestureTapDragDownCallback',
      'GestureTapDragUpCallback',
      'GestureTapDragStartCallback',
      'GestureTapDragUpdateCallback',
      'GestureTapDragEndCallback',
      'GestureCancelCallback',
      'PointerEnterEventListener',
      'PointerExitEventListener',
      'PointerHoverEventListener',
      'PointTransformer',
      'PlatformViewCreatedCallback',
      'UntilPredicate',
      'TextInputFormatFunction',
    ];
  }

  /// Positional arity of each function typedef in [functionTypedefs].
  static Map<String, ({int required, int max})> functionTypedefArity() {
    return {
      'MessageHandler': (required: 1, max: 1),
      'KeyEventCallback': (required: 1, max: 1),
      'SystemUiChangeCallback': (required: 1, max: 1),
      'AsyncCallback': (required: 0, max: 0),
      'AsyncValueGetter': (required: 0, max: 0),
      'AsyncValueSetter': (required: 1, max: 1),
      'ServiceExtensionCallback': (required: 1, max: 1),
      'SchedulingStrategy': (required: 0, max: 0),
      'TaskCallback': (required: 0, max: 0),
      'FrameCallback': (required: 1, max: 1),
      'RespondPointerEventCallback': (required: 0, max: 0),
      'PointerRoute': (required: 1, max: 1),
      'PointerSignalResolvedCallback': (required: 1, max: 1),
      'InformationCollector': (required: 0, max: 0),
      'IterableFilter': (required: 1, max: 1),
      'DevicePixelRatioGetter': (required: 1, max: 1),
      'GestureDragDownCallback': (required: 1, max: 1),
      'GestureDragStartCallback': (required: 1, max: 1),
      'GestureDragUpdateCallback': (required: 1, max: 1),
      'AllowedButtonsFilter': (required: 1, max: 1),
      'RecognizerCallback': (required: 0, max: 0),
      'GestureForcePressStartCallback': (required: 1, max: 1),
      'GestureForcePressPeakCallback': (required: 1, max: 1),
      'GestureForcePressUpdateCallback': (required: 1, max: 1),
      'GestureForcePressEndCallback': (required: 1, max: 1),
      'GestureForceInterpolation': (required: 3, max: 3),
      'GestureLongPressDownCallback': (required: 1, max: 1),
      'GestureLongPressCancelCallback': (required: 0, max: 0),
      'GestureLongPressCallback': (required: 0, max: 0),
      'GestureLongPressUpCallback': (required: 0, max: 0),
      'GestureLongPressStartCallback': (required: 1, max: 1),
      'GestureLongPressMoveUpdateCallback': (required: 1, max: 1),
      'GestureLongPressEndCallback': (required: 1, max: 1),
      'GestureDragEndCallback': (required: 1, max: 1),
      'GestureDragCancelCallback': (required: 0, max: 0),
      'GestureVelocityTrackerBuilder': (required: 1, max: 1),
      'GestureMultiDragStartCallback': (required: 1, max: 1),
      'GestureTapDownCallback': (required: 1, max: 1),
      'GestureTapUpCallback': (required: 1, max: 1),
      'GestureTapCallback': (required: 0, max: 0),
      'GestureTapMoveCallback': (required: 1, max: 1),
      'GestureTapCancelCallback': (required: 0, max: 0),
      'GestureDoubleTapCallback': (required: 0, max: 0),
      'GestureMultiTapDownCallback': (required: 2, max: 2),
      'GestureMultiTapUpCallback': (required: 2, max: 2),
      'GestureMultiTapCallback': (required: 1, max: 1),
      'GestureMultiTapCancelCallback': (required: 1, max: 1),
      'GestureSerialTapDownCallback': (required: 1, max: 1),
      'GestureSerialTapCancelCallback': (required: 1, max: 1),
      'GestureSerialTapUpCallback': (required: 1, max: 1),
      'HandleEventCallback': (required: 1, max: 1),
      'GestureScaleStartCallback': (required: 1, max: 1),
      'GestureScaleUpdateCallback': (required: 1, max: 1),
      'GestureScaleEndCallback': (required: 1, max: 1),
      'GestureTapDragDownCallback': (required: 1, max: 1),
      'GestureTapDragUpCallback': (required: 1, max: 1),
      'GestureTapDragStartCallback': (required: 1, max: 1),
      'GestureTapDragUpdateCallback': (required: 1, max: 1),
      'GestureTapDragEndCallback': (required: 1, max: 1),
      'GestureCancelCallback': (required: 0, max: 0),
      'PointerEnterEventListener': (required: 1, max: 1),
      'PointerExitEventListener': (required: 1, max: 1),
      'PointerHoverEventListener': (required: 1, max: 1),
      'PointTransformer': (required: 1, max: 1),
      'PlatformViewCreatedCallback': (required: 1, max: 1),
      'UntilPredicate': (required: 2, max: 2),
      'TextInputFormatFunction': (required: 2, max: 2),
    };
  }

  /// Returns all bridged enum definitions.
  static List<BridgedEnumDefinition> bridgedEnums() {
    return [
      BridgedEnumDefinition<$flutter_51.SmartDashesType>(
        name: 'SmartDashesType',
        values: $flutter_51.SmartDashesType.values,
      ),
      BridgedEnumDefinition<$flutter_51.SmartQuotesType>(
        name: 'SmartQuotesType',
        values: $flutter_51.SmartQuotesType.values,
      ),
      BridgedEnumDefinition<$flutter_51.TextInputAction>(
        name: 'TextInputAction',
        values: $flutter_51.TextInputAction.values,
      ),
      BridgedEnumDefinition<$flutter_51.TextCapitalization>(
        name: 'TextCapitalization',
        values: $flutter_51.TextCapitalization.values,
      ),
      BridgedEnumDefinition<$flutter_51.FloatingCursorDragState>(
        name: 'FloatingCursorDragState',
        values: $flutter_51.FloatingCursorDragState.values,
      ),
      BridgedEnumDefinition<$flutter_51.SelectionChangedCause>(
        name: 'SelectionChangedCause',
        values: $flutter_51.SelectionChangedCause.values,
        staticGetters: {
          'scribble': () => $flutter_51.SelectionChangedCause.scribble,
        },
      ),
      BridgedEnumDefinition<$flutter_24.KeyboardLockMode>(
        name: 'KeyboardLockMode',
        values: $flutter_24.KeyboardLockMode.values,
        getters: {
          'logicalKey': (visitor, target) => (target as $flutter_24.KeyboardLockMode).logicalKey,
        },
        staticMethods: {
          'findLockByLogicalKey': (visitor, positional, named, typeArgs) {
            return Function.apply($flutter_24.KeyboardLockMode.findLockByLogicalKey, positional, named.map((k, v) => MapEntry(Symbol(k), v)));
          },
        },
      ),
      BridgedEnumDefinition<$flutter_34.UiKitViewGestureBlockingPolicy>(
        name: 'UiKitViewGestureBlockingPolicy',
        values: $flutter_34.UiKitViewGestureBlockingPolicy.values,
      ),
      BridgedEnumDefinition<$flutter_35.SwipeEdge>(
        name: 'SwipeEdge',
        values: $flutter_35.SwipeEdge.values,
      ),
      BridgedEnumDefinition<$flutter_40.ContentSensitivity>(
        name: 'ContentSensitivity',
        values: $flutter_40.ContentSensitivity.values,
      ),
      BridgedEnumDefinition<$flutter_41.ServicesServiceExtensions>(
        name: 'ServicesServiceExtensions',
        values: $flutter_41.ServicesServiceExtensions.values,
      ),
      BridgedEnumDefinition<$flutter_44.DeviceOrientation>(
        name: 'DeviceOrientation',
        values: $flutter_44.DeviceOrientation.values,
      ),
      BridgedEnumDefinition<$flutter_44.SystemUiOverlay>(
        name: 'SystemUiOverlay',
        values: $flutter_44.SystemUiOverlay.values,
      ),
      BridgedEnumDefinition<$flutter_44.SystemUiMode>(
        name: 'SystemUiMode',
        values: $flutter_44.SystemUiMode.values,
      ),
      BridgedEnumDefinition<$flutter_46.SystemSoundType>(
        name: 'SystemSoundType',
        values: $flutter_46.SystemSoundType.values,
      ),
      BridgedEnumDefinition<$flutter_50.MaxLengthEnforcement>(
        name: 'MaxLengthEnforcement',
        values: $flutter_50.MaxLengthEnforcement.values,
      ),
      BridgedEnumDefinition<$flutter_53.UndoDirection>(
        name: 'UndoDirection',
        values: $flutter_53.UndoDirection.values,
      ),
    ];
  }

  /// Returns a map of enum names to their canonical source URIs.
  ///
  /// Used for deduplication when the same enum is exported through
  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).
  static Map<String, String> enumSourceUris() {
    return {
      'SmartDashesType': 'package:flutter/src/services/text_input.dart',
      'SmartQuotesType': 'package:flutter/src/services/text_input.dart',
      'TextInputAction': 'package:flutter/src/services/text_input.dart',
      'TextCapitalization': 'package:flutter/src/services/text_input.dart',
      'FloatingCursorDragState': 'package:flutter/src/services/text_input.dart',
      'SelectionChangedCause': 'package:flutter/src/services/text_input.dart',
      'KeyboardLockMode': 'package:flutter/src/services/hardware_keyboard.dart',
      'UiKitViewGestureBlockingPolicy': 'package:flutter/src/services/platform_views.dart',
      'SwipeEdge': 'package:flutter/src/services/predictive_back_event.dart',
      'ContentSensitivity': 'package:flutter/src/services/sensitive_content.dart',
      'ServicesServiceExtensions': 'package:flutter/src/services/service_extensions.dart',
      'DeviceOrientation': 'package:flutter/src/services/system_chrome.dart',
      'SystemUiOverlay': 'package:flutter/src/services/system_chrome.dart',
      'SystemUiMode': 'package:flutter/src/services/system_chrome.dart',
      'SystemSoundType': 'package:flutter/src/services/system_sound.dart',
      'MaxLengthEnforcement': 'package:flutter/src/services/text_formatter.dart',
      'UndoDirection': 'package:flutter/src/services/undo_manager.dart',
    };
  }

  /// Returns all bridged extension definitions.
  static List<BridgedExtensionDefinition> bridgedExtensions() {
    return [
    ];
  }

  /// Returns a map of extension identifiers to their canonical source URIs.
  static Map<String, String> extensionSourceUris() {
    return {
    };
  }

  /// GEN-107: Library re-exports declared by the bridged source
  /// libraries. Each tuple mirrors a Dart `export '…'` directive.
  /// Consumed by `registerBridges` via `D4rt.registerLibraryReExport`
  /// (mirrored on `D4rtRunner` in tom_d4rt_ast).
  static List<({String source, String target, Set<String>? show, Set<String>? hide})>
  bridgeReExports() {
    return [
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/app_version.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/asset_bundle.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/asset_manifest.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/autofill.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/binary_messenger.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/binding.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/browser_context_menu.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/clipboard.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/debug.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/deferred_component.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/flavor.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/flutter_version.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/font_loader.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/haptic_feedback.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/hardware_keyboard.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/keyboard_inserted_content.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/keyboard_maps.g.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/live_text.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/message_codec.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/message_codecs.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/mouse_cursor.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/mouse_tracking.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/platform_channel.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/platform_views.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/predictive_back_event.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/process_text.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_android.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_fuchsia.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_ios.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_linux.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_macos.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_web.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/raw_keyboard_windows.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/restoration.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/scribe.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/sensitive_content.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/service_extensions.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/spell_check.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/system_channels.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/system_chrome.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/system_navigator.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/system_sound.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/text_boundary.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/text_editing.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/text_editing_delta.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/text_formatter.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/text_input.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/text_layout_metrics.dart', show: null, hide: null),
      (source: 'package:flutter/services.dart', target: 'package:flutter/src/services/undo_manager.dart', show: null, hide: null),
      (source: 'package:flutter/src/services/asset_bundle.dart', target: 'dart:typed_data', show: {'ByteData'}, hide: null),
      (source: 'package:flutter/src/services/autofill.dart', target: 'package:flutter/src/services/text_input.dart', show: {'TextEditingValue', 'TextInputClient', 'TextInputConfiguration', 'TextInputConnection'}, hide: null),
      (source: 'package:flutter/src/services/text_input.dart', target: 'package:vector_math/vector_math_64.dart', show: {'Matrix4'}, hide: null),
      (source: 'package:flutter/src/services/text_input.dart', target: 'package:flutter/src/services/autofill.dart', show: {'AutofillConfiguration', 'AutofillScope'}, hide: null),
      (source: 'package:flutter/src/services/text_input.dart', target: 'package:flutter/src/services/text_editing.dart', show: {'TextSelection'}, hide: null),
      (source: 'package:flutter/src/services/text_editing_delta.dart', target: 'package:flutter/src/services/text_editing.dart', show: {'TextSelection'}, hide: null),
      (source: 'package:flutter/src/services/text_editing_delta.dart', target: 'package:flutter/src/services/text_input.dart', show: {'TextEditingValue'}, hide: null),
      (source: 'package:flutter/src/services/binary_messenger.dart', target: 'dart:typed_data', show: {'ByteData'}, hide: null),
      (source: 'package:flutter/src/services/keyboard_key.g.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/hardware_keyboard.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/hardware_keyboard.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/restoration.dart', target: 'dart:typed_data', show: {'Uint8List'}, hide: null),
      (source: 'package:flutter/src/services/binding.dart', target: 'package:flutter/src/services/binary_messenger.dart', show: {'BinaryMessenger'}, hide: null),
      (source: 'package:flutter/src/services/binding.dart', target: 'package:flutter/src/services/hardware_keyboard.dart', show: {'HardwareKeyboard', 'KeyEventManager'}, hide: null),
      (source: 'package:flutter/src/services/binding.dart', target: 'package:flutter/src/services/restoration.dart', show: {'RestorationManager'}, hide: null),
      (source: 'package:flutter/src/services/debug.dart', target: 'package:flutter/src/services/hardware_keyboard.dart', show: {'KeyDataTransitMode'}, hide: null),
      (source: 'package:flutter/src/services/font_loader.dart', target: 'dart:typed_data', show: {'ByteData'}, hide: null),
      (source: 'package:flutter/src/services/keyboard_maps.g.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/message_codec.dart', target: 'dart:typed_data', show: {'ByteData'}, hide: null),
      (source: 'package:flutter/src/services/message_codecs.dart', target: 'dart:typed_data', show: {'ByteData'}, hide: null),
      (source: 'package:flutter/src/services/message_codecs.dart', target: 'package:flutter/foundation.dart', show: {'ReadBuffer', 'WriteBuffer'}, hide: null),
      (source: 'package:flutter/src/services/message_codecs.dart', target: 'package:flutter/src/services/message_codec.dart', show: {'MethodCall'}, hide: null),
      (source: 'package:flutter/src/gestures/events.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/gestures/events.dart', target: 'package:vector_math/vector_math_64.dart', show: {'Matrix4'}, hide: null),
      (source: 'package:flutter/src/gestures/events.dart', target: 'package:flutter/src/gestures/gesture_settings.dart', show: {'DeviceGestureSettings'}, hide: null),
      (source: 'package:flutter/src/gestures/hit_test.dart', target: 'package:vector_math/vector_math_64.dart', show: {'Matrix4'}, hide: null),
      (source: 'package:flutter/src/gestures/hit_test.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/pointer_router.dart', target: 'package:vector_math/vector_math_64.dart', show: {'Matrix4'}, hide: null),
      (source: 'package:flutter/src/gestures/pointer_router.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/pointer_signal_resolver.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerSignalEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/binding.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticsNode', 'InformationCollector'}, hide: null),
      (source: 'package:flutter/src/gestures/binding.dart', target: 'package:flutter/src/gestures/arena.dart', show: {'GestureArenaManager'}, hide: null),
      (source: 'package:flutter/src/gestures/binding.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/binding.dart', target: 'package:flutter/src/gestures/hit_test.dart', show: {'HitTestEntry', 'HitTestResult', 'HitTestTarget'}, hide: null),
      (source: 'package:flutter/src/gestures/binding.dart', target: 'package:flutter/src/gestures/pointer_router.dart', show: {'PointerRouter'}, hide: null),
      (source: 'package:flutter/src/gestures/binding.dart', target: 'package:flutter/src/gestures/pointer_signal_resolver.dart', show: {'PointerSignalResolver'}, hide: null),
      (source: 'package:flutter/src/gestures/converter.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/drag_details.dart', target: 'package:flutter/src/gestures/velocity_tracker.dart', show: {'Velocity'}, hide: null),
      (source: 'package:flutter/src/gestures/drag.dart', target: 'package:flutter/src/gestures/drag_details.dart', show: {'DragEndDetails', 'DragUpdateDetails'}, hide: null),
      (source: 'package:flutter/src/gestures/eager.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent', 'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/force_press.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent', 'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/long_press.dart', target: 'package:flutter/src/gestures/arena.dart', show: {'GestureDisposition'}, hide: null),
      (source: 'package:flutter/src/gestures/long_press.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent', 'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/long_press.dart', target: 'package:flutter/src/gestures/velocity_tracker.dart', show: {'Velocity'}, hide: null),
      (source: 'package:flutter/src/gestures/team.dart', target: 'package:flutter/src/gestures/arena.dart', show: {'GestureArenaEntry', 'GestureArenaMember'}, hide: null),
      (source: 'package:flutter/src/gestures/recognizer.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/gestures/recognizer.dart', target: 'package:vector_math/vector_math_64.dart', show: {'Matrix4'}, hide: null),
      (source: 'package:flutter/src/gestures/recognizer.dart', target: 'package:flutter/src/gestures/arena.dart', show: {'GestureDisposition'}, hide: null),
      (source: 'package:flutter/src/gestures/recognizer.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent', 'PointerEvent', 'PointerPanZoomStartEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/recognizer.dart', target: 'package:flutter/src/gestures/gesture_settings.dart', show: {'DeviceGestureSettings'}, hide: null),
      (source: 'package:flutter/src/gestures/recognizer.dart', target: 'package:flutter/src/gestures/team.dart', show: {'GestureArenaTeam'}, hide: null),
      (source: 'package:flutter/src/gestures/monodrag.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/gestures/monodrag.dart', target: 'package:flutter/src/gestures/drag.dart', show: {'DragEndDetails', 'DragUpdateDetails'}, hide: null),
      (source: 'package:flutter/src/gestures/monodrag.dart', target: 'package:flutter/src/gestures/drag_details.dart', show: {'DragDownDetails', 'DragStartDetails', 'DragUpdateDetails', 'GestureDragDownCallback', 'GestureDragStartCallback', 'GestureDragUpdateCallback'}, hide: null),
      (source: 'package:flutter/src/gestures/monodrag.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent', 'PointerEvent', 'PointerPanZoomStartEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/monodrag.dart', target: 'package:flutter/src/gestures/recognizer.dart', show: {'DragStartBehavior'}, hide: null),
      (source: 'package:flutter/src/gestures/monodrag.dart', target: 'package:flutter/src/gestures/velocity_tracker.dart', show: {'VelocityEstimate', 'VelocityTracker'}, hide: null),
      (source: 'package:flutter/src/gestures/multidrag.dart', target: 'package:flutter/src/gestures/arena.dart', show: {'GestureDisposition'}, hide: null),
      (source: 'package:flutter/src/gestures/multidrag.dart', target: 'package:flutter/src/gestures/drag.dart', show: {'Drag'}, hide: null),
      (source: 'package:flutter/src/gestures/multidrag.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/multidrag.dart', target: 'package:flutter/src/gestures/gesture_settings.dart', show: {'DeviceGestureSettings'}, hide: null),
      (source: 'package:flutter/src/gestures/tap.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/gestures/tap.dart', target: 'package:vector_math/vector_math_64.dart', show: {'Matrix4'}, hide: null),
      (source: 'package:flutter/src/gestures/tap.dart', target: 'package:flutter/src/gestures/arena.dart', show: {'GestureDisposition'}, hide: null),
      (source: 'package:flutter/src/gestures/tap.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerCancelEvent', 'PointerDownEvent', 'PointerEvent', 'PointerUpEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/multitap.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/multitap.dart', target: 'package:flutter/src/gestures/tap.dart', show: {'GestureTapCancelCallback', 'GestureTapDownCallback', 'TapDownDetails', 'TapUpDetails'}, hide: null),
      (source: 'package:flutter/src/gestures/resampler.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/scale.dart', target: 'package:flutter/src/gestures/events.dart', show: {'PointerDownEvent', 'PointerEvent', 'PointerPanZoomStartEvent'}, hide: null),
      (source: 'package:flutter/src/gestures/scale.dart', target: 'package:flutter/src/gestures/recognizer.dart', show: {'DragStartBehavior'}, hide: null),
      (source: 'package:flutter/src/gestures/scale.dart', target: 'package:flutter/src/gestures/velocity_tracker.dart', show: {'Velocity'}, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/arena.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/binding.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/constants.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/converter.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/debug.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/drag.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/drag_details.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/eager.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/events.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/force_press.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/gesture_details.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/gesture_settings.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/hit_test.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/long_press.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/lsq_solver.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/monodrag.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/multidrag.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/multitap.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/pointer_router.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/pointer_signal_resolver.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/recognizer.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/resampler.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/scale.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/tap.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/tap_and_drag.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/team.dart', show: null, hide: null),
      (source: 'package:flutter/gestures.dart', target: 'package:flutter/src/gestures/velocity_tracker.dart', show: null, hide: null),
      (source: 'package:flutter/src/services/mouse_cursor.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticLevel', 'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/mouse_cursor.dart', target: 'package:flutter/gestures.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/services/mouse_tracking.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/mouse_tracking.dart', target: 'package:flutter/gestures.dart', show: {'PointerEnterEvent', 'PointerExitEvent', 'PointerHoverEvent'}, hide: null),
      (source: 'package:flutter/src/services/mouse_tracking.dart', target: 'package:flutter/src/services/mouse_cursor.dart', show: {'MouseCursor'}, hide: null),
      (source: 'package:flutter/src/services/platform_channel.dart', target: 'package:flutter/src/services/_background_isolate_binary_messenger_io.dart', show: null, hide: null),
      (source: 'package:flutter/src/services/platform_channel.dart', target: 'package:flutter/src/services/binary_messenger.dart', show: {'BinaryMessenger'}, hide: null),
      (source: 'package:flutter/src/services/platform_channel.dart', target: 'package:flutter/src/services/binding.dart', show: {'RootIsolateToken'}, hide: null),
      (source: 'package:flutter/src/services/platform_channel.dart', target: 'package:flutter/src/services/message_codec.dart', show: {'MessageCodec', 'MethodCall', 'MethodCodec'}, hide: null),
      (source: 'package:flutter/src/services/platform_views.dart', target: 'package:flutter/gestures.dart', show: {'PointerEvent'}, hide: null),
      (source: 'package:flutter/src/services/platform_views.dart', target: 'package:flutter/src/services/message_codec.dart', show: {'MessageCodec'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder', 'ValueChanged'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_android.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_android.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_fuchsia.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_fuchsia.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_ios.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_ios.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_linux.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_linux.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_macos.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_macos.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_web.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_web.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_windows.dart', target: 'package:flutter/foundation.dart', show: {'DiagnosticPropertiesBuilder'}, hide: null),
      (source: 'package:flutter/src/services/raw_keyboard_windows.dart', target: 'package:flutter/src/services/keyboard_key.g.dart', show: {'LogicalKeyboardKey', 'PhysicalKeyboardKey'}, hide: null),
      (source: 'package:flutter/src/services/system_channels.dart', target: 'package:flutter/src/services/platform_channel.dart', show: {'BasicMessageChannel', 'MethodChannel'}, hide: null),
      (source: 'package:flutter/src/services/system_chrome.dart', target: 'package:flutter/src/services/binding.dart', show: {'SystemUiChangeCallback'}, hide: null),
      (source: 'package:flutter/src/services/text_formatter.dart', target: 'package:flutter/foundation.dart', show: {'TargetPlatform'}, hide: null),
      (source: 'package:flutter/src/services/text_formatter.dart', target: 'package:flutter/src/services/text_input.dart', show: {'TextEditingValue'}, hide: null),
      (source: 'package:flutter/src/services/text_layout_metrics.dart', target: 'package:flutter/src/services/text_editing.dart', show: {'TextSelection'}, hide: null),
    ];
  }

  /// Registers all bridges with an interpreter.
  ///
  /// [importPath] is the package import path that D4rt scripts will use
  /// to access these classes (e.g., 'package:my_package/my_package.dart').
  ///
  /// With [onlyOwnPackage] (a sub-package barrel, [subPackageBarrels]),
  /// only the declarations whose source is in [importPath]'s package are
  /// registered: a script importing that barrel sees what the package
  /// declares, not the whole module. (Without it, a module bridging one
  /// `package:characters` extension would put all of its classes under
  /// `package:characters/characters.dart`, which `widgets.dart` re-exports.)
  static void registerBridges(D4rt interpreter, String importPath, {bool onlyOwnPackage = false}) {
    final String? ownPrefix = onlyOwnPackage ? 'package:${importPath.substring('package:'.length).split('/').first}/' : null;
    bool include(String? sourceUri) => ownPrefix == null || (sourceUri != null && sourceUri.startsWith(ownPrefix));
    // Step #17 — register deferred factory thunks (not pre-built
    // BridgedClass objects): a script touching N of the M classes
    // materializes ≈N (each thunk builds its class on first resolve).
    final classThunks = bridgeClassThunks();
    final classTypes = bridgeClassTypes();
    final classSources = classSourceUris();
    for (final entry in classThunks.entries) {
      if (!include(classSources[entry.key])) continue;
      interpreter.registerBridgedClassLazy(
        entry.key,
        classTypes[entry.key]!,
        entry.value,
        importPath,
        sourceUri: classSources[entry.key],
      );
    }

    // Register the flattened native supertype table so
    // interpreted subclasses pass subtype checks against bridged
    // ancestors. Idempotent — safe to call per barrel.
    BridgedClass.registerSupertypes(classSupertypes());

    // Register bridged enums with source URIs for deduplication
    final enums = bridgedEnums();
    final enumSources = enumSourceUris();
    for (final enumDef in enums) {
      if (!include(enumSources[enumDef.name])) continue;
      interpreter.registerBridgedEnum(enumDef, importPath, sourceUri: enumSources[enumDef.name]);
    }

    // Register global variables
    registerGlobalVariables(interpreter, importPath, include: include);

    // Register global functions with source URIs for deduplication
    final funcs = globalFunctions();
    final funcSources = globalFunctionSourceUris();
    final funcSigs = globalFunctionSignatures();
    for (final entry in funcs.entries) {
      if (!include(funcSources[entry.key])) continue;
      interpreter.registertopLevelFunction(entry.key, entry.value, importPath, sourceUri: funcSources[entry.key], signature: funcSigs[entry.key]);
    }

    // Register function typedefs for type resolution
    final typedefs = functionTypedefs();
    final typedefArity = functionTypedefArity();
    // Function typedefs carry no source; a sub-package barrel gets none.
    for (final name in typedefs) {
      if (ownPrefix != null) break;
      final arity = typedefArity[name];
      interpreter.registerFunctionTypedef(
        name,
        importPath,
        requiredPositional: arity?.required,
        maxPositional: arity?.max,
      );
    }

    // GEN-107: Register library re-exports
    for (final r in bridgeReExports()) {
      interpreter.registerLibraryReExport(r.source, r.target, show: r.show, hide: r.hide);
    }
  }

  /// Registers all global variables with the interpreter.
  ///
  /// [importPath] is the package import path for library-scoped registration.
  /// Collects all registration errors and throws a single exception
  /// with all error details if any registrations fail.
  static void registerGlobalVariables(D4rt interpreter, String importPath, {bool Function(String? sourceUri)? include}) {
    final errors = <String>[];

    if (include == null || include('package:flutter/src/services/app_version.dart')) {
    try {
      interpreter.registerGlobalVariable('appBuildName', $flutter_10.appBuildName, importPath, sourceUri: 'package:flutter/src/services/app_version.dart');
    } catch (e) {
      errors.add('Failed to register variable "appBuildName": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/app_version.dart')) {
    try {
      interpreter.registerGlobalVariable('appBuildNumber', $flutter_10.appBuildNumber, importPath, sourceUri: 'package:flutter/src/services/app_version.dart');
    } catch (e) {
      errors.add('Failed to register variable "appBuildNumber": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/asset_bundle.dart')) {
    try {
      interpreter.registerGlobalVariable('rootBundle', $flutter_11.rootBundle, importPath, sourceUri: 'package:flutter/src/services/asset_bundle.dart');
    } catch (e) {
      errors.add('Failed to register variable "rootBundle": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/debug.dart')) {
    try {
      interpreter.registerGlobalVariable('debugPrintKeyboardEvents', $flutter_18.debugPrintKeyboardEvents, importPath, sourceUri: 'package:flutter/src/services/debug.dart');
    } catch (e) {
      errors.add('Failed to register variable "debugPrintKeyboardEvents": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/debug.dart')) {
    try {
      interpreter.registerGlobalVariable('debugProfilePlatformChannels', $flutter_18.debugProfilePlatformChannels, importPath, sourceUri: 'package:flutter/src/services/debug.dart');
    } catch (e) {
      errors.add('Failed to register variable "debugProfilePlatformChannels": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/flavor.dart')) {
    try {
      interpreter.registerGlobalVariable('appFlavor', $flutter_20.appFlavor, importPath, sourceUri: 'package:flutter/src/services/flavor.dart');
    } catch (e) {
      errors.add('Failed to register variable "appFlavor": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kAndroidToLogicalKey', $flutter_27.kAndroidToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kAndroidToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kAndroidToPhysicalKey', $flutter_27.kAndroidToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kAndroidToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kAndroidNumPadMap', $flutter_27.kAndroidNumPadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kAndroidNumPadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kFuchsiaToLogicalKey', $flutter_27.kFuchsiaToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kFuchsiaToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kFuchsiaToPhysicalKey', $flutter_27.kFuchsiaToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kFuchsiaToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kMacOsToPhysicalKey', $flutter_27.kMacOsToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kMacOsToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kMacOsNumPadMap', $flutter_27.kMacOsNumPadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kMacOsNumPadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kMacOsFunctionKeyMap', $flutter_27.kMacOsFunctionKeyMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kMacOsFunctionKeyMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kMacOsToLogicalKey', $flutter_27.kMacOsToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kMacOsToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kIosToPhysicalKey', $flutter_27.kIosToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kIosToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kIosSpecialLogicalMap', $flutter_27.kIosSpecialLogicalMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kIosSpecialLogicalMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kIosNumPadMap', $flutter_27.kIosNumPadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kIosNumPadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kIosToLogicalKey', $flutter_27.kIosToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kIosToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kGlfwToLogicalKey', $flutter_27.kGlfwToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kGlfwToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kGlfwNumpadMap', $flutter_27.kGlfwNumpadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kGlfwNumpadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kGtkToLogicalKey', $flutter_27.kGtkToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kGtkToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kGtkNumpadMap', $flutter_27.kGtkNumpadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kGtkNumpadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kLinuxToPhysicalKey', $flutter_27.kLinuxToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kLinuxToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWebToLogicalKey', $flutter_27.kWebToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWebToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWebToPhysicalKey', $flutter_27.kWebToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWebToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWebNumPadMap', $flutter_27.kWebNumPadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWebNumPadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWebLocationMap', $flutter_27.kWebLocationMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWebLocationMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWindowsToLogicalKey', $flutter_27.kWindowsToLogicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWindowsToLogicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWindowsToPhysicalKey', $flutter_27.kWindowsToPhysicalKey, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWindowsToPhysicalKey": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/keyboard_maps.g.dart')) {
    try {
      interpreter.registerGlobalVariable('kWindowsNumPadMap', $flutter_27.kWindowsNumPadMap, importPath, sourceUri: 'package:flutter/src/services/keyboard_maps.g.dart');
    } catch (e) {
      errors.add('Failed to register variable "kWindowsNumPadMap": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/platform_channel.dart')) {
    try {
      interpreter.registerGlobalVariable('kProfilePlatformChannels', $flutter_33.kProfilePlatformChannels, importPath, sourceUri: 'package:flutter/src/services/platform_channel.dart');
    } catch (e) {
      errors.add('Failed to register variable "kProfilePlatformChannels": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/platform_views.dart')) {
    try {
      interpreter.registerGlobalVariable('platformViewsRegistry', $flutter_34.platformViewsRegistry, importPath, sourceUri: 'package:flutter/src/services/platform_views.dart');
    } catch (e) {
      errors.add('Failed to register variable "platformViewsRegistry": $e');
    }
    }
    if (include == null || include('package:flutter/src/services/platform_channel.dart')) {
    interpreter.registerGlobalGetter('shouldProfilePlatformChannels', () => $flutter_33.shouldProfilePlatformChannels, importPath, sourceUri: 'package:flutter/src/services/platform_channel.dart');
    }

    if (errors.isNotEmpty) {
      throw StateError('Bridge registration errors (flutter_services):\n${errors.join("\n")}');
    }
  }

  /// Returns a map of global function names to their native implementations.
  static Map<String, NativeFunctionImpl> globalFunctions() {
    return {
      'debugIsSerializableForRestoration': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'debugIsSerializableForRestoration');
        final object = D4.getRequiredArg<Object?>(positional, 0, 'object', 'debugIsSerializableForRestoration');
        return $flutter_38.debugIsSerializableForRestoration(object);
      },
      'debugAssertAllServicesVarsUnset': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'debugAssertAllServicesVarsUnset');
        final reason = D4.getRequiredArg<String>(positional, 0, 'reason', 'debugAssertAllServicesVarsUnset');
        return $flutter_18.debugAssertAllServicesVarsUnset(reason);
      },
      'runeToLowerCase': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'runeToLowerCase');
        final rune = D4.getRequiredArg<int>(positional, 0, 'rune', 'runeToLowerCase');
        return $flutter_37.runeToLowerCase(rune);
      },
    };
  }

  /// Returns a map of global function names to their canonical source URIs.
  ///
  /// Used for deduplication when the same function is exported through
  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).
  static Map<String, String> globalFunctionSourceUris() {
    return {
      'debugIsSerializableForRestoration': 'package:flutter/src/services/restoration.dart',
      'debugAssertAllServicesVarsUnset': 'package:flutter/src/services/debug.dart',
      'runeToLowerCase': 'package:flutter/src/services/raw_keyboard_macos.dart',
    };
  }

  /// Returns a map of global function names to their display signatures.
  static Map<String, String> globalFunctionSignatures() {
    return {
      'debugIsSerializableForRestoration': 'bool debugIsSerializableForRestoration(Object? object)',
      'debugAssertAllServicesVarsUnset': 'bool debugAssertAllServicesVarsUnset(String reason)',
      'runeToLowerCase': 'int runeToLowerCase(int rune)',
    };
  }

  /// Returns the list of canonical source library URIs.
  ///
  /// These are the actual source locations of all elements in this bridge,
  /// used for deduplication when the same libraries are exported through
  /// multiple barrels.
  static List<String> sourceLibraries() {
    return [
      'package:flutter/src/gestures/events.dart',
      'package:flutter/src/services/app_version.dart',
      'package:flutter/src/services/asset_bundle.dart',
      'package:flutter/src/services/asset_manifest.dart',
      'package:flutter/src/services/autofill.dart',
      'package:flutter/src/services/binary_messenger.dart',
      'package:flutter/src/services/binding.dart',
      'package:flutter/src/services/browser_context_menu.dart',
      'package:flutter/src/services/clipboard.dart',
      'package:flutter/src/services/debug.dart',
      'package:flutter/src/services/deferred_component.dart',
      'package:flutter/src/services/flavor.dart',
      'package:flutter/src/services/flutter_version.dart',
      'package:flutter/src/services/font_loader.dart',
      'package:flutter/src/services/haptic_feedback.dart',
      'package:flutter/src/services/hardware_keyboard.dart',
      'package:flutter/src/services/keyboard_inserted_content.dart',
      'package:flutter/src/services/keyboard_key.g.dart',
      'package:flutter/src/services/keyboard_maps.g.dart',
      'package:flutter/src/services/live_text.dart',
      'package:flutter/src/services/message_codec.dart',
      'package:flutter/src/services/message_codecs.dart',
      'package:flutter/src/services/mouse_cursor.dart',
      'package:flutter/src/services/mouse_tracking.dart',
      'package:flutter/src/services/platform_channel.dart',
      'package:flutter/src/services/platform_views.dart',
      'package:flutter/src/services/predictive_back_event.dart',
      'package:flutter/src/services/process_text.dart',
      'package:flutter/src/services/raw_keyboard_macos.dart',
      'package:flutter/src/services/restoration.dart',
      'package:flutter/src/services/scribe.dart',
      'package:flutter/src/services/sensitive_content.dart',
      'package:flutter/src/services/service_extensions.dart',
      'package:flutter/src/services/spell_check.dart',
      'package:flutter/src/services/system_channels.dart',
      'package:flutter/src/services/system_chrome.dart',
      'package:flutter/src/services/system_navigator.dart',
      'package:flutter/src/services/system_sound.dart',
      'package:flutter/src/services/text_boundary.dart',
      'package:flutter/src/services/text_editing_delta.dart',
      'package:flutter/src/services/text_formatter.dart',
      'package:flutter/src/services/text_input.dart',
      'package:flutter/src/services/text_layout_metrics.dart',
      'package:flutter/src/services/undo_manager.dart',
    ];
  }

  /// Returns the import statement needed for D4rt scripts.
  ///
  /// Use this in your D4rt initialization script to make all
  /// bridged classes available to scripts.
  static String getImportBlock() {
    return "import 'package:flutter/services.dart';";
  }

  /// Returns barrel import URIs for sub-packages discovered through re-exports.
  ///
  /// When a module follows re-exports into sub-packages (e.g., dcli re-exports
  /// dcli_core), D4rt scripts may import those sub-packages directly.
  /// These barrels need to be registered with the interpreter separately
  /// so that module resolution finds content for those URIs.
  static List<String> subPackageBarrels() {
    return [];
  }

  /// Returns a list of bridged enum names.
  static List<String> get enumNames => [
    'SmartDashesType',
    'SmartQuotesType',
    'TextInputAction',
    'TextCapitalization',
    'FloatingCursorDragState',
    'SelectionChangedCause',
    'KeyboardLockMode',
    'UiKitViewGestureBlockingPolicy',
    'SwipeEdge',
    'ContentSensitivity',
    'ServicesServiceExtensions',
    'DeviceOrientation',
    'SystemUiOverlay',
    'SystemUiMode',
    'SystemSoundType',
    'MaxLengthEnforcement',
    'UndoDirection',
  ];

}

// =============================================================================
// AssetBundle Bridge
// =============================================================================

BridgedClass _createAssetBundleBridge() {
  return BridgedClass(
    nativeType: $flutter_11.AssetBundle,
    name: 'AssetBundle',
    isAssignable: (v) => v is $flutter_11.AssetBundle,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'load': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        D4.requireMinArgs(positional, 1, 'load');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'load');
        return t.load(key);
      },
      'loadBuffer': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        D4.requireMinArgs(positional, 1, 'loadBuffer');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadBuffer');
        return t.loadBuffer(key);
      },
      'loadString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        D4.requireMinArgs(positional, 1, 'loadString');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadString');
        final cache = D4.getNamedArgWithDefault<bool>(named, 'cache', true);
        return t.loadString(key, cache: cache);
      },
      'loadStructuredData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredData<Object?>(key, ((String p0) { return Future.value(D4.callInterpreterCallback(visitor!, parserRaw, [p0])).then((v) => v as dynamic); }) as Future<dynamic> Function(String));
      },
      'loadStructuredBinaryData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredBinaryData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredBinaryData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredBinaryData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredBinaryData<Object?>(key, ((ByteData p0) { return D4.castCallbackResult<FutureOr<Object?>>(D4.callInterpreterCallback(visitor!, parserRaw, [p0])); }) as FutureOr<Object?> Function(ByteData));
      },
      'evict': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        D4.requireMinArgs(positional, 1, 'evict');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'evict');
        t.evict(key);
        return null;
      },
      'clear': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        t.clear();
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.AssetBundle>(target, 'AssetBundle');
        return t.toString();
      },
    },
    methodSignatures: {
      'load': 'Future<ByteData> load(String key)',
      'loadBuffer': 'Future<InvalidType> loadBuffer(String key)',
      'loadString': 'Future<String> loadString(String key, {bool cache = true})',
      'loadStructuredData': 'Future<T> loadStructuredData(String key, Future<T> Function(String value) parser)',
      'loadStructuredBinaryData': 'Future<T> loadStructuredBinaryData(String key, FutureOr<T> Function(ByteData data) parser)',
      'evict': 'void evict(String key)',
      'clear': 'void clear()',
      'toString': 'String toString()',
    },
  );
}

// =============================================================================
// NetworkAssetBundle Bridge
// =============================================================================

BridgedClass _createNetworkAssetBundleBridge() {
  return BridgedClass(
    nativeType: $flutter_11.NetworkAssetBundle,
    name: 'NetworkAssetBundle',
    isAssignable: (v) => v is $flutter_11.NetworkAssetBundle,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'NetworkAssetBundle');
        final baseUrl = D4.getRequiredArg<Uri>(positional, 0, 'baseUrl', 'NetworkAssetBundle');
        return $flutter_11.NetworkAssetBundle(baseUrl);
      },
    },
    methods: {
      'load': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        D4.requireMinArgs(positional, 1, 'load');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'load');
        return t.load(key);
      },
      'loadBuffer': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        D4.requireMinArgs(positional, 1, 'loadBuffer');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadBuffer');
        return t.loadBuffer(key);
      },
      'loadString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        D4.requireMinArgs(positional, 1, 'loadString');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadString');
        final cache = D4.getNamedArgWithDefault<bool>(named, 'cache', true);
        return t.loadString(key, cache: cache);
      },
      'loadStructuredData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredData<Object?>(key, ((String p0) { return Future.value(D4.callInterpreterCallback(visitor!, parserRaw, [p0])).then((v) => v as dynamic); }) as Future<dynamic> Function(String));
      },
      'loadStructuredBinaryData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredBinaryData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredBinaryData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredBinaryData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredBinaryData<Object?>(key, ((ByteData p0) { return D4.castCallbackResult<FutureOr<Object?>>(D4.callInterpreterCallback(visitor!, parserRaw, [p0])); }) as FutureOr<Object?> Function(ByteData));
      },
      'evict': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        D4.requireMinArgs(positional, 1, 'evict');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'evict');
        t.evict(key);
        return null;
      },
      'clear': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        t.clear();
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.NetworkAssetBundle>(target, 'NetworkAssetBundle');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'NetworkAssetBundle(Uri baseUrl)',
    },
    methodSignatures: {
      'load': 'Future<ByteData> load(String key)',
      'loadBuffer': 'Future<InvalidType> loadBuffer(String key)',
      'loadString': 'Future<String> loadString(String key, {bool cache = true})',
      'loadStructuredData': 'Future<T> loadStructuredData(String key, Future<T> Function(String value) parser)',
      'loadStructuredBinaryData': 'Future<T> loadStructuredBinaryData(String key, FutureOr<T> Function(ByteData data) parser)',
      'evict': 'void evict(String key)',
      'clear': 'void clear()',
      'toString': 'String toString()',
    },
  );
}

// =============================================================================
// CachingAssetBundle Bridge
// =============================================================================

BridgedClass _createCachingAssetBundleBridge() {
  return BridgedClass(
    nativeType: $flutter_11.CachingAssetBundle,
    name: 'CachingAssetBundle',
    isAssignable: (v) => v is $flutter_11.CachingAssetBundle,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'load': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        D4.requireMinArgs(positional, 1, 'load');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'load');
        return t.load(key);
      },
      'loadBuffer': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        D4.requireMinArgs(positional, 1, 'loadBuffer');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadBuffer');
        return t.loadBuffer(key);
      },
      'loadString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        D4.requireMinArgs(positional, 1, 'loadString');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadString');
        final cache = D4.getNamedArgWithDefault<bool>(named, 'cache', true);
        return t.loadString(key, cache: cache);
      },
      'loadStructuredData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredData<Object?>(key, ((String p0) { return Future.value(D4.callInterpreterCallback(visitor!, parserRaw, [p0])).then((v) => v as dynamic); }) as Future<dynamic> Function(String));
      },
      'loadStructuredBinaryData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredBinaryData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredBinaryData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredBinaryData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredBinaryData<Object?>(key, ((ByteData p0) { return D4.castCallbackResult<FutureOr<Object?>>(D4.callInterpreterCallback(visitor!, parserRaw, [p0])); }) as FutureOr<Object?> Function(ByteData));
      },
      'evict': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        D4.requireMinArgs(positional, 1, 'evict');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'evict');
        t.evict(key);
        return null;
      },
      'clear': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        t.clear();
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.CachingAssetBundle>(target, 'CachingAssetBundle');
        return t.toString();
      },
    },
    methodSignatures: {
      'load': 'Future<ByteData> load(String key)',
      'loadBuffer': 'Future<InvalidType> loadBuffer(String key)',
      'loadString': 'Future<String> loadString(String key, {bool cache = true})',
      'loadStructuredData': 'Future<T> loadStructuredData(String key, Future<T> Function(String value) parser)',
      'loadStructuredBinaryData': 'Future<T> loadStructuredBinaryData(String key, FutureOr<T> Function(ByteData data) parser)',
      'evict': 'void evict(String key)',
      'clear': 'void clear()',
      'toString': 'String toString()',
    },
  );
}

// =============================================================================
// PlatformAssetBundle Bridge
// =============================================================================

BridgedClass _createPlatformAssetBundleBridge() {
  return BridgedClass(
    nativeType: $flutter_11.PlatformAssetBundle,
    name: 'PlatformAssetBundle',
    isAssignable: (v) => v is $flutter_11.PlatformAssetBundle,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_11.PlatformAssetBundle();
      },
    },
    methods: {
      'load': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        D4.requireMinArgs(positional, 1, 'load');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'load');
        return t.load(key);
      },
      'loadBuffer': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        D4.requireMinArgs(positional, 1, 'loadBuffer');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadBuffer');
        return t.loadBuffer(key);
      },
      'loadString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        D4.requireMinArgs(positional, 1, 'loadString');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadString');
        final cache = D4.getNamedArgWithDefault<bool>(named, 'cache', true);
        return t.loadString(key, cache: cache);
      },
      'loadStructuredData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredData<Object?>(key, ((String p0) { return Future.value(D4.callInterpreterCallback(visitor!, parserRaw, [p0])).then((v) => v as dynamic); }) as Future<dynamic> Function(String));
      },
      'loadStructuredBinaryData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        D4.requireMinArgs(positional, 2, 'loadStructuredBinaryData');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'loadStructuredBinaryData');
        if (positional.length <= 1) {
          throw ArgumentError('loadStructuredBinaryData: Missing required argument "parser" at position 1');
        }
        final parserRaw = positional[1];
        return t.loadStructuredBinaryData<Object?>(key, ((ByteData p0) { return D4.castCallbackResult<FutureOr<Object?>>(D4.callInterpreterCallback(visitor!, parserRaw, [p0])); }) as FutureOr<Object?> Function(ByteData));
      },
      'evict': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        D4.requireMinArgs(positional, 1, 'evict');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'evict');
        t.evict(key);
        return null;
      },
      'clear': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        t.clear();
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_11.PlatformAssetBundle>(target, 'PlatformAssetBundle');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'PlatformAssetBundle()',
    },
    methodSignatures: {
      'load': 'Future<ByteData> load(String key)',
      'loadBuffer': 'Future<InvalidType> loadBuffer(String key)',
      'loadString': 'Future<String> loadString(String key, {bool cache = true})',
      'loadStructuredData': 'Future<T> loadStructuredData(String key, Future<T> Function(String value) parser)',
      'loadStructuredBinaryData': 'Future<T> loadStructuredBinaryData(String key, FutureOr<T> Function(ByteData data) parser)',
      'evict': 'void evict(String key)',
      'clear': 'void clear()',
      'toString': 'String toString()',
    },
  );
}

// =============================================================================
// AssetManifest Bridge
// =============================================================================

BridgedClass _createAssetManifestBridge() {
  return BridgedClass(
    nativeType: $flutter_12.AssetManifest,
    name: 'AssetManifest',
    isAssignable: (v) => v is $flutter_12.AssetManifest,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'listAssets': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_12.AssetManifest>(target, 'AssetManifest');
        return t.listAssets();
      },
      'getAssetVariants': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_12.AssetManifest>(target, 'AssetManifest');
        D4.requireMinArgs(positional, 1, 'getAssetVariants');
        final key = D4.getRequiredArg<String>(positional, 0, 'key', 'getAssetVariants');
        return t.getAssetVariants(key);
      },
    },
    staticMethods: {
      'loadFromAssetBundle': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'loadFromAssetBundle');
        final bundle = D4.getRequiredArg<$flutter_11.AssetBundle>(positional, 0, 'bundle', 'loadFromAssetBundle');
        return $flutter_12.AssetManifest.loadFromAssetBundle(bundle);
      },
    },
    methodSignatures: {
      'listAssets': 'List<String> listAssets()',
      'getAssetVariants': 'List<AssetMetadata>? getAssetVariants(String key)',
    },
    staticMethodSignatures: {
      'loadFromAssetBundle': 'Future<AssetManifest> loadFromAssetBundle(AssetBundle bundle)',
    },
  );
}

// =============================================================================
// AssetMetadata Bridge
// =============================================================================

BridgedClass _createAssetMetadataBridge() {
  return BridgedClass(
    nativeType: $flutter_12.AssetMetadata,
    name: 'AssetMetadata',
    isAssignable: (v) => v is $flutter_12.AssetMetadata,
    constructors: {
      '': (visitor, positional, named) {
        final key = D4.getRequiredNamedArg<String>(named, 'key', 'AssetMetadata');
        final targetDevicePixelRatio = D4.getRequiredNamedArg<double?>(named, 'targetDevicePixelRatio', 'AssetMetadata');
        final main = D4.getRequiredNamedArg<bool>(named, 'main', 'AssetMetadata');
        return $flutter_12.AssetMetadata(key: key, targetDevicePixelRatio: targetDevicePixelRatio, main: main);
      },
    },
    getters: {
      'targetDevicePixelRatio': (visitor, target) => D4.validateTarget<$flutter_12.AssetMetadata>(target, 'AssetMetadata').targetDevicePixelRatio,
      'key': (visitor, target) => D4.validateTarget<$flutter_12.AssetMetadata>(target, 'AssetMetadata').key,
      'main': (visitor, target) => D4.validateTarget<$flutter_12.AssetMetadata>(target, 'AssetMetadata').main,
    },
    constructorSignatures: {
      '': 'const AssetMetadata({required String key, required double? targetDevicePixelRatio, required bool main})',
    },
    getterSignatures: {
      'targetDevicePixelRatio': 'double? get targetDevicePixelRatio',
      'key': 'String get key',
      'main': 'bool get main',
    },
  );
}

// =============================================================================
// AutofillHints Bridge
// =============================================================================

BridgedClass _createAutofillHintsBridge() {
  return BridgedClass(
    nativeType: $flutter_13.AutofillHints,
    name: 'AutofillHints',
    isAssignable: (v) => v is $flutter_13.AutofillHints,
    isAbstract: true,
    constructors: {
    },
    staticGetters: {
      'addressCity': (visitor) => $flutter_13.AutofillHints.addressCity,
      'addressCityAndState': (visitor) => $flutter_13.AutofillHints.addressCityAndState,
      'addressState': (visitor) => $flutter_13.AutofillHints.addressState,
      'birthday': (visitor) => $flutter_13.AutofillHints.birthday,
      'birthdayDay': (visitor) => $flutter_13.AutofillHints.birthdayDay,
      'birthdayMonth': (visitor) => $flutter_13.AutofillHints.birthdayMonth,
      'birthdayYear': (visitor) => $flutter_13.AutofillHints.birthdayYear,
      'countryCode': (visitor) => $flutter_13.AutofillHints.countryCode,
      'countryName': (visitor) => $flutter_13.AutofillHints.countryName,
      'creditCardExpirationDate': (visitor) => $flutter_13.AutofillHints.creditCardExpirationDate,
      'creditCardExpirationDay': (visitor) => $flutter_13.AutofillHints.creditCardExpirationDay,
      'creditCardExpirationMonth': (visitor) => $flutter_13.AutofillHints.creditCardExpirationMonth,
      'creditCardExpirationYear': (visitor) => $flutter_13.AutofillHints.creditCardExpirationYear,
      'creditCardFamilyName': (visitor) => $flutter_13.AutofillHints.creditCardFamilyName,
      'creditCardGivenName': (visitor) => $flutter_13.AutofillHints.creditCardGivenName,
      'creditCardMiddleName': (visitor) => $flutter_13.AutofillHints.creditCardMiddleName,
      'creditCardName': (visitor) => $flutter_13.AutofillHints.creditCardName,
      'creditCardNumber': (visitor) => $flutter_13.AutofillHints.creditCardNumber,
      'creditCardSecurityCode': (visitor) => $flutter_13.AutofillHints.creditCardSecurityCode,
      'creditCardType': (visitor) => $flutter_13.AutofillHints.creditCardType,
      'email': (visitor) => $flutter_13.AutofillHints.email,
      'familyName': (visitor) => $flutter_13.AutofillHints.familyName,
      'fullStreetAddress': (visitor) => $flutter_13.AutofillHints.fullStreetAddress,
      'gender': (visitor) => $flutter_13.AutofillHints.gender,
      'givenName': (visitor) => $flutter_13.AutofillHints.givenName,
      'impp': (visitor) => $flutter_13.AutofillHints.impp,
      'jobTitle': (visitor) => $flutter_13.AutofillHints.jobTitle,
      'language': (visitor) => $flutter_13.AutofillHints.language,
      'location': (visitor) => $flutter_13.AutofillHints.location,
      'middleInitial': (visitor) => $flutter_13.AutofillHints.middleInitial,
      'middleName': (visitor) => $flutter_13.AutofillHints.middleName,
      'name': (visitor) => $flutter_13.AutofillHints.name,
      'namePrefix': (visitor) => $flutter_13.AutofillHints.namePrefix,
      'nameSuffix': (visitor) => $flutter_13.AutofillHints.nameSuffix,
      'newPassword': (visitor) => $flutter_13.AutofillHints.newPassword,
      'newUsername': (visitor) => $flutter_13.AutofillHints.newUsername,
      'nickname': (visitor) => $flutter_13.AutofillHints.nickname,
      'oneTimeCode': (visitor) => $flutter_13.AutofillHints.oneTimeCode,
      'organizationName': (visitor) => $flutter_13.AutofillHints.organizationName,
      'password': (visitor) => $flutter_13.AutofillHints.password,
      'photo': (visitor) => $flutter_13.AutofillHints.photo,
      'postalAddress': (visitor) => $flutter_13.AutofillHints.postalAddress,
      'postalAddressExtended': (visitor) => $flutter_13.AutofillHints.postalAddressExtended,
      'postalAddressExtendedPostalCode': (visitor) => $flutter_13.AutofillHints.postalAddressExtendedPostalCode,
      'postalCode': (visitor) => $flutter_13.AutofillHints.postalCode,
      'streetAddressLevel1': (visitor) => $flutter_13.AutofillHints.streetAddressLevel1,
      'streetAddressLevel2': (visitor) => $flutter_13.AutofillHints.streetAddressLevel2,
      'streetAddressLevel3': (visitor) => $flutter_13.AutofillHints.streetAddressLevel3,
      'streetAddressLevel4': (visitor) => $flutter_13.AutofillHints.streetAddressLevel4,
      'streetAddressLine1': (visitor) => $flutter_13.AutofillHints.streetAddressLine1,
      'streetAddressLine2': (visitor) => $flutter_13.AutofillHints.streetAddressLine2,
      'streetAddressLine3': (visitor) => $flutter_13.AutofillHints.streetAddressLine3,
      'sublocality': (visitor) => $flutter_13.AutofillHints.sublocality,
      'telephoneNumber': (visitor) => $flutter_13.AutofillHints.telephoneNumber,
      'telephoneNumberAreaCode': (visitor) => $flutter_13.AutofillHints.telephoneNumberAreaCode,
      'telephoneNumberCountryCode': (visitor) => $flutter_13.AutofillHints.telephoneNumberCountryCode,
      'telephoneNumberDevice': (visitor) => $flutter_13.AutofillHints.telephoneNumberDevice,
      'telephoneNumberExtension': (visitor) => $flutter_13.AutofillHints.telephoneNumberExtension,
      'telephoneNumberLocal': (visitor) => $flutter_13.AutofillHints.telephoneNumberLocal,
      'telephoneNumberLocalPrefix': (visitor) => $flutter_13.AutofillHints.telephoneNumberLocalPrefix,
      'telephoneNumberLocalSuffix': (visitor) => $flutter_13.AutofillHints.telephoneNumberLocalSuffix,
      'telephoneNumberNational': (visitor) => $flutter_13.AutofillHints.telephoneNumberNational,
      'transactionAmount': (visitor) => $flutter_13.AutofillHints.transactionAmount,
      'transactionCurrency': (visitor) => $flutter_13.AutofillHints.transactionCurrency,
      'url': (visitor) => $flutter_13.AutofillHints.url,
      'username': (visitor) => $flutter_13.AutofillHints.username,
    },
    staticGetterSignatures: {
      'addressCity': 'String get addressCity',
      'addressCityAndState': 'String get addressCityAndState',
      'addressState': 'String get addressState',
      'birthday': 'String get birthday',
      'birthdayDay': 'String get birthdayDay',
      'birthdayMonth': 'String get birthdayMonth',
      'birthdayYear': 'String get birthdayYear',
      'countryCode': 'String get countryCode',
      'countryName': 'String get countryName',
      'creditCardExpirationDate': 'String get creditCardExpirationDate',
      'creditCardExpirationDay': 'String get creditCardExpirationDay',
      'creditCardExpirationMonth': 'String get creditCardExpirationMonth',
      'creditCardExpirationYear': 'String get creditCardExpirationYear',
      'creditCardFamilyName': 'String get creditCardFamilyName',
      'creditCardGivenName': 'String get creditCardGivenName',
      'creditCardMiddleName': 'String get creditCardMiddleName',
      'creditCardName': 'String get creditCardName',
      'creditCardNumber': 'String get creditCardNumber',
      'creditCardSecurityCode': 'String get creditCardSecurityCode',
      'creditCardType': 'String get creditCardType',
      'email': 'String get email',
      'familyName': 'String get familyName',
      'fullStreetAddress': 'String get fullStreetAddress',
      'gender': 'String get gender',
      'givenName': 'String get givenName',
      'impp': 'String get impp',
      'jobTitle': 'String get jobTitle',
      'language': 'String get language',
      'location': 'String get location',
      'middleInitial': 'String get middleInitial',
      'middleName': 'String get middleName',
      'name': 'String get name',
      'namePrefix': 'String get namePrefix',
      'nameSuffix': 'String get nameSuffix',
      'newPassword': 'String get newPassword',
      'newUsername': 'String get newUsername',
      'nickname': 'String get nickname',
      'oneTimeCode': 'String get oneTimeCode',
      'organizationName': 'String get organizationName',
      'password': 'String get password',
      'photo': 'String get photo',
      'postalAddress': 'String get postalAddress',
      'postalAddressExtended': 'String get postalAddressExtended',
      'postalAddressExtendedPostalCode': 'String get postalAddressExtendedPostalCode',
      'postalCode': 'String get postalCode',
      'streetAddressLevel1': 'String get streetAddressLevel1',
      'streetAddressLevel2': 'String get streetAddressLevel2',
      'streetAddressLevel3': 'String get streetAddressLevel3',
      'streetAddressLevel4': 'String get streetAddressLevel4',
      'streetAddressLine1': 'String get streetAddressLine1',
      'streetAddressLine2': 'String get streetAddressLine2',
      'streetAddressLine3': 'String get streetAddressLine3',
      'sublocality': 'String get sublocality',
      'telephoneNumber': 'String get telephoneNumber',
      'telephoneNumberAreaCode': 'String get telephoneNumberAreaCode',
      'telephoneNumberCountryCode': 'String get telephoneNumberCountryCode',
      'telephoneNumberDevice': 'String get telephoneNumberDevice',
      'telephoneNumberExtension': 'String get telephoneNumberExtension',
      'telephoneNumberLocal': 'String get telephoneNumberLocal',
      'telephoneNumberLocalPrefix': 'String get telephoneNumberLocalPrefix',
      'telephoneNumberLocalSuffix': 'String get telephoneNumberLocalSuffix',
      'telephoneNumberNational': 'String get telephoneNumberNational',
      'transactionAmount': 'String get transactionAmount',
      'transactionCurrency': 'String get transactionCurrency',
      'url': 'String get url',
      'username': 'String get username',
    },
  );
}

// =============================================================================
// AutofillConfiguration Bridge
// =============================================================================

BridgedClass _createAutofillConfigurationBridge() {
  return BridgedClass(
    nativeType: $flutter_13.AutofillConfiguration,
    name: 'AutofillConfiguration',
    isAssignable: (v) => v is $flutter_13.AutofillConfiguration,
    constructors: {
      '': (visitor, positional, named) {
        final uniqueIdentifier = D4.getRequiredNamedArg<String>(named, 'uniqueIdentifier', 'AutofillConfiguration');
        if (!named.containsKey('autofillHints') || named['autofillHints'] == null) {
          throw ArgumentError('AutofillConfiguration: Missing required named argument "autofillHints"');
        }
        final autofillHints = D4.coerceList<String>(named['autofillHints'], 'autofillHints');
        final currentEditingValue = D4.getRequiredNamedArg<$flutter_51.TextEditingValue>(named, 'currentEditingValue', 'AutofillConfiguration');
        final hintText = D4.getOptionalNamedArg<String?>(named, 'hintText');
        return $flutter_13.AutofillConfiguration(uniqueIdentifier: uniqueIdentifier, autofillHints: autofillHints, currentEditingValue: currentEditingValue, hintText: hintText);
      },
    },
    getters: {
      'enabled': (visitor, target) => D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration').enabled,
      'uniqueIdentifier': (visitor, target) => D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration').uniqueIdentifier,
      'autofillHints': (visitor, target) => D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration').autofillHints,
      'currentEditingValue': (visitor, target) => D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration').currentEditingValue,
      'hintText': (visitor, target) => D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration').hintText,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration').hashCode,
    },
    methods: {
      'toJson': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration');
        return t.toJson();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillConfiguration>(target, 'AutofillConfiguration');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    staticGetters: {
      'disabled': (visitor) => $flutter_13.AutofillConfiguration.disabled,
    },
    constructorSignatures: {
      '': 'const AutofillConfiguration({required String uniqueIdentifier, required List<String> autofillHints, required TextEditingValue currentEditingValue, String? hintText})',
    },
    methodSignatures: {
      'toJson': 'Map<String, dynamic>? toJson()',
      'toString': 'String toString()',
    },
    getterSignatures: {
      'enabled': 'bool get enabled',
      'uniqueIdentifier': 'String get uniqueIdentifier',
      'autofillHints': 'List<String> get autofillHints',
      'currentEditingValue': 'TextEditingValue get currentEditingValue',
      'hintText': 'String? get hintText',
      'hashCode': 'int get hashCode',
    },
    staticGetterSignatures: {
      'disabled': 'AutofillConfiguration get disabled',
    },
  );
}

// =============================================================================
// AutofillClient Bridge
// =============================================================================

BridgedClass _createAutofillClientBridge() {
  return BridgedClass(
    nativeType: $flutter_13.AutofillClient,
    name: 'AutofillClient',
    isAssignable: (v) => v is $flutter_13.AutofillClient,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'autofillId': (visitor, target) => D4.validateTarget<$flutter_13.AutofillClient>(target, 'AutofillClient').autofillId,
      'textInputConfiguration': (visitor, target) => D4.validateTarget<$flutter_13.AutofillClient>(target, 'AutofillClient').textInputConfiguration,
    },
    methods: {
      'autofill': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillClient>(target, 'AutofillClient');
        D4.requireMinArgs(positional, 1, 'autofill');
        final newEditingValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'newEditingValue', 'autofill');
        t.autofill(newEditingValue);
        return null;
      },
    },
    methodSignatures: {
      'autofill': 'void autofill(TextEditingValue newEditingValue)',
    },
    getterSignatures: {
      'autofillId': 'String get autofillId',
      'textInputConfiguration': 'TextInputConfiguration get textInputConfiguration',
    },
  );
}

// =============================================================================
// AutofillScope Bridge
// =============================================================================

BridgedClass _createAutofillScopeBridge() {
  return BridgedClass(
    nativeType: $flutter_13.AutofillScope,
    name: 'AutofillScope',
    isAssignable: (v) => v is $flutter_13.AutofillScope,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'autofillClients': (visitor, target) => D4.validateTarget<$flutter_13.AutofillScope>(target, 'AutofillScope').autofillClients,
    },
    methods: {
      'getAutofillClient': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillScope>(target, 'AutofillScope');
        D4.requireMinArgs(positional, 1, 'getAutofillClient');
        final autofillId = D4.getRequiredArg<String>(positional, 0, 'autofillId', 'getAutofillClient');
        return t.getAutofillClient(autofillId);
      },
      'attach': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillScope>(target, 'AutofillScope');
        D4.requireMinArgs(positional, 2, 'attach');
        final trigger = D4.getRequiredArg<$flutter_51.TextInputClient>(positional, 0, 'trigger', 'attach');
        final configuration = D4.getRequiredArg<$flutter_51.TextInputConfiguration>(positional, 1, 'configuration', 'attach');
        return t.attach(trigger, configuration);
      },
    },
    methodSignatures: {
      'getAutofillClient': 'AutofillClient? getAutofillClient(String autofillId)',
      'attach': 'TextInputConnection attach(TextInputClient trigger, TextInputConfiguration configuration)',
    },
    getterSignatures: {
      'autofillClients': 'Iterable<AutofillClient> get autofillClients',
    },
  );
}

// =============================================================================
// AutofillScopeMixin Bridge
// =============================================================================

BridgedClass _createAutofillScopeMixinBridge() {
  return BridgedClass(
    nativeType: $flutter_13.AutofillScopeMixin,
    name: 'AutofillScopeMixin',
    isAssignable: (v) => v is $flutter_13.AutofillScopeMixin,
    hierarchyDepth: 1,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'autofillClients': (visitor, target) => D4.validateTarget<$flutter_13.AutofillScopeMixin>(target, 'AutofillScopeMixin').autofillClients,
    },
    methods: {
      'attach': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillScopeMixin>(target, 'AutofillScopeMixin');
        D4.requireMinArgs(positional, 2, 'attach');
        final trigger = D4.getRequiredArg<$flutter_51.TextInputClient>(positional, 0, 'trigger', 'attach');
        final configuration = D4.getRequiredArg<$flutter_51.TextInputConfiguration>(positional, 1, 'configuration', 'attach');
        return t.attach(trigger, configuration);
      },
      'getAutofillClient': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_13.AutofillScopeMixin>(target, 'AutofillScopeMixin');
        D4.requireMinArgs(positional, 1, 'getAutofillClient');
        final autofillId = D4.getRequiredArg<String>(positional, 0, 'autofillId', 'getAutofillClient');
        return t.getAutofillClient(autofillId);
      },
    },
    methodSignatures: {
      'attach': 'TextInputConnection attach(TextInputClient trigger, TextInputConfiguration configuration)',
      'getAutofillClient': 'AutofillClient? getAutofillClient(String autofillId)',
    },
    getterSignatures: {
      'autofillClients': 'Iterable<AutofillClient> get autofillClients',
    },
  );
}

// =============================================================================
// TextInputType Bridge
// =============================================================================

BridgedClass _createTextInputTypeBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInputType,
    name: 'TextInputType',
    isAssignable: (v) => v is $flutter_51.TextInputType,
    constructors: {
      'numberWithOptions': (visitor, positional, named) {
        final signed = D4.getNamedArgWithDefault<bool?>(named, 'signed', false);
        final decimal = D4.getNamedArgWithDefault<bool?>(named, 'decimal', false);
        return $flutter_51.TextInputType.numberWithOptions(signed: signed, decimal: decimal);
      },
    },
    getters: {
      'index': (visitor, target) => D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType').index,
      'signed': (visitor, target) => D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType').signed,
      'decimal': (visitor, target) => D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType').decimal,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType').hashCode,
    },
    methods: {
      'toJson': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType');
        return t.toJson();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputType>(target, 'TextInputType');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    staticGetters: {
      'text': (visitor) => $flutter_51.TextInputType.text,
      'multiline': (visitor) => $flutter_51.TextInputType.multiline,
      'number': (visitor) => $flutter_51.TextInputType.number,
      'phone': (visitor) => $flutter_51.TextInputType.phone,
      'datetime': (visitor) => $flutter_51.TextInputType.datetime,
      'emailAddress': (visitor) => $flutter_51.TextInputType.emailAddress,
      'url': (visitor) => $flutter_51.TextInputType.url,
      'visiblePassword': (visitor) => $flutter_51.TextInputType.visiblePassword,
      'name': (visitor) => $flutter_51.TextInputType.name,
      'streetAddress': (visitor) => $flutter_51.TextInputType.streetAddress,
      'none': (visitor) => $flutter_51.TextInputType.none,
      'webSearch': (visitor) => $flutter_51.TextInputType.webSearch,
      'twitter': (visitor) => $flutter_51.TextInputType.twitter,
      'values': (visitor) => $flutter_51.TextInputType.values,
    },
    constructorSignatures: {
      'numberWithOptions': 'const TextInputType.numberWithOptions({bool? signed = false, bool? decimal = false})',
    },
    methodSignatures: {
      'toJson': 'Map<String, dynamic> toJson()',
      'toString': 'String toString()',
    },
    getterSignatures: {
      'index': 'int get index',
      'signed': 'bool? get signed',
      'decimal': 'bool? get decimal',
      'hashCode': 'int get hashCode',
    },
    staticGetterSignatures: {
      'text': 'TextInputType get text',
      'multiline': 'TextInputType get multiline',
      'number': 'TextInputType get number',
      'phone': 'TextInputType get phone',
      'datetime': 'TextInputType get datetime',
      'emailAddress': 'TextInputType get emailAddress',
      'url': 'TextInputType get url',
      'visiblePassword': 'TextInputType get visiblePassword',
      'name': 'TextInputType get name',
      'streetAddress': 'TextInputType get streetAddress',
      'none': 'TextInputType get none',
      'webSearch': 'TextInputType get webSearch',
      'twitter': 'TextInputType get twitter',
      'values': 'List<TextInputType> get values',
    },
  );
}

// =============================================================================
// TextInputConfiguration Bridge
// =============================================================================

BridgedClass _createTextInputConfigurationBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInputConfiguration,
    name: 'TextInputConfiguration',
    isAssignable: (v) => v is $flutter_51.TextInputConfiguration,
    constructors: {
      '': (visitor, positional, named) {
        final viewId = D4.getOptionalNamedArg<int?>(named, 'viewId');
        final inputType = D4.getNamedArgWithDefault<$flutter_51.TextInputType>(named, 'inputType', $flutter_51.TextInputType.text);
        final readOnly = D4.getNamedArgWithDefault<bool>(named, 'readOnly', false);
        final obscureText = D4.getNamedArgWithDefault<bool>(named, 'obscureText', false);
        final autocorrect = D4.getNamedArgWithDefault<bool>(named, 'autocorrect', true);
        final smartDashesType = D4.getOptionalNamedArg<$flutter_51.SmartDashesType?>(named, 'smartDashesType');
        final smartQuotesType = D4.getOptionalNamedArg<$flutter_51.SmartQuotesType?>(named, 'smartQuotesType');
        final enableSuggestions = D4.getNamedArgWithDefault<bool>(named, 'enableSuggestions', true);
        final enableInteractiveSelection = D4.getNamedArgWithDefault<bool>(named, 'enableInteractiveSelection', true);
        final actionLabel = D4.getOptionalNamedArg<String?>(named, 'actionLabel');
        final inputAction = D4.getNamedArgWithDefault<$flutter_51.TextInputAction>(named, 'inputAction', $flutter_51.TextInputAction.done);
        final textCapitalization = D4.getNamedArgWithDefault<$flutter_51.TextCapitalization>(named, 'textCapitalization', $flutter_51.TextCapitalization.none);
        final autofillConfiguration = D4.getNamedArgWithDefault<$flutter_13.AutofillConfiguration>(named, 'autofillConfiguration', $flutter_13.AutofillConfiguration.disabled);
        final enableIMEPersonalizedLearning = D4.getNamedArgWithDefault<bool>(named, 'enableIMEPersonalizedLearning', true);
        final allowedMimeTypes = named.containsKey('allowedMimeTypes') && named['allowedMimeTypes'] != null
            ? D4.coerceList<String>(named['allowedMimeTypes'], 'allowedMimeTypes')
            : const <String>[];
        final enableDeltaModel = D4.getNamedArgWithDefault<bool>(named, 'enableDeltaModel', false);
        final hintLocales = named.containsKey('hintLocales') && named['hintLocales'] != null
            ? D4.coerceListOrNull<dynamic>(named['hintLocales'], 'hintLocales')
            : const <dynamic>[];
        final enableInlinePrediction = D4.getOptionalNamedArg<bool?>(named, 'enableInlinePrediction');
        if (!named.containsKey('keyboardAppearance')) {
          return $flutter_51.TextInputConfiguration(viewId: viewId, inputType: inputType, readOnly: readOnly, obscureText: obscureText, autocorrect: autocorrect, smartDashesType: smartDashesType, smartQuotesType: smartQuotesType, enableSuggestions: enableSuggestions, enableInteractiveSelection: enableInteractiveSelection, actionLabel: actionLabel, inputAction: inputAction, textCapitalization: textCapitalization, autofillConfiguration: autofillConfiguration, enableIMEPersonalizedLearning: enableIMEPersonalizedLearning, allowedMimeTypes: allowedMimeTypes, enableDeltaModel: enableDeltaModel, hintLocales: hintLocales, enableInlinePrediction: enableInlinePrediction);
        }
        if (named.containsKey('keyboardAppearance')) {
          final keyboardAppearance = D4.getRequiredNamedArg<dynamic>(named, 'keyboardAppearance', 'TextInputConfiguration');
          return $flutter_51.TextInputConfiguration(viewId: viewId, inputType: inputType, readOnly: readOnly, obscureText: obscureText, autocorrect: autocorrect, smartDashesType: smartDashesType, smartQuotesType: smartQuotesType, enableSuggestions: enableSuggestions, enableInteractiveSelection: enableInteractiveSelection, actionLabel: actionLabel, inputAction: inputAction, textCapitalization: textCapitalization, autofillConfiguration: autofillConfiguration, enableIMEPersonalizedLearning: enableIMEPersonalizedLearning, allowedMimeTypes: allowedMimeTypes, enableDeltaModel: enableDeltaModel, hintLocales: hintLocales, enableInlinePrediction: enableInlinePrediction, keyboardAppearance: keyboardAppearance);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').viewId,
      'inputType': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').inputType,
      'readOnly': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').readOnly,
      'obscureText': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').obscureText,
      'autocorrect': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').autocorrect,
      'autofillConfiguration': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').autofillConfiguration,
      'smartDashesType': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').smartDashesType,
      'smartQuotesType': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').smartQuotesType,
      'enableSuggestions': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').enableSuggestions,
      'enableInteractiveSelection': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').enableInteractiveSelection,
      'actionLabel': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').actionLabel,
      'inputAction': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').inputAction,
      'textCapitalization': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').textCapitalization,
      'keyboardAppearance': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').keyboardAppearance,
      'enableIMEPersonalizedLearning': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').enableIMEPersonalizedLearning,
      'allowedMimeTypes': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').allowedMimeTypes,
      'hintLocales': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').hintLocales,
      'enableInlinePrediction': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').enableInlinePrediction,
      'enableDeltaModel': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').enableDeltaModel,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration').hashCode,
    },
    methods: {
      'copyWith': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration');
        final viewId = D4.getOptionalNamedArg<int?>(named, 'viewId');
        final inputType = D4.getOptionalNamedArg<$flutter_51.TextInputType?>(named, 'inputType');
        final readOnly = D4.getOptionalNamedArg<bool?>(named, 'readOnly');
        final obscureText = D4.getOptionalNamedArg<bool?>(named, 'obscureText');
        final autocorrect = D4.getOptionalNamedArg<bool?>(named, 'autocorrect');
        final smartDashesType = D4.getOptionalNamedArg<$flutter_51.SmartDashesType?>(named, 'smartDashesType');
        final smartQuotesType = D4.getOptionalNamedArg<$flutter_51.SmartQuotesType?>(named, 'smartQuotesType');
        final enableSuggestions = D4.getOptionalNamedArg<bool?>(named, 'enableSuggestions');
        final enableInteractiveSelection = D4.getOptionalNamedArg<bool?>(named, 'enableInteractiveSelection');
        final actionLabel = D4.getOptionalNamedArg<String?>(named, 'actionLabel');
        final inputAction = D4.getOptionalNamedArg<$flutter_51.TextInputAction?>(named, 'inputAction');
        final textCapitalization = D4.getOptionalNamedArg<$flutter_51.TextCapitalization?>(named, 'textCapitalization');
        final enableIMEPersonalizedLearning = D4.getOptionalNamedArg<bool?>(named, 'enableIMEPersonalizedLearning');
        final allowedMimeTypes = D4.coerceListOrNull<String>(named['allowedMimeTypes'], 'allowedMimeTypes');
        final autofillConfiguration = D4.getOptionalNamedArg<$flutter_13.AutofillConfiguration?>(named, 'autofillConfiguration');
        final enableDeltaModel = D4.getOptionalNamedArg<bool?>(named, 'enableDeltaModel');
        final hintLocales = D4.coerceListOrNull<dynamic>(named['hintLocales'], 'hintLocales');
        final enableInlinePrediction = D4.getOptionalNamedArg<bool?>(named, 'enableInlinePrediction');
        if (!named.containsKey('keyboardAppearance')) {
          return t.copyWith(viewId: viewId, inputType: inputType, readOnly: readOnly, obscureText: obscureText, autocorrect: autocorrect, smartDashesType: smartDashesType, smartQuotesType: smartQuotesType, enableSuggestions: enableSuggestions, enableInteractiveSelection: enableInteractiveSelection, actionLabel: actionLabel, inputAction: inputAction, textCapitalization: textCapitalization, enableIMEPersonalizedLearning: enableIMEPersonalizedLearning, allowedMimeTypes: allowedMimeTypes, autofillConfiguration: autofillConfiguration, enableDeltaModel: enableDeltaModel, hintLocales: hintLocales, enableInlinePrediction: enableInlinePrediction);
        }
        if (named.containsKey('keyboardAppearance')) {
          final keyboardAppearance = D4.getRequiredNamedArg<dynamic>(named, 'keyboardAppearance', 'copyWith');
          return t.copyWith(viewId: viewId, inputType: inputType, readOnly: readOnly, obscureText: obscureText, autocorrect: autocorrect, smartDashesType: smartDashesType, smartQuotesType: smartQuotesType, enableSuggestions: enableSuggestions, enableInteractiveSelection: enableInteractiveSelection, actionLabel: actionLabel, inputAction: inputAction, textCapitalization: textCapitalization, enableIMEPersonalizedLearning: enableIMEPersonalizedLearning, allowedMimeTypes: allowedMimeTypes, autofillConfiguration: autofillConfiguration, enableDeltaModel: enableDeltaModel, hintLocales: hintLocales, enableInlinePrediction: enableInlinePrediction, keyboardAppearance: keyboardAppearance);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'toJson': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration');
        return t.toJson();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConfiguration>(target, 'TextInputConfiguration');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const TextInputConfiguration({int? viewId, TextInputType inputType = TextInputType.text, bool readOnly = false, bool obscureText = false, bool autocorrect = true, SmartDashesType? smartDashesType, SmartQuotesType? smartQuotesType, bool enableSuggestions = true, bool enableInteractiveSelection = true, String? actionLabel, TextInputAction inputAction = TextInputAction.done, InvalidType keyboardAppearance = Brightness.light, TextCapitalization textCapitalization = TextCapitalization.none, AutofillConfiguration autofillConfiguration = AutofillConfiguration.disabled, bool enableIMEPersonalizedLearning = true, List<String> allowedMimeTypes = const <String>[], bool enableDeltaModel = false, List<InvalidType>? hintLocales = const <Locale>[], bool? enableInlinePrediction})',
    },
    methodSignatures: {
      'copyWith': 'TextInputConfiguration copyWith({int? viewId, TextInputType? inputType, bool? readOnly, bool? obscureText, bool? autocorrect, SmartDashesType? smartDashesType, SmartQuotesType? smartQuotesType, bool? enableSuggestions, bool? enableInteractiveSelection, String? actionLabel, TextInputAction? inputAction, InvalidType keyboardAppearance, TextCapitalization? textCapitalization, bool? enableIMEPersonalizedLearning, List<String>? allowedMimeTypes, AutofillConfiguration? autofillConfiguration, bool? enableDeltaModel, List<InvalidType>? hintLocales, bool? enableInlinePrediction})',
      'toJson': 'Map<String, dynamic> toJson()',
      'toString': 'String toString()',
    },
    getterSignatures: {
      'viewId': 'int? get viewId',
      'inputType': 'TextInputType get inputType',
      'readOnly': 'bool get readOnly',
      'obscureText': 'bool get obscureText',
      'autocorrect': 'bool get autocorrect',
      'autofillConfiguration': 'AutofillConfiguration get autofillConfiguration',
      'smartDashesType': 'SmartDashesType get smartDashesType',
      'smartQuotesType': 'SmartQuotesType get smartQuotesType',
      'enableSuggestions': 'bool get enableSuggestions',
      'enableInteractiveSelection': 'bool get enableInteractiveSelection',
      'actionLabel': 'String? get actionLabel',
      'inputAction': 'TextInputAction get inputAction',
      'textCapitalization': 'TextCapitalization get textCapitalization',
      'keyboardAppearance': 'InvalidType get keyboardAppearance',
      'enableIMEPersonalizedLearning': 'bool get enableIMEPersonalizedLearning',
      'allowedMimeTypes': 'List<String> get allowedMimeTypes',
      'hintLocales': 'List<InvalidType>? get hintLocales',
      'enableInlinePrediction': 'bool? get enableInlinePrediction',
      'enableDeltaModel': 'bool get enableDeltaModel',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// RawFloatingCursorPoint Bridge
// =============================================================================

BridgedClass _createRawFloatingCursorPointBridge() {
  return BridgedClass(
    nativeType: $flutter_51.RawFloatingCursorPoint,
    name: 'RawFloatingCursorPoint',
    isAssignable: (v) => v is $flutter_51.RawFloatingCursorPoint,
    constructors: {
      '': (visitor, positional, named) {
        final startLocation = D4.getOptionalNamedArg<dynamic>(named, 'startLocation');
        final state = D4.getRequiredNamedArg<$flutter_51.FloatingCursorDragState>(named, 'state', 'RawFloatingCursorPoint');
        if (!named.containsKey('offset')) {
          return $flutter_51.RawFloatingCursorPoint(startLocation: startLocation, state: state);
        }
        if (named.containsKey('offset')) {
          final offset = D4.getRequiredNamedArg<dynamic>(named, 'offset', 'RawFloatingCursorPoint');
          return $flutter_51.RawFloatingCursorPoint(startLocation: startLocation, state: state, offset: offset);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'offset': (visitor, target) => D4.validateTarget<$flutter_51.RawFloatingCursorPoint>(target, 'RawFloatingCursorPoint').offset,
      'startLocation': (visitor, target) => D4.validateTarget<$flutter_51.RawFloatingCursorPoint>(target, 'RawFloatingCursorPoint').startLocation,
      'state': (visitor, target) => D4.validateTarget<$flutter_51.RawFloatingCursorPoint>(target, 'RawFloatingCursorPoint').state,
    },
    constructorSignatures: {
      '': 'RawFloatingCursorPoint({InvalidType offset, (InvalidType, InvalidType)? startLocation, required FloatingCursorDragState state})',
    },
    getterSignatures: {
      'offset': 'InvalidType get offset',
      'startLocation': '(InvalidType, InvalidType)? get startLocation',
      'state': 'FloatingCursorDragState get state',
    },
  );
}

// =============================================================================
// TextEditingValue Bridge
// =============================================================================

BridgedClass _createTextEditingValueBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextEditingValue,
    name: 'TextEditingValue',
    isAssignable: (v) => v is $flutter_51.TextEditingValue,
    constructors: {
      '': (visitor, positional, named) {
        final text = D4.getNamedArgWithDefault<String>(named, 'text', '');
        final selection = D4.getNamedArgWithDefault<$flutter_48.TextSelection>(named, 'selection', const $flutter_48.TextSelection.collapsed(offset: -1));
        if (!named.containsKey('composing')) {
          return $flutter_51.TextEditingValue(text: text, selection: selection);
        }
        if (named.containsKey('composing')) {
          final composing = D4.getRequiredNamedArg<dynamic>(named, 'composing', 'TextEditingValue');
          return $flutter_51.TextEditingValue(text: text, selection: selection, composing: composing);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'fromJSON': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'TextEditingValue');
        if (positional.isEmpty) {
          throw ArgumentError('TextEditingValue: Missing required argument "encoded" at position 0');
        }
        final encoded = D4.coerceMap<String, dynamic>(positional[0], 'encoded');
        return $flutter_51.TextEditingValue.fromJSON(encoded);
      },
    },
    getters: {
      'text': (visitor, target) => D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue').text,
      'selection': (visitor, target) => D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue').selection,
      'composing': (visitor, target) => D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue').composing,
      'isComposingRangeValid': (visitor, target) => D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue').isComposingRangeValid,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue').hashCode,
    },
    methods: {
      'copyWith': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue');
        final text = D4.getOptionalNamedArg<String?>(named, 'text');
        final selection = D4.getOptionalNamedArg<$flutter_48.TextSelection?>(named, 'selection');
        if (!named.containsKey('composing')) {
          return t.copyWith(text: text, selection: selection);
        }
        if (named.containsKey('composing')) {
          final composing = D4.getRequiredNamedArg<dynamic>(named, 'composing', 'copyWith');
          return t.copyWith(text: text, selection: selection, composing: composing);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'replaced': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue');
        D4.requireMinArgs(positional, 2, 'replaced');
        final replacementRange = D4.getRequiredArg<dynamic>(positional, 0, 'replacementRange', 'replaced');
        final replacementString = D4.getRequiredArg<String>(positional, 1, 'replacementString', 'replaced');
        return t.replaced(replacementRange, replacementString);
      },
      'toJSON': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue');
        return t.toJSON();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextEditingValue>(target, 'TextEditingValue');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    staticGetters: {
      'empty': (visitor) => $flutter_51.TextEditingValue.empty,
    },
    constructorSignatures: {
      '': 'const TextEditingValue({String text = \'\', TextSelection selection = const TextSelection.collapsed(offset: -1), InvalidType composing = TextRange.empty})',
      'fromJSON': 'factory TextEditingValue.fromJSON(Map<String, dynamic> encoded)',
    },
    methodSignatures: {
      'copyWith': 'TextEditingValue copyWith({String? text, TextSelection? selection, InvalidType composing})',
      'replaced': 'TextEditingValue replaced(InvalidType replacementRange, String replacementString)',
      'toJSON': 'Map<String, dynamic> toJSON()',
      'toString': 'String toString()',
    },
    getterSignatures: {
      'text': 'String get text',
      'selection': 'TextSelection get selection',
      'composing': 'InvalidType get composing',
      'isComposingRangeValid': 'bool get isComposingRangeValid',
      'hashCode': 'int get hashCode',
    },
    staticGetterSignatures: {
      'empty': 'TextEditingValue get empty',
    },
  );
}

// =============================================================================
// ScribbleClient Bridge
// =============================================================================

BridgedClass _createScribbleClientBridge() {
  return BridgedClass(
    nativeType: $flutter_51.ScribbleClient,
    name: 'ScribbleClient',
    isAssignable: (v) => v is $flutter_51.ScribbleClient,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'elementIdentifier': (visitor, target) => D4.validateTarget<$flutter_51.ScribbleClient>(target, 'ScribbleClient').elementIdentifier,
      'bounds': (visitor, target) => D4.validateTarget<$flutter_51.ScribbleClient>(target, 'ScribbleClient').bounds,
    },
    methods: {
      'onScribbleFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.ScribbleClient>(target, 'ScribbleClient');
        D4.requireMinArgs(positional, 1, 'onScribbleFocus');
        final offset = D4.getRequiredArg<dynamic>(positional, 0, 'offset', 'onScribbleFocus');
        t.onScribbleFocus(offset);
        return null;
      },
      'isInScribbleRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.ScribbleClient>(target, 'ScribbleClient');
        D4.requireMinArgs(positional, 1, 'isInScribbleRect');
        final rect = D4.getRequiredArg<dynamic>(positional, 0, 'rect', 'isInScribbleRect');
        return t.isInScribbleRect(rect);
      },
    },
    methodSignatures: {
      'onScribbleFocus': 'void onScribbleFocus(InvalidType offset)',
      'isInScribbleRect': 'bool isInScribbleRect(InvalidType rect)',
    },
    getterSignatures: {
      'elementIdentifier': 'String get elementIdentifier',
      'bounds': 'InvalidType get bounds',
    },
  );
}

// =============================================================================
// SelectionRect Bridge
// =============================================================================

BridgedClass _createSelectionRectBridge() {
  return BridgedClass(
    nativeType: $flutter_51.SelectionRect,
    name: 'SelectionRect',
    isAssignable: (v) => v is $flutter_51.SelectionRect,
    constructors: {
      '': (visitor, positional, named) {
        final position = D4.getRequiredNamedArg<int>(named, 'position', 'SelectionRect');
        final bounds = D4.getRequiredNamedArg<dynamic>(named, 'bounds', 'SelectionRect');
        if (!named.containsKey('direction')) {
          return $flutter_51.SelectionRect(position: position, bounds: bounds);
        }
        if (named.containsKey('direction')) {
          final direction = D4.getRequiredNamedArg<dynamic>(named, 'direction', 'SelectionRect');
          return $flutter_51.SelectionRect(position: position, bounds: bounds, direction: direction);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'position': (visitor, target) => D4.validateTarget<$flutter_51.SelectionRect>(target, 'SelectionRect').position,
      'bounds': (visitor, target) => D4.validateTarget<$flutter_51.SelectionRect>(target, 'SelectionRect').bounds,
      'direction': (visitor, target) => D4.validateTarget<$flutter_51.SelectionRect>(target, 'SelectionRect').direction,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.SelectionRect>(target, 'SelectionRect').hashCode,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SelectionRect>(target, 'SelectionRect');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SelectionRect>(target, 'SelectionRect');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const SelectionRect({required int position, required InvalidType bounds, InvalidType direction = TextDirection.ltr})',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'position': 'int get position',
      'bounds': 'InvalidType get bounds',
      'direction': 'InvalidType get direction',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// TextInputStyle Bridge
// =============================================================================

BridgedClass _createTextInputStyleBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInputStyle,
    name: 'TextInputStyle',
    isAssignable: (v) => v is $flutter_51.TextInputStyle,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        final fontFamily = D4.getOptionalNamedArg<String?>(named, 'fontFamily');
        final fontSize = D4.getOptionalNamedArg<double?>(named, 'fontSize');
        final textDirection = D4.getRequiredNamedArg<dynamic>(named, 'textDirection', 'TextInputStyle');
        final textAlign = D4.getRequiredNamedArg<dynamic>(named, 'textAlign', 'TextInputStyle');
        final letterSpacing = D4.getOptionalNamedArg<double?>(named, 'letterSpacing');
        final wordSpacing = D4.getOptionalNamedArg<double?>(named, 'wordSpacing');
        final lineHeight = D4.getOptionalNamedArg<double?>(named, 'lineHeight');
        if (!named.containsKey('fontWeight')) {
          return $flutter_51.TextInputStyle(fontFamily: fontFamily, fontSize: fontSize, textDirection: textDirection, textAlign: textAlign, letterSpacing: letterSpacing, wordSpacing: wordSpacing, lineHeight: lineHeight);
        }
        if (named.containsKey('fontWeight')) {
          final fontWeight = D4.getRequiredNamedArg<dynamic>(named, 'fontWeight', 'TextInputStyle');
          return $flutter_51.TextInputStyle(fontFamily: fontFamily, fontSize: fontSize, textDirection: textDirection, textAlign: textAlign, letterSpacing: letterSpacing, wordSpacing: wordSpacing, lineHeight: lineHeight, fontWeight: fontWeight);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'fontFamily': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').fontFamily,
      'fontSize': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').fontSize,
      'fontWeight': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').fontWeight,
      'textDirection': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').textDirection,
      'textAlign': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').textAlign,
      'letterSpacing': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').letterSpacing,
      'wordSpacing': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').wordSpacing,
      'lineHeight': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').lineHeight,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle').hashCode,
    },
    methods: {
      'toJson': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle');
        return t.toJson();
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputStyle>(target, 'TextInputStyle');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const TextInputStyle({String? fontFamily, double? fontSize, InvalidType fontWeight, required InvalidType textDirection, required InvalidType textAlign, double? letterSpacing, double? wordSpacing, double? lineHeight})',
    },
    methodSignatures: {
      'toJson': 'Map<String, dynamic> toJson()',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'fontFamily': 'String? get fontFamily',
      'fontSize': 'double? get fontSize',
      'fontWeight': 'InvalidType get fontWeight',
      'textDirection': 'InvalidType get textDirection',
      'textAlign': 'InvalidType get textAlign',
      'letterSpacing': 'double? get letterSpacing',
      'wordSpacing': 'double? get wordSpacing',
      'lineHeight': 'double? get lineHeight',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// TextInputConnection Bridge
// =============================================================================

BridgedClass _createTextInputConnectionBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInputConnection,
    name: 'TextInputConnection',
    isAssignable: (v) => v is $flutter_51.TextInputConnection,
    constructors: {
    },
    getters: {
      'attached': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection').attached,
      'scribbleInProgress': (visitor, target) => D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection').scribbleInProgress,
    },
    methods: {
      'show': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        t.show();
        return null;
      },
      'requestAutofill': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        t.requestAutofill();
        return null;
      },
      'updateConfig': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 1, 'updateConfig');
        final configuration = D4.getRequiredArg<$flutter_51.TextInputConfiguration>(positional, 0, 'configuration', 'updateConfig');
        t.updateConfig(configuration);
        return null;
      },
      'setEditingState': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 1, 'setEditingState');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'setEditingState');
        t.setEditingState(value);
        return null;
      },
      'setEditableSizeAndTransform': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 2, 'setEditableSizeAndTransform');
        final editableBoxSize = D4.getRequiredArg<dynamic>(positional, 0, 'editableBoxSize', 'setEditableSizeAndTransform');
        final transform = D4.getRequiredArg<$vector_math_1.Matrix4>(positional, 1, 'transform', 'setEditableSizeAndTransform');
        t.setEditableSizeAndTransform(editableBoxSize, transform);
        return null;
      },
      'setComposingRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 1, 'setComposingRect');
        final rect = D4.getRequiredArg<dynamic>(positional, 0, 'rect', 'setComposingRect');
        t.setComposingRect(rect);
        return null;
      },
      'setCaretRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 1, 'setCaretRect');
        final rect = D4.getRequiredArg<dynamic>(positional, 0, 'rect', 'setCaretRect');
        t.setCaretRect(rect);
        return null;
      },
      'setSelectionRects': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 1, 'setSelectionRects');
        if (positional.isEmpty) {
          throw ArgumentError('setSelectionRects: Missing required argument "selectionRects" at position 0');
        }
        final selectionRects = D4.coerceList<$flutter_51.SelectionRect>(positional[0], 'selectionRects');
        t.setSelectionRects(selectionRects);
        return null;
      },
      'setStyle': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        final fontFamily = D4.getRequiredNamedArg<String?>(named, 'fontFamily', 'setStyle');
        final fontSize = D4.getRequiredNamedArg<double?>(named, 'fontSize', 'setStyle');
        final fontWeight = D4.getRequiredNamedArg<dynamic>(named, 'fontWeight', 'setStyle');
        final textDirection = D4.getRequiredNamedArg<dynamic>(named, 'textDirection', 'setStyle');
        final textAlign = D4.getRequiredNamedArg<dynamic>(named, 'textAlign', 'setStyle');
        t.setStyle(fontFamily: fontFamily, fontSize: fontSize, fontWeight: fontWeight, textDirection: textDirection, textAlign: textAlign);
        return null;
      },
      'updateStyle': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        D4.requireMinArgs(positional, 1, 'updateStyle');
        final style = D4.getRequiredArg<$flutter_51.TextInputStyle>(positional, 0, 'style', 'updateStyle');
        t.updateStyle(style);
        return null;
      },
      'close': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        t.close();
        return null;
      },
      'connectionClosedReceived': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputConnection>(target, 'TextInputConnection');
        t.connectionClosedReceived();
        return null;
      },
    },
    staticMethods: {
      'debugResetId': (visitor, positional, named, typeArgs) {
        final to = D4.getNamedArgWithDefault<int>(named, 'to', 1);
        return $flutter_51.TextInputConnection.debugResetId(to: to);
      },
    },
    methodSignatures: {
      'show': 'void show()',
      'requestAutofill': 'void requestAutofill()',
      'updateConfig': 'void updateConfig(TextInputConfiguration configuration)',
      'setEditingState': 'void setEditingState(TextEditingValue value)',
      'setEditableSizeAndTransform': 'void setEditableSizeAndTransform(InvalidType editableBoxSize, Matrix4 transform)',
      'setComposingRect': 'void setComposingRect(InvalidType rect)',
      'setCaretRect': 'void setCaretRect(InvalidType rect)',
      'setSelectionRects': 'void setSelectionRects(List<SelectionRect> selectionRects)',
      'setStyle': 'void setStyle({required String? fontFamily, required double? fontSize, required InvalidType fontWeight, required InvalidType textDirection, required InvalidType textAlign})',
      'updateStyle': 'void updateStyle(TextInputStyle style)',
      'close': 'void close()',
      'connectionClosedReceived': 'void connectionClosedReceived()',
    },
    getterSignatures: {
      'attached': 'bool get attached',
      'scribbleInProgress': 'bool get scribbleInProgress',
    },
    staticMethodSignatures: {
      'debugResetId': 'void debugResetId({int to = 1})',
    },
  );
}

// =============================================================================
// TextInput Bridge
// =============================================================================

BridgedClass _createTextInputBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInput,
    name: 'TextInput',
    isAssignable: (v) => v is $flutter_51.TextInput,
    constructors: {
    },
    getters: {
      'scribbleInProgress': (visitor, target) => D4.validateTarget<$flutter_51.TextInput>(target, 'TextInput').scribbleInProgress,
    },
    staticGetters: {
      'scribbleClients': (visitor) => $flutter_51.TextInput.scribbleClients,
    },
    staticMethods: {
      'setChannel': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setChannel');
        final newChannel = D4.getRequiredArg<$flutter_33.MethodChannel>(positional, 0, 'newChannel', 'setChannel');
        return $flutter_51.TextInput.setChannel(newChannel);
      },
      'setInputControl': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setInputControl');
        final newControl = D4.getRequiredArg<$flutter_51.TextInputControl?>(positional, 0, 'newControl', 'setInputControl');
        return $flutter_51.TextInput.setInputControl(newControl);
      },
      'restorePlatformInputControl': (visitor, positional, named, typeArgs) {
        return $flutter_51.TextInput.restorePlatformInputControl();
      },
      'ensureInitialized': (visitor, positional, named, typeArgs) {
        return $flutter_51.TextInput.ensureInitialized();
      },
      'attach': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 2, 'attach');
        final client = D4.getRequiredArg<$flutter_51.TextInputClient>(positional, 0, 'client', 'attach');
        final configuration = D4.getRequiredArg<$flutter_51.TextInputConfiguration>(positional, 1, 'configuration', 'attach');
        return $flutter_51.TextInput.attach(client, configuration);
      },
      'updateEditingValue': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'updateEditingValue');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'updateEditingValue');
        return $flutter_51.TextInput.updateEditingValue(value);
      },
      'finishAutofillContext': (visitor, positional, named, typeArgs) {
        final shouldSave = D4.getNamedArgWithDefault<bool>(named, 'shouldSave', true);
        return $flutter_51.TextInput.finishAutofillContext(shouldSave: shouldSave);
      },
      'registerScribbleElement': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 2, 'registerScribbleElement');
        final elementIdentifier = D4.getRequiredArg<String>(positional, 0, 'elementIdentifier', 'registerScribbleElement');
        final scribbleClient = D4.getRequiredArg<$flutter_51.ScribbleClient>(positional, 1, 'scribbleClient', 'registerScribbleElement');
        return $flutter_51.TextInput.registerScribbleElement(elementIdentifier, scribbleClient);
      },
      'unregisterScribbleElement': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'unregisterScribbleElement');
        final elementIdentifier = D4.getRequiredArg<String>(positional, 0, 'elementIdentifier', 'unregisterScribbleElement');
        return $flutter_51.TextInput.unregisterScribbleElement(elementIdentifier);
      },
    },
    getterSignatures: {
      'scribbleInProgress': 'bool get scribbleInProgress',
    },
    staticMethodSignatures: {
      'setChannel': 'void setChannel(MethodChannel newChannel)',
      'setInputControl': 'void setInputControl(TextInputControl? newControl)',
      'restorePlatformInputControl': 'void restorePlatformInputControl()',
      'ensureInitialized': 'void ensureInitialized()',
      'attach': 'TextInputConnection attach(TextInputClient client, TextInputConfiguration configuration)',
      'updateEditingValue': 'void updateEditingValue(TextEditingValue value)',
      'finishAutofillContext': 'void finishAutofillContext({bool shouldSave = true})',
      'registerScribbleElement': 'void registerScribbleElement(String elementIdentifier, ScribbleClient scribbleClient)',
      'unregisterScribbleElement': 'void unregisterScribbleElement(String elementIdentifier)',
    },
    staticGetterSignatures: {
      'scribbleClients': 'Map<String, ScribbleClient> get scribbleClients',
    },
  );
}

// =============================================================================
// SystemContextMenuController Bridge
// =============================================================================

BridgedClass _createSystemContextMenuControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_51.SystemContextMenuController,
    name: 'SystemContextMenuController',
    isAssignable: (v) => v is $flutter_51.SystemContextMenuController,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        if (!named.containsKey('onSystemHide')) {
          return $flutter_51.SystemContextMenuController();
        }
        if (named.containsKey('onSystemHide')) {
          final onSystemHide = D4.getRequiredNamedArg<dynamic>(named, 'onSystemHide', 'SystemContextMenuController');
          return $flutter_51.SystemContextMenuController(onSystemHide: onSystemHide);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'onSystemHide': (visitor, target) => D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController').onSystemHide,
      'isVisible': (visitor, target) => D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController').isVisible,
    },
    methods: {
      'handleSystemHide': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        t.handleSystemHide();
        return null;
      },
      'handleCustomContextMenuAction': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        D4.requireMinArgs(positional, 1, 'handleCustomContextMenuAction');
        final callbackId = D4.getRequiredArg<String>(positional, 0, 'callbackId', 'handleCustomContextMenuAction');
        t.handleCustomContextMenuAction(callbackId);
        return null;
      },
      'show': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        D4.requireMinArgs(positional, 1, 'show');
        final targetRect = D4.getRequiredArg<dynamic>(positional, 0, 'targetRect', 'show');
        return t.show(targetRect);
      },
      'showWithItems': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        D4.requireMinArgs(positional, 2, 'showWithItems');
        final targetRect = D4.getRequiredArg<dynamic>(positional, 0, 'targetRect', 'showWithItems');
        if (positional.length <= 1) {
          throw ArgumentError('showWithItems: Missing required argument "items" at position 1');
        }
        final items = D4.coerceList<$flutter_51.IOSSystemContextMenuItemData>(positional[1], 'items');
        return t.showWithItems(targetRect, items);
      },
      'hide': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        return t.hide();
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        (t as dynamic).dispose();
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.SystemContextMenuController>(target, 'SystemContextMenuController');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
    },
    constructorSignatures: {
      '': 'SystemContextMenuController({InvalidType onSystemHide})',
    },
    methodSignatures: {
      'handleSystemHide': 'void handleSystemHide()',
      'handleCustomContextMenuAction': 'void handleCustomContextMenuAction(String callbackId)',
      'show': 'Future<void> show(InvalidType targetRect)',
      'showWithItems': 'Future<void> showWithItems(InvalidType targetRect, List<IOSSystemContextMenuItemData> items)',
      'hide': 'Future<void> hide()',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'dispose': 'void dispose()',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'onSystemHide': 'InvalidType get onSystemHide',
      'isVisible': 'bool get isVisible',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemData Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemData,
    name: 'IOSSystemContextMenuItemData',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemData,
    constructors: {
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemData>(target, 'IOSSystemContextMenuItemData').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemData>(target, 'IOSSystemContextMenuItemData').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemData>(target, 'IOSSystemContextMenuItemData');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    getterSignatures: {
      'title': 'String? get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataCopy Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataCopyBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataCopy,
    name: 'IOSSystemContextMenuItemDataCopy',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataCopy,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_51.IOSSystemContextMenuItemDataCopy();
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCopy>(target, 'IOSSystemContextMenuItemDataCopy').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCopy>(target, 'IOSSystemContextMenuItemDataCopy').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCopy>(target, 'IOSSystemContextMenuItemDataCopy');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataCopy()',
    },
    getterSignatures: {
      'title': 'String? get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataCut Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataCutBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataCut,
    name: 'IOSSystemContextMenuItemDataCut',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataCut,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_51.IOSSystemContextMenuItemDataCut();
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCut>(target, 'IOSSystemContextMenuItemDataCut').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCut>(target, 'IOSSystemContextMenuItemDataCut').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCut>(target, 'IOSSystemContextMenuItemDataCut');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataCut()',
    },
    getterSignatures: {
      'title': 'String? get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataPaste Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataPasteBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataPaste,
    name: 'IOSSystemContextMenuItemDataPaste',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataPaste,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_51.IOSSystemContextMenuItemDataPaste();
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataPaste>(target, 'IOSSystemContextMenuItemDataPaste').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataPaste>(target, 'IOSSystemContextMenuItemDataPaste').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataPaste>(target, 'IOSSystemContextMenuItemDataPaste');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataPaste()',
    },
    getterSignatures: {
      'title': 'String? get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataSelectAll Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataSelectAllBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataSelectAll,
    name: 'IOSSystemContextMenuItemDataSelectAll',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataSelectAll,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_51.IOSSystemContextMenuItemDataSelectAll();
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSelectAll>(target, 'IOSSystemContextMenuItemDataSelectAll').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSelectAll>(target, 'IOSSystemContextMenuItemDataSelectAll').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSelectAll>(target, 'IOSSystemContextMenuItemDataSelectAll');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataSelectAll()',
    },
    getterSignatures: {
      'title': 'String? get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataLookUp Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataLookUpBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataLookUp,
    name: 'IOSSystemContextMenuItemDataLookUp',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataLookUp,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final title = D4.getRequiredNamedArg<String>(named, 'title', 'IOSSystemContextMenuItemDataLookUp');
        return $flutter_51.IOSSystemContextMenuItemDataLookUp(title: title);
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp').hashCode,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLookUp>(target, 'IOSSystemContextMenuItemDataLookUp');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataLookUp({required String title})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'title': 'String get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataSearchWeb Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataSearchWebBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataSearchWeb,
    name: 'IOSSystemContextMenuItemDataSearchWeb',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataSearchWeb,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final title = D4.getRequiredNamedArg<String>(named, 'title', 'IOSSystemContextMenuItemDataSearchWeb');
        return $flutter_51.IOSSystemContextMenuItemDataSearchWeb(title: title);
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb').hashCode,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataSearchWeb>(target, 'IOSSystemContextMenuItemDataSearchWeb');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataSearchWeb({required String title})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'title': 'String get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataShare Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataShareBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataShare,
    name: 'IOSSystemContextMenuItemDataShare',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataShare,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final title = D4.getRequiredNamedArg<String>(named, 'title', 'IOSSystemContextMenuItemDataShare');
        return $flutter_51.IOSSystemContextMenuItemDataShare(title: title);
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare').hashCode,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataShare>(target, 'IOSSystemContextMenuItemDataShare');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataShare({required String title})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'title': 'String get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataLiveText Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataLiveTextBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataLiveText,
    name: 'IOSSystemContextMenuItemDataLiveText',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataLiveText,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_51.IOSSystemContextMenuItemDataLiveText();
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLiveText>(target, 'IOSSystemContextMenuItemDataLiveText').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLiveText>(target, 'IOSSystemContextMenuItemDataLiveText').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataLiveText>(target, 'IOSSystemContextMenuItemDataLiveText');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataLiveText()',
    },
    getterSignatures: {
      'title': 'String? get title',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// IOSSystemContextMenuItemDataCustom Bridge
// =============================================================================

BridgedClass _createIOSSystemContextMenuItemDataCustomBridge() {
  return BridgedClass(
    nativeType: $flutter_51.IOSSystemContextMenuItemDataCustom,
    name: 'IOSSystemContextMenuItemDataCustom',
    isAssignable: (v) => v is $flutter_51.IOSSystemContextMenuItemDataCustom,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final title = D4.getRequiredNamedArg<String>(named, 'title', 'IOSSystemContextMenuItemDataCustom');
        final onPressed = D4.getRequiredNamedArg<dynamic>(named, 'onPressed', 'IOSSystemContextMenuItemDataCustom');
        return $flutter_51.IOSSystemContextMenuItemDataCustom(title: title, onPressed: onPressed);
      },
    },
    getters: {
      'title': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom').title,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom').hashCode,
      'onPressed': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom').onPressed,
      'callbackId': (visitor, target) => D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom').callbackId,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.IOSSystemContextMenuItemDataCustom>(target, 'IOSSystemContextMenuItemDataCustom');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const IOSSystemContextMenuItemDataCustom({required String title, required InvalidType onPressed})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'title': 'String get title',
      'hashCode': 'int get hashCode',
      'onPressed': 'InvalidType get onPressed',
      'callbackId': 'String get callbackId',
    },
  );
}

// =============================================================================
// TextSelectionDelegate Bridge
// =============================================================================

BridgedClass _createTextSelectionDelegateBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextSelectionDelegate,
    name: 'TextSelectionDelegate',
    isAssignable: (v) => v is $flutter_51.TextSelectionDelegate,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'textEditingValue': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').textEditingValue,
      'cutEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').cutEnabled,
      'copyEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').copyEnabled,
      'pasteEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').pasteEnabled,
      'selectAllEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').selectAllEnabled,
      'lookUpEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').lookUpEnabled,
      'searchWebEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').searchWebEnabled,
      'shareEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').shareEnabled,
      'liveTextInputEnabled': (visitor, target) => D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate').liveTextInputEnabled,
    },
    methods: {
      'userUpdateTextEditingValue': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        D4.requireMinArgs(positional, 2, 'userUpdateTextEditingValue');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'userUpdateTextEditingValue');
        final cause = D4.getRequiredArg<$flutter_51.SelectionChangedCause>(positional, 1, 'cause', 'userUpdateTextEditingValue');
        t.userUpdateTextEditingValue(value, cause);
        return null;
      },
      'hideToolbar': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        final hideHandles = D4.getOptionalArgWithDefault<bool>(positional, 0, 'hideHandles', true);
        t.hideToolbar(hideHandles);
        return null;
      },
      'bringIntoView': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        D4.requireMinArgs(positional, 1, 'bringIntoView');
        final position = D4.getRequiredArg<dynamic>(positional, 0, 'position', 'bringIntoView');
        t.bringIntoView(position);
        return null;
      },
      'cutSelection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        D4.requireMinArgs(positional, 1, 'cutSelection');
        final cause = D4.getRequiredArg<$flutter_51.SelectionChangedCause>(positional, 0, 'cause', 'cutSelection');
        t.cutSelection(cause);
        return null;
      },
      'pasteText': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        D4.requireMinArgs(positional, 1, 'pasteText');
        final cause = D4.getRequiredArg<$flutter_51.SelectionChangedCause>(positional, 0, 'cause', 'pasteText');
        return t.pasteText(cause);
      },
      'selectAll': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        D4.requireMinArgs(positional, 1, 'selectAll');
        final cause = D4.getRequiredArg<$flutter_51.SelectionChangedCause>(positional, 0, 'cause', 'selectAll');
        t.selectAll(cause);
        return null;
      },
      'copySelection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextSelectionDelegate>(target, 'TextSelectionDelegate');
        D4.requireMinArgs(positional, 1, 'copySelection');
        final cause = D4.getRequiredArg<$flutter_51.SelectionChangedCause>(positional, 0, 'cause', 'copySelection');
        t.copySelection(cause);
        return null;
      },
    },
    methodSignatures: {
      'userUpdateTextEditingValue': 'void userUpdateTextEditingValue(TextEditingValue value, SelectionChangedCause cause)',
      'hideToolbar': 'void hideToolbar([bool hideHandles = true])',
      'bringIntoView': 'void bringIntoView(InvalidType position)',
      'cutSelection': 'void cutSelection(SelectionChangedCause cause)',
      'pasteText': 'Future<void> pasteText(SelectionChangedCause cause)',
      'selectAll': 'void selectAll(SelectionChangedCause cause)',
      'copySelection': 'void copySelection(SelectionChangedCause cause)',
    },
    getterSignatures: {
      'textEditingValue': 'TextEditingValue get textEditingValue',
      'cutEnabled': 'bool get cutEnabled',
      'copyEnabled': 'bool get copyEnabled',
      'pasteEnabled': 'bool get pasteEnabled',
      'selectAllEnabled': 'bool get selectAllEnabled',
      'lookUpEnabled': 'bool get lookUpEnabled',
      'searchWebEnabled': 'bool get searchWebEnabled',
      'shareEnabled': 'bool get shareEnabled',
      'liveTextInputEnabled': 'bool get liveTextInputEnabled',
    },
  );
}

// =============================================================================
// TextInputClient Bridge
// =============================================================================

BridgedClass _createTextInputClientBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInputClient,
    name: 'TextInputClient',
    isAssignable: (v) => v is $flutter_51.TextInputClient,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'currentTextEditingValue': (visitor, target) => D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient').currentTextEditingValue,
      'currentAutofillScope': (visitor, target) => D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient').currentAutofillScope,
    },
    methods: {
      'updateEditingValue': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 1, 'updateEditingValue');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'updateEditingValue');
        t.updateEditingValue(value);
        return null;
      },
      'performAction': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 1, 'performAction');
        final action = D4.getRequiredArg<$flutter_51.TextInputAction>(positional, 0, 'action', 'performAction');
        t.performAction(action);
        return null;
      },
      'insertContent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 1, 'insertContent');
        final content = D4.getRequiredArg<$flutter_25.KeyboardInsertedContent>(positional, 0, 'content', 'insertContent');
        t.insertContent(content);
        return null;
      },
      'performPrivateCommand': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 2, 'performPrivateCommand');
        final action = D4.getRequiredArg<String>(positional, 0, 'action', 'performPrivateCommand');
        if (positional.length <= 1) {
          throw ArgumentError('performPrivateCommand: Missing required argument "data" at position 1');
        }
        final data = D4.coerceMap<String, dynamic>(positional[1], 'data');
        t.performPrivateCommand(action, data);
        return null;
      },
      'updateFloatingCursor': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 1, 'updateFloatingCursor');
        final point = D4.getRequiredArg<$flutter_51.RawFloatingCursorPoint>(positional, 0, 'point', 'updateFloatingCursor');
        t.updateFloatingCursor(point);
        return null;
      },
      'showAutocorrectionPromptRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 2, 'showAutocorrectionPromptRect');
        final start = D4.getRequiredArg<int>(positional, 0, 'start', 'showAutocorrectionPromptRect');
        final end = D4.getRequiredArg<int>(positional, 1, 'end', 'showAutocorrectionPromptRect');
        t.showAutocorrectionPromptRect(start, end);
        return null;
      },
      'onFocusReceived': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        return t.onFocusReceived();
      },
      'connectionClosed': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        t.connectionClosed();
        return null;
      },
      'didChangeInputControl': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 2, 'didChangeInputControl');
        final oldControl = D4.getRequiredArg<$flutter_51.TextInputControl?>(positional, 0, 'oldControl', 'didChangeInputControl');
        final newControl = D4.getRequiredArg<$flutter_51.TextInputControl?>(positional, 1, 'newControl', 'didChangeInputControl');
        t.didChangeInputControl(oldControl, newControl);
        return null;
      },
      'showToolbar': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        t.showToolbar();
        return null;
      },
      'insertTextPlaceholder': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 1, 'insertTextPlaceholder');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'insertTextPlaceholder');
        t.insertTextPlaceholder(size);
        return null;
      },
      'removeTextPlaceholder': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        t.removeTextPlaceholder();
        return null;
      },
      'performSelector': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputClient>(target, 'TextInputClient');
        D4.requireMinArgs(positional, 1, 'performSelector');
        final selectorName = D4.getRequiredArg<String>(positional, 0, 'selectorName', 'performSelector');
        t.performSelector(selectorName);
        return null;
      },
    },
    methodSignatures: {
      'updateEditingValue': 'void updateEditingValue(TextEditingValue value)',
      'performAction': 'void performAction(TextInputAction action)',
      'insertContent': 'void insertContent(KeyboardInsertedContent content)',
      'performPrivateCommand': 'void performPrivateCommand(String action, Map<String, dynamic> data)',
      'updateFloatingCursor': 'void updateFloatingCursor(RawFloatingCursorPoint point)',
      'showAutocorrectionPromptRect': 'void showAutocorrectionPromptRect(int start, int end)',
      'onFocusReceived': 'bool onFocusReceived()',
      'connectionClosed': 'void connectionClosed()',
      'didChangeInputControl': 'void didChangeInputControl(TextInputControl? oldControl, TextInputControl? newControl)',
      'showToolbar': 'void showToolbar()',
      'insertTextPlaceholder': 'void insertTextPlaceholder(InvalidType size)',
      'removeTextPlaceholder': 'void removeTextPlaceholder()',
      'performSelector': 'void performSelector(String selectorName)',
    },
    getterSignatures: {
      'currentTextEditingValue': 'TextEditingValue? get currentTextEditingValue',
      'currentAutofillScope': 'AutofillScope? get currentAutofillScope',
    },
  );
}

// =============================================================================
// DeltaTextInputClient Bridge
// =============================================================================

BridgedClass _createDeltaTextInputClientBridge() {
  return BridgedClass(
    nativeType: $flutter_51.DeltaTextInputClient,
    name: 'DeltaTextInputClient',
    isAssignable: (v) => v is $flutter_51.DeltaTextInputClient,
    hierarchyDepth: 1,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'currentTextEditingValue': (visitor, target) => D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient').currentTextEditingValue,
      'currentAutofillScope': (visitor, target) => D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient').currentAutofillScope,
    },
    methods: {
      'updateEditingValueWithDeltas': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'updateEditingValueWithDeltas');
        if (positional.isEmpty) {
          throw ArgumentError('updateEditingValueWithDeltas: Missing required argument "textEditingDeltas" at position 0');
        }
        final textEditingDeltas = D4.coerceList<$flutter_49.TextEditingDelta>(positional[0], 'textEditingDeltas');
        t.updateEditingValueWithDeltas(textEditingDeltas);
        return null;
      },
      'updateEditingValue': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'updateEditingValue');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'updateEditingValue');
        t.updateEditingValue(value);
        return null;
      },
      'performAction': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'performAction');
        final action = D4.getRequiredArg<$flutter_51.TextInputAction>(positional, 0, 'action', 'performAction');
        t.performAction(action);
        return null;
      },
      'insertContent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'insertContent');
        final content = D4.getRequiredArg<$flutter_25.KeyboardInsertedContent>(positional, 0, 'content', 'insertContent');
        t.insertContent(content);
        return null;
      },
      'performPrivateCommand': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 2, 'performPrivateCommand');
        final action = D4.getRequiredArg<String>(positional, 0, 'action', 'performPrivateCommand');
        if (positional.length <= 1) {
          throw ArgumentError('performPrivateCommand: Missing required argument "data" at position 1');
        }
        final data = D4.coerceMap<String, dynamic>(positional[1], 'data');
        t.performPrivateCommand(action, data);
        return null;
      },
      'updateFloatingCursor': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'updateFloatingCursor');
        final point = D4.getRequiredArg<$flutter_51.RawFloatingCursorPoint>(positional, 0, 'point', 'updateFloatingCursor');
        t.updateFloatingCursor(point);
        return null;
      },
      'showAutocorrectionPromptRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 2, 'showAutocorrectionPromptRect');
        final start = D4.getRequiredArg<int>(positional, 0, 'start', 'showAutocorrectionPromptRect');
        final end = D4.getRequiredArg<int>(positional, 1, 'end', 'showAutocorrectionPromptRect');
        t.showAutocorrectionPromptRect(start, end);
        return null;
      },
      'onFocusReceived': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        return t.onFocusReceived();
      },
      'connectionClosed': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        t.connectionClosed();
        return null;
      },
      'didChangeInputControl': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 2, 'didChangeInputControl');
        final oldControl = D4.getRequiredArg<$flutter_51.TextInputControl?>(positional, 0, 'oldControl', 'didChangeInputControl');
        final newControl = D4.getRequiredArg<$flutter_51.TextInputControl?>(positional, 1, 'newControl', 'didChangeInputControl');
        t.didChangeInputControl(oldControl, newControl);
        return null;
      },
      'showToolbar': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        t.showToolbar();
        return null;
      },
      'insertTextPlaceholder': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'insertTextPlaceholder');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'insertTextPlaceholder');
        t.insertTextPlaceholder(size);
        return null;
      },
      'removeTextPlaceholder': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        t.removeTextPlaceholder();
        return null;
      },
      'performSelector': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.DeltaTextInputClient>(target, 'DeltaTextInputClient');
        D4.requireMinArgs(positional, 1, 'performSelector');
        final selectorName = D4.getRequiredArg<String>(positional, 0, 'selectorName', 'performSelector');
        t.performSelector(selectorName);
        return null;
      },
    },
    methodSignatures: {
      'updateEditingValueWithDeltas': 'void updateEditingValueWithDeltas(List<TextEditingDelta> textEditingDeltas)',
      'updateEditingValue': 'void updateEditingValue(TextEditingValue value)',
      'performAction': 'void performAction(TextInputAction action)',
      'insertContent': 'void insertContent(KeyboardInsertedContent content)',
      'performPrivateCommand': 'void performPrivateCommand(String action, Map<String, dynamic> data)',
      'updateFloatingCursor': 'void updateFloatingCursor(RawFloatingCursorPoint point)',
      'showAutocorrectionPromptRect': 'void showAutocorrectionPromptRect(int start, int end)',
      'onFocusReceived': 'bool onFocusReceived()',
      'connectionClosed': 'void connectionClosed()',
      'didChangeInputControl': 'void didChangeInputControl(TextInputControl? oldControl, TextInputControl? newControl)',
      'showToolbar': 'void showToolbar()',
      'insertTextPlaceholder': 'void insertTextPlaceholder(InvalidType size)',
      'removeTextPlaceholder': 'void removeTextPlaceholder()',
      'performSelector': 'void performSelector(String selectorName)',
    },
    getterSignatures: {
      'currentTextEditingValue': 'TextEditingValue? get currentTextEditingValue',
      'currentAutofillScope': 'AutofillScope? get currentAutofillScope',
    },
  );
}

// =============================================================================
// TextInputControl Bridge
// =============================================================================

BridgedClass _createTextInputControlBridge() {
  return BridgedClass(
    nativeType: $flutter_51.TextInputControl,
    name: 'TextInputControl',
    isAssignable: (v) => v is $flutter_51.TextInputControl,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'attach': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 2, 'attach');
        final client = D4.getRequiredArg<$flutter_51.TextInputClient>(positional, 0, 'client', 'attach');
        final configuration = D4.getRequiredArg<$flutter_51.TextInputConfiguration>(positional, 1, 'configuration', 'attach');
        t.attach(client, configuration);
        return null;
      },
      'detach': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'detach');
        final client = D4.getRequiredArg<$flutter_51.TextInputClient>(positional, 0, 'client', 'detach');
        t.detach(client);
        return null;
      },
      'show': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        t.show();
        return null;
      },
      'hide': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        t.hide();
        return null;
      },
      'updateConfig': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'updateConfig');
        final configuration = D4.getRequiredArg<$flutter_51.TextInputConfiguration>(positional, 0, 'configuration', 'updateConfig');
        t.updateConfig(configuration);
        return null;
      },
      'setEditingState': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'setEditingState');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'setEditingState');
        t.setEditingState(value);
        return null;
      },
      'setEditableSizeAndTransform': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 2, 'setEditableSizeAndTransform');
        final editableBoxSize = D4.getRequiredArg<dynamic>(positional, 0, 'editableBoxSize', 'setEditableSizeAndTransform');
        final transform = D4.getRequiredArg<$vector_math_1.Matrix4>(positional, 1, 'transform', 'setEditableSizeAndTransform');
        t.setEditableSizeAndTransform(editableBoxSize, transform);
        return null;
      },
      'setComposingRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'setComposingRect');
        final rect = D4.getRequiredArg<dynamic>(positional, 0, 'rect', 'setComposingRect');
        t.setComposingRect(rect);
        return null;
      },
      'setCaretRect': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'setCaretRect');
        final rect = D4.getRequiredArg<dynamic>(positional, 0, 'rect', 'setCaretRect');
        t.setCaretRect(rect);
        return null;
      },
      'setSelectionRects': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'setSelectionRects');
        if (positional.isEmpty) {
          throw ArgumentError('setSelectionRects: Missing required argument "selectionRects" at position 0');
        }
        final selectionRects = D4.coerceList<$flutter_51.SelectionRect>(positional[0], 'selectionRects');
        t.setSelectionRects(selectionRects);
        return null;
      },
      'setStyle': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        final fontFamily = D4.getRequiredNamedArg<String?>(named, 'fontFamily', 'setStyle');
        final fontSize = D4.getRequiredNamedArg<double?>(named, 'fontSize', 'setStyle');
        final fontWeight = D4.getRequiredNamedArg<dynamic>(named, 'fontWeight', 'setStyle');
        final textDirection = D4.getRequiredNamedArg<dynamic>(named, 'textDirection', 'setStyle');
        final textAlign = D4.getRequiredNamedArg<dynamic>(named, 'textAlign', 'setStyle');
        t.setStyle(fontFamily: fontFamily, fontSize: fontSize, fontWeight: fontWeight, textDirection: textDirection, textAlign: textAlign);
        return null;
      },
      'updateStyle': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        D4.requireMinArgs(positional, 1, 'updateStyle');
        final style = D4.getRequiredArg<$flutter_51.TextInputStyle>(positional, 0, 'style', 'updateStyle');
        t.updateStyle(style);
        return null;
      },
      'requestAutofill': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        t.requestAutofill();
        return null;
      },
      'finishAutofillContext': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_51.TextInputControl>(target, 'TextInputControl');
        final shouldSave = D4.getNamedArgWithDefault<bool>(named, 'shouldSave', true);
        t.finishAutofillContext(shouldSave: shouldSave);
        return null;
      },
    },
    methodSignatures: {
      'attach': 'void attach(TextInputClient client, TextInputConfiguration configuration)',
      'detach': 'void detach(TextInputClient client)',
      'show': 'void show()',
      'hide': 'void hide()',
      'updateConfig': 'void updateConfig(TextInputConfiguration configuration)',
      'setEditingState': 'void setEditingState(TextEditingValue value)',
      'setEditableSizeAndTransform': 'void setEditableSizeAndTransform(InvalidType editableBoxSize, Matrix4 transform)',
      'setComposingRect': 'void setComposingRect(InvalidType rect)',
      'setCaretRect': 'void setCaretRect(InvalidType rect)',
      'setSelectionRects': 'void setSelectionRects(List<SelectionRect> selectionRects)',
      'setStyle': 'void setStyle({required String? fontFamily, required double? fontSize, required InvalidType fontWeight, required InvalidType textDirection, required InvalidType textAlign})',
      'updateStyle': 'void updateStyle(TextInputStyle style)',
      'requestAutofill': 'void requestAutofill()',
      'finishAutofillContext': 'void finishAutofillContext({bool shouldSave = true})',
    },
  );
}

// =============================================================================
// TextEditingDelta Bridge
// =============================================================================

BridgedClass _createTextEditingDeltaBridge() {
  return BridgedClass(
    nativeType: $flutter_49.TextEditingDelta,
    name: 'TextEditingDelta',
    isAssignable: (v) => v is $flutter_49.TextEditingDelta,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
      'fromJSON': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'TextEditingDelta');
        if (positional.isEmpty) {
          throw ArgumentError('TextEditingDelta: Missing required argument "encoded" at position 0');
        }
        final encoded = D4.coerceMap<String, dynamic>(positional[0], 'encoded');
        return $flutter_49.TextEditingDelta.fromJSON(encoded);
      },
    },
    getters: {
      'oldText': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta').oldText,
      'selection': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta').selection,
      'composing': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta').composing,
    },
    methods: {
      'apply': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta');
        D4.requireMinArgs(positional, 1, 'apply');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'apply');
        return t.apply(value);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDelta>(target, 'TextEditingDelta');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    constructorSignatures: {
      'fromJSON': 'factory TextEditingDelta.fromJSON(Map<String, dynamic> encoded)',
    },
    methodSignatures: {
      'apply': 'TextEditingValue apply(TextEditingValue value)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'oldText': 'String get oldText',
      'selection': 'TextSelection get selection',
      'composing': 'InvalidType get composing',
    },
  );
}

// =============================================================================
// TextEditingDeltaInsertion Bridge
// =============================================================================

BridgedClass _createTextEditingDeltaInsertionBridge() {
  return BridgedClass(
    nativeType: $flutter_49.TextEditingDeltaInsertion,
    name: 'TextEditingDeltaInsertion',
    isAssignable: (v) => v is $flutter_49.TextEditingDeltaInsertion,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final oldText = D4.getRequiredNamedArg<String>(named, 'oldText', 'TextEditingDeltaInsertion');
        final textInserted = D4.getRequiredNamedArg<String>(named, 'textInserted', 'TextEditingDeltaInsertion');
        final insertionOffset = D4.getRequiredNamedArg<int>(named, 'insertionOffset', 'TextEditingDeltaInsertion');
        final selection = D4.getRequiredNamedArg<$flutter_48.TextSelection>(named, 'selection', 'TextEditingDeltaInsertion');
        final composing = D4.getRequiredNamedArg<dynamic>(named, 'composing', 'TextEditingDeltaInsertion');
        return $flutter_49.TextEditingDeltaInsertion(oldText: oldText, textInserted: textInserted, insertionOffset: insertionOffset, selection: selection, composing: composing);
      },
    },
    getters: {
      'oldText': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion').oldText,
      'selection': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion').selection,
      'composing': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion').composing,
      'textInserted': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion').textInserted,
      'insertionOffset': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion').insertionOffset,
    },
    methods: {
      'apply': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion');
        D4.requireMinArgs(positional, 1, 'apply');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'apply');
        return t.apply(value);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaInsertion>(target, 'TextEditingDeltaInsertion');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    constructorSignatures: {
      '': 'const TextEditingDeltaInsertion({required String oldText, required String textInserted, required int insertionOffset, required TextSelection selection, required InvalidType composing})',
    },
    methodSignatures: {
      'apply': 'TextEditingValue apply(TextEditingValue value)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'oldText': 'String get oldText',
      'selection': 'TextSelection get selection',
      'composing': 'InvalidType get composing',
      'textInserted': 'String get textInserted',
      'insertionOffset': 'int get insertionOffset',
    },
  );
}

// =============================================================================
// TextEditingDeltaDeletion Bridge
// =============================================================================

BridgedClass _createTextEditingDeltaDeletionBridge() {
  return BridgedClass(
    nativeType: $flutter_49.TextEditingDeltaDeletion,
    name: 'TextEditingDeltaDeletion',
    isAssignable: (v) => v is $flutter_49.TextEditingDeltaDeletion,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final oldText = D4.getRequiredNamedArg<String>(named, 'oldText', 'TextEditingDeltaDeletion');
        final deletedRange = D4.getRequiredNamedArg<dynamic>(named, 'deletedRange', 'TextEditingDeltaDeletion');
        final selection = D4.getRequiredNamedArg<$flutter_48.TextSelection>(named, 'selection', 'TextEditingDeltaDeletion');
        final composing = D4.getRequiredNamedArg<dynamic>(named, 'composing', 'TextEditingDeltaDeletion');
        return $flutter_49.TextEditingDeltaDeletion(oldText: oldText, deletedRange: deletedRange, selection: selection, composing: composing);
      },
    },
    getters: {
      'oldText': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion').oldText,
      'selection': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion').selection,
      'composing': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion').composing,
      'deletedRange': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion').deletedRange,
      'textDeleted': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion').textDeleted,
    },
    methods: {
      'apply': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion');
        D4.requireMinArgs(positional, 1, 'apply');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'apply');
        return t.apply(value);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaDeletion>(target, 'TextEditingDeltaDeletion');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    constructorSignatures: {
      '': 'const TextEditingDeltaDeletion({required String oldText, required InvalidType deletedRange, required TextSelection selection, required InvalidType composing})',
    },
    methodSignatures: {
      'apply': 'TextEditingValue apply(TextEditingValue value)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'oldText': 'String get oldText',
      'selection': 'TextSelection get selection',
      'composing': 'InvalidType get composing',
      'deletedRange': 'InvalidType get deletedRange',
      'textDeleted': 'String get textDeleted',
    },
  );
}

// =============================================================================
// TextEditingDeltaReplacement Bridge
// =============================================================================

BridgedClass _createTextEditingDeltaReplacementBridge() {
  return BridgedClass(
    nativeType: $flutter_49.TextEditingDeltaReplacement,
    name: 'TextEditingDeltaReplacement',
    isAssignable: (v) => v is $flutter_49.TextEditingDeltaReplacement,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final oldText = D4.getRequiredNamedArg<String>(named, 'oldText', 'TextEditingDeltaReplacement');
        final replacementText = D4.getRequiredNamedArg<String>(named, 'replacementText', 'TextEditingDeltaReplacement');
        final replacedRange = D4.getRequiredNamedArg<dynamic>(named, 'replacedRange', 'TextEditingDeltaReplacement');
        final selection = D4.getRequiredNamedArg<$flutter_48.TextSelection>(named, 'selection', 'TextEditingDeltaReplacement');
        final composing = D4.getRequiredNamedArg<dynamic>(named, 'composing', 'TextEditingDeltaReplacement');
        return $flutter_49.TextEditingDeltaReplacement(oldText: oldText, replacementText: replacementText, replacedRange: replacedRange, selection: selection, composing: composing);
      },
    },
    getters: {
      'oldText': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement').oldText,
      'selection': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement').selection,
      'composing': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement').composing,
      'replacementText': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement').replacementText,
      'replacedRange': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement').replacedRange,
      'textReplaced': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement').textReplaced,
    },
    methods: {
      'apply': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement');
        D4.requireMinArgs(positional, 1, 'apply');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'apply');
        return t.apply(value);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaReplacement>(target, 'TextEditingDeltaReplacement');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    constructorSignatures: {
      '': 'const TextEditingDeltaReplacement({required String oldText, required String replacementText, required InvalidType replacedRange, required TextSelection selection, required InvalidType composing})',
    },
    methodSignatures: {
      'apply': 'TextEditingValue apply(TextEditingValue value)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'oldText': 'String get oldText',
      'selection': 'TextSelection get selection',
      'composing': 'InvalidType get composing',
      'replacementText': 'String get replacementText',
      'replacedRange': 'InvalidType get replacedRange',
      'textReplaced': 'String get textReplaced',
    },
  );
}

// =============================================================================
// TextEditingDeltaNonTextUpdate Bridge
// =============================================================================

BridgedClass _createTextEditingDeltaNonTextUpdateBridge() {
  return BridgedClass(
    nativeType: $flutter_49.TextEditingDeltaNonTextUpdate,
    name: 'TextEditingDeltaNonTextUpdate',
    isAssignable: (v) => v is $flutter_49.TextEditingDeltaNonTextUpdate,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final oldText = D4.getRequiredNamedArg<String>(named, 'oldText', 'TextEditingDeltaNonTextUpdate');
        final selection = D4.getRequiredNamedArg<$flutter_48.TextSelection>(named, 'selection', 'TextEditingDeltaNonTextUpdate');
        final composing = D4.getRequiredNamedArg<dynamic>(named, 'composing', 'TextEditingDeltaNonTextUpdate');
        return $flutter_49.TextEditingDeltaNonTextUpdate(oldText: oldText, selection: selection, composing: composing);
      },
    },
    getters: {
      'oldText': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate').oldText,
      'selection': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate').selection,
      'composing': (visitor, target) => D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate').composing,
    },
    methods: {
      'apply': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate');
        D4.requireMinArgs(positional, 1, 'apply');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'apply');
        return t.apply(value);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_49.TextEditingDeltaNonTextUpdate>(target, 'TextEditingDeltaNonTextUpdate');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    constructorSignatures: {
      '': 'const TextEditingDeltaNonTextUpdate({required String oldText, required TextSelection selection, required InvalidType composing})',
    },
    methodSignatures: {
      'apply': 'TextEditingValue apply(TextEditingValue value)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'oldText': 'String get oldText',
      'selection': 'TextSelection get selection',
      'composing': 'InvalidType get composing',
    },
  );
}

// =============================================================================
// BinaryMessenger Bridge
// =============================================================================

BridgedClass _createBinaryMessengerBridge() {
  return BridgedClass(
    nativeType: $flutter_14.BinaryMessenger,
    name: 'BinaryMessenger',
    isAssignable: (v) => v is $flutter_14.BinaryMessenger,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'handlePlatformMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_14.BinaryMessenger>(target, 'BinaryMessenger');
        D4.requireMinArgs(positional, 3, 'handlePlatformMessage');
        final channel = D4.getRequiredArg<String>(positional, 0, 'channel', 'handlePlatformMessage');
        final data = D4.getRequiredArg<ByteData?>(positional, 1, 'data', 'handlePlatformMessage');
        final callback = D4.getRequiredArg<dynamic>(positional, 2, 'callback', 'handlePlatformMessage');
        return t.handlePlatformMessage(channel, data, callback);
      },
      'send': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_14.BinaryMessenger>(target, 'BinaryMessenger');
        D4.requireMinArgs(positional, 2, 'send');
        final channel = D4.getRequiredArg<String>(positional, 0, 'channel', 'send');
        final message = D4.getRequiredArg<ByteData?>(positional, 1, 'message', 'send');
        return t.send(channel, message);
      },
      'setMessageHandler': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_14.BinaryMessenger>(target, 'BinaryMessenger');
        D4.requireMinArgs(positional, 2, 'setMessageHandler');
        final channel = D4.getRequiredArg<String>(positional, 0, 'channel', 'setMessageHandler');
        if (positional.length <= 1) {
          throw ArgumentError('setMessageHandler: Missing required argument "handler" at position 1');
        }
        final handlerRaw = positional[1];
        t.setMessageHandler(channel, handlerRaw == null ? null : ((ByteData? p0) { final r = D4.callInterpreterCallback(visitor!, handlerRaw, [p0]); return r == null ? null : Future.value(r).then((v) => v as ByteData?); }) as Future<ByteData?>? Function(ByteData?));
        return null;
      },
    },
    methodSignatures: {
      'handlePlatformMessage': 'Future<void> handlePlatformMessage(String channel, ByteData? data, InvalidType callback)',
      'send': 'Future<ByteData?>? send(String channel, ByteData? message)',
      'setMessageHandler': 'void setMessageHandler(String channel, MessageHandler? handler)',
    },
  );
}

// =============================================================================
// KeyboardKey Bridge
// =============================================================================

BridgedClass _createKeyboardKeyBridge() {
  return BridgedClass(
    nativeType: $flutter_26.KeyboardKey,
    name: 'KeyboardKey',
    isAssignable: (v) => v is $flutter_26.KeyboardKey,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.KeyboardKey>(target, 'KeyboardKey');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.KeyboardKey>(target, 'KeyboardKey');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.KeyboardKey>(target, 'KeyboardKey');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.KeyboardKey>(target, 'KeyboardKey');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    methodSignatures: {
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
  );
}

// =============================================================================
// LogicalKeyboardKey Bridge
// =============================================================================

BridgedClass _createLogicalKeyboardKeyBridge() {
  return BridgedClass(
    nativeType: $flutter_26.LogicalKeyboardKey,
    name: 'LogicalKeyboardKey',
    isAssignable: (v) => v is $flutter_26.LogicalKeyboardKey,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'LogicalKeyboardKey');
        final keyId = D4.getRequiredArg<int>(positional, 0, 'keyId', 'LogicalKeyboardKey');
        return $flutter_26.LogicalKeyboardKey(keyId);
      },
    },
    getters: {
      'keyId': (visitor, target) => D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey').keyId,
      'keyLabel': (visitor, target) => D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey').keyLabel,
      'debugName': (visitor, target) => D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey').debugName,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey').hashCode,
      'isAutogenerated': (visitor, target) => D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey').isAutogenerated,
      'synonyms': (visitor, target) => D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey').synonyms,
    },
    methods: {
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.LogicalKeyboardKey>(target, 'LogicalKeyboardKey');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    staticGetters: {
      'valueMask': (visitor) => $flutter_26.LogicalKeyboardKey.valueMask,
      'planeMask': (visitor) => $flutter_26.LogicalKeyboardKey.planeMask,
      'unicodePlane': (visitor) => $flutter_26.LogicalKeyboardKey.unicodePlane,
      'unprintablePlane': (visitor) => $flutter_26.LogicalKeyboardKey.unprintablePlane,
      'flutterPlane': (visitor) => $flutter_26.LogicalKeyboardKey.flutterPlane,
      'startOfPlatformPlanes': (visitor) => $flutter_26.LogicalKeyboardKey.startOfPlatformPlanes,
      'androidPlane': (visitor) => $flutter_26.LogicalKeyboardKey.androidPlane,
      'fuchsiaPlane': (visitor) => $flutter_26.LogicalKeyboardKey.fuchsiaPlane,
      'iosPlane': (visitor) => $flutter_26.LogicalKeyboardKey.iosPlane,
      'macosPlane': (visitor) => $flutter_26.LogicalKeyboardKey.macosPlane,
      'gtkPlane': (visitor) => $flutter_26.LogicalKeyboardKey.gtkPlane,
      'windowsPlane': (visitor) => $flutter_26.LogicalKeyboardKey.windowsPlane,
      'webPlane': (visitor) => $flutter_26.LogicalKeyboardKey.webPlane,
      'glfwPlane': (visitor) => $flutter_26.LogicalKeyboardKey.glfwPlane,
      'space': (visitor) => $flutter_26.LogicalKeyboardKey.space,
      'exclamation': (visitor) => $flutter_26.LogicalKeyboardKey.exclamation,
      'quote': (visitor) => $flutter_26.LogicalKeyboardKey.quote,
      'numberSign': (visitor) => $flutter_26.LogicalKeyboardKey.numberSign,
      'dollar': (visitor) => $flutter_26.LogicalKeyboardKey.dollar,
      'percent': (visitor) => $flutter_26.LogicalKeyboardKey.percent,
      'ampersand': (visitor) => $flutter_26.LogicalKeyboardKey.ampersand,
      'quoteSingle': (visitor) => $flutter_26.LogicalKeyboardKey.quoteSingle,
      'parenthesisLeft': (visitor) => $flutter_26.LogicalKeyboardKey.parenthesisLeft,
      'parenthesisRight': (visitor) => $flutter_26.LogicalKeyboardKey.parenthesisRight,
      'asterisk': (visitor) => $flutter_26.LogicalKeyboardKey.asterisk,
      'add': (visitor) => $flutter_26.LogicalKeyboardKey.add,
      'comma': (visitor) => $flutter_26.LogicalKeyboardKey.comma,
      'minus': (visitor) => $flutter_26.LogicalKeyboardKey.minus,
      'period': (visitor) => $flutter_26.LogicalKeyboardKey.period,
      'slash': (visitor) => $flutter_26.LogicalKeyboardKey.slash,
      'digit0': (visitor) => $flutter_26.LogicalKeyboardKey.digit0,
      'digit1': (visitor) => $flutter_26.LogicalKeyboardKey.digit1,
      'digit2': (visitor) => $flutter_26.LogicalKeyboardKey.digit2,
      'digit3': (visitor) => $flutter_26.LogicalKeyboardKey.digit3,
      'digit4': (visitor) => $flutter_26.LogicalKeyboardKey.digit4,
      'digit5': (visitor) => $flutter_26.LogicalKeyboardKey.digit5,
      'digit6': (visitor) => $flutter_26.LogicalKeyboardKey.digit6,
      'digit7': (visitor) => $flutter_26.LogicalKeyboardKey.digit7,
      'digit8': (visitor) => $flutter_26.LogicalKeyboardKey.digit8,
      'digit9': (visitor) => $flutter_26.LogicalKeyboardKey.digit9,
      'colon': (visitor) => $flutter_26.LogicalKeyboardKey.colon,
      'semicolon': (visitor) => $flutter_26.LogicalKeyboardKey.semicolon,
      'less': (visitor) => $flutter_26.LogicalKeyboardKey.less,
      'equal': (visitor) => $flutter_26.LogicalKeyboardKey.equal,
      'greater': (visitor) => $flutter_26.LogicalKeyboardKey.greater,
      'question': (visitor) => $flutter_26.LogicalKeyboardKey.question,
      'at': (visitor) => $flutter_26.LogicalKeyboardKey.at,
      'bracketLeft': (visitor) => $flutter_26.LogicalKeyboardKey.bracketLeft,
      'backslash': (visitor) => $flutter_26.LogicalKeyboardKey.backslash,
      'bracketRight': (visitor) => $flutter_26.LogicalKeyboardKey.bracketRight,
      'caret': (visitor) => $flutter_26.LogicalKeyboardKey.caret,
      'underscore': (visitor) => $flutter_26.LogicalKeyboardKey.underscore,
      'backquote': (visitor) => $flutter_26.LogicalKeyboardKey.backquote,
      'keyA': (visitor) => $flutter_26.LogicalKeyboardKey.keyA,
      'keyB': (visitor) => $flutter_26.LogicalKeyboardKey.keyB,
      'keyC': (visitor) => $flutter_26.LogicalKeyboardKey.keyC,
      'keyD': (visitor) => $flutter_26.LogicalKeyboardKey.keyD,
      'keyE': (visitor) => $flutter_26.LogicalKeyboardKey.keyE,
      'keyF': (visitor) => $flutter_26.LogicalKeyboardKey.keyF,
      'keyG': (visitor) => $flutter_26.LogicalKeyboardKey.keyG,
      'keyH': (visitor) => $flutter_26.LogicalKeyboardKey.keyH,
      'keyI': (visitor) => $flutter_26.LogicalKeyboardKey.keyI,
      'keyJ': (visitor) => $flutter_26.LogicalKeyboardKey.keyJ,
      'keyK': (visitor) => $flutter_26.LogicalKeyboardKey.keyK,
      'keyL': (visitor) => $flutter_26.LogicalKeyboardKey.keyL,
      'keyM': (visitor) => $flutter_26.LogicalKeyboardKey.keyM,
      'keyN': (visitor) => $flutter_26.LogicalKeyboardKey.keyN,
      'keyO': (visitor) => $flutter_26.LogicalKeyboardKey.keyO,
      'keyP': (visitor) => $flutter_26.LogicalKeyboardKey.keyP,
      'keyQ': (visitor) => $flutter_26.LogicalKeyboardKey.keyQ,
      'keyR': (visitor) => $flutter_26.LogicalKeyboardKey.keyR,
      'keyS': (visitor) => $flutter_26.LogicalKeyboardKey.keyS,
      'keyT': (visitor) => $flutter_26.LogicalKeyboardKey.keyT,
      'keyU': (visitor) => $flutter_26.LogicalKeyboardKey.keyU,
      'keyV': (visitor) => $flutter_26.LogicalKeyboardKey.keyV,
      'keyW': (visitor) => $flutter_26.LogicalKeyboardKey.keyW,
      'keyX': (visitor) => $flutter_26.LogicalKeyboardKey.keyX,
      'keyY': (visitor) => $flutter_26.LogicalKeyboardKey.keyY,
      'keyZ': (visitor) => $flutter_26.LogicalKeyboardKey.keyZ,
      'braceLeft': (visitor) => $flutter_26.LogicalKeyboardKey.braceLeft,
      'bar': (visitor) => $flutter_26.LogicalKeyboardKey.bar,
      'braceRight': (visitor) => $flutter_26.LogicalKeyboardKey.braceRight,
      'tilde': (visitor) => $flutter_26.LogicalKeyboardKey.tilde,
      'unidentified': (visitor) => $flutter_26.LogicalKeyboardKey.unidentified,
      'backspace': (visitor) => $flutter_26.LogicalKeyboardKey.backspace,
      'tab': (visitor) => $flutter_26.LogicalKeyboardKey.tab,
      'enter': (visitor) => $flutter_26.LogicalKeyboardKey.enter,
      'escape': (visitor) => $flutter_26.LogicalKeyboardKey.escape,
      'delete': (visitor) => $flutter_26.LogicalKeyboardKey.delete,
      'accel': (visitor) => $flutter_26.LogicalKeyboardKey.accel,
      'altGraph': (visitor) => $flutter_26.LogicalKeyboardKey.altGraph,
      'capsLock': (visitor) => $flutter_26.LogicalKeyboardKey.capsLock,
      'fn': (visitor) => $flutter_26.LogicalKeyboardKey.fn,
      'fnLock': (visitor) => $flutter_26.LogicalKeyboardKey.fnLock,
      'hyper': (visitor) => $flutter_26.LogicalKeyboardKey.hyper,
      'numLock': (visitor) => $flutter_26.LogicalKeyboardKey.numLock,
      'scrollLock': (visitor) => $flutter_26.LogicalKeyboardKey.scrollLock,
      'superKey': (visitor) => $flutter_26.LogicalKeyboardKey.superKey,
      'symbol': (visitor) => $flutter_26.LogicalKeyboardKey.symbol,
      'symbolLock': (visitor) => $flutter_26.LogicalKeyboardKey.symbolLock,
      'shiftLevel5': (visitor) => $flutter_26.LogicalKeyboardKey.shiftLevel5,
      'arrowDown': (visitor) => $flutter_26.LogicalKeyboardKey.arrowDown,
      'arrowLeft': (visitor) => $flutter_26.LogicalKeyboardKey.arrowLeft,
      'arrowRight': (visitor) => $flutter_26.LogicalKeyboardKey.arrowRight,
      'arrowUp': (visitor) => $flutter_26.LogicalKeyboardKey.arrowUp,
      'end': (visitor) => $flutter_26.LogicalKeyboardKey.end,
      'home': (visitor) => $flutter_26.LogicalKeyboardKey.home,
      'pageDown': (visitor) => $flutter_26.LogicalKeyboardKey.pageDown,
      'pageUp': (visitor) => $flutter_26.LogicalKeyboardKey.pageUp,
      'clear': (visitor) => $flutter_26.LogicalKeyboardKey.clear,
      'copy': (visitor) => $flutter_26.LogicalKeyboardKey.copy,
      'crSel': (visitor) => $flutter_26.LogicalKeyboardKey.crSel,
      'cut': (visitor) => $flutter_26.LogicalKeyboardKey.cut,
      'eraseEof': (visitor) => $flutter_26.LogicalKeyboardKey.eraseEof,
      'exSel': (visitor) => $flutter_26.LogicalKeyboardKey.exSel,
      'insert': (visitor) => $flutter_26.LogicalKeyboardKey.insert,
      'paste': (visitor) => $flutter_26.LogicalKeyboardKey.paste,
      'redo': (visitor) => $flutter_26.LogicalKeyboardKey.redo,
      'undo': (visitor) => $flutter_26.LogicalKeyboardKey.undo,
      'accept': (visitor) => $flutter_26.LogicalKeyboardKey.accept,
      'again': (visitor) => $flutter_26.LogicalKeyboardKey.again,
      'attn': (visitor) => $flutter_26.LogicalKeyboardKey.attn,
      'cancel': (visitor) => $flutter_26.LogicalKeyboardKey.cancel,
      'contextMenu': (visitor) => $flutter_26.LogicalKeyboardKey.contextMenu,
      'execute': (visitor) => $flutter_26.LogicalKeyboardKey.execute,
      'find': (visitor) => $flutter_26.LogicalKeyboardKey.find,
      'help': (visitor) => $flutter_26.LogicalKeyboardKey.help,
      'pause': (visitor) => $flutter_26.LogicalKeyboardKey.pause,
      'play': (visitor) => $flutter_26.LogicalKeyboardKey.play,
      'props': (visitor) => $flutter_26.LogicalKeyboardKey.props,
      'select': (visitor) => $flutter_26.LogicalKeyboardKey.select,
      'zoomIn': (visitor) => $flutter_26.LogicalKeyboardKey.zoomIn,
      'zoomOut': (visitor) => $flutter_26.LogicalKeyboardKey.zoomOut,
      'brightnessDown': (visitor) => $flutter_26.LogicalKeyboardKey.brightnessDown,
      'brightnessUp': (visitor) => $flutter_26.LogicalKeyboardKey.brightnessUp,
      'camera': (visitor) => $flutter_26.LogicalKeyboardKey.camera,
      'eject': (visitor) => $flutter_26.LogicalKeyboardKey.eject,
      'logOff': (visitor) => $flutter_26.LogicalKeyboardKey.logOff,
      'power': (visitor) => $flutter_26.LogicalKeyboardKey.power,
      'powerOff': (visitor) => $flutter_26.LogicalKeyboardKey.powerOff,
      'printScreen': (visitor) => $flutter_26.LogicalKeyboardKey.printScreen,
      'hibernate': (visitor) => $flutter_26.LogicalKeyboardKey.hibernate,
      'standby': (visitor) => $flutter_26.LogicalKeyboardKey.standby,
      'wakeUp': (visitor) => $flutter_26.LogicalKeyboardKey.wakeUp,
      'allCandidates': (visitor) => $flutter_26.LogicalKeyboardKey.allCandidates,
      'alphanumeric': (visitor) => $flutter_26.LogicalKeyboardKey.alphanumeric,
      'codeInput': (visitor) => $flutter_26.LogicalKeyboardKey.codeInput,
      'compose': (visitor) => $flutter_26.LogicalKeyboardKey.compose,
      'convert': (visitor) => $flutter_26.LogicalKeyboardKey.convert,
      'finalMode': (visitor) => $flutter_26.LogicalKeyboardKey.finalMode,
      'groupFirst': (visitor) => $flutter_26.LogicalKeyboardKey.groupFirst,
      'groupLast': (visitor) => $flutter_26.LogicalKeyboardKey.groupLast,
      'groupNext': (visitor) => $flutter_26.LogicalKeyboardKey.groupNext,
      'groupPrevious': (visitor) => $flutter_26.LogicalKeyboardKey.groupPrevious,
      'modeChange': (visitor) => $flutter_26.LogicalKeyboardKey.modeChange,
      'nextCandidate': (visitor) => $flutter_26.LogicalKeyboardKey.nextCandidate,
      'nonConvert': (visitor) => $flutter_26.LogicalKeyboardKey.nonConvert,
      'previousCandidate': (visitor) => $flutter_26.LogicalKeyboardKey.previousCandidate,
      'process': (visitor) => $flutter_26.LogicalKeyboardKey.process,
      'singleCandidate': (visitor) => $flutter_26.LogicalKeyboardKey.singleCandidate,
      'hangulMode': (visitor) => $flutter_26.LogicalKeyboardKey.hangulMode,
      'hanjaMode': (visitor) => $flutter_26.LogicalKeyboardKey.hanjaMode,
      'junjaMode': (visitor) => $flutter_26.LogicalKeyboardKey.junjaMode,
      'eisu': (visitor) => $flutter_26.LogicalKeyboardKey.eisu,
      'hankaku': (visitor) => $flutter_26.LogicalKeyboardKey.hankaku,
      'hiragana': (visitor) => $flutter_26.LogicalKeyboardKey.hiragana,
      'hiraganaKatakana': (visitor) => $flutter_26.LogicalKeyboardKey.hiraganaKatakana,
      'kanaMode': (visitor) => $flutter_26.LogicalKeyboardKey.kanaMode,
      'kanjiMode': (visitor) => $flutter_26.LogicalKeyboardKey.kanjiMode,
      'katakana': (visitor) => $flutter_26.LogicalKeyboardKey.katakana,
      'romaji': (visitor) => $flutter_26.LogicalKeyboardKey.romaji,
      'zenkaku': (visitor) => $flutter_26.LogicalKeyboardKey.zenkaku,
      'zenkakuHankaku': (visitor) => $flutter_26.LogicalKeyboardKey.zenkakuHankaku,
      'f1': (visitor) => $flutter_26.LogicalKeyboardKey.f1,
      'f2': (visitor) => $flutter_26.LogicalKeyboardKey.f2,
      'f3': (visitor) => $flutter_26.LogicalKeyboardKey.f3,
      'f4': (visitor) => $flutter_26.LogicalKeyboardKey.f4,
      'f5': (visitor) => $flutter_26.LogicalKeyboardKey.f5,
      'f6': (visitor) => $flutter_26.LogicalKeyboardKey.f6,
      'f7': (visitor) => $flutter_26.LogicalKeyboardKey.f7,
      'f8': (visitor) => $flutter_26.LogicalKeyboardKey.f8,
      'f9': (visitor) => $flutter_26.LogicalKeyboardKey.f9,
      'f10': (visitor) => $flutter_26.LogicalKeyboardKey.f10,
      'f11': (visitor) => $flutter_26.LogicalKeyboardKey.f11,
      'f12': (visitor) => $flutter_26.LogicalKeyboardKey.f12,
      'f13': (visitor) => $flutter_26.LogicalKeyboardKey.f13,
      'f14': (visitor) => $flutter_26.LogicalKeyboardKey.f14,
      'f15': (visitor) => $flutter_26.LogicalKeyboardKey.f15,
      'f16': (visitor) => $flutter_26.LogicalKeyboardKey.f16,
      'f17': (visitor) => $flutter_26.LogicalKeyboardKey.f17,
      'f18': (visitor) => $flutter_26.LogicalKeyboardKey.f18,
      'f19': (visitor) => $flutter_26.LogicalKeyboardKey.f19,
      'f20': (visitor) => $flutter_26.LogicalKeyboardKey.f20,
      'f21': (visitor) => $flutter_26.LogicalKeyboardKey.f21,
      'f22': (visitor) => $flutter_26.LogicalKeyboardKey.f22,
      'f23': (visitor) => $flutter_26.LogicalKeyboardKey.f23,
      'f24': (visitor) => $flutter_26.LogicalKeyboardKey.f24,
      'soft1': (visitor) => $flutter_26.LogicalKeyboardKey.soft1,
      'soft2': (visitor) => $flutter_26.LogicalKeyboardKey.soft2,
      'soft3': (visitor) => $flutter_26.LogicalKeyboardKey.soft3,
      'soft4': (visitor) => $flutter_26.LogicalKeyboardKey.soft4,
      'soft5': (visitor) => $flutter_26.LogicalKeyboardKey.soft5,
      'soft6': (visitor) => $flutter_26.LogicalKeyboardKey.soft6,
      'soft7': (visitor) => $flutter_26.LogicalKeyboardKey.soft7,
      'soft8': (visitor) => $flutter_26.LogicalKeyboardKey.soft8,
      'close': (visitor) => $flutter_26.LogicalKeyboardKey.close,
      'mailForward': (visitor) => $flutter_26.LogicalKeyboardKey.mailForward,
      'mailReply': (visitor) => $flutter_26.LogicalKeyboardKey.mailReply,
      'mailSend': (visitor) => $flutter_26.LogicalKeyboardKey.mailSend,
      'mediaPlayPause': (visitor) => $flutter_26.LogicalKeyboardKey.mediaPlayPause,
      'mediaStop': (visitor) => $flutter_26.LogicalKeyboardKey.mediaStop,
      'mediaTrackNext': (visitor) => $flutter_26.LogicalKeyboardKey.mediaTrackNext,
      'mediaTrackPrevious': (visitor) => $flutter_26.LogicalKeyboardKey.mediaTrackPrevious,
      'newKey': (visitor) => $flutter_26.LogicalKeyboardKey.newKey,
      'open': (visitor) => $flutter_26.LogicalKeyboardKey.open,
      'print': (visitor) => $flutter_26.LogicalKeyboardKey.print,
      'save': (visitor) => $flutter_26.LogicalKeyboardKey.save,
      'spellCheck': (visitor) => $flutter_26.LogicalKeyboardKey.spellCheck,
      'audioVolumeDown': (visitor) => $flutter_26.LogicalKeyboardKey.audioVolumeDown,
      'audioVolumeUp': (visitor) => $flutter_26.LogicalKeyboardKey.audioVolumeUp,
      'audioVolumeMute': (visitor) => $flutter_26.LogicalKeyboardKey.audioVolumeMute,
      'launchApplication2': (visitor) => $flutter_26.LogicalKeyboardKey.launchApplication2,
      'launchCalendar': (visitor) => $flutter_26.LogicalKeyboardKey.launchCalendar,
      'launchMail': (visitor) => $flutter_26.LogicalKeyboardKey.launchMail,
      'launchMediaPlayer': (visitor) => $flutter_26.LogicalKeyboardKey.launchMediaPlayer,
      'launchMusicPlayer': (visitor) => $flutter_26.LogicalKeyboardKey.launchMusicPlayer,
      'launchApplication1': (visitor) => $flutter_26.LogicalKeyboardKey.launchApplication1,
      'launchScreenSaver': (visitor) => $flutter_26.LogicalKeyboardKey.launchScreenSaver,
      'launchSpreadsheet': (visitor) => $flutter_26.LogicalKeyboardKey.launchSpreadsheet,
      'launchWebBrowser': (visitor) => $flutter_26.LogicalKeyboardKey.launchWebBrowser,
      'launchWebCam': (visitor) => $flutter_26.LogicalKeyboardKey.launchWebCam,
      'launchWordProcessor': (visitor) => $flutter_26.LogicalKeyboardKey.launchWordProcessor,
      'launchContacts': (visitor) => $flutter_26.LogicalKeyboardKey.launchContacts,
      'launchPhone': (visitor) => $flutter_26.LogicalKeyboardKey.launchPhone,
      'launchAssistant': (visitor) => $flutter_26.LogicalKeyboardKey.launchAssistant,
      'launchControlPanel': (visitor) => $flutter_26.LogicalKeyboardKey.launchControlPanel,
      'browserBack': (visitor) => $flutter_26.LogicalKeyboardKey.browserBack,
      'browserFavorites': (visitor) => $flutter_26.LogicalKeyboardKey.browserFavorites,
      'browserForward': (visitor) => $flutter_26.LogicalKeyboardKey.browserForward,
      'browserHome': (visitor) => $flutter_26.LogicalKeyboardKey.browserHome,
      'browserRefresh': (visitor) => $flutter_26.LogicalKeyboardKey.browserRefresh,
      'browserSearch': (visitor) => $flutter_26.LogicalKeyboardKey.browserSearch,
      'browserStop': (visitor) => $flutter_26.LogicalKeyboardKey.browserStop,
      'audioBalanceLeft': (visitor) => $flutter_26.LogicalKeyboardKey.audioBalanceLeft,
      'audioBalanceRight': (visitor) => $flutter_26.LogicalKeyboardKey.audioBalanceRight,
      'audioBassBoostDown': (visitor) => $flutter_26.LogicalKeyboardKey.audioBassBoostDown,
      'audioBassBoostUp': (visitor) => $flutter_26.LogicalKeyboardKey.audioBassBoostUp,
      'audioFaderFront': (visitor) => $flutter_26.LogicalKeyboardKey.audioFaderFront,
      'audioFaderRear': (visitor) => $flutter_26.LogicalKeyboardKey.audioFaderRear,
      'audioSurroundModeNext': (visitor) => $flutter_26.LogicalKeyboardKey.audioSurroundModeNext,
      'avrInput': (visitor) => $flutter_26.LogicalKeyboardKey.avrInput,
      'avrPower': (visitor) => $flutter_26.LogicalKeyboardKey.avrPower,
      'channelDown': (visitor) => $flutter_26.LogicalKeyboardKey.channelDown,
      'channelUp': (visitor) => $flutter_26.LogicalKeyboardKey.channelUp,
      'colorF0Red': (visitor) => $flutter_26.LogicalKeyboardKey.colorF0Red,
      'colorF1Green': (visitor) => $flutter_26.LogicalKeyboardKey.colorF1Green,
      'colorF2Yellow': (visitor) => $flutter_26.LogicalKeyboardKey.colorF2Yellow,
      'colorF3Blue': (visitor) => $flutter_26.LogicalKeyboardKey.colorF3Blue,
      'colorF4Grey': (visitor) => $flutter_26.LogicalKeyboardKey.colorF4Grey,
      'colorF5Brown': (visitor) => $flutter_26.LogicalKeyboardKey.colorF5Brown,
      'closedCaptionToggle': (visitor) => $flutter_26.LogicalKeyboardKey.closedCaptionToggle,
      'dimmer': (visitor) => $flutter_26.LogicalKeyboardKey.dimmer,
      'displaySwap': (visitor) => $flutter_26.LogicalKeyboardKey.displaySwap,
      'exit': (visitor) => $flutter_26.LogicalKeyboardKey.exit,
      'favoriteClear0': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteClear0,
      'favoriteClear1': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteClear1,
      'favoriteClear2': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteClear2,
      'favoriteClear3': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteClear3,
      'favoriteRecall0': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteRecall0,
      'favoriteRecall1': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteRecall1,
      'favoriteRecall2': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteRecall2,
      'favoriteRecall3': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteRecall3,
      'favoriteStore0': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteStore0,
      'favoriteStore1': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteStore1,
      'favoriteStore2': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteStore2,
      'favoriteStore3': (visitor) => $flutter_26.LogicalKeyboardKey.favoriteStore3,
      'guide': (visitor) => $flutter_26.LogicalKeyboardKey.guide,
      'guideNextDay': (visitor) => $flutter_26.LogicalKeyboardKey.guideNextDay,
      'guidePreviousDay': (visitor) => $flutter_26.LogicalKeyboardKey.guidePreviousDay,
      'info': (visitor) => $flutter_26.LogicalKeyboardKey.info,
      'instantReplay': (visitor) => $flutter_26.LogicalKeyboardKey.instantReplay,
      'link': (visitor) => $flutter_26.LogicalKeyboardKey.link,
      'listProgram': (visitor) => $flutter_26.LogicalKeyboardKey.listProgram,
      'liveContent': (visitor) => $flutter_26.LogicalKeyboardKey.liveContent,
      'lock': (visitor) => $flutter_26.LogicalKeyboardKey.lock,
      'mediaApps': (visitor) => $flutter_26.LogicalKeyboardKey.mediaApps,
      'mediaFastForward': (visitor) => $flutter_26.LogicalKeyboardKey.mediaFastForward,
      'mediaLast': (visitor) => $flutter_26.LogicalKeyboardKey.mediaLast,
      'mediaPause': (visitor) => $flutter_26.LogicalKeyboardKey.mediaPause,
      'mediaPlay': (visitor) => $flutter_26.LogicalKeyboardKey.mediaPlay,
      'mediaRecord': (visitor) => $flutter_26.LogicalKeyboardKey.mediaRecord,
      'mediaRewind': (visitor) => $flutter_26.LogicalKeyboardKey.mediaRewind,
      'mediaSkip': (visitor) => $flutter_26.LogicalKeyboardKey.mediaSkip,
      'nextFavoriteChannel': (visitor) => $flutter_26.LogicalKeyboardKey.nextFavoriteChannel,
      'nextUserProfile': (visitor) => $flutter_26.LogicalKeyboardKey.nextUserProfile,
      'onDemand': (visitor) => $flutter_26.LogicalKeyboardKey.onDemand,
      'pInPDown': (visitor) => $flutter_26.LogicalKeyboardKey.pInPDown,
      'pInPMove': (visitor) => $flutter_26.LogicalKeyboardKey.pInPMove,
      'pInPToggle': (visitor) => $flutter_26.LogicalKeyboardKey.pInPToggle,
      'pInPUp': (visitor) => $flutter_26.LogicalKeyboardKey.pInPUp,
      'playSpeedDown': (visitor) => $flutter_26.LogicalKeyboardKey.playSpeedDown,
      'playSpeedReset': (visitor) => $flutter_26.LogicalKeyboardKey.playSpeedReset,
      'playSpeedUp': (visitor) => $flutter_26.LogicalKeyboardKey.playSpeedUp,
      'randomToggle': (visitor) => $flutter_26.LogicalKeyboardKey.randomToggle,
      'rcLowBattery': (visitor) => $flutter_26.LogicalKeyboardKey.rcLowBattery,
      'recordSpeedNext': (visitor) => $flutter_26.LogicalKeyboardKey.recordSpeedNext,
      'rfBypass': (visitor) => $flutter_26.LogicalKeyboardKey.rfBypass,
      'scanChannelsToggle': (visitor) => $flutter_26.LogicalKeyboardKey.scanChannelsToggle,
      'screenModeNext': (visitor) => $flutter_26.LogicalKeyboardKey.screenModeNext,
      'settings': (visitor) => $flutter_26.LogicalKeyboardKey.settings,
      'splitScreenToggle': (visitor) => $flutter_26.LogicalKeyboardKey.splitScreenToggle,
      'stbInput': (visitor) => $flutter_26.LogicalKeyboardKey.stbInput,
      'stbPower': (visitor) => $flutter_26.LogicalKeyboardKey.stbPower,
      'subtitle': (visitor) => $flutter_26.LogicalKeyboardKey.subtitle,
      'teletext': (visitor) => $flutter_26.LogicalKeyboardKey.teletext,
      'tv': (visitor) => $flutter_26.LogicalKeyboardKey.tv,
      'tvInput': (visitor) => $flutter_26.LogicalKeyboardKey.tvInput,
      'tvPower': (visitor) => $flutter_26.LogicalKeyboardKey.tvPower,
      'videoModeNext': (visitor) => $flutter_26.LogicalKeyboardKey.videoModeNext,
      'wink': (visitor) => $flutter_26.LogicalKeyboardKey.wink,
      'zoomToggle': (visitor) => $flutter_26.LogicalKeyboardKey.zoomToggle,
      'dvr': (visitor) => $flutter_26.LogicalKeyboardKey.dvr,
      'mediaAudioTrack': (visitor) => $flutter_26.LogicalKeyboardKey.mediaAudioTrack,
      'mediaSkipBackward': (visitor) => $flutter_26.LogicalKeyboardKey.mediaSkipBackward,
      'mediaSkipForward': (visitor) => $flutter_26.LogicalKeyboardKey.mediaSkipForward,
      'mediaStepBackward': (visitor) => $flutter_26.LogicalKeyboardKey.mediaStepBackward,
      'mediaStepForward': (visitor) => $flutter_26.LogicalKeyboardKey.mediaStepForward,
      'mediaTopMenu': (visitor) => $flutter_26.LogicalKeyboardKey.mediaTopMenu,
      'navigateIn': (visitor) => $flutter_26.LogicalKeyboardKey.navigateIn,
      'navigateNext': (visitor) => $flutter_26.LogicalKeyboardKey.navigateNext,
      'navigateOut': (visitor) => $flutter_26.LogicalKeyboardKey.navigateOut,
      'navigatePrevious': (visitor) => $flutter_26.LogicalKeyboardKey.navigatePrevious,
      'pairing': (visitor) => $flutter_26.LogicalKeyboardKey.pairing,
      'mediaClose': (visitor) => $flutter_26.LogicalKeyboardKey.mediaClose,
      'audioBassBoostToggle': (visitor) => $flutter_26.LogicalKeyboardKey.audioBassBoostToggle,
      'audioTrebleDown': (visitor) => $flutter_26.LogicalKeyboardKey.audioTrebleDown,
      'audioTrebleUp': (visitor) => $flutter_26.LogicalKeyboardKey.audioTrebleUp,
      'microphoneToggle': (visitor) => $flutter_26.LogicalKeyboardKey.microphoneToggle,
      'microphoneVolumeDown': (visitor) => $flutter_26.LogicalKeyboardKey.microphoneVolumeDown,
      'microphoneVolumeUp': (visitor) => $flutter_26.LogicalKeyboardKey.microphoneVolumeUp,
      'microphoneVolumeMute': (visitor) => $flutter_26.LogicalKeyboardKey.microphoneVolumeMute,
      'speechCorrectionList': (visitor) => $flutter_26.LogicalKeyboardKey.speechCorrectionList,
      'speechInputToggle': (visitor) => $flutter_26.LogicalKeyboardKey.speechInputToggle,
      'appSwitch': (visitor) => $flutter_26.LogicalKeyboardKey.appSwitch,
      'call': (visitor) => $flutter_26.LogicalKeyboardKey.call,
      'cameraFocus': (visitor) => $flutter_26.LogicalKeyboardKey.cameraFocus,
      'endCall': (visitor) => $flutter_26.LogicalKeyboardKey.endCall,
      'goBack': (visitor) => $flutter_26.LogicalKeyboardKey.goBack,
      'goHome': (visitor) => $flutter_26.LogicalKeyboardKey.goHome,
      'headsetHook': (visitor) => $flutter_26.LogicalKeyboardKey.headsetHook,
      'lastNumberRedial': (visitor) => $flutter_26.LogicalKeyboardKey.lastNumberRedial,
      'notification': (visitor) => $flutter_26.LogicalKeyboardKey.notification,
      'mannerMode': (visitor) => $flutter_26.LogicalKeyboardKey.mannerMode,
      'voiceDial': (visitor) => $flutter_26.LogicalKeyboardKey.voiceDial,
      'tv3DMode': (visitor) => $flutter_26.LogicalKeyboardKey.tv3DMode,
      'tvAntennaCable': (visitor) => $flutter_26.LogicalKeyboardKey.tvAntennaCable,
      'tvAudioDescription': (visitor) => $flutter_26.LogicalKeyboardKey.tvAudioDescription,
      'tvAudioDescriptionMixDown': (visitor) => $flutter_26.LogicalKeyboardKey.tvAudioDescriptionMixDown,
      'tvAudioDescriptionMixUp': (visitor) => $flutter_26.LogicalKeyboardKey.tvAudioDescriptionMixUp,
      'tvContentsMenu': (visitor) => $flutter_26.LogicalKeyboardKey.tvContentsMenu,
      'tvDataService': (visitor) => $flutter_26.LogicalKeyboardKey.tvDataService,
      'tvInputComponent1': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputComponent1,
      'tvInputComponent2': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputComponent2,
      'tvInputComposite1': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputComposite1,
      'tvInputComposite2': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputComposite2,
      'tvInputHDMI1': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputHDMI1,
      'tvInputHDMI2': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputHDMI2,
      'tvInputHDMI3': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputHDMI3,
      'tvInputHDMI4': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputHDMI4,
      'tvInputVGA1': (visitor) => $flutter_26.LogicalKeyboardKey.tvInputVGA1,
      'tvMediaContext': (visitor) => $flutter_26.LogicalKeyboardKey.tvMediaContext,
      'tvNetwork': (visitor) => $flutter_26.LogicalKeyboardKey.tvNetwork,
      'tvNumberEntry': (visitor) => $flutter_26.LogicalKeyboardKey.tvNumberEntry,
      'tvRadioService': (visitor) => $flutter_26.LogicalKeyboardKey.tvRadioService,
      'tvSatellite': (visitor) => $flutter_26.LogicalKeyboardKey.tvSatellite,
      'tvSatelliteBS': (visitor) => $flutter_26.LogicalKeyboardKey.tvSatelliteBS,
      'tvSatelliteCS': (visitor) => $flutter_26.LogicalKeyboardKey.tvSatelliteCS,
      'tvSatelliteToggle': (visitor) => $flutter_26.LogicalKeyboardKey.tvSatelliteToggle,
      'tvTerrestrialAnalog': (visitor) => $flutter_26.LogicalKeyboardKey.tvTerrestrialAnalog,
      'tvTerrestrialDigital': (visitor) => $flutter_26.LogicalKeyboardKey.tvTerrestrialDigital,
      'tvTimer': (visitor) => $flutter_26.LogicalKeyboardKey.tvTimer,
      'key11': (visitor) => $flutter_26.LogicalKeyboardKey.key11,
      'key12': (visitor) => $flutter_26.LogicalKeyboardKey.key12,
      'suspend': (visitor) => $flutter_26.LogicalKeyboardKey.suspend,
      'resume': (visitor) => $flutter_26.LogicalKeyboardKey.resume,
      'sleep': (visitor) => $flutter_26.LogicalKeyboardKey.sleep,
      'abort': (visitor) => $flutter_26.LogicalKeyboardKey.abort,
      'lang1': (visitor) => $flutter_26.LogicalKeyboardKey.lang1,
      'lang2': (visitor) => $flutter_26.LogicalKeyboardKey.lang2,
      'lang3': (visitor) => $flutter_26.LogicalKeyboardKey.lang3,
      'lang4': (visitor) => $flutter_26.LogicalKeyboardKey.lang4,
      'lang5': (visitor) => $flutter_26.LogicalKeyboardKey.lang5,
      'intlBackslash': (visitor) => $flutter_26.LogicalKeyboardKey.intlBackslash,
      'intlRo': (visitor) => $flutter_26.LogicalKeyboardKey.intlRo,
      'intlYen': (visitor) => $flutter_26.LogicalKeyboardKey.intlYen,
      'controlLeft': (visitor) => $flutter_26.LogicalKeyboardKey.controlLeft,
      'controlRight': (visitor) => $flutter_26.LogicalKeyboardKey.controlRight,
      'shiftLeft': (visitor) => $flutter_26.LogicalKeyboardKey.shiftLeft,
      'shiftRight': (visitor) => $flutter_26.LogicalKeyboardKey.shiftRight,
      'altLeft': (visitor) => $flutter_26.LogicalKeyboardKey.altLeft,
      'altRight': (visitor) => $flutter_26.LogicalKeyboardKey.altRight,
      'metaLeft': (visitor) => $flutter_26.LogicalKeyboardKey.metaLeft,
      'metaRight': (visitor) => $flutter_26.LogicalKeyboardKey.metaRight,
      'control': (visitor) => $flutter_26.LogicalKeyboardKey.control,
      'shift': (visitor) => $flutter_26.LogicalKeyboardKey.shift,
      'alt': (visitor) => $flutter_26.LogicalKeyboardKey.alt,
      'meta': (visitor) => $flutter_26.LogicalKeyboardKey.meta,
      'numpadEnter': (visitor) => $flutter_26.LogicalKeyboardKey.numpadEnter,
      'numpadParenLeft': (visitor) => $flutter_26.LogicalKeyboardKey.numpadParenLeft,
      'numpadParenRight': (visitor) => $flutter_26.LogicalKeyboardKey.numpadParenRight,
      'numpadMultiply': (visitor) => $flutter_26.LogicalKeyboardKey.numpadMultiply,
      'numpadAdd': (visitor) => $flutter_26.LogicalKeyboardKey.numpadAdd,
      'numpadComma': (visitor) => $flutter_26.LogicalKeyboardKey.numpadComma,
      'numpadSubtract': (visitor) => $flutter_26.LogicalKeyboardKey.numpadSubtract,
      'numpadDecimal': (visitor) => $flutter_26.LogicalKeyboardKey.numpadDecimal,
      'numpadDivide': (visitor) => $flutter_26.LogicalKeyboardKey.numpadDivide,
      'numpad0': (visitor) => $flutter_26.LogicalKeyboardKey.numpad0,
      'numpad1': (visitor) => $flutter_26.LogicalKeyboardKey.numpad1,
      'numpad2': (visitor) => $flutter_26.LogicalKeyboardKey.numpad2,
      'numpad3': (visitor) => $flutter_26.LogicalKeyboardKey.numpad3,
      'numpad4': (visitor) => $flutter_26.LogicalKeyboardKey.numpad4,
      'numpad5': (visitor) => $flutter_26.LogicalKeyboardKey.numpad5,
      'numpad6': (visitor) => $flutter_26.LogicalKeyboardKey.numpad6,
      'numpad7': (visitor) => $flutter_26.LogicalKeyboardKey.numpad7,
      'numpad8': (visitor) => $flutter_26.LogicalKeyboardKey.numpad8,
      'numpad9': (visitor) => $flutter_26.LogicalKeyboardKey.numpad9,
      'numpadEqual': (visitor) => $flutter_26.LogicalKeyboardKey.numpadEqual,
      'gameButton1': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton1,
      'gameButton2': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton2,
      'gameButton3': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton3,
      'gameButton4': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton4,
      'gameButton5': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton5,
      'gameButton6': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton6,
      'gameButton7': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton7,
      'gameButton8': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton8,
      'gameButton9': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton9,
      'gameButton10': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton10,
      'gameButton11': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton11,
      'gameButton12': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton12,
      'gameButton13': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton13,
      'gameButton14': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton14,
      'gameButton15': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton15,
      'gameButton16': (visitor) => $flutter_26.LogicalKeyboardKey.gameButton16,
      'gameButtonA': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonA,
      'gameButtonB': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonB,
      'gameButtonC': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonC,
      'gameButtonLeft1': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonLeft1,
      'gameButtonLeft2': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonLeft2,
      'gameButtonMode': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonMode,
      'gameButtonRight1': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonRight1,
      'gameButtonRight2': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonRight2,
      'gameButtonSelect': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonSelect,
      'gameButtonStart': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonStart,
      'gameButtonThumbLeft': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonThumbLeft,
      'gameButtonThumbRight': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonThumbRight,
      'gameButtonX': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonX,
      'gameButtonY': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonY,
      'gameButtonZ': (visitor) => $flutter_26.LogicalKeyboardKey.gameButtonZ,
      'knownLogicalKeys': (visitor) => $flutter_26.LogicalKeyboardKey.knownLogicalKeys,
    },
    staticMethods: {
      'findKeyByKeyId': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'findKeyByKeyId');
        final keyId = D4.getRequiredArg<int>(positional, 0, 'keyId', 'findKeyByKeyId');
        return $flutter_26.LogicalKeyboardKey.findKeyByKeyId(keyId);
      },
      'isControlCharacter': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'isControlCharacter');
        final label = D4.getRequiredArg<String>(positional, 0, 'label', 'isControlCharacter');
        return $flutter_26.LogicalKeyboardKey.isControlCharacter(label);
      },
      'collapseSynonyms': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'collapseSynonyms');
        if (positional.isEmpty) {
          throw ArgumentError('collapseSynonyms: Missing required argument "input" at position 0');
        }
        final input = D4.coerceSet<$flutter_26.LogicalKeyboardKey>(positional[0], 'input');
        return $flutter_26.LogicalKeyboardKey.collapseSynonyms(input);
      },
      'expandSynonyms': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'expandSynonyms');
        if (positional.isEmpty) {
          throw ArgumentError('expandSynonyms: Missing required argument "input" at position 0');
        }
        final input = D4.coerceSet<$flutter_26.LogicalKeyboardKey>(positional[0], 'input');
        return $flutter_26.LogicalKeyboardKey.expandSynonyms(input);
      },
    },
    constructorSignatures: {
      '': 'const LogicalKeyboardKey(int keyId)',
    },
    methodSignatures: {
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'keyId': 'int get keyId',
      'keyLabel': 'String get keyLabel',
      'debugName': 'String? get debugName',
      'hashCode': 'int get hashCode',
      'isAutogenerated': 'bool get isAutogenerated',
      'synonyms': 'Set<LogicalKeyboardKey> get synonyms',
    },
    staticMethodSignatures: {
      'findKeyByKeyId': 'LogicalKeyboardKey? findKeyByKeyId(int keyId)',
      'isControlCharacter': 'bool isControlCharacter(String label)',
      'collapseSynonyms': 'Set<LogicalKeyboardKey> collapseSynonyms(Set<LogicalKeyboardKey> input)',
      'expandSynonyms': 'Set<LogicalKeyboardKey> expandSynonyms(Set<LogicalKeyboardKey> input)',
    },
    staticGetterSignatures: {
      'valueMask': 'int get valueMask',
      'planeMask': 'int get planeMask',
      'unicodePlane': 'int get unicodePlane',
      'unprintablePlane': 'int get unprintablePlane',
      'flutterPlane': 'int get flutterPlane',
      'startOfPlatformPlanes': 'int get startOfPlatformPlanes',
      'androidPlane': 'int get androidPlane',
      'fuchsiaPlane': 'int get fuchsiaPlane',
      'iosPlane': 'int get iosPlane',
      'macosPlane': 'int get macosPlane',
      'gtkPlane': 'int get gtkPlane',
      'windowsPlane': 'int get windowsPlane',
      'webPlane': 'int get webPlane',
      'glfwPlane': 'int get glfwPlane',
      'space': 'LogicalKeyboardKey get space',
      'exclamation': 'LogicalKeyboardKey get exclamation',
      'quote': 'LogicalKeyboardKey get quote',
      'numberSign': 'LogicalKeyboardKey get numberSign',
      'dollar': 'LogicalKeyboardKey get dollar',
      'percent': 'LogicalKeyboardKey get percent',
      'ampersand': 'LogicalKeyboardKey get ampersand',
      'quoteSingle': 'LogicalKeyboardKey get quoteSingle',
      'parenthesisLeft': 'LogicalKeyboardKey get parenthesisLeft',
      'parenthesisRight': 'LogicalKeyboardKey get parenthesisRight',
      'asterisk': 'LogicalKeyboardKey get asterisk',
      'add': 'LogicalKeyboardKey get add',
      'comma': 'LogicalKeyboardKey get comma',
      'minus': 'LogicalKeyboardKey get minus',
      'period': 'LogicalKeyboardKey get period',
      'slash': 'LogicalKeyboardKey get slash',
      'digit0': 'LogicalKeyboardKey get digit0',
      'digit1': 'LogicalKeyboardKey get digit1',
      'digit2': 'LogicalKeyboardKey get digit2',
      'digit3': 'LogicalKeyboardKey get digit3',
      'digit4': 'LogicalKeyboardKey get digit4',
      'digit5': 'LogicalKeyboardKey get digit5',
      'digit6': 'LogicalKeyboardKey get digit6',
      'digit7': 'LogicalKeyboardKey get digit7',
      'digit8': 'LogicalKeyboardKey get digit8',
      'digit9': 'LogicalKeyboardKey get digit9',
      'colon': 'LogicalKeyboardKey get colon',
      'semicolon': 'LogicalKeyboardKey get semicolon',
      'less': 'LogicalKeyboardKey get less',
      'equal': 'LogicalKeyboardKey get equal',
      'greater': 'LogicalKeyboardKey get greater',
      'question': 'LogicalKeyboardKey get question',
      'at': 'LogicalKeyboardKey get at',
      'bracketLeft': 'LogicalKeyboardKey get bracketLeft',
      'backslash': 'LogicalKeyboardKey get backslash',
      'bracketRight': 'LogicalKeyboardKey get bracketRight',
      'caret': 'LogicalKeyboardKey get caret',
      'underscore': 'LogicalKeyboardKey get underscore',
      'backquote': 'LogicalKeyboardKey get backquote',
      'keyA': 'LogicalKeyboardKey get keyA',
      'keyB': 'LogicalKeyboardKey get keyB',
      'keyC': 'LogicalKeyboardKey get keyC',
      'keyD': 'LogicalKeyboardKey get keyD',
      'keyE': 'LogicalKeyboardKey get keyE',
      'keyF': 'LogicalKeyboardKey get keyF',
      'keyG': 'LogicalKeyboardKey get keyG',
      'keyH': 'LogicalKeyboardKey get keyH',
      'keyI': 'LogicalKeyboardKey get keyI',
      'keyJ': 'LogicalKeyboardKey get keyJ',
      'keyK': 'LogicalKeyboardKey get keyK',
      'keyL': 'LogicalKeyboardKey get keyL',
      'keyM': 'LogicalKeyboardKey get keyM',
      'keyN': 'LogicalKeyboardKey get keyN',
      'keyO': 'LogicalKeyboardKey get keyO',
      'keyP': 'LogicalKeyboardKey get keyP',
      'keyQ': 'LogicalKeyboardKey get keyQ',
      'keyR': 'LogicalKeyboardKey get keyR',
      'keyS': 'LogicalKeyboardKey get keyS',
      'keyT': 'LogicalKeyboardKey get keyT',
      'keyU': 'LogicalKeyboardKey get keyU',
      'keyV': 'LogicalKeyboardKey get keyV',
      'keyW': 'LogicalKeyboardKey get keyW',
      'keyX': 'LogicalKeyboardKey get keyX',
      'keyY': 'LogicalKeyboardKey get keyY',
      'keyZ': 'LogicalKeyboardKey get keyZ',
      'braceLeft': 'LogicalKeyboardKey get braceLeft',
      'bar': 'LogicalKeyboardKey get bar',
      'braceRight': 'LogicalKeyboardKey get braceRight',
      'tilde': 'LogicalKeyboardKey get tilde',
      'unidentified': 'LogicalKeyboardKey get unidentified',
      'backspace': 'LogicalKeyboardKey get backspace',
      'tab': 'LogicalKeyboardKey get tab',
      'enter': 'LogicalKeyboardKey get enter',
      'escape': 'LogicalKeyboardKey get escape',
      'delete': 'LogicalKeyboardKey get delete',
      'accel': 'LogicalKeyboardKey get accel',
      'altGraph': 'LogicalKeyboardKey get altGraph',
      'capsLock': 'LogicalKeyboardKey get capsLock',
      'fn': 'LogicalKeyboardKey get fn',
      'fnLock': 'LogicalKeyboardKey get fnLock',
      'hyper': 'LogicalKeyboardKey get hyper',
      'numLock': 'LogicalKeyboardKey get numLock',
      'scrollLock': 'LogicalKeyboardKey get scrollLock',
      'superKey': 'LogicalKeyboardKey get superKey',
      'symbol': 'LogicalKeyboardKey get symbol',
      'symbolLock': 'LogicalKeyboardKey get symbolLock',
      'shiftLevel5': 'LogicalKeyboardKey get shiftLevel5',
      'arrowDown': 'LogicalKeyboardKey get arrowDown',
      'arrowLeft': 'LogicalKeyboardKey get arrowLeft',
      'arrowRight': 'LogicalKeyboardKey get arrowRight',
      'arrowUp': 'LogicalKeyboardKey get arrowUp',
      'end': 'LogicalKeyboardKey get end',
      'home': 'LogicalKeyboardKey get home',
      'pageDown': 'LogicalKeyboardKey get pageDown',
      'pageUp': 'LogicalKeyboardKey get pageUp',
      'clear': 'LogicalKeyboardKey get clear',
      'copy': 'LogicalKeyboardKey get copy',
      'crSel': 'LogicalKeyboardKey get crSel',
      'cut': 'LogicalKeyboardKey get cut',
      'eraseEof': 'LogicalKeyboardKey get eraseEof',
      'exSel': 'LogicalKeyboardKey get exSel',
      'insert': 'LogicalKeyboardKey get insert',
      'paste': 'LogicalKeyboardKey get paste',
      'redo': 'LogicalKeyboardKey get redo',
      'undo': 'LogicalKeyboardKey get undo',
      'accept': 'LogicalKeyboardKey get accept',
      'again': 'LogicalKeyboardKey get again',
      'attn': 'LogicalKeyboardKey get attn',
      'cancel': 'LogicalKeyboardKey get cancel',
      'contextMenu': 'LogicalKeyboardKey get contextMenu',
      'execute': 'LogicalKeyboardKey get execute',
      'find': 'LogicalKeyboardKey get find',
      'help': 'LogicalKeyboardKey get help',
      'pause': 'LogicalKeyboardKey get pause',
      'play': 'LogicalKeyboardKey get play',
      'props': 'LogicalKeyboardKey get props',
      'select': 'LogicalKeyboardKey get select',
      'zoomIn': 'LogicalKeyboardKey get zoomIn',
      'zoomOut': 'LogicalKeyboardKey get zoomOut',
      'brightnessDown': 'LogicalKeyboardKey get brightnessDown',
      'brightnessUp': 'LogicalKeyboardKey get brightnessUp',
      'camera': 'LogicalKeyboardKey get camera',
      'eject': 'LogicalKeyboardKey get eject',
      'logOff': 'LogicalKeyboardKey get logOff',
      'power': 'LogicalKeyboardKey get power',
      'powerOff': 'LogicalKeyboardKey get powerOff',
      'printScreen': 'LogicalKeyboardKey get printScreen',
      'hibernate': 'LogicalKeyboardKey get hibernate',
      'standby': 'LogicalKeyboardKey get standby',
      'wakeUp': 'LogicalKeyboardKey get wakeUp',
      'allCandidates': 'LogicalKeyboardKey get allCandidates',
      'alphanumeric': 'LogicalKeyboardKey get alphanumeric',
      'codeInput': 'LogicalKeyboardKey get codeInput',
      'compose': 'LogicalKeyboardKey get compose',
      'convert': 'LogicalKeyboardKey get convert',
      'finalMode': 'LogicalKeyboardKey get finalMode',
      'groupFirst': 'LogicalKeyboardKey get groupFirst',
      'groupLast': 'LogicalKeyboardKey get groupLast',
      'groupNext': 'LogicalKeyboardKey get groupNext',
      'groupPrevious': 'LogicalKeyboardKey get groupPrevious',
      'modeChange': 'LogicalKeyboardKey get modeChange',
      'nextCandidate': 'LogicalKeyboardKey get nextCandidate',
      'nonConvert': 'LogicalKeyboardKey get nonConvert',
      'previousCandidate': 'LogicalKeyboardKey get previousCandidate',
      'process': 'LogicalKeyboardKey get process',
      'singleCandidate': 'LogicalKeyboardKey get singleCandidate',
      'hangulMode': 'LogicalKeyboardKey get hangulMode',
      'hanjaMode': 'LogicalKeyboardKey get hanjaMode',
      'junjaMode': 'LogicalKeyboardKey get junjaMode',
      'eisu': 'LogicalKeyboardKey get eisu',
      'hankaku': 'LogicalKeyboardKey get hankaku',
      'hiragana': 'LogicalKeyboardKey get hiragana',
      'hiraganaKatakana': 'LogicalKeyboardKey get hiraganaKatakana',
      'kanaMode': 'LogicalKeyboardKey get kanaMode',
      'kanjiMode': 'LogicalKeyboardKey get kanjiMode',
      'katakana': 'LogicalKeyboardKey get katakana',
      'romaji': 'LogicalKeyboardKey get romaji',
      'zenkaku': 'LogicalKeyboardKey get zenkaku',
      'zenkakuHankaku': 'LogicalKeyboardKey get zenkakuHankaku',
      'f1': 'LogicalKeyboardKey get f1',
      'f2': 'LogicalKeyboardKey get f2',
      'f3': 'LogicalKeyboardKey get f3',
      'f4': 'LogicalKeyboardKey get f4',
      'f5': 'LogicalKeyboardKey get f5',
      'f6': 'LogicalKeyboardKey get f6',
      'f7': 'LogicalKeyboardKey get f7',
      'f8': 'LogicalKeyboardKey get f8',
      'f9': 'LogicalKeyboardKey get f9',
      'f10': 'LogicalKeyboardKey get f10',
      'f11': 'LogicalKeyboardKey get f11',
      'f12': 'LogicalKeyboardKey get f12',
      'f13': 'LogicalKeyboardKey get f13',
      'f14': 'LogicalKeyboardKey get f14',
      'f15': 'LogicalKeyboardKey get f15',
      'f16': 'LogicalKeyboardKey get f16',
      'f17': 'LogicalKeyboardKey get f17',
      'f18': 'LogicalKeyboardKey get f18',
      'f19': 'LogicalKeyboardKey get f19',
      'f20': 'LogicalKeyboardKey get f20',
      'f21': 'LogicalKeyboardKey get f21',
      'f22': 'LogicalKeyboardKey get f22',
      'f23': 'LogicalKeyboardKey get f23',
      'f24': 'LogicalKeyboardKey get f24',
      'soft1': 'LogicalKeyboardKey get soft1',
      'soft2': 'LogicalKeyboardKey get soft2',
      'soft3': 'LogicalKeyboardKey get soft3',
      'soft4': 'LogicalKeyboardKey get soft4',
      'soft5': 'LogicalKeyboardKey get soft5',
      'soft6': 'LogicalKeyboardKey get soft6',
      'soft7': 'LogicalKeyboardKey get soft7',
      'soft8': 'LogicalKeyboardKey get soft8',
      'close': 'LogicalKeyboardKey get close',
      'mailForward': 'LogicalKeyboardKey get mailForward',
      'mailReply': 'LogicalKeyboardKey get mailReply',
      'mailSend': 'LogicalKeyboardKey get mailSend',
      'mediaPlayPause': 'LogicalKeyboardKey get mediaPlayPause',
      'mediaStop': 'LogicalKeyboardKey get mediaStop',
      'mediaTrackNext': 'LogicalKeyboardKey get mediaTrackNext',
      'mediaTrackPrevious': 'LogicalKeyboardKey get mediaTrackPrevious',
      'newKey': 'LogicalKeyboardKey get newKey',
      'open': 'LogicalKeyboardKey get open',
      'print': 'LogicalKeyboardKey get print',
      'save': 'LogicalKeyboardKey get save',
      'spellCheck': 'LogicalKeyboardKey get spellCheck',
      'audioVolumeDown': 'LogicalKeyboardKey get audioVolumeDown',
      'audioVolumeUp': 'LogicalKeyboardKey get audioVolumeUp',
      'audioVolumeMute': 'LogicalKeyboardKey get audioVolumeMute',
      'launchApplication2': 'LogicalKeyboardKey get launchApplication2',
      'launchCalendar': 'LogicalKeyboardKey get launchCalendar',
      'launchMail': 'LogicalKeyboardKey get launchMail',
      'launchMediaPlayer': 'LogicalKeyboardKey get launchMediaPlayer',
      'launchMusicPlayer': 'LogicalKeyboardKey get launchMusicPlayer',
      'launchApplication1': 'LogicalKeyboardKey get launchApplication1',
      'launchScreenSaver': 'LogicalKeyboardKey get launchScreenSaver',
      'launchSpreadsheet': 'LogicalKeyboardKey get launchSpreadsheet',
      'launchWebBrowser': 'LogicalKeyboardKey get launchWebBrowser',
      'launchWebCam': 'LogicalKeyboardKey get launchWebCam',
      'launchWordProcessor': 'LogicalKeyboardKey get launchWordProcessor',
      'launchContacts': 'LogicalKeyboardKey get launchContacts',
      'launchPhone': 'LogicalKeyboardKey get launchPhone',
      'launchAssistant': 'LogicalKeyboardKey get launchAssistant',
      'launchControlPanel': 'LogicalKeyboardKey get launchControlPanel',
      'browserBack': 'LogicalKeyboardKey get browserBack',
      'browserFavorites': 'LogicalKeyboardKey get browserFavorites',
      'browserForward': 'LogicalKeyboardKey get browserForward',
      'browserHome': 'LogicalKeyboardKey get browserHome',
      'browserRefresh': 'LogicalKeyboardKey get browserRefresh',
      'browserSearch': 'LogicalKeyboardKey get browserSearch',
      'browserStop': 'LogicalKeyboardKey get browserStop',
      'audioBalanceLeft': 'LogicalKeyboardKey get audioBalanceLeft',
      'audioBalanceRight': 'LogicalKeyboardKey get audioBalanceRight',
      'audioBassBoostDown': 'LogicalKeyboardKey get audioBassBoostDown',
      'audioBassBoostUp': 'LogicalKeyboardKey get audioBassBoostUp',
      'audioFaderFront': 'LogicalKeyboardKey get audioFaderFront',
      'audioFaderRear': 'LogicalKeyboardKey get audioFaderRear',
      'audioSurroundModeNext': 'LogicalKeyboardKey get audioSurroundModeNext',
      'avrInput': 'LogicalKeyboardKey get avrInput',
      'avrPower': 'LogicalKeyboardKey get avrPower',
      'channelDown': 'LogicalKeyboardKey get channelDown',
      'channelUp': 'LogicalKeyboardKey get channelUp',
      'colorF0Red': 'LogicalKeyboardKey get colorF0Red',
      'colorF1Green': 'LogicalKeyboardKey get colorF1Green',
      'colorF2Yellow': 'LogicalKeyboardKey get colorF2Yellow',
      'colorF3Blue': 'LogicalKeyboardKey get colorF3Blue',
      'colorF4Grey': 'LogicalKeyboardKey get colorF4Grey',
      'colorF5Brown': 'LogicalKeyboardKey get colorF5Brown',
      'closedCaptionToggle': 'LogicalKeyboardKey get closedCaptionToggle',
      'dimmer': 'LogicalKeyboardKey get dimmer',
      'displaySwap': 'LogicalKeyboardKey get displaySwap',
      'exit': 'LogicalKeyboardKey get exit',
      'favoriteClear0': 'LogicalKeyboardKey get favoriteClear0',
      'favoriteClear1': 'LogicalKeyboardKey get favoriteClear1',
      'favoriteClear2': 'LogicalKeyboardKey get favoriteClear2',
      'favoriteClear3': 'LogicalKeyboardKey get favoriteClear3',
      'favoriteRecall0': 'LogicalKeyboardKey get favoriteRecall0',
      'favoriteRecall1': 'LogicalKeyboardKey get favoriteRecall1',
      'favoriteRecall2': 'LogicalKeyboardKey get favoriteRecall2',
      'favoriteRecall3': 'LogicalKeyboardKey get favoriteRecall3',
      'favoriteStore0': 'LogicalKeyboardKey get favoriteStore0',
      'favoriteStore1': 'LogicalKeyboardKey get favoriteStore1',
      'favoriteStore2': 'LogicalKeyboardKey get favoriteStore2',
      'favoriteStore3': 'LogicalKeyboardKey get favoriteStore3',
      'guide': 'LogicalKeyboardKey get guide',
      'guideNextDay': 'LogicalKeyboardKey get guideNextDay',
      'guidePreviousDay': 'LogicalKeyboardKey get guidePreviousDay',
      'info': 'LogicalKeyboardKey get info',
      'instantReplay': 'LogicalKeyboardKey get instantReplay',
      'link': 'LogicalKeyboardKey get link',
      'listProgram': 'LogicalKeyboardKey get listProgram',
      'liveContent': 'LogicalKeyboardKey get liveContent',
      'lock': 'LogicalKeyboardKey get lock',
      'mediaApps': 'LogicalKeyboardKey get mediaApps',
      'mediaFastForward': 'LogicalKeyboardKey get mediaFastForward',
      'mediaLast': 'LogicalKeyboardKey get mediaLast',
      'mediaPause': 'LogicalKeyboardKey get mediaPause',
      'mediaPlay': 'LogicalKeyboardKey get mediaPlay',
      'mediaRecord': 'LogicalKeyboardKey get mediaRecord',
      'mediaRewind': 'LogicalKeyboardKey get mediaRewind',
      'mediaSkip': 'LogicalKeyboardKey get mediaSkip',
      'nextFavoriteChannel': 'LogicalKeyboardKey get nextFavoriteChannel',
      'nextUserProfile': 'LogicalKeyboardKey get nextUserProfile',
      'onDemand': 'LogicalKeyboardKey get onDemand',
      'pInPDown': 'LogicalKeyboardKey get pInPDown',
      'pInPMove': 'LogicalKeyboardKey get pInPMove',
      'pInPToggle': 'LogicalKeyboardKey get pInPToggle',
      'pInPUp': 'LogicalKeyboardKey get pInPUp',
      'playSpeedDown': 'LogicalKeyboardKey get playSpeedDown',
      'playSpeedReset': 'LogicalKeyboardKey get playSpeedReset',
      'playSpeedUp': 'LogicalKeyboardKey get playSpeedUp',
      'randomToggle': 'LogicalKeyboardKey get randomToggle',
      'rcLowBattery': 'LogicalKeyboardKey get rcLowBattery',
      'recordSpeedNext': 'LogicalKeyboardKey get recordSpeedNext',
      'rfBypass': 'LogicalKeyboardKey get rfBypass',
      'scanChannelsToggle': 'LogicalKeyboardKey get scanChannelsToggle',
      'screenModeNext': 'LogicalKeyboardKey get screenModeNext',
      'settings': 'LogicalKeyboardKey get settings',
      'splitScreenToggle': 'LogicalKeyboardKey get splitScreenToggle',
      'stbInput': 'LogicalKeyboardKey get stbInput',
      'stbPower': 'LogicalKeyboardKey get stbPower',
      'subtitle': 'LogicalKeyboardKey get subtitle',
      'teletext': 'LogicalKeyboardKey get teletext',
      'tv': 'LogicalKeyboardKey get tv',
      'tvInput': 'LogicalKeyboardKey get tvInput',
      'tvPower': 'LogicalKeyboardKey get tvPower',
      'videoModeNext': 'LogicalKeyboardKey get videoModeNext',
      'wink': 'LogicalKeyboardKey get wink',
      'zoomToggle': 'LogicalKeyboardKey get zoomToggle',
      'dvr': 'LogicalKeyboardKey get dvr',
      'mediaAudioTrack': 'LogicalKeyboardKey get mediaAudioTrack',
      'mediaSkipBackward': 'LogicalKeyboardKey get mediaSkipBackward',
      'mediaSkipForward': 'LogicalKeyboardKey get mediaSkipForward',
      'mediaStepBackward': 'LogicalKeyboardKey get mediaStepBackward',
      'mediaStepForward': 'LogicalKeyboardKey get mediaStepForward',
      'mediaTopMenu': 'LogicalKeyboardKey get mediaTopMenu',
      'navigateIn': 'LogicalKeyboardKey get navigateIn',
      'navigateNext': 'LogicalKeyboardKey get navigateNext',
      'navigateOut': 'LogicalKeyboardKey get navigateOut',
      'navigatePrevious': 'LogicalKeyboardKey get navigatePrevious',
      'pairing': 'LogicalKeyboardKey get pairing',
      'mediaClose': 'LogicalKeyboardKey get mediaClose',
      'audioBassBoostToggle': 'LogicalKeyboardKey get audioBassBoostToggle',
      'audioTrebleDown': 'LogicalKeyboardKey get audioTrebleDown',
      'audioTrebleUp': 'LogicalKeyboardKey get audioTrebleUp',
      'microphoneToggle': 'LogicalKeyboardKey get microphoneToggle',
      'microphoneVolumeDown': 'LogicalKeyboardKey get microphoneVolumeDown',
      'microphoneVolumeUp': 'LogicalKeyboardKey get microphoneVolumeUp',
      'microphoneVolumeMute': 'LogicalKeyboardKey get microphoneVolumeMute',
      'speechCorrectionList': 'LogicalKeyboardKey get speechCorrectionList',
      'speechInputToggle': 'LogicalKeyboardKey get speechInputToggle',
      'appSwitch': 'LogicalKeyboardKey get appSwitch',
      'call': 'LogicalKeyboardKey get call',
      'cameraFocus': 'LogicalKeyboardKey get cameraFocus',
      'endCall': 'LogicalKeyboardKey get endCall',
      'goBack': 'LogicalKeyboardKey get goBack',
      'goHome': 'LogicalKeyboardKey get goHome',
      'headsetHook': 'LogicalKeyboardKey get headsetHook',
      'lastNumberRedial': 'LogicalKeyboardKey get lastNumberRedial',
      'notification': 'LogicalKeyboardKey get notification',
      'mannerMode': 'LogicalKeyboardKey get mannerMode',
      'voiceDial': 'LogicalKeyboardKey get voiceDial',
      'tv3DMode': 'LogicalKeyboardKey get tv3DMode',
      'tvAntennaCable': 'LogicalKeyboardKey get tvAntennaCable',
      'tvAudioDescription': 'LogicalKeyboardKey get tvAudioDescription',
      'tvAudioDescriptionMixDown': 'LogicalKeyboardKey get tvAudioDescriptionMixDown',
      'tvAudioDescriptionMixUp': 'LogicalKeyboardKey get tvAudioDescriptionMixUp',
      'tvContentsMenu': 'LogicalKeyboardKey get tvContentsMenu',
      'tvDataService': 'LogicalKeyboardKey get tvDataService',
      'tvInputComponent1': 'LogicalKeyboardKey get tvInputComponent1',
      'tvInputComponent2': 'LogicalKeyboardKey get tvInputComponent2',
      'tvInputComposite1': 'LogicalKeyboardKey get tvInputComposite1',
      'tvInputComposite2': 'LogicalKeyboardKey get tvInputComposite2',
      'tvInputHDMI1': 'LogicalKeyboardKey get tvInputHDMI1',
      'tvInputHDMI2': 'LogicalKeyboardKey get tvInputHDMI2',
      'tvInputHDMI3': 'LogicalKeyboardKey get tvInputHDMI3',
      'tvInputHDMI4': 'LogicalKeyboardKey get tvInputHDMI4',
      'tvInputVGA1': 'LogicalKeyboardKey get tvInputVGA1',
      'tvMediaContext': 'LogicalKeyboardKey get tvMediaContext',
      'tvNetwork': 'LogicalKeyboardKey get tvNetwork',
      'tvNumberEntry': 'LogicalKeyboardKey get tvNumberEntry',
      'tvRadioService': 'LogicalKeyboardKey get tvRadioService',
      'tvSatellite': 'LogicalKeyboardKey get tvSatellite',
      'tvSatelliteBS': 'LogicalKeyboardKey get tvSatelliteBS',
      'tvSatelliteCS': 'LogicalKeyboardKey get tvSatelliteCS',
      'tvSatelliteToggle': 'LogicalKeyboardKey get tvSatelliteToggle',
      'tvTerrestrialAnalog': 'LogicalKeyboardKey get tvTerrestrialAnalog',
      'tvTerrestrialDigital': 'LogicalKeyboardKey get tvTerrestrialDigital',
      'tvTimer': 'LogicalKeyboardKey get tvTimer',
      'key11': 'LogicalKeyboardKey get key11',
      'key12': 'LogicalKeyboardKey get key12',
      'suspend': 'LogicalKeyboardKey get suspend',
      'resume': 'LogicalKeyboardKey get resume',
      'sleep': 'LogicalKeyboardKey get sleep',
      'abort': 'LogicalKeyboardKey get abort',
      'lang1': 'LogicalKeyboardKey get lang1',
      'lang2': 'LogicalKeyboardKey get lang2',
      'lang3': 'LogicalKeyboardKey get lang3',
      'lang4': 'LogicalKeyboardKey get lang4',
      'lang5': 'LogicalKeyboardKey get lang5',
      'intlBackslash': 'LogicalKeyboardKey get intlBackslash',
      'intlRo': 'LogicalKeyboardKey get intlRo',
      'intlYen': 'LogicalKeyboardKey get intlYen',
      'controlLeft': 'LogicalKeyboardKey get controlLeft',
      'controlRight': 'LogicalKeyboardKey get controlRight',
      'shiftLeft': 'LogicalKeyboardKey get shiftLeft',
      'shiftRight': 'LogicalKeyboardKey get shiftRight',
      'altLeft': 'LogicalKeyboardKey get altLeft',
      'altRight': 'LogicalKeyboardKey get altRight',
      'metaLeft': 'LogicalKeyboardKey get metaLeft',
      'metaRight': 'LogicalKeyboardKey get metaRight',
      'control': 'LogicalKeyboardKey get control',
      'shift': 'LogicalKeyboardKey get shift',
      'alt': 'LogicalKeyboardKey get alt',
      'meta': 'LogicalKeyboardKey get meta',
      'numpadEnter': 'LogicalKeyboardKey get numpadEnter',
      'numpadParenLeft': 'LogicalKeyboardKey get numpadParenLeft',
      'numpadParenRight': 'LogicalKeyboardKey get numpadParenRight',
      'numpadMultiply': 'LogicalKeyboardKey get numpadMultiply',
      'numpadAdd': 'LogicalKeyboardKey get numpadAdd',
      'numpadComma': 'LogicalKeyboardKey get numpadComma',
      'numpadSubtract': 'LogicalKeyboardKey get numpadSubtract',
      'numpadDecimal': 'LogicalKeyboardKey get numpadDecimal',
      'numpadDivide': 'LogicalKeyboardKey get numpadDivide',
      'numpad0': 'LogicalKeyboardKey get numpad0',
      'numpad1': 'LogicalKeyboardKey get numpad1',
      'numpad2': 'LogicalKeyboardKey get numpad2',
      'numpad3': 'LogicalKeyboardKey get numpad3',
      'numpad4': 'LogicalKeyboardKey get numpad4',
      'numpad5': 'LogicalKeyboardKey get numpad5',
      'numpad6': 'LogicalKeyboardKey get numpad6',
      'numpad7': 'LogicalKeyboardKey get numpad7',
      'numpad8': 'LogicalKeyboardKey get numpad8',
      'numpad9': 'LogicalKeyboardKey get numpad9',
      'numpadEqual': 'LogicalKeyboardKey get numpadEqual',
      'gameButton1': 'LogicalKeyboardKey get gameButton1',
      'gameButton2': 'LogicalKeyboardKey get gameButton2',
      'gameButton3': 'LogicalKeyboardKey get gameButton3',
      'gameButton4': 'LogicalKeyboardKey get gameButton4',
      'gameButton5': 'LogicalKeyboardKey get gameButton5',
      'gameButton6': 'LogicalKeyboardKey get gameButton6',
      'gameButton7': 'LogicalKeyboardKey get gameButton7',
      'gameButton8': 'LogicalKeyboardKey get gameButton8',
      'gameButton9': 'LogicalKeyboardKey get gameButton9',
      'gameButton10': 'LogicalKeyboardKey get gameButton10',
      'gameButton11': 'LogicalKeyboardKey get gameButton11',
      'gameButton12': 'LogicalKeyboardKey get gameButton12',
      'gameButton13': 'LogicalKeyboardKey get gameButton13',
      'gameButton14': 'LogicalKeyboardKey get gameButton14',
      'gameButton15': 'LogicalKeyboardKey get gameButton15',
      'gameButton16': 'LogicalKeyboardKey get gameButton16',
      'gameButtonA': 'LogicalKeyboardKey get gameButtonA',
      'gameButtonB': 'LogicalKeyboardKey get gameButtonB',
      'gameButtonC': 'LogicalKeyboardKey get gameButtonC',
      'gameButtonLeft1': 'LogicalKeyboardKey get gameButtonLeft1',
      'gameButtonLeft2': 'LogicalKeyboardKey get gameButtonLeft2',
      'gameButtonMode': 'LogicalKeyboardKey get gameButtonMode',
      'gameButtonRight1': 'LogicalKeyboardKey get gameButtonRight1',
      'gameButtonRight2': 'LogicalKeyboardKey get gameButtonRight2',
      'gameButtonSelect': 'LogicalKeyboardKey get gameButtonSelect',
      'gameButtonStart': 'LogicalKeyboardKey get gameButtonStart',
      'gameButtonThumbLeft': 'LogicalKeyboardKey get gameButtonThumbLeft',
      'gameButtonThumbRight': 'LogicalKeyboardKey get gameButtonThumbRight',
      'gameButtonX': 'LogicalKeyboardKey get gameButtonX',
      'gameButtonY': 'LogicalKeyboardKey get gameButtonY',
      'gameButtonZ': 'LogicalKeyboardKey get gameButtonZ',
      'knownLogicalKeys': 'Iterable<LogicalKeyboardKey> get knownLogicalKeys',
    },
  );
}

// =============================================================================
// PhysicalKeyboardKey Bridge
// =============================================================================

BridgedClass _createPhysicalKeyboardKeyBridge() {
  return BridgedClass(
    nativeType: $flutter_26.PhysicalKeyboardKey,
    name: 'PhysicalKeyboardKey',
    isAssignable: (v) => v is $flutter_26.PhysicalKeyboardKey,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'PhysicalKeyboardKey');
        final usbHidUsage = D4.getRequiredArg<int>(positional, 0, 'usbHidUsage', 'PhysicalKeyboardKey');
        return $flutter_26.PhysicalKeyboardKey(usbHidUsage);
      },
    },
    getters: {
      'usbHidUsage': (visitor, target) => D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey').usbHidUsage,
      'debugName': (visitor, target) => D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey').debugName,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey').hashCode,
    },
    methods: {
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_26.PhysicalKeyboardKey>(target, 'PhysicalKeyboardKey');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    staticGetters: {
      'hyper': (visitor) => $flutter_26.PhysicalKeyboardKey.hyper,
      'superKey': (visitor) => $flutter_26.PhysicalKeyboardKey.superKey,
      'fn': (visitor) => $flutter_26.PhysicalKeyboardKey.fn,
      'fnLock': (visitor) => $flutter_26.PhysicalKeyboardKey.fnLock,
      'suspend': (visitor) => $flutter_26.PhysicalKeyboardKey.suspend,
      'resume': (visitor) => $flutter_26.PhysicalKeyboardKey.resume,
      'turbo': (visitor) => $flutter_26.PhysicalKeyboardKey.turbo,
      'privacyScreenToggle': (visitor) => $flutter_26.PhysicalKeyboardKey.privacyScreenToggle,
      'microphoneMuteToggle': (visitor) => $flutter_26.PhysicalKeyboardKey.microphoneMuteToggle,
      'sleep': (visitor) => $flutter_26.PhysicalKeyboardKey.sleep,
      'wakeUp': (visitor) => $flutter_26.PhysicalKeyboardKey.wakeUp,
      'displayToggleIntExt': (visitor) => $flutter_26.PhysicalKeyboardKey.displayToggleIntExt,
      'gameButton1': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton1,
      'gameButton2': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton2,
      'gameButton3': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton3,
      'gameButton4': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton4,
      'gameButton5': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton5,
      'gameButton6': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton6,
      'gameButton7': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton7,
      'gameButton8': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton8,
      'gameButton9': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton9,
      'gameButton10': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton10,
      'gameButton11': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton11,
      'gameButton12': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton12,
      'gameButton13': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton13,
      'gameButton14': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton14,
      'gameButton15': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton15,
      'gameButton16': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButton16,
      'gameButtonA': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonA,
      'gameButtonB': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonB,
      'gameButtonC': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonC,
      'gameButtonLeft1': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonLeft1,
      'gameButtonLeft2': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonLeft2,
      'gameButtonMode': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonMode,
      'gameButtonRight1': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonRight1,
      'gameButtonRight2': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonRight2,
      'gameButtonSelect': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonSelect,
      'gameButtonStart': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonStart,
      'gameButtonThumbLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonThumbLeft,
      'gameButtonThumbRight': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonThumbRight,
      'gameButtonX': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonX,
      'gameButtonY': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonY,
      'gameButtonZ': (visitor) => $flutter_26.PhysicalKeyboardKey.gameButtonZ,
      'usbReserved': (visitor) => $flutter_26.PhysicalKeyboardKey.usbReserved,
      'usbErrorRollOver': (visitor) => $flutter_26.PhysicalKeyboardKey.usbErrorRollOver,
      'usbPostFail': (visitor) => $flutter_26.PhysicalKeyboardKey.usbPostFail,
      'usbErrorUndefined': (visitor) => $flutter_26.PhysicalKeyboardKey.usbErrorUndefined,
      'keyA': (visitor) => $flutter_26.PhysicalKeyboardKey.keyA,
      'keyB': (visitor) => $flutter_26.PhysicalKeyboardKey.keyB,
      'keyC': (visitor) => $flutter_26.PhysicalKeyboardKey.keyC,
      'keyD': (visitor) => $flutter_26.PhysicalKeyboardKey.keyD,
      'keyE': (visitor) => $flutter_26.PhysicalKeyboardKey.keyE,
      'keyF': (visitor) => $flutter_26.PhysicalKeyboardKey.keyF,
      'keyG': (visitor) => $flutter_26.PhysicalKeyboardKey.keyG,
      'keyH': (visitor) => $flutter_26.PhysicalKeyboardKey.keyH,
      'keyI': (visitor) => $flutter_26.PhysicalKeyboardKey.keyI,
      'keyJ': (visitor) => $flutter_26.PhysicalKeyboardKey.keyJ,
      'keyK': (visitor) => $flutter_26.PhysicalKeyboardKey.keyK,
      'keyL': (visitor) => $flutter_26.PhysicalKeyboardKey.keyL,
      'keyM': (visitor) => $flutter_26.PhysicalKeyboardKey.keyM,
      'keyN': (visitor) => $flutter_26.PhysicalKeyboardKey.keyN,
      'keyO': (visitor) => $flutter_26.PhysicalKeyboardKey.keyO,
      'keyP': (visitor) => $flutter_26.PhysicalKeyboardKey.keyP,
      'keyQ': (visitor) => $flutter_26.PhysicalKeyboardKey.keyQ,
      'keyR': (visitor) => $flutter_26.PhysicalKeyboardKey.keyR,
      'keyS': (visitor) => $flutter_26.PhysicalKeyboardKey.keyS,
      'keyT': (visitor) => $flutter_26.PhysicalKeyboardKey.keyT,
      'keyU': (visitor) => $flutter_26.PhysicalKeyboardKey.keyU,
      'keyV': (visitor) => $flutter_26.PhysicalKeyboardKey.keyV,
      'keyW': (visitor) => $flutter_26.PhysicalKeyboardKey.keyW,
      'keyX': (visitor) => $flutter_26.PhysicalKeyboardKey.keyX,
      'keyY': (visitor) => $flutter_26.PhysicalKeyboardKey.keyY,
      'keyZ': (visitor) => $flutter_26.PhysicalKeyboardKey.keyZ,
      'digit1': (visitor) => $flutter_26.PhysicalKeyboardKey.digit1,
      'digit2': (visitor) => $flutter_26.PhysicalKeyboardKey.digit2,
      'digit3': (visitor) => $flutter_26.PhysicalKeyboardKey.digit3,
      'digit4': (visitor) => $flutter_26.PhysicalKeyboardKey.digit4,
      'digit5': (visitor) => $flutter_26.PhysicalKeyboardKey.digit5,
      'digit6': (visitor) => $flutter_26.PhysicalKeyboardKey.digit6,
      'digit7': (visitor) => $flutter_26.PhysicalKeyboardKey.digit7,
      'digit8': (visitor) => $flutter_26.PhysicalKeyboardKey.digit8,
      'digit9': (visitor) => $flutter_26.PhysicalKeyboardKey.digit9,
      'digit0': (visitor) => $flutter_26.PhysicalKeyboardKey.digit0,
      'enter': (visitor) => $flutter_26.PhysicalKeyboardKey.enter,
      'escape': (visitor) => $flutter_26.PhysicalKeyboardKey.escape,
      'backspace': (visitor) => $flutter_26.PhysicalKeyboardKey.backspace,
      'tab': (visitor) => $flutter_26.PhysicalKeyboardKey.tab,
      'space': (visitor) => $flutter_26.PhysicalKeyboardKey.space,
      'minus': (visitor) => $flutter_26.PhysicalKeyboardKey.minus,
      'equal': (visitor) => $flutter_26.PhysicalKeyboardKey.equal,
      'bracketLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.bracketLeft,
      'bracketRight': (visitor) => $flutter_26.PhysicalKeyboardKey.bracketRight,
      'backslash': (visitor) => $flutter_26.PhysicalKeyboardKey.backslash,
      'semicolon': (visitor) => $flutter_26.PhysicalKeyboardKey.semicolon,
      'quote': (visitor) => $flutter_26.PhysicalKeyboardKey.quote,
      'backquote': (visitor) => $flutter_26.PhysicalKeyboardKey.backquote,
      'comma': (visitor) => $flutter_26.PhysicalKeyboardKey.comma,
      'period': (visitor) => $flutter_26.PhysicalKeyboardKey.period,
      'slash': (visitor) => $flutter_26.PhysicalKeyboardKey.slash,
      'capsLock': (visitor) => $flutter_26.PhysicalKeyboardKey.capsLock,
      'f1': (visitor) => $flutter_26.PhysicalKeyboardKey.f1,
      'f2': (visitor) => $flutter_26.PhysicalKeyboardKey.f2,
      'f3': (visitor) => $flutter_26.PhysicalKeyboardKey.f3,
      'f4': (visitor) => $flutter_26.PhysicalKeyboardKey.f4,
      'f5': (visitor) => $flutter_26.PhysicalKeyboardKey.f5,
      'f6': (visitor) => $flutter_26.PhysicalKeyboardKey.f6,
      'f7': (visitor) => $flutter_26.PhysicalKeyboardKey.f7,
      'f8': (visitor) => $flutter_26.PhysicalKeyboardKey.f8,
      'f9': (visitor) => $flutter_26.PhysicalKeyboardKey.f9,
      'f10': (visitor) => $flutter_26.PhysicalKeyboardKey.f10,
      'f11': (visitor) => $flutter_26.PhysicalKeyboardKey.f11,
      'f12': (visitor) => $flutter_26.PhysicalKeyboardKey.f12,
      'printScreen': (visitor) => $flutter_26.PhysicalKeyboardKey.printScreen,
      'scrollLock': (visitor) => $flutter_26.PhysicalKeyboardKey.scrollLock,
      'pause': (visitor) => $flutter_26.PhysicalKeyboardKey.pause,
      'insert': (visitor) => $flutter_26.PhysicalKeyboardKey.insert,
      'home': (visitor) => $flutter_26.PhysicalKeyboardKey.home,
      'pageUp': (visitor) => $flutter_26.PhysicalKeyboardKey.pageUp,
      'delete': (visitor) => $flutter_26.PhysicalKeyboardKey.delete,
      'end': (visitor) => $flutter_26.PhysicalKeyboardKey.end,
      'pageDown': (visitor) => $flutter_26.PhysicalKeyboardKey.pageDown,
      'arrowRight': (visitor) => $flutter_26.PhysicalKeyboardKey.arrowRight,
      'arrowLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.arrowLeft,
      'arrowDown': (visitor) => $flutter_26.PhysicalKeyboardKey.arrowDown,
      'arrowUp': (visitor) => $flutter_26.PhysicalKeyboardKey.arrowUp,
      'numLock': (visitor) => $flutter_26.PhysicalKeyboardKey.numLock,
      'numpadDivide': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadDivide,
      'numpadMultiply': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadMultiply,
      'numpadSubtract': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadSubtract,
      'numpadAdd': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadAdd,
      'numpadEnter': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadEnter,
      'numpad1': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad1,
      'numpad2': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad2,
      'numpad3': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad3,
      'numpad4': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad4,
      'numpad5': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad5,
      'numpad6': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad6,
      'numpad7': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad7,
      'numpad8': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad8,
      'numpad9': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad9,
      'numpad0': (visitor) => $flutter_26.PhysicalKeyboardKey.numpad0,
      'numpadDecimal': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadDecimal,
      'intlBackslash': (visitor) => $flutter_26.PhysicalKeyboardKey.intlBackslash,
      'contextMenu': (visitor) => $flutter_26.PhysicalKeyboardKey.contextMenu,
      'power': (visitor) => $flutter_26.PhysicalKeyboardKey.power,
      'numpadEqual': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadEqual,
      'f13': (visitor) => $flutter_26.PhysicalKeyboardKey.f13,
      'f14': (visitor) => $flutter_26.PhysicalKeyboardKey.f14,
      'f15': (visitor) => $flutter_26.PhysicalKeyboardKey.f15,
      'f16': (visitor) => $flutter_26.PhysicalKeyboardKey.f16,
      'f17': (visitor) => $flutter_26.PhysicalKeyboardKey.f17,
      'f18': (visitor) => $flutter_26.PhysicalKeyboardKey.f18,
      'f19': (visitor) => $flutter_26.PhysicalKeyboardKey.f19,
      'f20': (visitor) => $flutter_26.PhysicalKeyboardKey.f20,
      'f21': (visitor) => $flutter_26.PhysicalKeyboardKey.f21,
      'f22': (visitor) => $flutter_26.PhysicalKeyboardKey.f22,
      'f23': (visitor) => $flutter_26.PhysicalKeyboardKey.f23,
      'f24': (visitor) => $flutter_26.PhysicalKeyboardKey.f24,
      'open': (visitor) => $flutter_26.PhysicalKeyboardKey.open,
      'help': (visitor) => $flutter_26.PhysicalKeyboardKey.help,
      'select': (visitor) => $flutter_26.PhysicalKeyboardKey.select,
      'again': (visitor) => $flutter_26.PhysicalKeyboardKey.again,
      'undo': (visitor) => $flutter_26.PhysicalKeyboardKey.undo,
      'cut': (visitor) => $flutter_26.PhysicalKeyboardKey.cut,
      'copy': (visitor) => $flutter_26.PhysicalKeyboardKey.copy,
      'paste': (visitor) => $flutter_26.PhysicalKeyboardKey.paste,
      'find': (visitor) => $flutter_26.PhysicalKeyboardKey.find,
      'audioVolumeMute': (visitor) => $flutter_26.PhysicalKeyboardKey.audioVolumeMute,
      'audioVolumeUp': (visitor) => $flutter_26.PhysicalKeyboardKey.audioVolumeUp,
      'audioVolumeDown': (visitor) => $flutter_26.PhysicalKeyboardKey.audioVolumeDown,
      'numpadComma': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadComma,
      'intlRo': (visitor) => $flutter_26.PhysicalKeyboardKey.intlRo,
      'kanaMode': (visitor) => $flutter_26.PhysicalKeyboardKey.kanaMode,
      'intlYen': (visitor) => $flutter_26.PhysicalKeyboardKey.intlYen,
      'convert': (visitor) => $flutter_26.PhysicalKeyboardKey.convert,
      'nonConvert': (visitor) => $flutter_26.PhysicalKeyboardKey.nonConvert,
      'lang1': (visitor) => $flutter_26.PhysicalKeyboardKey.lang1,
      'lang2': (visitor) => $flutter_26.PhysicalKeyboardKey.lang2,
      'lang3': (visitor) => $flutter_26.PhysicalKeyboardKey.lang3,
      'lang4': (visitor) => $flutter_26.PhysicalKeyboardKey.lang4,
      'lang5': (visitor) => $flutter_26.PhysicalKeyboardKey.lang5,
      'abort': (visitor) => $flutter_26.PhysicalKeyboardKey.abort,
      'props': (visitor) => $flutter_26.PhysicalKeyboardKey.props,
      'numpadParenLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadParenLeft,
      'numpadParenRight': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadParenRight,
      'numpadBackspace': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadBackspace,
      'numpadMemoryStore': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadMemoryStore,
      'numpadMemoryRecall': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadMemoryRecall,
      'numpadMemoryClear': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadMemoryClear,
      'numpadMemoryAdd': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadMemoryAdd,
      'numpadMemorySubtract': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadMemorySubtract,
      'numpadSignChange': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadSignChange,
      'numpadClear': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadClear,
      'numpadClearEntry': (visitor) => $flutter_26.PhysicalKeyboardKey.numpadClearEntry,
      'controlLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.controlLeft,
      'shiftLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.shiftLeft,
      'altLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.altLeft,
      'metaLeft': (visitor) => $flutter_26.PhysicalKeyboardKey.metaLeft,
      'controlRight': (visitor) => $flutter_26.PhysicalKeyboardKey.controlRight,
      'shiftRight': (visitor) => $flutter_26.PhysicalKeyboardKey.shiftRight,
      'altRight': (visitor) => $flutter_26.PhysicalKeyboardKey.altRight,
      'metaRight': (visitor) => $flutter_26.PhysicalKeyboardKey.metaRight,
      'info': (visitor) => $flutter_26.PhysicalKeyboardKey.info,
      'closedCaptionToggle': (visitor) => $flutter_26.PhysicalKeyboardKey.closedCaptionToggle,
      'brightnessUp': (visitor) => $flutter_26.PhysicalKeyboardKey.brightnessUp,
      'brightnessDown': (visitor) => $flutter_26.PhysicalKeyboardKey.brightnessDown,
      'brightnessToggle': (visitor) => $flutter_26.PhysicalKeyboardKey.brightnessToggle,
      'brightnessMinimum': (visitor) => $flutter_26.PhysicalKeyboardKey.brightnessMinimum,
      'brightnessMaximum': (visitor) => $flutter_26.PhysicalKeyboardKey.brightnessMaximum,
      'brightnessAuto': (visitor) => $flutter_26.PhysicalKeyboardKey.brightnessAuto,
      'kbdIllumUp': (visitor) => $flutter_26.PhysicalKeyboardKey.kbdIllumUp,
      'kbdIllumDown': (visitor) => $flutter_26.PhysicalKeyboardKey.kbdIllumDown,
      'mediaLast': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaLast,
      'launchPhone': (visitor) => $flutter_26.PhysicalKeyboardKey.launchPhone,
      'programGuide': (visitor) => $flutter_26.PhysicalKeyboardKey.programGuide,
      'exit': (visitor) => $flutter_26.PhysicalKeyboardKey.exit,
      'channelUp': (visitor) => $flutter_26.PhysicalKeyboardKey.channelUp,
      'channelDown': (visitor) => $flutter_26.PhysicalKeyboardKey.channelDown,
      'mediaPlay': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaPlay,
      'mediaPause': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaPause,
      'mediaRecord': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaRecord,
      'mediaFastForward': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaFastForward,
      'mediaRewind': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaRewind,
      'mediaTrackNext': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaTrackNext,
      'mediaTrackPrevious': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaTrackPrevious,
      'mediaStop': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaStop,
      'eject': (visitor) => $flutter_26.PhysicalKeyboardKey.eject,
      'mediaPlayPause': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaPlayPause,
      'speechInputToggle': (visitor) => $flutter_26.PhysicalKeyboardKey.speechInputToggle,
      'bassBoost': (visitor) => $flutter_26.PhysicalKeyboardKey.bassBoost,
      'mediaSelect': (visitor) => $flutter_26.PhysicalKeyboardKey.mediaSelect,
      'launchWordProcessor': (visitor) => $flutter_26.PhysicalKeyboardKey.launchWordProcessor,
      'launchSpreadsheet': (visitor) => $flutter_26.PhysicalKeyboardKey.launchSpreadsheet,
      'launchMail': (visitor) => $flutter_26.PhysicalKeyboardKey.launchMail,
      'launchContacts': (visitor) => $flutter_26.PhysicalKeyboardKey.launchContacts,
      'launchCalendar': (visitor) => $flutter_26.PhysicalKeyboardKey.launchCalendar,
      'launchApp2': (visitor) => $flutter_26.PhysicalKeyboardKey.launchApp2,
      'launchApp1': (visitor) => $flutter_26.PhysicalKeyboardKey.launchApp1,
      'launchInternetBrowser': (visitor) => $flutter_26.PhysicalKeyboardKey.launchInternetBrowser,
      'logOff': (visitor) => $flutter_26.PhysicalKeyboardKey.logOff,
      'lockScreen': (visitor) => $flutter_26.PhysicalKeyboardKey.lockScreen,
      'launchControlPanel': (visitor) => $flutter_26.PhysicalKeyboardKey.launchControlPanel,
      'selectTask': (visitor) => $flutter_26.PhysicalKeyboardKey.selectTask,
      'launchDocuments': (visitor) => $flutter_26.PhysicalKeyboardKey.launchDocuments,
      'spellCheck': (visitor) => $flutter_26.PhysicalKeyboardKey.spellCheck,
      'launchKeyboardLayout': (visitor) => $flutter_26.PhysicalKeyboardKey.launchKeyboardLayout,
      'launchScreenSaver': (visitor) => $flutter_26.PhysicalKeyboardKey.launchScreenSaver,
      'launchAudioBrowser': (visitor) => $flutter_26.PhysicalKeyboardKey.launchAudioBrowser,
      'launchAssistant': (visitor) => $flutter_26.PhysicalKeyboardKey.launchAssistant,
      'newKey': (visitor) => $flutter_26.PhysicalKeyboardKey.newKey,
      'close': (visitor) => $flutter_26.PhysicalKeyboardKey.close,
      'save': (visitor) => $flutter_26.PhysicalKeyboardKey.save,
      'print': (visitor) => $flutter_26.PhysicalKeyboardKey.print,
      'browserSearch': (visitor) => $flutter_26.PhysicalKeyboardKey.browserSearch,
      'browserHome': (visitor) => $flutter_26.PhysicalKeyboardKey.browserHome,
      'browserBack': (visitor) => $flutter_26.PhysicalKeyboardKey.browserBack,
      'browserForward': (visitor) => $flutter_26.PhysicalKeyboardKey.browserForward,
      'browserStop': (visitor) => $flutter_26.PhysicalKeyboardKey.browserStop,
      'browserRefresh': (visitor) => $flutter_26.PhysicalKeyboardKey.browserRefresh,
      'browserFavorites': (visitor) => $flutter_26.PhysicalKeyboardKey.browserFavorites,
      'zoomIn': (visitor) => $flutter_26.PhysicalKeyboardKey.zoomIn,
      'zoomOut': (visitor) => $flutter_26.PhysicalKeyboardKey.zoomOut,
      'zoomToggle': (visitor) => $flutter_26.PhysicalKeyboardKey.zoomToggle,
      'redo': (visitor) => $flutter_26.PhysicalKeyboardKey.redo,
      'mailReply': (visitor) => $flutter_26.PhysicalKeyboardKey.mailReply,
      'mailForward': (visitor) => $flutter_26.PhysicalKeyboardKey.mailForward,
      'mailSend': (visitor) => $flutter_26.PhysicalKeyboardKey.mailSend,
      'keyboardLayoutSelect': (visitor) => $flutter_26.PhysicalKeyboardKey.keyboardLayoutSelect,
      'showAllWindows': (visitor) => $flutter_26.PhysicalKeyboardKey.showAllWindows,
      'knownPhysicalKeys': (visitor) => $flutter_26.PhysicalKeyboardKey.knownPhysicalKeys,
    },
    staticMethods: {
      'findKeyByCode': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'findKeyByCode');
        final usageCode = D4.getRequiredArg<int>(positional, 0, 'usageCode', 'findKeyByCode');
        return $flutter_26.PhysicalKeyboardKey.findKeyByCode(usageCode);
      },
    },
    constructorSignatures: {
      '': 'const PhysicalKeyboardKey(int usbHidUsage)',
    },
    methodSignatures: {
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'usbHidUsage': 'int get usbHidUsage',
      'debugName': 'String? get debugName',
      'hashCode': 'int get hashCode',
    },
    staticMethodSignatures: {
      'findKeyByCode': 'PhysicalKeyboardKey? findKeyByCode(int usageCode)',
    },
    staticGetterSignatures: {
      'hyper': 'PhysicalKeyboardKey get hyper',
      'superKey': 'PhysicalKeyboardKey get superKey',
      'fn': 'PhysicalKeyboardKey get fn',
      'fnLock': 'PhysicalKeyboardKey get fnLock',
      'suspend': 'PhysicalKeyboardKey get suspend',
      'resume': 'PhysicalKeyboardKey get resume',
      'turbo': 'PhysicalKeyboardKey get turbo',
      'privacyScreenToggle': 'PhysicalKeyboardKey get privacyScreenToggle',
      'microphoneMuteToggle': 'PhysicalKeyboardKey get microphoneMuteToggle',
      'sleep': 'PhysicalKeyboardKey get sleep',
      'wakeUp': 'PhysicalKeyboardKey get wakeUp',
      'displayToggleIntExt': 'PhysicalKeyboardKey get displayToggleIntExt',
      'gameButton1': 'PhysicalKeyboardKey get gameButton1',
      'gameButton2': 'PhysicalKeyboardKey get gameButton2',
      'gameButton3': 'PhysicalKeyboardKey get gameButton3',
      'gameButton4': 'PhysicalKeyboardKey get gameButton4',
      'gameButton5': 'PhysicalKeyboardKey get gameButton5',
      'gameButton6': 'PhysicalKeyboardKey get gameButton6',
      'gameButton7': 'PhysicalKeyboardKey get gameButton7',
      'gameButton8': 'PhysicalKeyboardKey get gameButton8',
      'gameButton9': 'PhysicalKeyboardKey get gameButton9',
      'gameButton10': 'PhysicalKeyboardKey get gameButton10',
      'gameButton11': 'PhysicalKeyboardKey get gameButton11',
      'gameButton12': 'PhysicalKeyboardKey get gameButton12',
      'gameButton13': 'PhysicalKeyboardKey get gameButton13',
      'gameButton14': 'PhysicalKeyboardKey get gameButton14',
      'gameButton15': 'PhysicalKeyboardKey get gameButton15',
      'gameButton16': 'PhysicalKeyboardKey get gameButton16',
      'gameButtonA': 'PhysicalKeyboardKey get gameButtonA',
      'gameButtonB': 'PhysicalKeyboardKey get gameButtonB',
      'gameButtonC': 'PhysicalKeyboardKey get gameButtonC',
      'gameButtonLeft1': 'PhysicalKeyboardKey get gameButtonLeft1',
      'gameButtonLeft2': 'PhysicalKeyboardKey get gameButtonLeft2',
      'gameButtonMode': 'PhysicalKeyboardKey get gameButtonMode',
      'gameButtonRight1': 'PhysicalKeyboardKey get gameButtonRight1',
      'gameButtonRight2': 'PhysicalKeyboardKey get gameButtonRight2',
      'gameButtonSelect': 'PhysicalKeyboardKey get gameButtonSelect',
      'gameButtonStart': 'PhysicalKeyboardKey get gameButtonStart',
      'gameButtonThumbLeft': 'PhysicalKeyboardKey get gameButtonThumbLeft',
      'gameButtonThumbRight': 'PhysicalKeyboardKey get gameButtonThumbRight',
      'gameButtonX': 'PhysicalKeyboardKey get gameButtonX',
      'gameButtonY': 'PhysicalKeyboardKey get gameButtonY',
      'gameButtonZ': 'PhysicalKeyboardKey get gameButtonZ',
      'usbReserved': 'PhysicalKeyboardKey get usbReserved',
      'usbErrorRollOver': 'PhysicalKeyboardKey get usbErrorRollOver',
      'usbPostFail': 'PhysicalKeyboardKey get usbPostFail',
      'usbErrorUndefined': 'PhysicalKeyboardKey get usbErrorUndefined',
      'keyA': 'PhysicalKeyboardKey get keyA',
      'keyB': 'PhysicalKeyboardKey get keyB',
      'keyC': 'PhysicalKeyboardKey get keyC',
      'keyD': 'PhysicalKeyboardKey get keyD',
      'keyE': 'PhysicalKeyboardKey get keyE',
      'keyF': 'PhysicalKeyboardKey get keyF',
      'keyG': 'PhysicalKeyboardKey get keyG',
      'keyH': 'PhysicalKeyboardKey get keyH',
      'keyI': 'PhysicalKeyboardKey get keyI',
      'keyJ': 'PhysicalKeyboardKey get keyJ',
      'keyK': 'PhysicalKeyboardKey get keyK',
      'keyL': 'PhysicalKeyboardKey get keyL',
      'keyM': 'PhysicalKeyboardKey get keyM',
      'keyN': 'PhysicalKeyboardKey get keyN',
      'keyO': 'PhysicalKeyboardKey get keyO',
      'keyP': 'PhysicalKeyboardKey get keyP',
      'keyQ': 'PhysicalKeyboardKey get keyQ',
      'keyR': 'PhysicalKeyboardKey get keyR',
      'keyS': 'PhysicalKeyboardKey get keyS',
      'keyT': 'PhysicalKeyboardKey get keyT',
      'keyU': 'PhysicalKeyboardKey get keyU',
      'keyV': 'PhysicalKeyboardKey get keyV',
      'keyW': 'PhysicalKeyboardKey get keyW',
      'keyX': 'PhysicalKeyboardKey get keyX',
      'keyY': 'PhysicalKeyboardKey get keyY',
      'keyZ': 'PhysicalKeyboardKey get keyZ',
      'digit1': 'PhysicalKeyboardKey get digit1',
      'digit2': 'PhysicalKeyboardKey get digit2',
      'digit3': 'PhysicalKeyboardKey get digit3',
      'digit4': 'PhysicalKeyboardKey get digit4',
      'digit5': 'PhysicalKeyboardKey get digit5',
      'digit6': 'PhysicalKeyboardKey get digit6',
      'digit7': 'PhysicalKeyboardKey get digit7',
      'digit8': 'PhysicalKeyboardKey get digit8',
      'digit9': 'PhysicalKeyboardKey get digit9',
      'digit0': 'PhysicalKeyboardKey get digit0',
      'enter': 'PhysicalKeyboardKey get enter',
      'escape': 'PhysicalKeyboardKey get escape',
      'backspace': 'PhysicalKeyboardKey get backspace',
      'tab': 'PhysicalKeyboardKey get tab',
      'space': 'PhysicalKeyboardKey get space',
      'minus': 'PhysicalKeyboardKey get minus',
      'equal': 'PhysicalKeyboardKey get equal',
      'bracketLeft': 'PhysicalKeyboardKey get bracketLeft',
      'bracketRight': 'PhysicalKeyboardKey get bracketRight',
      'backslash': 'PhysicalKeyboardKey get backslash',
      'semicolon': 'PhysicalKeyboardKey get semicolon',
      'quote': 'PhysicalKeyboardKey get quote',
      'backquote': 'PhysicalKeyboardKey get backquote',
      'comma': 'PhysicalKeyboardKey get comma',
      'period': 'PhysicalKeyboardKey get period',
      'slash': 'PhysicalKeyboardKey get slash',
      'capsLock': 'PhysicalKeyboardKey get capsLock',
      'f1': 'PhysicalKeyboardKey get f1',
      'f2': 'PhysicalKeyboardKey get f2',
      'f3': 'PhysicalKeyboardKey get f3',
      'f4': 'PhysicalKeyboardKey get f4',
      'f5': 'PhysicalKeyboardKey get f5',
      'f6': 'PhysicalKeyboardKey get f6',
      'f7': 'PhysicalKeyboardKey get f7',
      'f8': 'PhysicalKeyboardKey get f8',
      'f9': 'PhysicalKeyboardKey get f9',
      'f10': 'PhysicalKeyboardKey get f10',
      'f11': 'PhysicalKeyboardKey get f11',
      'f12': 'PhysicalKeyboardKey get f12',
      'printScreen': 'PhysicalKeyboardKey get printScreen',
      'scrollLock': 'PhysicalKeyboardKey get scrollLock',
      'pause': 'PhysicalKeyboardKey get pause',
      'insert': 'PhysicalKeyboardKey get insert',
      'home': 'PhysicalKeyboardKey get home',
      'pageUp': 'PhysicalKeyboardKey get pageUp',
      'delete': 'PhysicalKeyboardKey get delete',
      'end': 'PhysicalKeyboardKey get end',
      'pageDown': 'PhysicalKeyboardKey get pageDown',
      'arrowRight': 'PhysicalKeyboardKey get arrowRight',
      'arrowLeft': 'PhysicalKeyboardKey get arrowLeft',
      'arrowDown': 'PhysicalKeyboardKey get arrowDown',
      'arrowUp': 'PhysicalKeyboardKey get arrowUp',
      'numLock': 'PhysicalKeyboardKey get numLock',
      'numpadDivide': 'PhysicalKeyboardKey get numpadDivide',
      'numpadMultiply': 'PhysicalKeyboardKey get numpadMultiply',
      'numpadSubtract': 'PhysicalKeyboardKey get numpadSubtract',
      'numpadAdd': 'PhysicalKeyboardKey get numpadAdd',
      'numpadEnter': 'PhysicalKeyboardKey get numpadEnter',
      'numpad1': 'PhysicalKeyboardKey get numpad1',
      'numpad2': 'PhysicalKeyboardKey get numpad2',
      'numpad3': 'PhysicalKeyboardKey get numpad3',
      'numpad4': 'PhysicalKeyboardKey get numpad4',
      'numpad5': 'PhysicalKeyboardKey get numpad5',
      'numpad6': 'PhysicalKeyboardKey get numpad6',
      'numpad7': 'PhysicalKeyboardKey get numpad7',
      'numpad8': 'PhysicalKeyboardKey get numpad8',
      'numpad9': 'PhysicalKeyboardKey get numpad9',
      'numpad0': 'PhysicalKeyboardKey get numpad0',
      'numpadDecimal': 'PhysicalKeyboardKey get numpadDecimal',
      'intlBackslash': 'PhysicalKeyboardKey get intlBackslash',
      'contextMenu': 'PhysicalKeyboardKey get contextMenu',
      'power': 'PhysicalKeyboardKey get power',
      'numpadEqual': 'PhysicalKeyboardKey get numpadEqual',
      'f13': 'PhysicalKeyboardKey get f13',
      'f14': 'PhysicalKeyboardKey get f14',
      'f15': 'PhysicalKeyboardKey get f15',
      'f16': 'PhysicalKeyboardKey get f16',
      'f17': 'PhysicalKeyboardKey get f17',
      'f18': 'PhysicalKeyboardKey get f18',
      'f19': 'PhysicalKeyboardKey get f19',
      'f20': 'PhysicalKeyboardKey get f20',
      'f21': 'PhysicalKeyboardKey get f21',
      'f22': 'PhysicalKeyboardKey get f22',
      'f23': 'PhysicalKeyboardKey get f23',
      'f24': 'PhysicalKeyboardKey get f24',
      'open': 'PhysicalKeyboardKey get open',
      'help': 'PhysicalKeyboardKey get help',
      'select': 'PhysicalKeyboardKey get select',
      'again': 'PhysicalKeyboardKey get again',
      'undo': 'PhysicalKeyboardKey get undo',
      'cut': 'PhysicalKeyboardKey get cut',
      'copy': 'PhysicalKeyboardKey get copy',
      'paste': 'PhysicalKeyboardKey get paste',
      'find': 'PhysicalKeyboardKey get find',
      'audioVolumeMute': 'PhysicalKeyboardKey get audioVolumeMute',
      'audioVolumeUp': 'PhysicalKeyboardKey get audioVolumeUp',
      'audioVolumeDown': 'PhysicalKeyboardKey get audioVolumeDown',
      'numpadComma': 'PhysicalKeyboardKey get numpadComma',
      'intlRo': 'PhysicalKeyboardKey get intlRo',
      'kanaMode': 'PhysicalKeyboardKey get kanaMode',
      'intlYen': 'PhysicalKeyboardKey get intlYen',
      'convert': 'PhysicalKeyboardKey get convert',
      'nonConvert': 'PhysicalKeyboardKey get nonConvert',
      'lang1': 'PhysicalKeyboardKey get lang1',
      'lang2': 'PhysicalKeyboardKey get lang2',
      'lang3': 'PhysicalKeyboardKey get lang3',
      'lang4': 'PhysicalKeyboardKey get lang4',
      'lang5': 'PhysicalKeyboardKey get lang5',
      'abort': 'PhysicalKeyboardKey get abort',
      'props': 'PhysicalKeyboardKey get props',
      'numpadParenLeft': 'PhysicalKeyboardKey get numpadParenLeft',
      'numpadParenRight': 'PhysicalKeyboardKey get numpadParenRight',
      'numpadBackspace': 'PhysicalKeyboardKey get numpadBackspace',
      'numpadMemoryStore': 'PhysicalKeyboardKey get numpadMemoryStore',
      'numpadMemoryRecall': 'PhysicalKeyboardKey get numpadMemoryRecall',
      'numpadMemoryClear': 'PhysicalKeyboardKey get numpadMemoryClear',
      'numpadMemoryAdd': 'PhysicalKeyboardKey get numpadMemoryAdd',
      'numpadMemorySubtract': 'PhysicalKeyboardKey get numpadMemorySubtract',
      'numpadSignChange': 'PhysicalKeyboardKey get numpadSignChange',
      'numpadClear': 'PhysicalKeyboardKey get numpadClear',
      'numpadClearEntry': 'PhysicalKeyboardKey get numpadClearEntry',
      'controlLeft': 'PhysicalKeyboardKey get controlLeft',
      'shiftLeft': 'PhysicalKeyboardKey get shiftLeft',
      'altLeft': 'PhysicalKeyboardKey get altLeft',
      'metaLeft': 'PhysicalKeyboardKey get metaLeft',
      'controlRight': 'PhysicalKeyboardKey get controlRight',
      'shiftRight': 'PhysicalKeyboardKey get shiftRight',
      'altRight': 'PhysicalKeyboardKey get altRight',
      'metaRight': 'PhysicalKeyboardKey get metaRight',
      'info': 'PhysicalKeyboardKey get info',
      'closedCaptionToggle': 'PhysicalKeyboardKey get closedCaptionToggle',
      'brightnessUp': 'PhysicalKeyboardKey get brightnessUp',
      'brightnessDown': 'PhysicalKeyboardKey get brightnessDown',
      'brightnessToggle': 'PhysicalKeyboardKey get brightnessToggle',
      'brightnessMinimum': 'PhysicalKeyboardKey get brightnessMinimum',
      'brightnessMaximum': 'PhysicalKeyboardKey get brightnessMaximum',
      'brightnessAuto': 'PhysicalKeyboardKey get brightnessAuto',
      'kbdIllumUp': 'PhysicalKeyboardKey get kbdIllumUp',
      'kbdIllumDown': 'PhysicalKeyboardKey get kbdIllumDown',
      'mediaLast': 'PhysicalKeyboardKey get mediaLast',
      'launchPhone': 'PhysicalKeyboardKey get launchPhone',
      'programGuide': 'PhysicalKeyboardKey get programGuide',
      'exit': 'PhysicalKeyboardKey get exit',
      'channelUp': 'PhysicalKeyboardKey get channelUp',
      'channelDown': 'PhysicalKeyboardKey get channelDown',
      'mediaPlay': 'PhysicalKeyboardKey get mediaPlay',
      'mediaPause': 'PhysicalKeyboardKey get mediaPause',
      'mediaRecord': 'PhysicalKeyboardKey get mediaRecord',
      'mediaFastForward': 'PhysicalKeyboardKey get mediaFastForward',
      'mediaRewind': 'PhysicalKeyboardKey get mediaRewind',
      'mediaTrackNext': 'PhysicalKeyboardKey get mediaTrackNext',
      'mediaTrackPrevious': 'PhysicalKeyboardKey get mediaTrackPrevious',
      'mediaStop': 'PhysicalKeyboardKey get mediaStop',
      'eject': 'PhysicalKeyboardKey get eject',
      'mediaPlayPause': 'PhysicalKeyboardKey get mediaPlayPause',
      'speechInputToggle': 'PhysicalKeyboardKey get speechInputToggle',
      'bassBoost': 'PhysicalKeyboardKey get bassBoost',
      'mediaSelect': 'PhysicalKeyboardKey get mediaSelect',
      'launchWordProcessor': 'PhysicalKeyboardKey get launchWordProcessor',
      'launchSpreadsheet': 'PhysicalKeyboardKey get launchSpreadsheet',
      'launchMail': 'PhysicalKeyboardKey get launchMail',
      'launchContacts': 'PhysicalKeyboardKey get launchContacts',
      'launchCalendar': 'PhysicalKeyboardKey get launchCalendar',
      'launchApp2': 'PhysicalKeyboardKey get launchApp2',
      'launchApp1': 'PhysicalKeyboardKey get launchApp1',
      'launchInternetBrowser': 'PhysicalKeyboardKey get launchInternetBrowser',
      'logOff': 'PhysicalKeyboardKey get logOff',
      'lockScreen': 'PhysicalKeyboardKey get lockScreen',
      'launchControlPanel': 'PhysicalKeyboardKey get launchControlPanel',
      'selectTask': 'PhysicalKeyboardKey get selectTask',
      'launchDocuments': 'PhysicalKeyboardKey get launchDocuments',
      'spellCheck': 'PhysicalKeyboardKey get spellCheck',
      'launchKeyboardLayout': 'PhysicalKeyboardKey get launchKeyboardLayout',
      'launchScreenSaver': 'PhysicalKeyboardKey get launchScreenSaver',
      'launchAudioBrowser': 'PhysicalKeyboardKey get launchAudioBrowser',
      'launchAssistant': 'PhysicalKeyboardKey get launchAssistant',
      'newKey': 'PhysicalKeyboardKey get newKey',
      'close': 'PhysicalKeyboardKey get close',
      'save': 'PhysicalKeyboardKey get save',
      'print': 'PhysicalKeyboardKey get print',
      'browserSearch': 'PhysicalKeyboardKey get browserSearch',
      'browserHome': 'PhysicalKeyboardKey get browserHome',
      'browserBack': 'PhysicalKeyboardKey get browserBack',
      'browserForward': 'PhysicalKeyboardKey get browserForward',
      'browserStop': 'PhysicalKeyboardKey get browserStop',
      'browserRefresh': 'PhysicalKeyboardKey get browserRefresh',
      'browserFavorites': 'PhysicalKeyboardKey get browserFavorites',
      'zoomIn': 'PhysicalKeyboardKey get zoomIn',
      'zoomOut': 'PhysicalKeyboardKey get zoomOut',
      'zoomToggle': 'PhysicalKeyboardKey get zoomToggle',
      'redo': 'PhysicalKeyboardKey get redo',
      'mailReply': 'PhysicalKeyboardKey get mailReply',
      'mailForward': 'PhysicalKeyboardKey get mailForward',
      'mailSend': 'PhysicalKeyboardKey get mailSend',
      'keyboardLayoutSelect': 'PhysicalKeyboardKey get keyboardLayoutSelect',
      'showAllWindows': 'PhysicalKeyboardKey get showAllWindows',
      'knownPhysicalKeys': 'Iterable<PhysicalKeyboardKey> get knownPhysicalKeys',
    },
  );
}

// =============================================================================
// KeyEvent Bridge
// =============================================================================

BridgedClass _createKeyEventBridge() {
  return BridgedClass(
    nativeType: $flutter_24.KeyEvent,
    name: 'KeyEvent',
    isAssignable: (v) => v is $flutter_24.KeyEvent,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'physicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent').physicalKey,
      'logicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent').logicalKey,
      'character': (visitor, target) => D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent').character,
      'timeStamp': (visitor, target) => D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent').timeStamp,
      'deviceType': (visitor, target) => D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent').deviceType,
      'synthesized': (visitor, target) => D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent').synthesized,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyEvent>(target, 'KeyEvent');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'physicalKey': 'PhysicalKeyboardKey get physicalKey',
      'logicalKey': 'LogicalKeyboardKey get logicalKey',
      'character': 'String? get character',
      'timeStamp': 'Duration get timeStamp',
      'deviceType': 'InvalidType get deviceType',
      'synthesized': 'bool get synthesized',
    },
  );
}

// =============================================================================
// KeyDownEvent Bridge
// =============================================================================

BridgedClass _createKeyDownEventBridge() {
  return BridgedClass(
    nativeType: $flutter_24.KeyDownEvent,
    name: 'KeyDownEvent',
    isAssignable: (v) => v is $flutter_24.KeyDownEvent,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final physicalKey = D4.getRequiredNamedArg<$flutter_26.PhysicalKeyboardKey>(named, 'physicalKey', 'KeyDownEvent');
        final logicalKey = D4.getRequiredNamedArg<$flutter_26.LogicalKeyboardKey>(named, 'logicalKey', 'KeyDownEvent');
        final character = D4.getOptionalNamedArg<String?>(named, 'character');
        final timeStamp = D4.getRequiredNamedArg<Duration>(named, 'timeStamp', 'KeyDownEvent');
        final synthesized = D4.getNamedArgWithDefault<bool>(named, 'synthesized', false);
        if (!named.containsKey('deviceType')) {
          return $flutter_24.KeyDownEvent(physicalKey: physicalKey, logicalKey: logicalKey, character: character, timeStamp: timeStamp, synthesized: synthesized);
        }
        if (named.containsKey('deviceType')) {
          final deviceType = D4.getRequiredNamedArg<dynamic>(named, 'deviceType', 'KeyDownEvent');
          return $flutter_24.KeyDownEvent(physicalKey: physicalKey, logicalKey: logicalKey, character: character, timeStamp: timeStamp, synthesized: synthesized, deviceType: deviceType);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'physicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent').physicalKey,
      'logicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent').logicalKey,
      'character': (visitor, target) => D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent').character,
      'timeStamp': (visitor, target) => D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent').timeStamp,
      'deviceType': (visitor, target) => D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent').deviceType,
      'synthesized': (visitor, target) => D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent').synthesized,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyDownEvent>(target, 'KeyDownEvent');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
    },
    constructorSignatures: {
      '': 'const KeyDownEvent({required PhysicalKeyboardKey physicalKey, required LogicalKeyboardKey logicalKey, String? character, required Duration timeStamp, bool synthesized = false, InvalidType deviceType})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'physicalKey': 'PhysicalKeyboardKey get physicalKey',
      'logicalKey': 'LogicalKeyboardKey get logicalKey',
      'character': 'String? get character',
      'timeStamp': 'Duration get timeStamp',
      'deviceType': 'InvalidType get deviceType',
      'synthesized': 'bool get synthesized',
    },
  );
}

// =============================================================================
// KeyUpEvent Bridge
// =============================================================================

BridgedClass _createKeyUpEventBridge() {
  return BridgedClass(
    nativeType: $flutter_24.KeyUpEvent,
    name: 'KeyUpEvent',
    isAssignable: (v) => v is $flutter_24.KeyUpEvent,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final physicalKey = D4.getRequiredNamedArg<$flutter_26.PhysicalKeyboardKey>(named, 'physicalKey', 'KeyUpEvent');
        final logicalKey = D4.getRequiredNamedArg<$flutter_26.LogicalKeyboardKey>(named, 'logicalKey', 'KeyUpEvent');
        final timeStamp = D4.getRequiredNamedArg<Duration>(named, 'timeStamp', 'KeyUpEvent');
        final synthesized = D4.getNamedArgWithDefault<bool>(named, 'synthesized', false);
        if (!named.containsKey('deviceType')) {
          return $flutter_24.KeyUpEvent(physicalKey: physicalKey, logicalKey: logicalKey, timeStamp: timeStamp, synthesized: synthesized);
        }
        if (named.containsKey('deviceType')) {
          final deviceType = D4.getRequiredNamedArg<dynamic>(named, 'deviceType', 'KeyUpEvent');
          return $flutter_24.KeyUpEvent(physicalKey: physicalKey, logicalKey: logicalKey, timeStamp: timeStamp, synthesized: synthesized, deviceType: deviceType);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'physicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent').physicalKey,
      'logicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent').logicalKey,
      'character': (visitor, target) => D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent').character,
      'timeStamp': (visitor, target) => D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent').timeStamp,
      'deviceType': (visitor, target) => D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent').deviceType,
      'synthesized': (visitor, target) => D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent').synthesized,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyUpEvent>(target, 'KeyUpEvent');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
    },
    constructorSignatures: {
      '': 'const KeyUpEvent({required PhysicalKeyboardKey physicalKey, required LogicalKeyboardKey logicalKey, required Duration timeStamp, bool synthesized = false, InvalidType deviceType})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'physicalKey': 'PhysicalKeyboardKey get physicalKey',
      'logicalKey': 'LogicalKeyboardKey get logicalKey',
      'character': 'String? get character',
      'timeStamp': 'Duration get timeStamp',
      'deviceType': 'InvalidType get deviceType',
      'synthesized': 'bool get synthesized',
    },
  );
}

// =============================================================================
// KeyRepeatEvent Bridge
// =============================================================================

BridgedClass _createKeyRepeatEventBridge() {
  return BridgedClass(
    nativeType: $flutter_24.KeyRepeatEvent,
    name: 'KeyRepeatEvent',
    isAssignable: (v) => v is $flutter_24.KeyRepeatEvent,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        final physicalKey = D4.getRequiredNamedArg<$flutter_26.PhysicalKeyboardKey>(named, 'physicalKey', 'KeyRepeatEvent');
        final logicalKey = D4.getRequiredNamedArg<$flutter_26.LogicalKeyboardKey>(named, 'logicalKey', 'KeyRepeatEvent');
        final character = D4.getOptionalNamedArg<String?>(named, 'character');
        final timeStamp = D4.getRequiredNamedArg<Duration>(named, 'timeStamp', 'KeyRepeatEvent');
        if (!named.containsKey('deviceType')) {
          return $flutter_24.KeyRepeatEvent(physicalKey: physicalKey, logicalKey: logicalKey, character: character, timeStamp: timeStamp);
        }
        if (named.containsKey('deviceType')) {
          final deviceType = D4.getRequiredNamedArg<dynamic>(named, 'deviceType', 'KeyRepeatEvent');
          return $flutter_24.KeyRepeatEvent(physicalKey: physicalKey, logicalKey: logicalKey, character: character, timeStamp: timeStamp, deviceType: deviceType);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'physicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent').physicalKey,
      'logicalKey': (visitor, target) => D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent').logicalKey,
      'character': (visitor, target) => D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent').character,
      'timeStamp': (visitor, target) => D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent').timeStamp,
      'deviceType': (visitor, target) => D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent').deviceType,
      'synthesized': (visitor, target) => D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent').synthesized,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.KeyRepeatEvent>(target, 'KeyRepeatEvent');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
    },
    constructorSignatures: {
      '': 'const KeyRepeatEvent({required PhysicalKeyboardKey physicalKey, required LogicalKeyboardKey logicalKey, String? character, required Duration timeStamp, InvalidType deviceType})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'physicalKey': 'PhysicalKeyboardKey get physicalKey',
      'logicalKey': 'LogicalKeyboardKey get logicalKey',
      'character': 'String? get character',
      'timeStamp': 'Duration get timeStamp',
      'deviceType': 'InvalidType get deviceType',
      'synthesized': 'bool get synthesized',
    },
  );
}

// =============================================================================
// HardwareKeyboard Bridge
// =============================================================================

BridgedClass _createHardwareKeyboardBridge() {
  return BridgedClass(
    nativeType: $flutter_24.HardwareKeyboard,
    name: 'HardwareKeyboard',
    isAssignable: (v) => v is $flutter_24.HardwareKeyboard,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_24.HardwareKeyboard();
      },
    },
    getters: {
      'physicalKeysPressed': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').physicalKeysPressed,
      'logicalKeysPressed': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').logicalKeysPressed,
      'lockModesEnabled': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').lockModesEnabled,
      'isControlPressed': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').isControlPressed,
      'isShiftPressed': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').isShiftPressed,
      'isAltPressed': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').isAltPressed,
      'isMetaPressed': (visitor, target) => D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard').isMetaPressed,
    },
    methods: {
      'lookUpLayout': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        D4.requireMinArgs(positional, 1, 'lookUpLayout');
        final physicalKey = D4.getRequiredArg<$flutter_26.PhysicalKeyboardKey>(positional, 0, 'physicalKey', 'lookUpLayout');
        return t.lookUpLayout(physicalKey);
      },
      'isLogicalKeyPressed': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        D4.requireMinArgs(positional, 1, 'isLogicalKeyPressed');
        final key = D4.getRequiredArg<$flutter_26.LogicalKeyboardKey>(positional, 0, 'key', 'isLogicalKeyPressed');
        return t.isLogicalKeyPressed(key);
      },
      'isPhysicalKeyPressed': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        D4.requireMinArgs(positional, 1, 'isPhysicalKeyPressed');
        final key = D4.getRequiredArg<$flutter_26.PhysicalKeyboardKey>(positional, 0, 'key', 'isPhysicalKeyPressed');
        return t.isPhysicalKeyPressed(key);
      },
      'addHandler': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        D4.requireMinArgs(positional, 1, 'addHandler');
        if (positional.isEmpty) {
          throw ArgumentError('addHandler: Missing required argument "handler" at position 0');
        }
        final handlerRaw = positional[0];
        t.addHandler((($flutter_24.KeyEvent p0) { return D4.callInterpreterCallback(visitor!, handlerRaw, [p0]) as bool; }) as bool Function($flutter_24.KeyEvent));
        return null;
      },
      'removeHandler': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        D4.requireMinArgs(positional, 1, 'removeHandler');
        if (positional.isEmpty) {
          throw ArgumentError('removeHandler: Missing required argument "handler" at position 0');
        }
        final handlerRaw = positional[0];
        t.removeHandler((($flutter_24.KeyEvent p0) { return D4.callInterpreterCallback(visitor!, handlerRaw, [p0]) as bool; }) as bool Function($flutter_24.KeyEvent));
        return null;
      },
      'syncKeyboardState': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        return t.syncKeyboardState();
      },
      'handleKeyEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        D4.requireMinArgs(positional, 1, 'handleKeyEvent');
        final event = D4.getRequiredArg<$flutter_24.KeyEvent>(positional, 0, 'event', 'handleKeyEvent');
        return t.handleKeyEvent(event);
      },
      'clearState': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_24.HardwareKeyboard>(target, 'HardwareKeyboard');
        t.clearState();
        return null;
      },
    },
    staticGetters: {
      'instance': (visitor) => $flutter_24.HardwareKeyboard.instance,
    },
    constructorSignatures: {
      '': 'HardwareKeyboard()',
    },
    methodSignatures: {
      'lookUpLayout': 'LogicalKeyboardKey? lookUpLayout(PhysicalKeyboardKey physicalKey)',
      'isLogicalKeyPressed': 'bool isLogicalKeyPressed(LogicalKeyboardKey key)',
      'isPhysicalKeyPressed': 'bool isPhysicalKeyPressed(PhysicalKeyboardKey key)',
      'addHandler': 'void addHandler(KeyEventCallback handler)',
      'removeHandler': 'void removeHandler(KeyEventCallback handler)',
      'syncKeyboardState': 'Future<void> syncKeyboardState()',
      'handleKeyEvent': 'bool handleKeyEvent(KeyEvent event)',
      'clearState': 'void clearState()',
    },
    getterSignatures: {
      'physicalKeysPressed': 'Set<PhysicalKeyboardKey> get physicalKeysPressed',
      'logicalKeysPressed': 'Set<LogicalKeyboardKey> get logicalKeysPressed',
      'lockModesEnabled': 'Set<KeyboardLockMode> get lockModesEnabled',
      'isControlPressed': 'bool get isControlPressed',
      'isShiftPressed': 'bool get isShiftPressed',
      'isAltPressed': 'bool get isAltPressed',
      'isMetaPressed': 'bool get isMetaPressed',
    },
    staticGetterSignatures: {
      'instance': 'HardwareKeyboard get instance',
    },
  );
}

// =============================================================================
// RestorationManager Bridge
// =============================================================================

BridgedClass _createRestorationManagerBridge() {
  return BridgedClass(
    nativeType: $flutter_38.RestorationManager,
    name: 'RestorationManager',
    isAssignable: (v) => v is $flutter_38.RestorationManager,
    hierarchyDepth: 2,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_38.RestorationManager();
      },
    },
    getters: {
      'rootBucket': (visitor, target) => D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager').rootBucket,
      'isReplacing': (visitor, target) => D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager').isReplacing,
      'hasListeners': (visitor, target) => D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager').hasListeners,
    },
    methods: {
      'initChannels': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        t.initChannels();
        return null;
      },
      'handleRestorationUpdateFromEngine': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        final enabled = D4.getRequiredNamedArg<bool>(named, 'enabled', 'handleRestorationUpdateFromEngine');
        final data = D4.getRequiredNamedArg<Uint8List?>(named, 'data', 'handleRestorationUpdateFromEngine');
        t.handleRestorationUpdateFromEngine(enabled: enabled, data: data);
        return null;
      },
      'sendToEngine': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        D4.requireMinArgs(positional, 1, 'sendToEngine');
        final encodedData = D4.getRequiredArg<Uint8List>(positional, 0, 'encodedData', 'sendToEngine');
        return t.sendToEngine(encodedData);
      },
      'scheduleSerializationFor': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        D4.requireMinArgs(positional, 1, 'scheduleSerializationFor');
        final bucket = D4.getRequiredArg<$flutter_38.RestorationBucket>(positional, 0, 'bucket', 'scheduleSerializationFor');
        t.scheduleSerializationFor(bucket);
        return null;
      },
      'unscheduleSerializationFor': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        D4.requireMinArgs(positional, 1, 'unscheduleSerializationFor');
        final bucket = D4.getRequiredArg<$flutter_38.RestorationBucket>(positional, 0, 'bucket', 'unscheduleSerializationFor');
        t.unscheduleSerializationFor(bucket);
        return null;
      },
      'flushData': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        t.flushData();
        return null;
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        (t as dynamic).dispose();
        return null;
      },
      'addListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        D4.requireMinArgs(positional, 1, 'addListener');
        final listener = D4.getRequiredArg<dynamic>(positional, 0, 'listener', 'addListener');
        t.addListener(listener);
        return null;
      },
      'removeListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        D4.requireMinArgs(positional, 1, 'removeListener');
        final listener = D4.getRequiredArg<dynamic>(positional, 0, 'listener', 'removeListener');
        t.removeListener(listener);
        return null;
      },
      'notifyListeners': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationManager>(target, 'RestorationManager');
        t.notifyListeners();
        return null;
      },
    },
    constructorSignatures: {
      '': 'RestorationManager()',
    },
    methodSignatures: {
      'initChannels': 'void initChannels()',
      'handleRestorationUpdateFromEngine': 'void handleRestorationUpdateFromEngine({required bool enabled, required Uint8List? data})',
      'sendToEngine': 'Future<void> sendToEngine(Uint8List encodedData)',
      'scheduleSerializationFor': 'void scheduleSerializationFor(RestorationBucket bucket)',
      'unscheduleSerializationFor': 'void unscheduleSerializationFor(RestorationBucket bucket)',
      'flushData': 'void flushData()',
      'dispose': 'void dispose()',
      'addListener': 'void addListener(InvalidType listener)',
      'removeListener': 'void removeListener(InvalidType listener)',
      'notifyListeners': 'void notifyListeners()',
    },
    getterSignatures: {
      'rootBucket': 'Future<RestorationBucket?> get rootBucket',
      'isReplacing': 'bool get isReplacing',
      'hasListeners': 'bool get hasListeners',
    },
  );
}

// =============================================================================
// RestorationBucket Bridge
// =============================================================================

BridgedClass _createRestorationBucketBridge() {
  return BridgedClass(
    nativeType: $flutter_38.RestorationBucket,
    name: 'RestorationBucket',
    isAssignable: (v) => v is $flutter_38.RestorationBucket,
    constructors: {
      'empty': (visitor, positional, named) {
        final restorationId = D4.getRequiredNamedArg<String>(named, 'restorationId', 'RestorationBucket');
        final debugOwner = D4.getRequiredNamedArg<Object?>(named, 'debugOwner', 'RestorationBucket');
        return $flutter_38.RestorationBucket.empty(restorationId: restorationId, debugOwner: debugOwner);
      },
      'root': (visitor, positional, named) {
        final manager = D4.getRequiredNamedArg<$flutter_38.RestorationManager>(named, 'manager', 'RestorationBucket');
        if (!named.containsKey('rawData')) {
          throw ArgumentError('RestorationBucket: Missing required named argument "rawData"');
        }
        final rawData = D4.coerceMapOrNull<Object?, Object?>(named['rawData'], 'rawData');
        return $flutter_38.RestorationBucket.root(manager: manager, rawData: rawData);
      },
      'child': (visitor, positional, named) {
        final restorationId = D4.getRequiredNamedArg<String>(named, 'restorationId', 'RestorationBucket');
        final parent = D4.getRequiredNamedArg<$flutter_38.RestorationBucket>(named, 'parent', 'RestorationBucket');
        final debugOwner = D4.getRequiredNamedArg<Object?>(named, 'debugOwner', 'RestorationBucket');
        return $flutter_38.RestorationBucket.child(restorationId: restorationId, parent: parent, debugOwner: debugOwner);
      },
    },
    getters: {
      'debugOwner': (visitor, target) => D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket').debugOwner,
      'isReplacing': (visitor, target) => D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket').isReplacing,
      'restorationId': (visitor, target) => D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket').restorationId,
    },
    methods: {
      'read': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 1, 'read');
        final restorationId = D4.getRequiredArg<String>(positional, 0, 'restorationId', 'read');
        return t.read(restorationId);
      },
      'write': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 2, 'write');
        final restorationId = D4.getRequiredArg<String>(positional, 0, 'restorationId', 'write');
        final value = D4.getRequiredArg<dynamic>(positional, 1, 'value', 'write');
        t.write(restorationId, value);
        return null;
      },
      'remove': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 1, 'remove');
        final restorationId = D4.getRequiredArg<String>(positional, 0, 'restorationId', 'remove');
        return t.remove(restorationId);
      },
      'contains': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 1, 'contains');
        final restorationId = D4.getRequiredArg<String>(positional, 0, 'restorationId', 'contains');
        return t.contains(restorationId);
      },
      'claimChild': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 1, 'claimChild');
        final restorationId = D4.getRequiredArg<String>(positional, 0, 'restorationId', 'claimChild');
        final debugOwner = D4.getRequiredNamedArg<Object?>(named, 'debugOwner', 'claimChild');
        return t.claimChild(restorationId, debugOwner: debugOwner);
      },
      'adoptChild': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 1, 'adoptChild');
        final child = D4.getRequiredArg<$flutter_38.RestorationBucket>(positional, 0, 'child', 'adoptChild');
        t.adoptChild(child);
        return null;
      },
      'finalize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        t.finalize();
        return null;
      },
      'rename': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        D4.requireMinArgs(positional, 1, 'rename');
        final newRestorationId = D4.getRequiredArg<String>(positional, 0, 'newRestorationId', 'rename');
        t.rename(newRestorationId);
        return null;
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        (t as dynamic).dispose();
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_38.RestorationBucket>(target, 'RestorationBucket');
        return t.toString();
      },
    },
    constructorSignatures: {
      'empty': 'RestorationBucket.empty({required String restorationId, required Object? debugOwner})',
      'root': 'RestorationBucket.root({required RestorationManager manager, required Map<Object?, Object?>? rawData})',
      'child': 'RestorationBucket.child({required String restorationId, required RestorationBucket parent, required Object? debugOwner})',
    },
    methodSignatures: {
      'read': 'P? read(String restorationId)',
      'write': 'void write(String restorationId, P value)',
      'remove': 'P? remove(String restorationId)',
      'contains': 'bool contains(String restorationId)',
      'claimChild': 'RestorationBucket claimChild(String restorationId, {required Object? debugOwner})',
      'adoptChild': 'void adoptChild(RestorationBucket child)',
      'finalize': 'void finalize()',
      'rename': 'void rename(String newRestorationId)',
      'dispose': 'void dispose()',
      'toString': 'String toString()',
    },
    getterSignatures: {
      'debugOwner': 'Object? get debugOwner',
      'isReplacing': 'bool get isReplacing',
      'restorationId': 'String get restorationId',
    },
  );
}

// =============================================================================
// ServicesBinding Bridge
// =============================================================================

BridgedClass _createServicesBindingBridge() {
  return BridgedClass(
    nativeType: $flutter_15.ServicesBinding,
    name: 'ServicesBinding',
    isAssignable: (v) => v is $flutter_15.ServicesBinding,
    hierarchyDepth: 2,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'accessibilityFocus': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').accessibilityFocus,
      'keyboard': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').keyboard,
      'keyEventManager': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').keyEventManager,
      'defaultBinaryMessenger': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').defaultBinaryMessenger,
      'channelBuffers': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').channelBuffers,
      'restorationManager': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').restorationManager,
      'window': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').window,
      'platformDispatcher': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').platformDispatcher,
      'locked': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').locked,
      'lifecycleState': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').lifecycleState,
      'schedulingStrategy': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').schedulingStrategy,
      'transientCallbackCount': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').transientCallbackCount,
      'endOfFrame': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').endOfFrame,
      'hasScheduledFrame': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').hasScheduledFrame,
      'schedulerPhase': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').schedulerPhase,
      'framesEnabled': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').framesEnabled,
      'currentFrameTimeStamp': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').currentFrameTimeStamp,
      'currentSystemFrameTimeStamp': (visitor, target) => D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').currentSystemFrameTimeStamp,
    },
    setters: {
      'schedulingStrategy': (visitor, target, value) {
        final schedulingStrategyRaw = D4.extractBridgedArgOrNull<dynamic>(value, 'schedulingStrategy');
        D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding').schedulingStrategy = ({required int priority, required $flutter_8.SchedulerBinding scheduler}) { return D4.callInterpreterCallback(visitor!, schedulingStrategyRaw, [], {'priority': priority, 'scheduler': scheduler}) as bool; };
      },
    },
    methods: {
      'initInstances': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.initInstances();
        return null;
      },
      'createBinaryMessenger': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.createBinaryMessenger();
      },
      'handleMemoryPressure': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.handleMemoryPressure();
        return null;
      },
      'handleSystemMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'handleSystemMessage');
        final systemMessage = D4.getRequiredArg<Object>(positional, 0, 'systemMessage', 'handleSystemMessage');
        return t.handleSystemMessage(systemMessage);
      },
      'initLicenses': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.initLicenses();
        return null;
      },
      'initServiceExtensions': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        (t as dynamic).initServiceExtensions();
        return null;
      },
      'evict': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'evict');
        final asset = D4.getRequiredArg<String>(positional, 0, 'asset', 'evict');
        t.evict(asset);
        return null;
      },
      'readInitialLifecycleStateFromNativeWindow': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.readInitialLifecycleStateFromNativeWindow();
        return null;
      },
      'handleViewFocusChanged': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'handleViewFocusChanged');
        final event = D4.getRequiredArg<dynamic>(positional, 0, 'event', 'handleViewFocusChanged');
        t.handleViewFocusChanged(event);
        return null;
      },
      'handleRequestAppExit': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.handleRequestAppExit();
      },
      'exitApplication': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'exitApplication');
        final exitType = D4.getRequiredArg<dynamic>(positional, 0, 'exitType', 'exitApplication');
        final exitCode = D4.getOptionalArgWithDefault<int>(positional, 1, 'exitCode', 0);
        return t.exitApplication(exitType, exitCode);
      },
      'createRestorationManager': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.createRestorationManager();
      },
      'setSystemUiChangeCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'setSystemUiChangeCallback');
        if (positional.isEmpty) {
          throw ArgumentError('setSystemUiChangeCallback: Missing required argument "callback" at position 0');
        }
        final callbackRaw = positional[0];
        t.setSystemUiChangeCallback(callbackRaw == null ? null : ((bool p0) { return Future.value(D4.callInterpreterCallback(visitor!, callbackRaw, [p0])); }) as Future<void> Function(bool));
        return null;
      },
      'initializationComplete': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.initializationComplete();
      },
      'debugCheckZone': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'debugCheckZone');
        final entryPoint = D4.getRequiredArg<String>(positional, 0, 'entryPoint', 'debugCheckZone');
        return t.debugCheckZone(entryPoint);
      },
      'lockEvents': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'lockEvents');
        if (positional.isEmpty) {
          throw ArgumentError('lockEvents: Missing required argument "callback" at position 0');
        }
        final callbackRaw = positional[0];
        return t.lockEvents((() { return Future.value(D4.callInterpreterCallback(visitor!, callbackRaw, [])); }) as Future<void> Function());
      },
      'unlocked': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        (t as dynamic).unlocked();
        return null;
      },
      'reassembleApplication': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.reassembleApplication();
      },
      'performReassemble': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.performReassemble();
      },
      'registerSignalServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        final name = D4.getRequiredNamedArg<String>(named, 'name', 'registerSignalServiceExtension');
        if (!named.containsKey('callback') || named['callback'] == null) {
          throw ArgumentError('registerSignalServiceExtension: Missing required named argument "callback"');
        }
        final callbackRaw = named['callback'];
        t.registerSignalServiceExtension(name: name, callback: (() { return Future.value(D4.callInterpreterCallback(visitor!, callbackRaw, [])); }) as Future<void> Function());
        return null;
      },
      'registerBoolServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        final name = D4.getRequiredNamedArg<String>(named, 'name', 'registerBoolServiceExtension');
        if (!named.containsKey('getter') || named['getter'] == null) {
          throw ArgumentError('registerBoolServiceExtension: Missing required named argument "getter"');
        }
        final getterRaw = named['getter'];
        if (!named.containsKey('setter') || named['setter'] == null) {
          throw ArgumentError('registerBoolServiceExtension: Missing required named argument "setter"');
        }
        final setterRaw = named['setter'];
        t.registerBoolServiceExtension(name: name, getter: (() { return Future.value(D4.callInterpreterCallback(visitor!, getterRaw, [])).then((v) => v as bool); }) as Future<bool> Function(), setter: ((bool p0) { return Future.value(D4.callInterpreterCallback(visitor!, setterRaw, [p0])); }) as Future<void> Function(bool));
        return null;
      },
      'registerNumericServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        final name = D4.getRequiredNamedArg<String>(named, 'name', 'registerNumericServiceExtension');
        if (!named.containsKey('getter') || named['getter'] == null) {
          throw ArgumentError('registerNumericServiceExtension: Missing required named argument "getter"');
        }
        final getterRaw = named['getter'];
        if (!named.containsKey('setter') || named['setter'] == null) {
          throw ArgumentError('registerNumericServiceExtension: Missing required named argument "setter"');
        }
        final setterRaw = named['setter'];
        t.registerNumericServiceExtension(name: name, getter: (() { return Future.value(D4.callInterpreterCallback(visitor!, getterRaw, [])).then((v) => v as double); }) as Future<double> Function(), setter: ((double p0) { return Future.value(D4.callInterpreterCallback(visitor!, setterRaw, [p0])); }) as Future<void> Function(double));
        return null;
      },
      'postEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 2, 'postEvent');
        final eventKind = D4.getRequiredArg<String>(positional, 0, 'eventKind', 'postEvent');
        if (positional.length <= 1) {
          throw ArgumentError('postEvent: Missing required argument "eventData" at position 1');
        }
        final eventData = D4.coerceMap<String, dynamic>(positional[1], 'eventData');
        t.postEvent(eventKind, eventData);
        return null;
      },
      'registerStringServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        final name = D4.getRequiredNamedArg<String>(named, 'name', 'registerStringServiceExtension');
        if (!named.containsKey('getter') || named['getter'] == null) {
          throw ArgumentError('registerStringServiceExtension: Missing required named argument "getter"');
        }
        final getterRaw = named['getter'];
        if (!named.containsKey('setter') || named['setter'] == null) {
          throw ArgumentError('registerStringServiceExtension: Missing required named argument "setter"');
        }
        final setterRaw = named['setter'];
        t.registerStringServiceExtension(name: name, getter: (() { return Future.value(D4.callInterpreterCallback(visitor!, getterRaw, [])).then((v) => v as String); }) as Future<String> Function(), setter: ((String p0) { return Future.value(D4.callInterpreterCallback(visitor!, setterRaw, [p0])); }) as Future<void> Function(String));
        return null;
      },
      'registerServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        final name = D4.getRequiredNamedArg<String>(named, 'name', 'registerServiceExtension');
        if (!named.containsKey('callback') || named['callback'] == null) {
          throw ArgumentError('registerServiceExtension: Missing required named argument "callback"');
        }
        final callbackRaw = named['callback'];
        t.registerServiceExtension(name: name, callback: ((Map<String, String> p0) { return Future.value(D4.callInterpreterCallback(visitor!, callbackRaw, [p0])).then((v) => v as Map<String, dynamic>); }) as Future<Map<String, dynamic>> Function(Map<String, String>));
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.toString();
      },
      'addTimingsCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'addTimingsCallback');
        final callback = D4.getRequiredArg<dynamic>(positional, 0, 'callback', 'addTimingsCallback');
        t.addTimingsCallback(callback);
        return null;
      },
      'removeTimingsCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'removeTimingsCallback');
        final callback = D4.getRequiredArg<dynamic>(positional, 0, 'callback', 'removeTimingsCallback');
        t.removeTimingsCallback(callback);
        return null;
      },
      'resetInternalState': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.resetInternalState();
        return null;
      },
      'handleAppLifecycleStateChanged': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'handleAppLifecycleStateChanged');
        final state = D4.getRequiredArg<dynamic>(positional, 0, 'state', 'handleAppLifecycleStateChanged');
        t.handleAppLifecycleStateChanged(state);
        return null;
      },
      'scheduleTask': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 2, 'scheduleTask');
        if (positional.isEmpty) {
          throw ArgumentError('scheduleTask: Missing required argument "task" at position 0');
        }
        final taskRaw = positional[0];
        final priority = D4.getRequiredArg<$flutter_9.Priority>(positional, 1, 'priority', 'scheduleTask');
        final debugLabel = D4.getOptionalNamedArg<String?>(named, 'debugLabel');
        final flow = D4.getOptionalNamedArg<Flow?>(named, 'flow');
        return t.scheduleTask<Object?>((() { return D4.castCallbackResult<FutureOr<Object?>>(D4.callInterpreterCallback(visitor!, taskRaw, [])); }) as FutureOr<Object?> Function(), priority, debugLabel: debugLabel, flow: flow);
      },
      'handleEventLoopCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.handleEventLoopCallback();
      },
      'scheduleFrameCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'scheduleFrameCallback');
        if (positional.isEmpty) {
          throw ArgumentError('scheduleFrameCallback: Missing required argument "callback" at position 0');
        }
        final callbackRaw = positional[0];
        final rescheduling = D4.getNamedArgWithDefault<bool>(named, 'rescheduling', false);
        final scheduleNewFrame = D4.getNamedArgWithDefault<bool>(named, 'scheduleNewFrame', true);
        return t.scheduleFrameCallback((Duration p0) async { D4.callInterpreterCallback(visitor!, callbackRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); }, rescheduling: rescheduling, scheduleNewFrame: scheduleNewFrame);
      },
      'cancelFrameCallbackWithId': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'cancelFrameCallbackWithId');
        final id = D4.getRequiredArg<int>(positional, 0, 'id', 'cancelFrameCallbackWithId');
        t.cancelFrameCallbackWithId(id);
        return null;
      },
      'debugAssertNoTransientCallbacks': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'debugAssertNoTransientCallbacks');
        final reason = D4.getRequiredArg<String>(positional, 0, 'reason', 'debugAssertNoTransientCallbacks');
        return t.debugAssertNoTransientCallbacks(reason);
      },
      'debugAssertNoPendingPerformanceModeRequests': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'debugAssertNoPendingPerformanceModeRequests');
        final reason = D4.getRequiredArg<String>(positional, 0, 'reason', 'debugAssertNoPendingPerformanceModeRequests');
        return t.debugAssertNoPendingPerformanceModeRequests(reason);
      },
      'debugAssertNoTimeDilation': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'debugAssertNoTimeDilation');
        final reason = D4.getRequiredArg<String>(positional, 0, 'reason', 'debugAssertNoTimeDilation');
        return t.debugAssertNoTimeDilation(reason);
      },
      'addPersistentFrameCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'addPersistentFrameCallback');
        if (positional.isEmpty) {
          throw ArgumentError('addPersistentFrameCallback: Missing required argument "callback" at position 0');
        }
        final callbackRaw = positional[0];
        t.addPersistentFrameCallback((Duration p0) async { D4.callInterpreterCallback(visitor!, callbackRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'addPostFrameCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'addPostFrameCallback');
        if (positional.isEmpty) {
          throw ArgumentError('addPostFrameCallback: Missing required argument "callback" at position 0');
        }
        final callbackRaw = positional[0];
        final debugLabel = D4.getNamedArgWithDefault<String>(named, 'debugLabel', 'callback');
        t.addPostFrameCallback((Duration p0) async { D4.callInterpreterCallback(visitor!, callbackRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); }, debugLabel: debugLabel);
        return null;
      },
      'ensureFrameCallbacksRegistered': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.ensureFrameCallbacksRegistered();
        return null;
      },
      'ensureVisualUpdate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.ensureVisualUpdate();
        return null;
      },
      'scheduleFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.scheduleFrame();
        return null;
      },
      'scheduleForcedFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.scheduleForcedFrame();
        return null;
      },
      'scheduleWarmUpFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.scheduleWarmUpFrame();
        return null;
      },
      'resetEpoch': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.resetEpoch();
        return null;
      },
      'handleBeginFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'handleBeginFrame');
        final rawTimeStamp = D4.getRequiredArg<Duration?>(positional, 0, 'rawTimeStamp', 'handleBeginFrame');
        t.handleBeginFrame(rawTimeStamp);
        return null;
      },
      'requestPerformanceMode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        D4.requireMinArgs(positional, 1, 'requestPerformanceMode');
        final mode = D4.getRequiredArg<dynamic>(positional, 0, 'mode', 'requestPerformanceMode');
        return t.requestPerformanceMode(mode);
      },
      'debugGetRequestedPerformanceMode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        return t.debugGetRequestedPerformanceMode();
      },
      'handleDrawFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.ServicesBinding>(target, 'ServicesBinding');
        t.handleDrawFrame();
        return null;
      },
    },
    staticGetters: {
      'instance': (visitor) => $flutter_15.ServicesBinding.instance,
      'rootIsolateToken': (visitor) => $flutter_15.ServicesBinding.rootIsolateToken,
    },
    staticSetters: {
      'systemContextMenuClient': (visitor, value) => 
        $flutter_15.ServicesBinding.systemContextMenuClient = D4.extractBridgedArgOrNull<$flutter_15.SystemContextMenuClient>(value, 'systemContextMenuClient'),
    },
    methodSignatures: {
      'initInstances': 'void initInstances()',
      'createBinaryMessenger': 'BinaryMessenger createBinaryMessenger()',
      'handleMemoryPressure': 'void handleMemoryPressure()',
      'handleSystemMessage': 'Future<void> handleSystemMessage(Object systemMessage)',
      'initLicenses': 'void initLicenses()',
      'initServiceExtensions': 'void initServiceExtensions()',
      'evict': 'void evict(String asset)',
      'readInitialLifecycleStateFromNativeWindow': 'void readInitialLifecycleStateFromNativeWindow()',
      'handleViewFocusChanged': 'void handleViewFocusChanged(InvalidType event)',
      'handleRequestAppExit': 'Future<InvalidType> handleRequestAppExit()',
      'exitApplication': 'Future<InvalidType> exitApplication(InvalidType exitType, [int exitCode = 0])',
      'createRestorationManager': 'RestorationManager createRestorationManager()',
      'setSystemUiChangeCallback': 'void setSystemUiChangeCallback(SystemUiChangeCallback? callback)',
      'initializationComplete': 'Future<void> initializationComplete()',
      'debugCheckZone': 'bool debugCheckZone(String entryPoint)',
      'lockEvents': 'Future<void> lockEvents(Future<void> Function() callback)',
      'unlocked': 'void unlocked()',
      'reassembleApplication': 'Future<void> reassembleApplication()',
      'performReassemble': 'Future<void> performReassemble()',
      'registerSignalServiceExtension': 'void registerSignalServiceExtension({required String name, required AsyncCallback callback})',
      'registerBoolServiceExtension': 'void registerBoolServiceExtension({required String name, required AsyncValueGetter<bool> getter, required AsyncValueSetter<bool> setter})',
      'registerNumericServiceExtension': 'void registerNumericServiceExtension({required String name, required AsyncValueGetter<double> getter, required AsyncValueSetter<double> setter})',
      'postEvent': 'void postEvent(String eventKind, Map<String, dynamic> eventData)',
      'registerStringServiceExtension': 'void registerStringServiceExtension({required String name, required AsyncValueGetter<String> getter, required AsyncValueSetter<String> setter})',
      'registerServiceExtension': 'void registerServiceExtension({required String name, required ServiceExtensionCallback callback})',
      'toString': 'String toString()',
      'addTimingsCallback': 'void addTimingsCallback(InvalidType callback)',
      'removeTimingsCallback': 'void removeTimingsCallback(InvalidType callback)',
      'resetInternalState': 'void resetInternalState()',
      'handleAppLifecycleStateChanged': 'void handleAppLifecycleStateChanged(InvalidType state)',
      'scheduleTask': 'Future<T> scheduleTask(TaskCallback<T> task, Priority priority, {String? debugLabel, Flow? flow})',
      'handleEventLoopCallback': 'bool handleEventLoopCallback()',
      'scheduleFrameCallback': 'int scheduleFrameCallback(FrameCallback callback, {bool rescheduling = false, bool scheduleNewFrame = true})',
      'cancelFrameCallbackWithId': 'void cancelFrameCallbackWithId(int id)',
      'debugAssertNoTransientCallbacks': 'bool debugAssertNoTransientCallbacks(String reason)',
      'debugAssertNoPendingPerformanceModeRequests': 'bool debugAssertNoPendingPerformanceModeRequests(String reason)',
      'debugAssertNoTimeDilation': 'bool debugAssertNoTimeDilation(String reason)',
      'addPersistentFrameCallback': 'void addPersistentFrameCallback(FrameCallback callback)',
      'addPostFrameCallback': 'void addPostFrameCallback(FrameCallback callback, {String debugLabel = \'callback\'})',
      'ensureFrameCallbacksRegistered': 'void ensureFrameCallbacksRegistered()',
      'ensureVisualUpdate': 'void ensureVisualUpdate()',
      'scheduleFrame': 'void scheduleFrame()',
      'scheduleForcedFrame': 'void scheduleForcedFrame()',
      'scheduleWarmUpFrame': 'void scheduleWarmUpFrame()',
      'resetEpoch': 'void resetEpoch()',
      'handleBeginFrame': 'void handleBeginFrame(Duration? rawTimeStamp)',
      'requestPerformanceMode': 'PerformanceModeRequestHandle? requestPerformanceMode(InvalidType mode)',
      'debugGetRequestedPerformanceMode': 'InvalidType debugGetRequestedPerformanceMode()',
      'handleDrawFrame': 'void handleDrawFrame()',
    },
    getterSignatures: {
      'accessibilityFocus': 'ValueNotifier<int?> get accessibilityFocus',
      'keyboard': 'HardwareKeyboard get keyboard',
      'keyEventManager': 'KeyEventManager get keyEventManager',
      'defaultBinaryMessenger': 'BinaryMessenger get defaultBinaryMessenger',
      'channelBuffers': 'InvalidType get channelBuffers',
      'restorationManager': 'RestorationManager get restorationManager',
      'window': 'InvalidType get window',
      'platformDispatcher': 'InvalidType get platformDispatcher',
      'locked': 'bool get locked',
      'lifecycleState': 'InvalidType get lifecycleState',
      'schedulingStrategy': 'SchedulingStrategy get schedulingStrategy',
      'transientCallbackCount': 'int get transientCallbackCount',
      'endOfFrame': 'Future<void> get endOfFrame',
      'hasScheduledFrame': 'bool get hasScheduledFrame',
      'schedulerPhase': 'SchedulerPhase get schedulerPhase',
      'framesEnabled': 'bool get framesEnabled',
      'currentFrameTimeStamp': 'Duration get currentFrameTimeStamp',
      'currentSystemFrameTimeStamp': 'Duration get currentSystemFrameTimeStamp',
    },
    setterSignatures: {
      'schedulingStrategy': 'set schedulingStrategy(SchedulingStrategy value)',
    },
    staticGetterSignatures: {
      'instance': 'ServicesBinding get instance',
      'rootIsolateToken': 'InvalidType get rootIsolateToken',
    },
    staticSetterSignatures: {
      'systemContextMenuClient': 'set systemContextMenuClient(SystemContextMenuClient? value)',
    },
  );
}

// =============================================================================
// SystemContextMenuClient Bridge
// =============================================================================

BridgedClass _createSystemContextMenuClientBridge() {
  return BridgedClass(
    nativeType: $flutter_15.SystemContextMenuClient,
    name: 'SystemContextMenuClient',
    isAssignable: (v) => v is $flutter_15.SystemContextMenuClient,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'handleSystemHide': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.SystemContextMenuClient>(target, 'SystemContextMenuClient');
        t.handleSystemHide();
        return null;
      },
      'handleCustomContextMenuAction': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_15.SystemContextMenuClient>(target, 'SystemContextMenuClient');
        D4.requireMinArgs(positional, 1, 'handleCustomContextMenuAction');
        final actionId = D4.getRequiredArg<String>(positional, 0, 'actionId', 'handleCustomContextMenuAction');
        t.handleCustomContextMenuAction(actionId);
        return null;
      },
    },
    methodSignatures: {
      'handleSystemHide': 'void handleSystemHide()',
      'handleCustomContextMenuAction': 'void handleCustomContextMenuAction(String actionId)',
    },
  );
}

// =============================================================================
// BrowserContextMenu Bridge
// =============================================================================

BridgedClass _createBrowserContextMenuBridge() {
  return BridgedClass(
    nativeType: $flutter_16.BrowserContextMenu,
    name: 'BrowserContextMenu',
    isAssignable: (v) => v is $flutter_16.BrowserContextMenu,
    constructors: {
    },
    staticGetters: {
      'enabled': (visitor) => $flutter_16.BrowserContextMenu.enabled,
    },
    staticMethods: {
      'disableContextMenu': (visitor, positional, named, typeArgs) {
        return $flutter_16.BrowserContextMenu.disableContextMenu();
      },
      'enableContextMenu': (visitor, positional, named, typeArgs) {
        return $flutter_16.BrowserContextMenu.enableContextMenu();
      },
    },
    staticMethodSignatures: {
      'disableContextMenu': 'Future<void> disableContextMenu()',
      'enableContextMenu': 'Future<void> enableContextMenu()',
    },
    staticGetterSignatures: {
      'enabled': 'bool get enabled',
    },
  );
}

// =============================================================================
// ClipboardData Bridge
// =============================================================================

BridgedClass _createClipboardDataBridge() {
  return BridgedClass(
    nativeType: $flutter_17.ClipboardData,
    name: 'ClipboardData',
    isAssignable: (v) => v is $flutter_17.ClipboardData,
    constructors: {
      '': (visitor, positional, named) {
        final text = D4.getRequiredNamedArg<String>(named, 'text', 'ClipboardData');
        return $flutter_17.ClipboardData(text: text);
      },
    },
    getters: {
      'text': (visitor, target) => D4.validateTarget<$flutter_17.ClipboardData>(target, 'ClipboardData').text,
    },
    constructorSignatures: {
      '': 'const ClipboardData({required String text})',
    },
    getterSignatures: {
      'text': 'String? get text',
    },
  );
}

// =============================================================================
// Clipboard Bridge
// =============================================================================

BridgedClass _createClipboardBridge() {
  return BridgedClass(
    nativeType: $flutter_17.Clipboard,
    name: 'Clipboard',
    isAssignable: (v) => v is $flutter_17.Clipboard,
    isAbstract: true,
    constructors: {
    },
    staticGetters: {
      'kTextPlain': (visitor) => $flutter_17.Clipboard.kTextPlain,
    },
    staticMethods: {
      'setData': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setData');
        final data = D4.getRequiredArg<$flutter_17.ClipboardData>(positional, 0, 'data', 'setData');
        return $flutter_17.Clipboard.setData(data);
      },
      'getData': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'getData');
        final format = D4.getRequiredArg<String>(positional, 0, 'format', 'getData');
        return $flutter_17.Clipboard.getData(format);
      },
      'hasStrings': (visitor, positional, named, typeArgs) {
        return $flutter_17.Clipboard.hasStrings();
      },
    },
    staticMethodSignatures: {
      'setData': 'Future<void> setData(ClipboardData data)',
      'getData': 'Future<ClipboardData?> getData(String format)',
      'hasStrings': 'Future<bool> hasStrings()',
    },
    staticGetterSignatures: {
      'kTextPlain': 'String get kTextPlain',
    },
  );
}

// =============================================================================
// DeferredComponent Bridge
// =============================================================================

BridgedClass _createDeferredComponentBridge() {
  return BridgedClass(
    nativeType: $flutter_19.DeferredComponent,
    name: 'DeferredComponent',
    isAssignable: (v) => v is $flutter_19.DeferredComponent,
    isAbstract: true,
    constructors: {
    },
    staticMethods: {
      'installDeferredComponent': (visitor, positional, named, typeArgs) {
        final componentName = D4.getRequiredNamedArg<String>(named, 'componentName', 'installDeferredComponent');
        return $flutter_19.DeferredComponent.installDeferredComponent(componentName: componentName);
      },
      'uninstallDeferredComponent': (visitor, positional, named, typeArgs) {
        final componentName = D4.getRequiredNamedArg<String>(named, 'componentName', 'uninstallDeferredComponent');
        return $flutter_19.DeferredComponent.uninstallDeferredComponent(componentName: componentName);
      },
    },
    staticMethodSignatures: {
      'installDeferredComponent': 'Future<void> installDeferredComponent({required String componentName})',
      'uninstallDeferredComponent': 'Future<void> uninstallDeferredComponent({required String componentName})',
    },
  );
}

// =============================================================================
// FlutterVersion Bridge
// =============================================================================

BridgedClass _createFlutterVersionBridge() {
  return BridgedClass(
    nativeType: $flutter_21.FlutterVersion,
    name: 'FlutterVersion',
    isAssignable: (v) => v is $flutter_21.FlutterVersion,
    isAbstract: true,
    constructors: {
    },
    staticGetters: {
      'version': (visitor) => $flutter_21.FlutterVersion.version,
      'channel': (visitor) => $flutter_21.FlutterVersion.channel,
      'gitUrl': (visitor) => $flutter_21.FlutterVersion.gitUrl,
      'frameworkRevision': (visitor) => $flutter_21.FlutterVersion.frameworkRevision,
      'engineRevision': (visitor) => $flutter_21.FlutterVersion.engineRevision,
      'dartVersion': (visitor) => $flutter_21.FlutterVersion.dartVersion,
    },
    staticGetterSignatures: {
      'version': 'String? get version',
      'channel': 'String? get channel',
      'gitUrl': 'String? get gitUrl',
      'frameworkRevision': 'String? get frameworkRevision',
      'engineRevision': 'String? get engineRevision',
      'dartVersion': 'String? get dartVersion',
    },
  );
}

// =============================================================================
// FontLoader Bridge
// =============================================================================

BridgedClass _createFontLoaderBridge() {
  return BridgedClass(
    nativeType: $flutter_22.FontLoader,
    name: 'FontLoader',
    isAssignable: (v) => v is $flutter_22.FontLoader,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'FontLoader');
        final family = D4.getRequiredArg<String>(positional, 0, 'family', 'FontLoader');
        return $flutter_22.FontLoader(family);
      },
    },
    getters: {
      'family': (visitor, target) => D4.validateTarget<$flutter_22.FontLoader>(target, 'FontLoader').family,
    },
    methods: {
      'addFont': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_22.FontLoader>(target, 'FontLoader');
        D4.requireMinArgs(positional, 1, 'addFont');
        final bytes = D4.getRequiredArg<Future<ByteData>>(positional, 0, 'bytes', 'addFont');
        t.addFont(bytes);
        return null;
      },
      'load': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_22.FontLoader>(target, 'FontLoader');
        return t.load();
      },
      'loadFont': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_22.FontLoader>(target, 'FontLoader');
        D4.requireMinArgs(positional, 2, 'loadFont');
        final list = D4.getRequiredArg<Uint8List>(positional, 0, 'list', 'loadFont');
        final family = D4.getRequiredArg<String>(positional, 1, 'family', 'loadFont');
        return t.loadFont(list, family);
      },
    },
    constructorSignatures: {
      '': 'FontLoader(String family)',
    },
    methodSignatures: {
      'addFont': 'void addFont(Future<ByteData> bytes)',
      'load': 'Future<void> load()',
      'loadFont': 'Future<void> loadFont(Uint8List list, String family)',
    },
    getterSignatures: {
      'family': 'String get family',
    },
  );
}

// =============================================================================
// HapticFeedback Bridge
// =============================================================================

BridgedClass _createHapticFeedbackBridge() {
  return BridgedClass(
    nativeType: $flutter_23.HapticFeedback,
    name: 'HapticFeedback',
    isAssignable: (v) => v is $flutter_23.HapticFeedback,
    isAbstract: true,
    constructors: {
    },
    staticMethods: {
      'vibrate': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.vibrate();
      },
      'lightImpact': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.lightImpact();
      },
      'mediumImpact': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.mediumImpact();
      },
      'heavyImpact': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.heavyImpact();
      },
      'selectionClick': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.selectionClick();
      },
      'successNotification': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.successNotification();
      },
      'warningNotification': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.warningNotification();
      },
      'errorNotification': (visitor, positional, named, typeArgs) {
        return $flutter_23.HapticFeedback.errorNotification();
      },
    },
    staticMethodSignatures: {
      'vibrate': 'Future<void> vibrate()',
      'lightImpact': 'Future<void> lightImpact()',
      'mediumImpact': 'Future<void> mediumImpact()',
      'heavyImpact': 'Future<void> heavyImpact()',
      'selectionClick': 'Future<void> selectionClick()',
      'successNotification': 'Future<void> successNotification()',
      'warningNotification': 'Future<void> warningNotification()',
      'errorNotification': 'Future<void> errorNotification()',
    },
  );
}

// =============================================================================
// KeyboardInsertedContent Bridge
// =============================================================================

BridgedClass _createKeyboardInsertedContentBridge() {
  return BridgedClass(
    nativeType: $flutter_25.KeyboardInsertedContent,
    name: 'KeyboardInsertedContent',
    isAssignable: (v) => v is $flutter_25.KeyboardInsertedContent,
    constructors: {
      '': (visitor, positional, named) {
        final mimeType = D4.getRequiredNamedArg<String>(named, 'mimeType', 'KeyboardInsertedContent');
        final uri = D4.getRequiredNamedArg<String>(named, 'uri', 'KeyboardInsertedContent');
        final data = D4.getOptionalNamedArg<Uint8List?>(named, 'data');
        return $flutter_25.KeyboardInsertedContent(mimeType: mimeType, uri: uri, data: data);
      },
      'fromJson': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'KeyboardInsertedContent');
        if (positional.isEmpty) {
          throw ArgumentError('KeyboardInsertedContent: Missing required argument "metadata" at position 0');
        }
        final metadata = D4.coerceMap<String, dynamic>(positional[0], 'metadata');
        return $flutter_25.KeyboardInsertedContent.fromJson(metadata);
      },
    },
    getters: {
      'mimeType': (visitor, target) => D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent').mimeType,
      'uri': (visitor, target) => D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent').uri,
      'data': (visitor, target) => D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent').data,
      'hasData': (visitor, target) => D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent').hasData,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent').hashCode,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_25.KeyboardInsertedContent>(target, 'KeyboardInsertedContent');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const KeyboardInsertedContent({required String mimeType, required String uri, Uint8List? data})',
      'fromJson': 'KeyboardInsertedContent.fromJson(Map<String, dynamic> metadata)',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'mimeType': 'String get mimeType',
      'uri': 'String get uri',
      'data': 'Uint8List? get data',
      'hasData': 'bool get hasData',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// LiveText Bridge
// =============================================================================

BridgedClass _createLiveTextBridge() {
  return BridgedClass(
    nativeType: $flutter_28.LiveText,
    name: 'LiveText',
    isAssignable: (v) => v is $flutter_28.LiveText,
    isAbstract: true,
    constructors: {
    },
    staticMethods: {
      'isLiveTextInputAvailable': (visitor, positional, named, typeArgs) {
        return $flutter_28.LiveText.isLiveTextInputAvailable();
      },
      'startLiveTextInput': (visitor, positional, named, typeArgs) {
        return $flutter_28.LiveText.startLiveTextInput();
      },
    },
    staticMethodSignatures: {
      'isLiveTextInputAvailable': 'Future<bool> isLiveTextInputAvailable()',
      'startLiveTextInput': 'Future<void> startLiveTextInput()',
    },
  );
}

// =============================================================================
// MessageCodec Bridge
// =============================================================================

BridgedClass _createMessageCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_29.MessageCodec,
    name: 'MessageCodec',
    isAssignable: (v) => v is $flutter_29.MessageCodec,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'encodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MessageCodec>(target, 'MessageCodec');
        D4.requireMinArgs(positional, 1, 'encodeMessage');
        final message = D4.getRequiredArg<dynamic>(positional, 0, 'message', 'encodeMessage');
        return t.encodeMessage(message);
      },
      'decodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MessageCodec>(target, 'MessageCodec');
        D4.requireMinArgs(positional, 1, 'decodeMessage');
        final message = D4.getRequiredArg<ByteData?>(positional, 0, 'message', 'decodeMessage');
        return t.decodeMessage(message);
      },
    },
    methodSignatures: {
      'encodeMessage': 'ByteData? encodeMessage(T message)',
      'decodeMessage': 'T? decodeMessage(ByteData? message)',
    },
  );
}

// =============================================================================
// MethodCall Bridge
// =============================================================================

BridgedClass _createMethodCallBridge() {
  return BridgedClass(
    nativeType: $flutter_29.MethodCall,
    name: 'MethodCall',
    isAssignable: (v) => v is $flutter_29.MethodCall,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'MethodCall');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'MethodCall');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return $flutter_29.MethodCall(method, arguments);
      },
    },
    getters: {
      'method': (visitor, target) => D4.validateTarget<$flutter_29.MethodCall>(target, 'MethodCall').method,
      'arguments': (visitor, target) => D4.validateTarget<$flutter_29.MethodCall>(target, 'MethodCall').arguments,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MethodCall>(target, 'MethodCall');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'const MethodCall(String method, [dynamic arguments])',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'method': 'String get method',
      'arguments': 'dynamic get arguments',
    },
  );
}

// =============================================================================
// MethodCodec Bridge
// =============================================================================

BridgedClass _createMethodCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_29.MethodCodec,
    name: 'MethodCodec',
    isAssignable: (v) => v is $flutter_29.MethodCodec,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'encodeMethodCall': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MethodCodec>(target, 'MethodCodec');
        D4.requireMinArgs(positional, 1, 'encodeMethodCall');
        final methodCall = D4.getRequiredArg<$flutter_29.MethodCall>(positional, 0, 'methodCall', 'encodeMethodCall');
        return t.encodeMethodCall(methodCall);
      },
      'decodeMethodCall': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MethodCodec>(target, 'MethodCodec');
        D4.requireMinArgs(positional, 1, 'decodeMethodCall');
        final methodCall = D4.getRequiredArg<ByteData?>(positional, 0, 'methodCall', 'decodeMethodCall');
        return t.decodeMethodCall(methodCall);
      },
      'decodeEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MethodCodec>(target, 'MethodCodec');
        D4.requireMinArgs(positional, 1, 'decodeEnvelope');
        final envelope = D4.getRequiredArg<ByteData>(positional, 0, 'envelope', 'decodeEnvelope');
        return t.decodeEnvelope(envelope);
      },
      'encodeSuccessEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MethodCodec>(target, 'MethodCodec');
        D4.requireMinArgs(positional, 1, 'encodeSuccessEnvelope');
        final result = D4.getRequiredArg<Object?>(positional, 0, 'result', 'encodeSuccessEnvelope');
        return t.encodeSuccessEnvelope(result);
      },
      'encodeErrorEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MethodCodec>(target, 'MethodCodec');
        final code = D4.getRequiredNamedArg<String>(named, 'code', 'encodeErrorEnvelope');
        final message = D4.getOptionalNamedArg<String?>(named, 'message');
        final details = D4.getOptionalNamedArg<Object?>(named, 'details');
        return t.encodeErrorEnvelope(code: code, message: message, details: details);
      },
    },
    methodSignatures: {
      'encodeMethodCall': 'ByteData encodeMethodCall(MethodCall methodCall)',
      'decodeMethodCall': 'MethodCall decodeMethodCall(ByteData? methodCall)',
      'decodeEnvelope': 'dynamic decodeEnvelope(ByteData envelope)',
      'encodeSuccessEnvelope': 'ByteData encodeSuccessEnvelope(Object? result)',
      'encodeErrorEnvelope': 'ByteData encodeErrorEnvelope({required String code, String? message, Object? details})',
    },
  );
}

// =============================================================================
// PlatformException Bridge
// =============================================================================

BridgedClass _createPlatformExceptionBridge() {
  return BridgedClass(
    nativeType: $flutter_29.PlatformException,
    name: 'PlatformException',
    isAssignable: (v) => v is $flutter_29.PlatformException,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        final code = D4.getRequiredNamedArg<String>(named, 'code', 'PlatformException');
        final message = D4.getOptionalNamedArg<String?>(named, 'message');
        final stacktrace = D4.getOptionalNamedArg<String?>(named, 'stacktrace');
        if (!named.containsKey('details')) {
          return $flutter_29.PlatformException(code: code, message: message, stacktrace: stacktrace);
        }
        if (named.containsKey('details')) {
          final details = D4.getRequiredNamedArg<dynamic>(named, 'details', 'PlatformException');
          return $flutter_29.PlatformException(code: code, message: message, stacktrace: stacktrace, details: details);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'code': (visitor, target) => D4.validateTarget<$flutter_29.PlatformException>(target, 'PlatformException').code,
      'message': (visitor, target) => D4.validateTarget<$flutter_29.PlatformException>(target, 'PlatformException').message,
      'details': (visitor, target) => D4.validateTarget<$flutter_29.PlatformException>(target, 'PlatformException').details,
      'stacktrace': (visitor, target) => D4.validateTarget<$flutter_29.PlatformException>(target, 'PlatformException').stacktrace,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.PlatformException>(target, 'PlatformException');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'PlatformException({required String code, String? message, dynamic details, String? stacktrace})',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'code': 'String get code',
      'message': 'String? get message',
      'details': 'dynamic get details',
      'stacktrace': 'String? get stacktrace',
    },
  );
}

// =============================================================================
// MissingPluginException Bridge
// =============================================================================

BridgedClass _createMissingPluginExceptionBridge() {
  return BridgedClass(
    nativeType: $flutter_29.MissingPluginException,
    name: 'MissingPluginException',
    isAssignable: (v) => v is $flutter_29.MissingPluginException,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        final message = D4.getOptionalArg<String?>(positional, 0, 'message');
        return $flutter_29.MissingPluginException(message);
      },
    },
    getters: {
      'message': (visitor, target) => D4.validateTarget<$flutter_29.MissingPluginException>(target, 'MissingPluginException').message,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_29.MissingPluginException>(target, 'MissingPluginException');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'MissingPluginException([String? message])',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'message': 'String? get message',
    },
  );
}

// =============================================================================
// BinaryCodec Bridge
// =============================================================================

BridgedClass _createBinaryCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_30.BinaryCodec,
    name: 'BinaryCodec',
    isAssignable: (v) => v is $flutter_30.BinaryCodec,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_30.BinaryCodec();
      },
    },
    methods: {
      'decodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.BinaryCodec>(target, 'BinaryCodec');
        D4.requireMinArgs(positional, 1, 'decodeMessage');
        final message = D4.getRequiredArg<ByteData?>(positional, 0, 'message', 'decodeMessage');
        return t.decodeMessage(message);
      },
      'encodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.BinaryCodec>(target, 'BinaryCodec');
        D4.requireMinArgs(positional, 1, 'encodeMessage');
        final message = D4.getRequiredArg<ByteData?>(positional, 0, 'message', 'encodeMessage');
        return t.encodeMessage(message);
      },
    },
    constructorSignatures: {
      '': 'const BinaryCodec()',
    },
    methodSignatures: {
      'decodeMessage': 'ByteData? decodeMessage(ByteData? message)',
      'encodeMessage': 'ByteData? encodeMessage(ByteData? message)',
    },
  );
}

// =============================================================================
// StringCodec Bridge
// =============================================================================

BridgedClass _createStringCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_30.StringCodec,
    name: 'StringCodec',
    isAssignable: (v) => v is $flutter_30.StringCodec,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_30.StringCodec();
      },
    },
    methods: {
      'decodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StringCodec>(target, 'StringCodec');
        D4.requireMinArgs(positional, 1, 'decodeMessage');
        final message = D4.getRequiredArg<ByteData?>(positional, 0, 'message', 'decodeMessage');
        return t.decodeMessage(message);
      },
      'encodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StringCodec>(target, 'StringCodec');
        D4.requireMinArgs(positional, 1, 'encodeMessage');
        final message = D4.getRequiredArg<String?>(positional, 0, 'message', 'encodeMessage');
        return t.encodeMessage(message);
      },
    },
    constructorSignatures: {
      '': 'const StringCodec()',
    },
    methodSignatures: {
      'decodeMessage': 'String? decodeMessage(ByteData? message)',
      'encodeMessage': 'ByteData? encodeMessage(String? message)',
    },
  );
}

// =============================================================================
// JSONMessageCodec Bridge
// =============================================================================

BridgedClass _createJSONMessageCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_30.JSONMessageCodec,
    name: 'JSONMessageCodec',
    isAssignable: (v) => v is $flutter_30.JSONMessageCodec,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_30.JSONMessageCodec();
      },
    },
    methods: {
      'encodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMessageCodec>(target, 'JSONMessageCodec');
        D4.requireMinArgs(positional, 1, 'encodeMessage');
        final message = D4.getRequiredArg<Object?>(positional, 0, 'message', 'encodeMessage');
        return t.encodeMessage(message);
      },
      'decodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMessageCodec>(target, 'JSONMessageCodec');
        D4.requireMinArgs(positional, 1, 'decodeMessage');
        final message = D4.getRequiredArg<ByteData?>(positional, 0, 'message', 'decodeMessage');
        return t.decodeMessage(message);
      },
    },
    constructorSignatures: {
      '': 'const JSONMessageCodec()',
    },
    methodSignatures: {
      'encodeMessage': 'ByteData? encodeMessage(Object? message)',
      'decodeMessage': 'dynamic decodeMessage(ByteData? message)',
    },
  );
}

// =============================================================================
// JSONMethodCodec Bridge
// =============================================================================

BridgedClass _createJSONMethodCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_30.JSONMethodCodec,
    name: 'JSONMethodCodec',
    isAssignable: (v) => v is $flutter_30.JSONMethodCodec,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_30.JSONMethodCodec();
      },
    },
    methods: {
      'encodeMethodCall': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMethodCodec>(target, 'JSONMethodCodec');
        D4.requireMinArgs(positional, 1, 'encodeMethodCall');
        final methodCall = D4.getRequiredArg<$flutter_29.MethodCall>(positional, 0, 'methodCall', 'encodeMethodCall');
        return t.encodeMethodCall(methodCall);
      },
      'decodeMethodCall': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMethodCodec>(target, 'JSONMethodCodec');
        D4.requireMinArgs(positional, 1, 'decodeMethodCall');
        final methodCall = D4.getRequiredArg<ByteData?>(positional, 0, 'methodCall', 'decodeMethodCall');
        return t.decodeMethodCall(methodCall);
      },
      'decodeEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMethodCodec>(target, 'JSONMethodCodec');
        D4.requireMinArgs(positional, 1, 'decodeEnvelope');
        final envelope = D4.getRequiredArg<ByteData>(positional, 0, 'envelope', 'decodeEnvelope');
        return t.decodeEnvelope(envelope);
      },
      'encodeSuccessEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMethodCodec>(target, 'JSONMethodCodec');
        D4.requireMinArgs(positional, 1, 'encodeSuccessEnvelope');
        final result = D4.getRequiredArg<Object?>(positional, 0, 'result', 'encodeSuccessEnvelope');
        return t.encodeSuccessEnvelope(result);
      },
      'encodeErrorEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.JSONMethodCodec>(target, 'JSONMethodCodec');
        final code = D4.getRequiredNamedArg<String>(named, 'code', 'encodeErrorEnvelope');
        final message = D4.getOptionalNamedArg<String?>(named, 'message');
        final details = D4.getOptionalNamedArg<Object?>(named, 'details');
        return t.encodeErrorEnvelope(code: code, message: message, details: details);
      },
    },
    constructorSignatures: {
      '': 'const JSONMethodCodec()',
    },
    methodSignatures: {
      'encodeMethodCall': 'ByteData encodeMethodCall(MethodCall methodCall)',
      'decodeMethodCall': 'MethodCall decodeMethodCall(ByteData? methodCall)',
      'decodeEnvelope': 'dynamic decodeEnvelope(ByteData envelope)',
      'encodeSuccessEnvelope': 'ByteData encodeSuccessEnvelope(Object? result)',
      'encodeErrorEnvelope': 'ByteData encodeErrorEnvelope({required String code, String? message, Object? details})',
    },
  );
}

// =============================================================================
// StandardMessageCodec Bridge
// =============================================================================

BridgedClass _createStandardMessageCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_30.StandardMessageCodec,
    name: 'StandardMessageCodec',
    isAssignable: (v) => v is $flutter_30.StandardMessageCodec,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_30.StandardMessageCodec();
      },
    },
    methods: {
      'encodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 1, 'encodeMessage');
        final message = D4.getRequiredArg<Object?>(positional, 0, 'message', 'encodeMessage');
        return t.encodeMessage(message);
      },
      'decodeMessage': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 1, 'decodeMessage');
        final message = D4.getRequiredArg<ByteData?>(positional, 0, 'message', 'decodeMessage');
        return t.decodeMessage(message);
      },
      'writeValue': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 2, 'writeValue');
        final buffer = D4.getRequiredArg<$flutter_6.WriteBuffer>(positional, 0, 'buffer', 'writeValue');
        final value = D4.getRequiredArg<Object?>(positional, 1, 'value', 'writeValue');
        t.writeValue(buffer, value);
        return null;
      },
      'readValue': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 1, 'readValue');
        final buffer = D4.getRequiredArg<$flutter_6.ReadBuffer>(positional, 0, 'buffer', 'readValue');
        return t.readValue(buffer);
      },
      'readValueOfType': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 2, 'readValueOfType');
        final type = D4.getRequiredArg<int>(positional, 0, 'type', 'readValueOfType');
        final buffer = D4.getRequiredArg<$flutter_6.ReadBuffer>(positional, 1, 'buffer', 'readValueOfType');
        return t.readValueOfType(type, buffer);
      },
      'writeSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 2, 'writeSize');
        final buffer = D4.getRequiredArg<$flutter_6.WriteBuffer>(positional, 0, 'buffer', 'writeSize');
        final value = D4.getRequiredArg<int>(positional, 1, 'value', 'writeSize');
        t.writeSize(buffer, value);
        return null;
      },
      'readSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMessageCodec>(target, 'StandardMessageCodec');
        D4.requireMinArgs(positional, 1, 'readSize');
        final buffer = D4.getRequiredArg<$flutter_6.ReadBuffer>(positional, 0, 'buffer', 'readSize');
        return t.readSize(buffer);
      },
    },
    constructorSignatures: {
      '': 'const StandardMessageCodec()',
    },
    methodSignatures: {
      'encodeMessage': 'ByteData? encodeMessage(Object? message)',
      'decodeMessage': 'dynamic decodeMessage(ByteData? message)',
      'writeValue': 'void writeValue(WriteBuffer buffer, Object? value)',
      'readValue': 'Object? readValue(ReadBuffer buffer)',
      'readValueOfType': 'Object? readValueOfType(int type, ReadBuffer buffer)',
      'writeSize': 'void writeSize(WriteBuffer buffer, int value)',
      'readSize': 'int readSize(ReadBuffer buffer)',
    },
  );
}

// =============================================================================
// StandardMethodCodec Bridge
// =============================================================================

BridgedClass _createStandardMethodCodecBridge() {
  return BridgedClass(
    nativeType: $flutter_30.StandardMethodCodec,
    name: 'StandardMethodCodec',
    isAssignable: (v) => v is $flutter_30.StandardMethodCodec,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        final messageCodec = D4.getOptionalArgWithDefault<$flutter_30.StandardMessageCodec>(positional, 0, 'messageCodec', const $flutter_30.StandardMessageCodec());
        return $flutter_30.StandardMethodCodec(messageCodec);
      },
    },
    getters: {
      'messageCodec': (visitor, target) => D4.validateTarget<$flutter_30.StandardMethodCodec>(target, 'StandardMethodCodec').messageCodec,
    },
    methods: {
      'encodeMethodCall': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMethodCodec>(target, 'StandardMethodCodec');
        D4.requireMinArgs(positional, 1, 'encodeMethodCall');
        final methodCall = D4.getRequiredArg<$flutter_29.MethodCall>(positional, 0, 'methodCall', 'encodeMethodCall');
        return t.encodeMethodCall(methodCall);
      },
      'decodeMethodCall': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMethodCodec>(target, 'StandardMethodCodec');
        D4.requireMinArgs(positional, 1, 'decodeMethodCall');
        final methodCall = D4.getRequiredArg<ByteData?>(positional, 0, 'methodCall', 'decodeMethodCall');
        return t.decodeMethodCall(methodCall);
      },
      'encodeSuccessEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMethodCodec>(target, 'StandardMethodCodec');
        D4.requireMinArgs(positional, 1, 'encodeSuccessEnvelope');
        final result = D4.getRequiredArg<Object?>(positional, 0, 'result', 'encodeSuccessEnvelope');
        return t.encodeSuccessEnvelope(result);
      },
      'encodeErrorEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMethodCodec>(target, 'StandardMethodCodec');
        final code = D4.getRequiredNamedArg<String>(named, 'code', 'encodeErrorEnvelope');
        final message = D4.getOptionalNamedArg<String?>(named, 'message');
        final details = D4.getOptionalNamedArg<Object?>(named, 'details');
        return t.encodeErrorEnvelope(code: code, message: message, details: details);
      },
      'decodeEnvelope': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_30.StandardMethodCodec>(target, 'StandardMethodCodec');
        D4.requireMinArgs(positional, 1, 'decodeEnvelope');
        final envelope = D4.getRequiredArg<ByteData>(positional, 0, 'envelope', 'decodeEnvelope');
        return t.decodeEnvelope(envelope);
      },
    },
    constructorSignatures: {
      '': 'const StandardMethodCodec([StandardMessageCodec messageCodec = const StandardMessageCodec()])',
    },
    methodSignatures: {
      'encodeMethodCall': 'ByteData encodeMethodCall(MethodCall methodCall)',
      'decodeMethodCall': 'MethodCall decodeMethodCall(ByteData? methodCall)',
      'encodeSuccessEnvelope': 'ByteData encodeSuccessEnvelope(Object? result)',
      'encodeErrorEnvelope': 'ByteData encodeErrorEnvelope({required String code, String? message, Object? details})',
      'decodeEnvelope': 'dynamic decodeEnvelope(ByteData envelope)',
    },
    getterSignatures: {
      'messageCodec': 'StandardMessageCodec get messageCodec',
    },
  );
}

// =============================================================================
// PointerEvent Bridge
// =============================================================================

BridgedClass _createPointerEventBridge() {
  return BridgedClass(
    nativeType: $flutter_7.PointerEvent,
    name: 'PointerEvent',
    isAssignable: (v) => v is $flutter_7.PointerEvent,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').viewId,
      'embedderId': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').embedderId,
      'timeStamp': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').timeStamp,
      'pointer': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').pointer,
      'kind': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').kind,
      'device': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').device,
      'position': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').position,
      'delta': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').delta,
      'buttons': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').buttons,
      'down': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').down,
      'obscured': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').obscured,
      'pressure': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').pressure,
      'pressureMin': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').pressureMin,
      'pressureMax': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').pressureMax,
      'distance': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').distance,
      'distanceMax': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').distanceMax,
      'size': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').size,
      'radiusMajor': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').radiusMajor,
      'radiusMinor': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').radiusMinor,
      'radiusMin': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').radiusMin,
      'radiusMax': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').radiusMax,
      'orientation': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').orientation,
      'tilt': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').tilt,
      'platformData': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').platformData,
      'synthesized': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').synthesized,
      'transform': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').transform,
      'original': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').original,
      'localPosition': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').localPosition,
      'localDelta': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').localDelta,
      'distanceMin': (visitor, target) => D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent').distanceMin,
    },
    methods: {
      'transformed': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent');
        D4.requireMinArgs(positional, 1, 'transformed');
        final transform = D4.getRequiredArg<$vector_math_1.Matrix4?>(positional, 0, 'transform', 'transformed');
        return t.transformed(transform);
      },
      'copyWith': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent');
        final viewId = D4.getOptionalNamedArg<int?>(named, 'viewId');
        final timeStamp = D4.getOptionalNamedArg<Duration?>(named, 'timeStamp');
        final pointer = D4.getOptionalNamedArg<int?>(named, 'pointer');
        final device = D4.getOptionalNamedArg<int?>(named, 'device');
        final buttons = D4.getOptionalNamedArg<int?>(named, 'buttons');
        final obscured = D4.getOptionalNamedArg<bool?>(named, 'obscured');
        final pressure = D4.getOptionalNamedArg<double?>(named, 'pressure');
        final pressureMin = D4.getOptionalNamedArg<double?>(named, 'pressureMin');
        final pressureMax = D4.getOptionalNamedArg<double?>(named, 'pressureMax');
        final distance = D4.getOptionalNamedArg<double?>(named, 'distance');
        final distanceMax = D4.getOptionalNamedArg<double?>(named, 'distanceMax');
        final size = D4.getOptionalNamedArg<double?>(named, 'size');
        final radiusMajor = D4.getOptionalNamedArg<double?>(named, 'radiusMajor');
        final radiusMinor = D4.getOptionalNamedArg<double?>(named, 'radiusMinor');
        final radiusMin = D4.getOptionalNamedArg<double?>(named, 'radiusMin');
        final radiusMax = D4.getOptionalNamedArg<double?>(named, 'radiusMax');
        final orientation = D4.getOptionalNamedArg<double?>(named, 'orientation');
        final tilt = D4.getOptionalNamedArg<double?>(named, 'tilt');
        final synthesized = D4.getOptionalNamedArg<bool?>(named, 'synthesized');
        final embedderId = D4.getOptionalNamedArg<int?>(named, 'embedderId');
        if (!named.containsKey('kind') && !named.containsKey('position') && !named.containsKey('delta')) {
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId);
        }
        if (named.containsKey('kind') && !named.containsKey('position') && !named.containsKey('delta')) {
          final kind = D4.getRequiredNamedArg<dynamic>(named, 'kind', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, kind: kind);
        }
        if (!named.containsKey('kind') && named.containsKey('position') && !named.containsKey('delta')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, position: position);
        }
        if (named.containsKey('kind') && named.containsKey('position') && !named.containsKey('delta')) {
          final kind = D4.getRequiredNamedArg<dynamic>(named, 'kind', 'copyWith');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, kind: kind, position: position);
        }
        if (!named.containsKey('kind') && !named.containsKey('position') && named.containsKey('delta')) {
          final delta = D4.getRequiredNamedArg<dynamic>(named, 'delta', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, delta: delta);
        }
        if (named.containsKey('kind') && !named.containsKey('position') && named.containsKey('delta')) {
          final kind = D4.getRequiredNamedArg<dynamic>(named, 'kind', 'copyWith');
          final delta = D4.getRequiredNamedArg<dynamic>(named, 'delta', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, kind: kind, delta: delta);
        }
        if (!named.containsKey('kind') && named.containsKey('position') && named.containsKey('delta')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'copyWith');
          final delta = D4.getRequiredNamedArg<dynamic>(named, 'delta', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, position: position, delta: delta);
        }
        if (named.containsKey('kind') && named.containsKey('position') && named.containsKey('delta')) {
          final kind = D4.getRequiredNamedArg<dynamic>(named, 'kind', 'copyWith');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'copyWith');
          final delta = D4.getRequiredNamedArg<dynamic>(named, 'delta', 'copyWith');
          return t.copyWith(viewId: viewId, timeStamp: timeStamp, pointer: pointer, device: device, buttons: buttons, obscured: obscured, pressure: pressure, pressureMin: pressureMin, pressureMax: pressureMax, distance: distance, distanceMax: distanceMax, size: size, radiusMajor: radiusMajor, radiusMinor: radiusMinor, radiusMin: radiusMin, radiusMax: radiusMax, orientation: orientation, tilt: tilt, synthesized: synthesized, embedderId: embedderId, kind: kind, position: position, delta: delta);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_7.PointerEvent>(target, 'PointerEvent');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    staticMethods: {
      'transformPosition': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 2, 'transformPosition');
        final transform = D4.getRequiredArg<$vector_math_1.Matrix4?>(positional, 0, 'transform', 'transformPosition');
        final position = D4.getRequiredArg<dynamic>(positional, 1, 'position', 'transformPosition');
        return $flutter_7.PointerEvent.transformPosition(transform, position);
      },
      'transformDeltaViaPositions': (visitor, positional, named, typeArgs) {
        final untransformedEndPosition = D4.getRequiredNamedArg<dynamic>(named, 'untransformedEndPosition', 'transformDeltaViaPositions');
        final transformedEndPosition = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'transformedEndPosition', 'transformDeltaViaPositions', '<default unavailable>');
        final untransformedDelta = D4.getRequiredNamedArg<dynamic>(named, 'untransformedDelta', 'transformDeltaViaPositions');
        final transform = D4.getRequiredNamedArg<$vector_math_1.Matrix4?>(named, 'transform', 'transformDeltaViaPositions');
        return $flutter_7.PointerEvent.transformDeltaViaPositions(untransformedEndPosition: untransformedEndPosition, transformedEndPosition: transformedEndPosition, untransformedDelta: untransformedDelta, transform: transform);
      },
      'removePerspectiveTransform': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'removePerspectiveTransform');
        final transform = D4.getRequiredArg<$vector_math_1.Matrix4>(positional, 0, 'transform', 'removePerspectiveTransform');
        return $flutter_7.PointerEvent.removePerspectiveTransform(transform);
      },
    },
    methodSignatures: {
      'transformed': 'PointerEvent transformed(Matrix4? transform)',
      'copyWith': 'PointerEvent copyWith({int? viewId, Duration? timeStamp, int? pointer, InvalidType kind, int? device, InvalidType position, InvalidType delta, int? buttons, bool? obscured, double? pressure, double? pressureMin, double? pressureMax, double? distance, double? distanceMax, double? size, double? radiusMajor, double? radiusMinor, double? radiusMin, double? radiusMax, double? orientation, double? tilt, bool? synthesized, int? embedderId})',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'embedderId': 'int get embedderId',
      'timeStamp': 'Duration get timeStamp',
      'pointer': 'int get pointer',
      'kind': 'InvalidType get kind',
      'device': 'int get device',
      'position': 'InvalidType get position',
      'delta': 'InvalidType get delta',
      'buttons': 'int get buttons',
      'down': 'bool get down',
      'obscured': 'bool get obscured',
      'pressure': 'double get pressure',
      'pressureMin': 'double get pressureMin',
      'pressureMax': 'double get pressureMax',
      'distance': 'double get distance',
      'distanceMax': 'double get distanceMax',
      'size': 'double get size',
      'radiusMajor': 'double get radiusMajor',
      'radiusMinor': 'double get radiusMinor',
      'radiusMin': 'double get radiusMin',
      'radiusMax': 'double get radiusMax',
      'orientation': 'double get orientation',
      'tilt': 'double get tilt',
      'platformData': 'int get platformData',
      'synthesized': 'bool get synthesized',
      'transform': 'Matrix4? get transform',
      'original': 'PointerEvent? get original',
      'localPosition': 'InvalidType get localPosition',
      'localDelta': 'InvalidType get localDelta',
      'distanceMin': 'double get distanceMin',
    },
    staticMethodSignatures: {
      'transformPosition': 'InvalidType transformPosition(Matrix4? transform, InvalidType position)',
      'transformDeltaViaPositions': 'InvalidType transformDeltaViaPositions({required InvalidType untransformedEndPosition, InvalidType transformedEndPosition, required InvalidType untransformedDelta, required Matrix4? transform})',
      'removePerspectiveTransform': 'Matrix4 removePerspectiveTransform(Matrix4 transform)',
    },
  );
}

// =============================================================================
// MouseCursorManager Bridge
// =============================================================================

BridgedClass _createMouseCursorManagerBridge() {
  return BridgedClass(
    nativeType: $flutter_31.MouseCursorManager,
    name: 'MouseCursorManager',
    isAssignable: (v) => v is $flutter_31.MouseCursorManager,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'MouseCursorManager');
        final fallbackMouseCursor = D4.getRequiredArg<$flutter_31.MouseCursor>(positional, 0, 'fallbackMouseCursor', 'MouseCursorManager');
        return $flutter_31.MouseCursorManager(fallbackMouseCursor);
      },
    },
    getters: {
      'fallbackMouseCursor': (visitor, target) => D4.validateTarget<$flutter_31.MouseCursorManager>(target, 'MouseCursorManager').fallbackMouseCursor,
    },
    methods: {
      'debugDeviceActiveCursor': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursorManager>(target, 'MouseCursorManager');
        D4.requireMinArgs(positional, 1, 'debugDeviceActiveCursor');
        final device = D4.getRequiredArg<int>(positional, 0, 'device', 'debugDeviceActiveCursor');
        return t.debugDeviceActiveCursor(device);
      },
      'handleDeviceCursorUpdate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursorManager>(target, 'MouseCursorManager');
        D4.requireMinArgs(positional, 3, 'handleDeviceCursorUpdate');
        final device = D4.getRequiredArg<int>(positional, 0, 'device', 'handleDeviceCursorUpdate');
        final triggeringEvent = D4.getRequiredArg<$flutter_7.PointerEvent?>(positional, 1, 'triggeringEvent', 'handleDeviceCursorUpdate');
        if (positional.length <= 2) {
          throw ArgumentError('handleDeviceCursorUpdate: Missing required argument "cursorCandidates" at position 2');
        }
        final cursorCandidates = D4.coerceList<$flutter_31.MouseCursor>(positional[2], 'cursorCandidates');
        t.handleDeviceCursorUpdate(device, triggeringEvent, cursorCandidates);
        return null;
      },
    },
    constructorSignatures: {
      '': 'MouseCursorManager(MouseCursor fallbackMouseCursor)',
    },
    methodSignatures: {
      'debugDeviceActiveCursor': 'MouseCursor? debugDeviceActiveCursor(int device)',
      'handleDeviceCursorUpdate': 'void handleDeviceCursorUpdate(int device, PointerEvent? triggeringEvent, Iterable<MouseCursor> cursorCandidates)',
    },
    getterSignatures: {
      'fallbackMouseCursor': 'MouseCursor get fallbackMouseCursor',
    },
  );
}

// =============================================================================
// MouseCursorSession Bridge
// =============================================================================

BridgedClass _createMouseCursorSessionBridge() {
  return BridgedClass(
    nativeType: $flutter_31.MouseCursorSession,
    name: 'MouseCursorSession',
    isAssignable: (v) => v is $flutter_31.MouseCursorSession,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'cursor': (visitor, target) => (D4.validateTarget<$flutter_31.MouseCursorSession>(target, 'MouseCursorSession') as dynamic).cursor,
      'device': (visitor, target) => D4.validateTarget<$flutter_31.MouseCursorSession>(target, 'MouseCursorSession').device,
    },
    methods: {
      'activate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursorSession>(target, 'MouseCursorSession');
        return (t as dynamic).activate();
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursorSession>(target, 'MouseCursorSession');
        (t as dynamic).dispose();
        return null;
      },
    },
    methodSignatures: {
      'activate': 'Future<void> activate()',
      'dispose': 'void dispose()',
    },
    getterSignatures: {
      'cursor': 'MouseCursor get cursor',
      'device': 'int get device',
    },
  );
}

// =============================================================================
// MouseCursor Bridge
// =============================================================================

BridgedClass _createMouseCursorBridge() {
  return BridgedClass(
    nativeType: $flutter_31.MouseCursor,
    name: 'MouseCursor',
    isAssignable: (v) => v is $flutter_31.MouseCursor,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'debugDescription': (visitor, target) => D4.validateTarget<$flutter_31.MouseCursor>(target, 'MouseCursor').debugDescription,
    },
    methods: {
      'createSession': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursor>(target, 'MouseCursor');
        D4.requireMinArgs(positional, 1, 'createSession');
        final device = D4.getRequiredArg<int>(positional, 0, 'device', 'createSession');
        return t.createSession(device);
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursor>(target, 'MouseCursor');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursor>(target, 'MouseCursor');
        return t.toStringShort();
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursor>(target, 'MouseCursor');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.MouseCursor>(target, 'MouseCursor');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
    },
    staticGetters: {
      'defer': (visitor) => $flutter_31.MouseCursor.defer,
      'uncontrolled': (visitor) => $flutter_31.MouseCursor.uncontrolled,
    },
    methodSignatures: {
      'createSession': 'MouseCursorSession createSession(int device)',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toStringShort': 'String toStringShort()',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'debugDescription': 'String get debugDescription',
    },
    staticGetterSignatures: {
      'defer': 'MouseCursor get defer',
      'uncontrolled': 'MouseCursor get uncontrolled',
    },
  );
}

// =============================================================================
// SystemMouseCursor Bridge
// =============================================================================

BridgedClass _createSystemMouseCursorBridge() {
  return BridgedClass(
    nativeType: $flutter_31.SystemMouseCursor,
    name: 'SystemMouseCursor',
    isAssignable: (v) => v is $flutter_31.SystemMouseCursor,
    hierarchyDepth: 2,
    constructors: {
    },
    getters: {
      'debugDescription': (visitor, target) => D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor').debugDescription,
      'kind': (visitor, target) => D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor').kind,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor').hashCode,
    },
    methods: {
      'createSession': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor');
        D4.requireMinArgs(positional, 1, 'createSession');
        final device = D4.getRequiredArg<int>(positional, 0, 'device', 'createSession');
        return t.createSession(device);
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor');
        return t.toStringShort();
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_31.SystemMouseCursor>(target, 'SystemMouseCursor');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    methodSignatures: {
      'createSession': 'MouseCursorSession createSession(int device)',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toStringShort': 'String toStringShort()',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
    },
    getterSignatures: {
      'debugDescription': 'String get debugDescription',
      'kind': 'String get kind',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// SystemMouseCursors Bridge
// =============================================================================

BridgedClass _createSystemMouseCursorsBridge() {
  return BridgedClass(
    nativeType: $flutter_31.SystemMouseCursors,
    name: 'SystemMouseCursors',
    isAssignable: (v) => v is $flutter_31.SystemMouseCursors,
    isAbstract: true,
    constructors: {
    },
    staticGetters: {
      'none': (visitor) => $flutter_31.SystemMouseCursors.none,
      'basic': (visitor) => $flutter_31.SystemMouseCursors.basic,
      'click': (visitor) => $flutter_31.SystemMouseCursors.click,
      'forbidden': (visitor) => $flutter_31.SystemMouseCursors.forbidden,
      'wait': (visitor) => $flutter_31.SystemMouseCursors.wait,
      'progress': (visitor) => $flutter_31.SystemMouseCursors.progress,
      'contextMenu': (visitor) => $flutter_31.SystemMouseCursors.contextMenu,
      'help': (visitor) => $flutter_31.SystemMouseCursors.help,
      'text': (visitor) => $flutter_31.SystemMouseCursors.text,
      'verticalText': (visitor) => $flutter_31.SystemMouseCursors.verticalText,
      'cell': (visitor) => $flutter_31.SystemMouseCursors.cell,
      'precise': (visitor) => $flutter_31.SystemMouseCursors.precise,
      'move': (visitor) => $flutter_31.SystemMouseCursors.move,
      'grab': (visitor) => $flutter_31.SystemMouseCursors.grab,
      'grabbing': (visitor) => $flutter_31.SystemMouseCursors.grabbing,
      'noDrop': (visitor) => $flutter_31.SystemMouseCursors.noDrop,
      'alias': (visitor) => $flutter_31.SystemMouseCursors.alias,
      'copy': (visitor) => $flutter_31.SystemMouseCursors.copy,
      'disappearing': (visitor) => $flutter_31.SystemMouseCursors.disappearing,
      'allScroll': (visitor) => $flutter_31.SystemMouseCursors.allScroll,
      'resizeLeftRight': (visitor) => $flutter_31.SystemMouseCursors.resizeLeftRight,
      'resizeUpDown': (visitor) => $flutter_31.SystemMouseCursors.resizeUpDown,
      'resizeUpLeftDownRight': (visitor) => $flutter_31.SystemMouseCursors.resizeUpLeftDownRight,
      'resizeUpRightDownLeft': (visitor) => $flutter_31.SystemMouseCursors.resizeUpRightDownLeft,
      'resizeUp': (visitor) => $flutter_31.SystemMouseCursors.resizeUp,
      'resizeDown': (visitor) => $flutter_31.SystemMouseCursors.resizeDown,
      'resizeLeft': (visitor) => $flutter_31.SystemMouseCursors.resizeLeft,
      'resizeRight': (visitor) => $flutter_31.SystemMouseCursors.resizeRight,
      'resizeUpLeft': (visitor) => $flutter_31.SystemMouseCursors.resizeUpLeft,
      'resizeUpRight': (visitor) => $flutter_31.SystemMouseCursors.resizeUpRight,
      'resizeDownLeft': (visitor) => $flutter_31.SystemMouseCursors.resizeDownLeft,
      'resizeDownRight': (visitor) => $flutter_31.SystemMouseCursors.resizeDownRight,
      'resizeColumn': (visitor) => $flutter_31.SystemMouseCursors.resizeColumn,
      'resizeRow': (visitor) => $flutter_31.SystemMouseCursors.resizeRow,
      'zoomIn': (visitor) => $flutter_31.SystemMouseCursors.zoomIn,
      'zoomOut': (visitor) => $flutter_31.SystemMouseCursors.zoomOut,
    },
    staticGetterSignatures: {
      'none': 'SystemMouseCursor get none',
      'basic': 'SystemMouseCursor get basic',
      'click': 'SystemMouseCursor get click',
      'forbidden': 'SystemMouseCursor get forbidden',
      'wait': 'SystemMouseCursor get wait',
      'progress': 'SystemMouseCursor get progress',
      'contextMenu': 'SystemMouseCursor get contextMenu',
      'help': 'SystemMouseCursor get help',
      'text': 'SystemMouseCursor get text',
      'verticalText': 'SystemMouseCursor get verticalText',
      'cell': 'SystemMouseCursor get cell',
      'precise': 'SystemMouseCursor get precise',
      'move': 'SystemMouseCursor get move',
      'grab': 'SystemMouseCursor get grab',
      'grabbing': 'SystemMouseCursor get grabbing',
      'noDrop': 'SystemMouseCursor get noDrop',
      'alias': 'SystemMouseCursor get alias',
      'copy': 'SystemMouseCursor get copy',
      'disappearing': 'SystemMouseCursor get disappearing',
      'allScroll': 'SystemMouseCursor get allScroll',
      'resizeLeftRight': 'SystemMouseCursor get resizeLeftRight',
      'resizeUpDown': 'SystemMouseCursor get resizeUpDown',
      'resizeUpLeftDownRight': 'SystemMouseCursor get resizeUpLeftDownRight',
      'resizeUpRightDownLeft': 'SystemMouseCursor get resizeUpRightDownLeft',
      'resizeUp': 'SystemMouseCursor get resizeUp',
      'resizeDown': 'SystemMouseCursor get resizeDown',
      'resizeLeft': 'SystemMouseCursor get resizeLeft',
      'resizeRight': 'SystemMouseCursor get resizeRight',
      'resizeUpLeft': 'SystemMouseCursor get resizeUpLeft',
      'resizeUpRight': 'SystemMouseCursor get resizeUpRight',
      'resizeDownLeft': 'SystemMouseCursor get resizeDownLeft',
      'resizeDownRight': 'SystemMouseCursor get resizeDownRight',
      'resizeColumn': 'SystemMouseCursor get resizeColumn',
      'resizeRow': 'SystemMouseCursor get resizeRow',
      'zoomIn': 'SystemMouseCursor get zoomIn',
      'zoomOut': 'SystemMouseCursor get zoomOut',
    },
  );
}

// =============================================================================
// MouseTrackerAnnotation Bridge
// =============================================================================

BridgedClass _createMouseTrackerAnnotationBridge() {
  return BridgedClass(
    nativeType: $flutter_32.MouseTrackerAnnotation,
    name: 'MouseTrackerAnnotation',
    isAssignable: (v) => v is $flutter_32.MouseTrackerAnnotation,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        final onEnterRaw = named['onEnter'];
        final onExitRaw = named['onExit'];
        final cursor = D4.getNamedArgWithDefault<$flutter_31.MouseCursor>(named, 'cursor', $flutter_31.MouseCursor.defer);
        final validForMouseTracker = D4.getNamedArgWithDefault<bool>(named, 'validForMouseTracker', true);
        return $flutter_32.MouseTrackerAnnotation(onEnter: onEnterRaw == null ? null : ($flutter_7.PointerEnterEvent p0) async { D4.callInterpreterCallback(visitor!, onEnterRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); }, onExit: onExitRaw == null ? null : ($flutter_7.PointerExitEvent p0) async { D4.callInterpreterCallback(visitor!, onExitRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); }, cursor: cursor, validForMouseTracker: validForMouseTracker);
      },
    },
    getters: {
      'onEnter': (visitor, target) => D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation').onEnter,
      'onExit': (visitor, target) => D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation').onExit,
      'cursor': (visitor, target) => (D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation') as dynamic).cursor,
      'validForMouseTracker': (visitor, target) => D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation').validForMouseTracker,
    },
    methods: {
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_32.MouseTrackerAnnotation>(target, 'MouseTrackerAnnotation');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
    },
    constructorSignatures: {
      '': 'const MouseTrackerAnnotation({PointerEnterEventListener? onEnter, PointerExitEventListener? onExit, MouseCursor cursor = MouseCursor.defer, bool validForMouseTracker = true})',
    },
    methodSignatures: {
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'onEnter': 'PointerEnterEventListener? get onEnter',
      'onExit': 'PointerExitEventListener? get onExit',
      'cursor': 'MouseCursor get cursor',
      'validForMouseTracker': 'bool get validForMouseTracker',
    },
  );
}

// =============================================================================
// BasicMessageChannel Bridge
// =============================================================================

BridgedClass _createBasicMessageChannelBridge() {
  return BridgedClass(
    nativeType: $flutter_33.BasicMessageChannel,
    name: 'BasicMessageChannel',
    isAssignable: (v) => v is $flutter_33.BasicMessageChannel,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 2, 'BasicMessageChannel');
        final name = D4.getRequiredArg<String>(positional, 0, 'name', 'BasicMessageChannel');
        final codec = D4.getRequiredArg<$flutter_29.MessageCodec<dynamic>>(positional, 1, 'codec', 'BasicMessageChannel');
        final binaryMessenger = D4.getOptionalNamedArg<$flutter_14.BinaryMessenger?>(named, 'binaryMessenger');
        return $flutter_33.BasicMessageChannel(name, codec, binaryMessenger: binaryMessenger);
      },
    },
    getters: {
      'name': (visitor, target) => D4.validateTarget<$flutter_33.BasicMessageChannel>(target, 'BasicMessageChannel').name,
      'codec': (visitor, target) => (D4.validateTarget<$flutter_33.BasicMessageChannel>(target, 'BasicMessageChannel') as dynamic).codec,
      'binaryMessenger': (visitor, target) => D4.validateTarget<$flutter_33.BasicMessageChannel>(target, 'BasicMessageChannel').binaryMessenger,
    },
    methods: {
      'send': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.BasicMessageChannel>(target, 'BasicMessageChannel');
        D4.requireMinArgs(positional, 1, 'send');
        final message = D4.getRequiredArg<dynamic>(positional, 0, 'message', 'send');
        return t.send(message);
      },
      'setMessageHandler': $tom_d4rt_flutter_ast_1.BasicMessageChannelUserBridge.overrideMethodSetMessageHandler,
    },
    constructorSignatures: {
      '': 'const BasicMessageChannel(String name, MessageCodec<T> codec, {BinaryMessenger? binaryMessenger})',
    },
    methodSignatures: {
      'send': 'Future<T?> send(T message)',
      'setMessageHandler': 'void setMessageHandler(Future<T> Function(T? message)? handler)',
    },
    getterSignatures: {
      'name': 'String get name',
      'codec': 'MessageCodec<T> get codec',
      'binaryMessenger': 'BinaryMessenger get binaryMessenger',
    },
  );
}

// =============================================================================
// MethodChannel Bridge
// =============================================================================

BridgedClass _createMethodChannelBridge() {
  return BridgedClass(
    nativeType: $flutter_33.MethodChannel,
    name: 'MethodChannel',
    isAssignable: (v) => v is $flutter_33.MethodChannel,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'MethodChannel');
        final name = D4.getRequiredArg<String>(positional, 0, 'name', 'MethodChannel');
        final codec = D4.getOptionalArgWithDefault<$flutter_29.MethodCodec>(positional, 1, 'codec', const $flutter_30.StandardMethodCodec());
        final binaryMessenger = D4.getOptionalArg<$flutter_14.BinaryMessenger?>(positional, 2, 'binaryMessenger');
        return $flutter_33.MethodChannel(name, codec, binaryMessenger);
      },
    },
    getters: {
      'name': (visitor, target) => D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel').name,
      'codec': (visitor, target) => D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel').codec,
      'binaryMessenger': (visitor, target) => D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel').binaryMessenger,
    },
    methods: {
      'invokeMethod': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel');
        D4.requireMinArgs(positional, 1, 'invokeMethod');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'invokeMethod');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return t.invokeMethod(method, arguments);
      },
      'invokeListMethod': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel');
        D4.requireMinArgs(positional, 1, 'invokeListMethod');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'invokeListMethod');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return t.invokeListMethod(method, arguments);
      },
      'invokeMapMethod': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel');
        D4.requireMinArgs(positional, 1, 'invokeMapMethod');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'invokeMapMethod');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return t.invokeMapMethod(method, arguments);
      },
      'setMethodCallHandler': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.MethodChannel>(target, 'MethodChannel');
        D4.requireMinArgs(positional, 1, 'setMethodCallHandler');
        if (positional.isEmpty) {
          throw ArgumentError('setMethodCallHandler: Missing required argument "handler" at position 0');
        }
        final handlerRaw = positional[0];
        t.setMethodCallHandler(handlerRaw == null ? null : (($flutter_29.MethodCall p0) { return Future.value(D4.callInterpreterCallback(visitor!, handlerRaw, [p0])).then((v) => v as dynamic); }) as Future<dynamic> Function($flutter_29.MethodCall));
        return null;
      },
    },
    constructorSignatures: {
      '': 'const MethodChannel(String name, [MethodCodec codec = const StandardMethodCodec(), BinaryMessenger? binaryMessenger])',
    },
    methodSignatures: {
      'invokeMethod': 'Future<T?> invokeMethod(String method, [dynamic arguments])',
      'invokeListMethod': 'Future<List<T>?> invokeListMethod(String method, [dynamic arguments])',
      'invokeMapMethod': 'Future<Map<K, V>?> invokeMapMethod(String method, [dynamic arguments])',
      'setMethodCallHandler': 'void setMethodCallHandler(Future Function(MethodCall call)? handler)',
    },
    getterSignatures: {
      'name': 'String get name',
      'codec': 'MethodCodec get codec',
      'binaryMessenger': 'BinaryMessenger get binaryMessenger',
    },
  );
}

// =============================================================================
// OptionalMethodChannel Bridge
// =============================================================================

BridgedClass _createOptionalMethodChannelBridge() {
  return BridgedClass(
    nativeType: $flutter_33.OptionalMethodChannel,
    name: 'OptionalMethodChannel',
    isAssignable: (v) => v is $flutter_33.OptionalMethodChannel,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'OptionalMethodChannel');
        final name = D4.getRequiredArg<String>(positional, 0, 'name', 'OptionalMethodChannel');
        final codec = D4.getOptionalArgWithDefault<$flutter_29.MethodCodec>(positional, 1, 'codec', const $flutter_30.StandardMethodCodec());
        final binaryMessenger = D4.getOptionalArg<$flutter_14.BinaryMessenger?>(positional, 2, 'binaryMessenger');
        return $flutter_33.OptionalMethodChannel(name, codec, binaryMessenger);
      },
    },
    getters: {
      'name': (visitor, target) => D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel').name,
      'codec': (visitor, target) => D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel').codec,
      'binaryMessenger': (visitor, target) => D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel').binaryMessenger,
    },
    methods: {
      'invokeMethod': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel');
        D4.requireMinArgs(positional, 1, 'invokeMethod');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'invokeMethod');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return t.invokeMethod(method, arguments);
      },
      'invokeListMethod': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel');
        D4.requireMinArgs(positional, 1, 'invokeListMethod');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'invokeListMethod');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return t.invokeListMethod(method, arguments);
      },
      'invokeMapMethod': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel');
        D4.requireMinArgs(positional, 1, 'invokeMapMethod');
        final method = D4.getRequiredArg<String>(positional, 0, 'method', 'invokeMapMethod');
        final arguments = D4.getOptionalArg<dynamic>(positional, 1, 'arguments');
        return t.invokeMapMethod(method, arguments);
      },
      'setMethodCallHandler': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.OptionalMethodChannel>(target, 'OptionalMethodChannel');
        D4.requireMinArgs(positional, 1, 'setMethodCallHandler');
        if (positional.isEmpty) {
          throw ArgumentError('setMethodCallHandler: Missing required argument "handler" at position 0');
        }
        final handlerRaw = positional[0];
        t.setMethodCallHandler(handlerRaw == null ? null : (($flutter_29.MethodCall p0) { return Future.value(D4.callInterpreterCallback(visitor!, handlerRaw, [p0])).then((v) => v as dynamic); }) as Future<dynamic> Function($flutter_29.MethodCall));
        return null;
      },
    },
    constructorSignatures: {
      '': 'const OptionalMethodChannel(String name, [MethodCodec codec = const StandardMethodCodec(), BinaryMessenger? binaryMessenger])',
    },
    methodSignatures: {
      'invokeMethod': 'Future<T?> invokeMethod(String method, [dynamic arguments])',
      'invokeListMethod': 'Future<List<T>?> invokeListMethod(String method, [dynamic arguments])',
      'invokeMapMethod': 'Future<Map<K, V>?> invokeMapMethod(String method, [dynamic arguments])',
      'setMethodCallHandler': 'void setMethodCallHandler(Future Function(MethodCall call)? handler)',
    },
    getterSignatures: {
      'name': 'String get name',
      'codec': 'MethodCodec get codec',
      'binaryMessenger': 'BinaryMessenger get binaryMessenger',
    },
  );
}

// =============================================================================
// EventChannel Bridge
// =============================================================================

BridgedClass _createEventChannelBridge() {
  return BridgedClass(
    nativeType: $flutter_33.EventChannel,
    name: 'EventChannel',
    isAssignable: (v) => v is $flutter_33.EventChannel,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'EventChannel');
        final name = D4.getRequiredArg<String>(positional, 0, 'name', 'EventChannel');
        final codec = D4.getOptionalArgWithDefault<$flutter_29.MethodCodec>(positional, 1, 'codec', const $flutter_30.StandardMethodCodec());
        final binaryMessenger = D4.getOptionalArg<$flutter_14.BinaryMessenger?>(positional, 2, 'binaryMessenger');
        return $flutter_33.EventChannel(name, codec, binaryMessenger);
      },
    },
    getters: {
      'name': (visitor, target) => D4.validateTarget<$flutter_33.EventChannel>(target, 'EventChannel').name,
      'codec': (visitor, target) => D4.validateTarget<$flutter_33.EventChannel>(target, 'EventChannel').codec,
      'binaryMessenger': (visitor, target) => D4.validateTarget<$flutter_33.EventChannel>(target, 'EventChannel').binaryMessenger,
    },
    methods: {
      'receiveBroadcastStream': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_33.EventChannel>(target, 'EventChannel');
        final arguments = D4.getOptionalArg<dynamic>(positional, 0, 'arguments');
        return t.receiveBroadcastStream(arguments);
      },
    },
    constructorSignatures: {
      '': 'const EventChannel(String name, [MethodCodec codec = const StandardMethodCodec(), BinaryMessenger? binaryMessenger])',
    },
    methodSignatures: {
      'receiveBroadcastStream': 'Stream receiveBroadcastStream([dynamic arguments])',
    },
    getterSignatures: {
      'name': 'String get name',
      'codec': 'MethodCodec get codec',
      'binaryMessenger': 'BinaryMessenger get binaryMessenger',
    },
  );
}

// =============================================================================
// PlatformViewsRegistry Bridge
// =============================================================================

BridgedClass _createPlatformViewsRegistryBridge() {
  return BridgedClass(
    nativeType: $flutter_34.PlatformViewsRegistry,
    name: 'PlatformViewsRegistry',
    isAssignable: (v) => v is $flutter_34.PlatformViewsRegistry,
    constructors: {
    },
    methods: {
      'getNextPlatformViewId': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.PlatformViewsRegistry>(target, 'PlatformViewsRegistry');
        return t.getNextPlatformViewId();
      },
    },
    methodSignatures: {
      'getNextPlatformViewId': 'int getNextPlatformViewId()',
    },
  );
}

// =============================================================================
// PlatformViewsService Bridge
// =============================================================================

BridgedClass _createPlatformViewsServiceBridge() {
  return BridgedClass(
    nativeType: $flutter_34.PlatformViewsService,
    name: 'PlatformViewsService',
    isAssignable: (v) => v is $flutter_34.PlatformViewsService,
    constructors: {
    },
    staticMethods: {
      'initAndroidView': (visitor, positional, named, typeArgs) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'initAndroidView');
        final viewType = D4.getRequiredNamedArg<String>(named, 'viewType', 'initAndroidView');
        final layoutDirection = D4.getRequiredNamedArg<dynamic>(named, 'layoutDirection', 'initAndroidView');
        final creationParams = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'creationParams', 'initAndroidView', '<default unavailable>');
        final creationParamsCodec = D4.getOptionalNamedArg<$flutter_29.MessageCodec?>(named, 'creationParamsCodec');
        final onFocus = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'onFocus', 'initAndroidView', '<default unavailable>');
        return $flutter_34.PlatformViewsService.initAndroidView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus);
      },
      'initSurfaceAndroidView': (visitor, positional, named, typeArgs) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'initSurfaceAndroidView');
        final viewType = D4.getRequiredNamedArg<String>(named, 'viewType', 'initSurfaceAndroidView');
        final layoutDirection = D4.getRequiredNamedArg<dynamic>(named, 'layoutDirection', 'initSurfaceAndroidView');
        final creationParams = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'creationParams', 'initSurfaceAndroidView', '<default unavailable>');
        final creationParamsCodec = D4.getOptionalNamedArg<$flutter_29.MessageCodec?>(named, 'creationParamsCodec');
        final onFocus = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'onFocus', 'initSurfaceAndroidView', '<default unavailable>');
        return $flutter_34.PlatformViewsService.initSurfaceAndroidView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus);
      },
      'initExpensiveAndroidView': (visitor, positional, named, typeArgs) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'initExpensiveAndroidView');
        final viewType = D4.getRequiredNamedArg<String>(named, 'viewType', 'initExpensiveAndroidView');
        final layoutDirection = D4.getRequiredNamedArg<dynamic>(named, 'layoutDirection', 'initExpensiveAndroidView');
        final creationParams = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'creationParams', 'initExpensiveAndroidView', '<default unavailable>');
        final creationParamsCodec = D4.getOptionalNamedArg<$flutter_29.MessageCodec?>(named, 'creationParamsCodec');
        final onFocus = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'onFocus', 'initExpensiveAndroidView', '<default unavailable>');
        return $flutter_34.PlatformViewsService.initExpensiveAndroidView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus);
      },
      'initHybridAndroidView': (visitor, positional, named, typeArgs) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'initHybridAndroidView');
        final viewType = D4.getRequiredNamedArg<String>(named, 'viewType', 'initHybridAndroidView');
        final layoutDirection = D4.getRequiredNamedArg<dynamic>(named, 'layoutDirection', 'initHybridAndroidView');
        final creationParams = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'creationParams', 'initHybridAndroidView', '<default unavailable>');
        final creationParamsCodec = D4.getOptionalNamedArg<$flutter_29.MessageCodec?>(named, 'creationParamsCodec');
        final onFocus = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'onFocus', 'initHybridAndroidView', '<default unavailable>');
        return $flutter_34.PlatformViewsService.initHybridAndroidView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus);
      },
      'initUiKitView': (visitor, positional, named, typeArgs) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'initUiKitView');
        final viewType = D4.getRequiredNamedArg<String>(named, 'viewType', 'initUiKitView');
        final layoutDirection = D4.getRequiredNamedArg<dynamic>(named, 'layoutDirection', 'initUiKitView');
        final creationParams = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'creationParams', 'initUiKitView', '<default unavailable>');
        final creationParamsCodec = D4.getOptionalNamedArg<$flutter_29.MessageCodec?>(named, 'creationParamsCodec');
        final onFocus = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'onFocus', 'initUiKitView', '<default unavailable>');
        if (!named.containsKey('gestureBlockingPolicy')) {
          return $flutter_34.PlatformViewsService.initUiKitView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus);
        }
        if (named.containsKey('gestureBlockingPolicy')) {
          final gestureBlockingPolicy = D4.getRequiredNamedArg<$flutter_34.UiKitViewGestureBlockingPolicy>(named, 'gestureBlockingPolicy', 'initUiKitView');
          return $flutter_34.PlatformViewsService.initUiKitView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus, gestureBlockingPolicy: gestureBlockingPolicy);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'initAppKitView': (visitor, positional, named, typeArgs) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'initAppKitView');
        final viewType = D4.getRequiredNamedArg<String>(named, 'viewType', 'initAppKitView');
        final layoutDirection = D4.getRequiredNamedArg<dynamic>(named, 'layoutDirection', 'initAppKitView');
        final creationParams = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'creationParams', 'initAppKitView', '<default unavailable>');
        final creationParamsCodec = D4.getOptionalNamedArg<$flutter_29.MessageCodec?>(named, 'creationParamsCodec');
        final onFocus = D4.getRequiredNamedArgTodoDefault<dynamic>(named, 'onFocus', 'initAppKitView', '<default unavailable>');
        return $flutter_34.PlatformViewsService.initAppKitView(id: id, viewType: viewType, layoutDirection: layoutDirection, creationParams: creationParams, creationParamsCodec: creationParamsCodec, onFocus: onFocus);
      },
    },
    staticMethodSignatures: {
      'initAndroidView': 'AndroidViewController initAndroidView({required int id, required String viewType, required InvalidType layoutDirection, dynamic creationParams, MessageCodec? creationParamsCodec, InvalidType onFocus})',
      'initSurfaceAndroidView': 'SurfaceAndroidViewController initSurfaceAndroidView({required int id, required String viewType, required InvalidType layoutDirection, dynamic creationParams, MessageCodec? creationParamsCodec, InvalidType onFocus})',
      'initExpensiveAndroidView': 'ExpensiveAndroidViewController initExpensiveAndroidView({required int id, required String viewType, required InvalidType layoutDirection, dynamic creationParams, MessageCodec? creationParamsCodec, InvalidType onFocus})',
      'initHybridAndroidView': 'HybridAndroidViewController initHybridAndroidView({required int id, required String viewType, required InvalidType layoutDirection, dynamic creationParams, MessageCodec? creationParamsCodec, InvalidType onFocus})',
      'initUiKitView': 'Future<UiKitViewController> initUiKitView({required int id, required String viewType, UiKitViewGestureBlockingPolicy gestureBlockingPolicy = .fallbackToPluginDefault, required InvalidType layoutDirection, dynamic creationParams, MessageCodec? creationParamsCodec, InvalidType onFocus})',
      'initAppKitView': 'Future<AppKitViewController> initAppKitView({required int id, required String viewType, required InvalidType layoutDirection, dynamic creationParams, MessageCodec? creationParamsCodec, InvalidType onFocus})',
    },
  );
}

// =============================================================================
// AndroidPointerProperties Bridge
// =============================================================================

BridgedClass _createAndroidPointerPropertiesBridge() {
  return BridgedClass(
    nativeType: $flutter_34.AndroidPointerProperties,
    name: 'AndroidPointerProperties',
    isAssignable: (v) => v is $flutter_34.AndroidPointerProperties,
    constructors: {
      '': (visitor, positional, named) {
        final id = D4.getRequiredNamedArg<int>(named, 'id', 'AndroidPointerProperties');
        final toolType = D4.getRequiredNamedArg<int>(named, 'toolType', 'AndroidPointerProperties');
        return $flutter_34.AndroidPointerProperties(id: id, toolType: toolType);
      },
    },
    getters: {
      'id': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerProperties>(target, 'AndroidPointerProperties').id,
      'toolType': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerProperties>(target, 'AndroidPointerProperties').toolType,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidPointerProperties>(target, 'AndroidPointerProperties');
        return t.toString();
      },
    },
    staticGetters: {
      'kToolTypeUnknown': (visitor) => $flutter_34.AndroidPointerProperties.kToolTypeUnknown,
      'kToolTypeFinger': (visitor) => $flutter_34.AndroidPointerProperties.kToolTypeFinger,
      'kToolTypeStylus': (visitor) => $flutter_34.AndroidPointerProperties.kToolTypeStylus,
      'kToolTypeMouse': (visitor) => $flutter_34.AndroidPointerProperties.kToolTypeMouse,
      'kToolTypeEraser': (visitor) => $flutter_34.AndroidPointerProperties.kToolTypeEraser,
    },
    constructorSignatures: {
      '': 'const AndroidPointerProperties({required int id, required int toolType})',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'id': 'int get id',
      'toolType': 'int get toolType',
    },
    staticGetterSignatures: {
      'kToolTypeUnknown': 'int get kToolTypeUnknown',
      'kToolTypeFinger': 'int get kToolTypeFinger',
      'kToolTypeStylus': 'int get kToolTypeStylus',
      'kToolTypeMouse': 'int get kToolTypeMouse',
      'kToolTypeEraser': 'int get kToolTypeEraser',
    },
  );
}

// =============================================================================
// AndroidPointerCoords Bridge
// =============================================================================

BridgedClass _createAndroidPointerCoordsBridge() {
  return BridgedClass(
    nativeType: $flutter_34.AndroidPointerCoords,
    name: 'AndroidPointerCoords',
    isAssignable: (v) => v is $flutter_34.AndroidPointerCoords,
    constructors: {
      '': (visitor, positional, named) {
        final orientation = D4.getRequiredNamedArg<double>(named, 'orientation', 'AndroidPointerCoords');
        final pressure = D4.getRequiredNamedArg<double>(named, 'pressure', 'AndroidPointerCoords');
        final size = D4.getRequiredNamedArg<double>(named, 'size', 'AndroidPointerCoords');
        final toolMajor = D4.getRequiredNamedArg<double>(named, 'toolMajor', 'AndroidPointerCoords');
        final toolMinor = D4.getRequiredNamedArg<double>(named, 'toolMinor', 'AndroidPointerCoords');
        final touchMajor = D4.getRequiredNamedArg<double>(named, 'touchMajor', 'AndroidPointerCoords');
        final touchMinor = D4.getRequiredNamedArg<double>(named, 'touchMinor', 'AndroidPointerCoords');
        final x = D4.getRequiredNamedArg<double>(named, 'x', 'AndroidPointerCoords');
        final y = D4.getRequiredNamedArg<double>(named, 'y', 'AndroidPointerCoords');
        return $flutter_34.AndroidPointerCoords(orientation: orientation, pressure: pressure, size: size, toolMajor: toolMajor, toolMinor: toolMinor, touchMajor: touchMajor, touchMinor: touchMinor, x: x, y: y);
      },
    },
    getters: {
      'orientation': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').orientation,
      'pressure': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').pressure,
      'size': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').size,
      'toolMajor': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').toolMajor,
      'toolMinor': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').toolMinor,
      'touchMajor': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').touchMajor,
      'touchMinor': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').touchMinor,
      'x': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').x,
      'y': (visitor, target) => D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords').y,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidPointerCoords>(target, 'AndroidPointerCoords');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'const AndroidPointerCoords({required double orientation, required double pressure, required double size, required double toolMajor, required double toolMinor, required double touchMajor, required double touchMinor, required double x, required double y})',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'orientation': 'double get orientation',
      'pressure': 'double get pressure',
      'size': 'double get size',
      'toolMajor': 'double get toolMajor',
      'toolMinor': 'double get toolMinor',
      'touchMajor': 'double get touchMajor',
      'touchMinor': 'double get touchMinor',
      'x': 'double get x',
      'y': 'double get y',
    },
  );
}

// =============================================================================
// AndroidMotionEvent Bridge
// =============================================================================

BridgedClass _createAndroidMotionEventBridge() {
  return BridgedClass(
    nativeType: $flutter_34.AndroidMotionEvent,
    name: 'AndroidMotionEvent',
    isAssignable: (v) => v is $flutter_34.AndroidMotionEvent,
    constructors: {
      '': (visitor, positional, named) {
        final downTime = D4.getRequiredNamedArg<int>(named, 'downTime', 'AndroidMotionEvent');
        final eventTime = D4.getRequiredNamedArg<int>(named, 'eventTime', 'AndroidMotionEvent');
        final action = D4.getRequiredNamedArg<int>(named, 'action', 'AndroidMotionEvent');
        final pointerCount = D4.getRequiredNamedArg<int>(named, 'pointerCount', 'AndroidMotionEvent');
        if (!named.containsKey('pointerProperties') || named['pointerProperties'] == null) {
          throw ArgumentError('AndroidMotionEvent: Missing required named argument "pointerProperties"');
        }
        final pointerProperties = D4.coerceList<$flutter_34.AndroidPointerProperties>(named['pointerProperties'], 'pointerProperties');
        if (!named.containsKey('pointerCoords') || named['pointerCoords'] == null) {
          throw ArgumentError('AndroidMotionEvent: Missing required named argument "pointerCoords"');
        }
        final pointerCoords = D4.coerceList<$flutter_34.AndroidPointerCoords>(named['pointerCoords'], 'pointerCoords');
        final metaState = D4.getRequiredNamedArg<int>(named, 'metaState', 'AndroidMotionEvent');
        final buttonState = D4.getRequiredNamedArg<int>(named, 'buttonState', 'AndroidMotionEvent');
        final xPrecision = D4.getRequiredNamedArg<double>(named, 'xPrecision', 'AndroidMotionEvent');
        final yPrecision = D4.getRequiredNamedArg<double>(named, 'yPrecision', 'AndroidMotionEvent');
        final deviceId = D4.getRequiredNamedArg<int>(named, 'deviceId', 'AndroidMotionEvent');
        final edgeFlags = D4.getRequiredNamedArg<int>(named, 'edgeFlags', 'AndroidMotionEvent');
        final source = D4.getRequiredNamedArg<int>(named, 'source', 'AndroidMotionEvent');
        final flags = D4.getRequiredNamedArg<int>(named, 'flags', 'AndroidMotionEvent');
        final motionEventId = D4.getRequiredNamedArg<int>(named, 'motionEventId', 'AndroidMotionEvent');
        return $flutter_34.AndroidMotionEvent(downTime: downTime, eventTime: eventTime, action: action, pointerCount: pointerCount, pointerProperties: pointerProperties, pointerCoords: pointerCoords, metaState: metaState, buttonState: buttonState, xPrecision: xPrecision, yPrecision: yPrecision, deviceId: deviceId, edgeFlags: edgeFlags, source: source, flags: flags, motionEventId: motionEventId);
      },
    },
    getters: {
      'downTime': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').downTime,
      'eventTime': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').eventTime,
      'action': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').action,
      'pointerCount': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').pointerCount,
      'pointerProperties': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').pointerProperties,
      'pointerCoords': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').pointerCoords,
      'metaState': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').metaState,
      'buttonState': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').buttonState,
      'xPrecision': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').xPrecision,
      'yPrecision': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').yPrecision,
      'deviceId': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').deviceId,
      'edgeFlags': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').edgeFlags,
      'source': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').source,
      'flags': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').flags,
      'motionEventId': (visitor, target) => D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent').motionEventId,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidMotionEvent>(target, 'AndroidMotionEvent');
        return t.toString();
      },
    },
    constructorSignatures: {
      '': 'AndroidMotionEvent({required int downTime, required int eventTime, required int action, required int pointerCount, required List<AndroidPointerProperties> pointerProperties, required List<AndroidPointerCoords> pointerCoords, required int metaState, required int buttonState, required double xPrecision, required double yPrecision, required int deviceId, required int edgeFlags, required int source, required int flags, required int motionEventId})',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'downTime': 'int get downTime',
      'eventTime': 'int get eventTime',
      'action': 'int get action',
      'pointerCount': 'int get pointerCount',
      'pointerProperties': 'List<AndroidPointerProperties> get pointerProperties',
      'pointerCoords': 'List<AndroidPointerCoords> get pointerCoords',
      'metaState': 'int get metaState',
      'buttonState': 'int get buttonState',
      'xPrecision': 'double get xPrecision',
      'yPrecision': 'double get yPrecision',
      'deviceId': 'int get deviceId',
      'edgeFlags': 'int get edgeFlags',
      'source': 'int get source',
      'flags': 'int get flags',
      'motionEventId': 'int get motionEventId',
    },
  );
}

// =============================================================================
// AndroidViewController Bridge
// =============================================================================

BridgedClass _createAndroidViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.AndroidViewController,
    name: 'AndroidViewController',
    isAssignable: (v) => v is $flutter_34.AndroidViewController,
    hierarchyDepth: 1,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').viewId,
      'awaitingCreation': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').awaitingCreation,
      'textureId': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').textureId,
      'requiresViewComposition': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').requiresViewComposition,
      'pointTransformer': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').pointTransformer,
      'isCreated': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').isCreated,
      'createdCallbacks': (visitor, target) => D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').createdCallbacks,
    },
    setters: {
      'pointTransformer': (visitor, target, value) {
        final pointTransformerRaw = D4.extractBridgedArgOrNull<dynamic>(value, 'pointTransformer');
        D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController').pointTransformer = (dynamic p0) { return D4.castCallbackResult<dynamic>(D4.callInterpreterCallback(visitor!, pointTransformerRaw, [p0])); };
      },
    },
    methods: {
      'dispatchPointerEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'dispatchPointerEvent');
        final event = D4.getRequiredArg<$flutter_7.PointerEvent>(positional, 0, 'event', 'dispatchPointerEvent');
        return t.dispatchPointerEvent(event);
      },
      'create': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        if (!named.containsKey('size') && !named.containsKey('position')) {
          return t.create();
        }
        if (named.containsKey('size') && !named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          return t.create(size: size);
        }
        if (!named.containsKey('size') && named.containsKey('position')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(position: position);
        }
        if (named.containsKey('size') && named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(size: size, position: position);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        return (t as dynamic).dispose();
      },
      'clearFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        return t.clearFocus();
      },
      'setSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'setSize');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'setSize');
        return t.setSize(size);
      },
      'setOffset': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'setOffset');
        final off = D4.getRequiredArg<dynamic>(positional, 0, 'off', 'setOffset');
        return t.setOffset(off);
      },
      'sendMotionEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'sendMotionEvent');
        final event = D4.getRequiredArg<$flutter_34.AndroidMotionEvent>(positional, 0, 'event', 'sendMotionEvent');
        return t.sendMotionEvent(event);
      },
      'addOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'addOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('addOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.addOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'removeOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'removeOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('removeOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.removeOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AndroidViewController>(target, 'AndroidViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
    },
    staticGetters: {
      'kActionDown': (visitor) => $flutter_34.AndroidViewController.kActionDown,
      'kActionUp': (visitor) => $flutter_34.AndroidViewController.kActionUp,
      'kActionMove': (visitor) => $flutter_34.AndroidViewController.kActionMove,
      'kActionCancel': (visitor) => $flutter_34.AndroidViewController.kActionCancel,
      'kActionPointerDown': (visitor) => $flutter_34.AndroidViewController.kActionPointerDown,
      'kActionPointerUp': (visitor) => $flutter_34.AndroidViewController.kActionPointerUp,
      'kAndroidLayoutDirectionLtr': (visitor) => $flutter_34.AndroidViewController.kAndroidLayoutDirectionLtr,
      'kAndroidLayoutDirectionRtl': (visitor) => $flutter_34.AndroidViewController.kAndroidLayoutDirectionRtl,
      'kInputDeviceSourceUnknown': (visitor) => $flutter_34.AndroidViewController.kInputDeviceSourceUnknown,
      'kInputDeviceSourceTouchScreen': (visitor) => $flutter_34.AndroidViewController.kInputDeviceSourceTouchScreen,
      'kInputDeviceSourceMouse': (visitor) => $flutter_34.AndroidViewController.kInputDeviceSourceMouse,
      'kInputDeviceSourceStylus': (visitor) => $flutter_34.AndroidViewController.kInputDeviceSourceStylus,
      'kInputDeviceSourceTouchPad': (visitor) => $flutter_34.AndroidViewController.kInputDeviceSourceTouchPad,
    },
    staticMethods: {
      'pointerAction': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 2, 'pointerAction');
        final pointerId = D4.getRequiredArg<int>(positional, 0, 'pointerId', 'pointerAction');
        final action = D4.getRequiredArg<int>(positional, 1, 'action', 'pointerAction');
        return $flutter_34.AndroidViewController.pointerAction(pointerId, action);
      },
    },
    methodSignatures: {
      'dispatchPointerEvent': 'Future<void> dispatchPointerEvent(PointerEvent event)',
      'create': 'Future<void> create({InvalidType size, InvalidType position})',
      'dispose': 'Future<void> dispose()',
      'clearFocus': 'Future<void> clearFocus()',
      'setSize': 'Future<InvalidType> setSize(InvalidType size)',
      'setOffset': 'Future<void> setOffset(InvalidType off)',
      'sendMotionEvent': 'Future<void> sendMotionEvent(AndroidMotionEvent event)',
      'addOnPlatformViewCreatedListener': 'void addOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'removeOnPlatformViewCreatedListener': 'void removeOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'awaitingCreation': 'bool get awaitingCreation',
      'textureId': 'int? get textureId',
      'requiresViewComposition': 'bool get requiresViewComposition',
      'pointTransformer': 'PointTransformer get pointTransformer',
      'isCreated': 'bool get isCreated',
      'createdCallbacks': 'List<PlatformViewCreatedCallback> get createdCallbacks',
    },
    setterSignatures: {
      'pointTransformer': 'set pointTransformer(PointTransformer value)',
    },
    staticMethodSignatures: {
      'pointerAction': 'int pointerAction(int pointerId, int action)',
    },
    staticGetterSignatures: {
      'kActionDown': 'int get kActionDown',
      'kActionUp': 'int get kActionUp',
      'kActionMove': 'int get kActionMove',
      'kActionCancel': 'int get kActionCancel',
      'kActionPointerDown': 'int get kActionPointerDown',
      'kActionPointerUp': 'int get kActionPointerUp',
      'kAndroidLayoutDirectionLtr': 'int get kAndroidLayoutDirectionLtr',
      'kAndroidLayoutDirectionRtl': 'int get kAndroidLayoutDirectionRtl',
      'kInputDeviceSourceUnknown': 'int get kInputDeviceSourceUnknown',
      'kInputDeviceSourceTouchScreen': 'int get kInputDeviceSourceTouchScreen',
      'kInputDeviceSourceMouse': 'int get kInputDeviceSourceMouse',
      'kInputDeviceSourceStylus': 'int get kInputDeviceSourceStylus',
      'kInputDeviceSourceTouchPad': 'int get kInputDeviceSourceTouchPad',
    },
  );
}

// =============================================================================
// SurfaceAndroidViewController Bridge
// =============================================================================

BridgedClass _createSurfaceAndroidViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.SurfaceAndroidViewController,
    name: 'SurfaceAndroidViewController',
    isAssignable: (v) => v is $flutter_34.SurfaceAndroidViewController,
    hierarchyDepth: 2,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').viewId,
      'awaitingCreation': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').awaitingCreation,
      'textureId': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').textureId,
      'requiresViewComposition': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').requiresViewComposition,
      'pointTransformer': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').pointTransformer,
      'isCreated': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').isCreated,
      'createdCallbacks': (visitor, target) => D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').createdCallbacks,
    },
    setters: {
      'pointTransformer': (visitor, target, value) {
        final pointTransformerRaw = D4.extractBridgedArgOrNull<dynamic>(value, 'pointTransformer');
        D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController').pointTransformer = (dynamic p0) { return D4.castCallbackResult<dynamic>(D4.callInterpreterCallback(visitor!, pointTransformerRaw, [p0])); };
      },
    },
    methods: {
      'dispatchPointerEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'dispatchPointerEvent');
        final event = D4.getRequiredArg<$flutter_7.PointerEvent>(positional, 0, 'event', 'dispatchPointerEvent');
        return t.dispatchPointerEvent(event);
      },
      'create': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        if (!named.containsKey('size') && !named.containsKey('position')) {
          return t.create();
        }
        if (named.containsKey('size') && !named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          return t.create(size: size);
        }
        if (!named.containsKey('size') && named.containsKey('position')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(position: position);
        }
        if (named.containsKey('size') && named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(size: size, position: position);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        return (t as dynamic).dispose();
      },
      'clearFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        return t.clearFocus();
      },
      'setSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setSize');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'setSize');
        return t.setSize(size);
      },
      'setOffset': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setOffset');
        final off = D4.getRequiredArg<dynamic>(positional, 0, 'off', 'setOffset');
        return t.setOffset(off);
      },
      'sendMotionEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'sendMotionEvent');
        final event = D4.getRequiredArg<$flutter_34.AndroidMotionEvent>(positional, 0, 'event', 'sendMotionEvent');
        return t.sendMotionEvent(event);
      },
      'addOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'addOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('addOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.addOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'removeOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'removeOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('removeOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.removeOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.SurfaceAndroidViewController>(target, 'SurfaceAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
    },
    methodSignatures: {
      'dispatchPointerEvent': 'Future<void> dispatchPointerEvent(PointerEvent event)',
      'create': 'Future<void> create({InvalidType size, InvalidType position})',
      'dispose': 'Future<void> dispose()',
      'clearFocus': 'Future<void> clearFocus()',
      'setSize': 'Future<InvalidType> setSize(InvalidType size)',
      'setOffset': 'Future<void> setOffset(InvalidType off)',
      'sendMotionEvent': 'Future<void> sendMotionEvent(AndroidMotionEvent event)',
      'addOnPlatformViewCreatedListener': 'void addOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'removeOnPlatformViewCreatedListener': 'void removeOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'awaitingCreation': 'bool get awaitingCreation',
      'textureId': 'int? get textureId',
      'requiresViewComposition': 'bool get requiresViewComposition',
      'pointTransformer': 'PointTransformer get pointTransformer',
      'isCreated': 'bool get isCreated',
      'createdCallbacks': 'List<PlatformViewCreatedCallback> get createdCallbacks',
    },
    setterSignatures: {
      'pointTransformer': 'set pointTransformer(PointTransformer value)',
    },
  );
}

// =============================================================================
// ExpensiveAndroidViewController Bridge
// =============================================================================

BridgedClass _createExpensiveAndroidViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.ExpensiveAndroidViewController,
    name: 'ExpensiveAndroidViewController',
    isAssignable: (v) => v is $flutter_34.ExpensiveAndroidViewController,
    hierarchyDepth: 2,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').viewId,
      'awaitingCreation': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').awaitingCreation,
      'textureId': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').textureId,
      'requiresViewComposition': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').requiresViewComposition,
      'pointTransformer': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').pointTransformer,
      'isCreated': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').isCreated,
      'createdCallbacks': (visitor, target) => D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').createdCallbacks,
    },
    setters: {
      'pointTransformer': (visitor, target, value) {
        final pointTransformerRaw = D4.extractBridgedArgOrNull<dynamic>(value, 'pointTransformer');
        D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController').pointTransformer = (dynamic p0) { return D4.castCallbackResult<dynamic>(D4.callInterpreterCallback(visitor!, pointTransformerRaw, [p0])); };
      },
    },
    methods: {
      'dispatchPointerEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'dispatchPointerEvent');
        final event = D4.getRequiredArg<$flutter_7.PointerEvent>(positional, 0, 'event', 'dispatchPointerEvent');
        return t.dispatchPointerEvent(event);
      },
      'create': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        if (!named.containsKey('size') && !named.containsKey('position')) {
          return t.create();
        }
        if (named.containsKey('size') && !named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          return t.create(size: size);
        }
        if (!named.containsKey('size') && named.containsKey('position')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(position: position);
        }
        if (named.containsKey('size') && named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(size: size, position: position);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        return (t as dynamic).dispose();
      },
      'clearFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        return t.clearFocus();
      },
      'setSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setSize');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'setSize');
        return t.setSize(size);
      },
      'setOffset': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setOffset');
        final off = D4.getRequiredArg<dynamic>(positional, 0, 'off', 'setOffset');
        return t.setOffset(off);
      },
      'sendMotionEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'sendMotionEvent');
        final event = D4.getRequiredArg<$flutter_34.AndroidMotionEvent>(positional, 0, 'event', 'sendMotionEvent');
        return t.sendMotionEvent(event);
      },
      'addOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'addOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('addOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.addOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'removeOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'removeOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('removeOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.removeOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.ExpensiveAndroidViewController>(target, 'ExpensiveAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
    },
    methodSignatures: {
      'dispatchPointerEvent': 'Future<void> dispatchPointerEvent(PointerEvent event)',
      'create': 'Future<void> create({InvalidType size, InvalidType position})',
      'dispose': 'Future<void> dispose()',
      'clearFocus': 'Future<void> clearFocus()',
      'setSize': 'Future<InvalidType> setSize(InvalidType size)',
      'setOffset': 'Future<void> setOffset(InvalidType off)',
      'sendMotionEvent': 'Future<void> sendMotionEvent(AndroidMotionEvent event)',
      'addOnPlatformViewCreatedListener': 'void addOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'removeOnPlatformViewCreatedListener': 'void removeOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'awaitingCreation': 'bool get awaitingCreation',
      'textureId': 'int? get textureId',
      'requiresViewComposition': 'bool get requiresViewComposition',
      'pointTransformer': 'PointTransformer get pointTransformer',
      'isCreated': 'bool get isCreated',
      'createdCallbacks': 'List<PlatformViewCreatedCallback> get createdCallbacks',
    },
    setterSignatures: {
      'pointTransformer': 'set pointTransformer(PointTransformer value)',
    },
  );
}

// =============================================================================
// HybridAndroidViewController Bridge
// =============================================================================

BridgedClass _createHybridAndroidViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.HybridAndroidViewController,
    name: 'HybridAndroidViewController',
    isAssignable: (v) => v is $flutter_34.HybridAndroidViewController,
    hierarchyDepth: 2,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').viewId,
      'awaitingCreation': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').awaitingCreation,
      'textureId': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').textureId,
      'requiresViewComposition': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').requiresViewComposition,
      'pointTransformer': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').pointTransformer,
      'isCreated': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').isCreated,
      'createdCallbacks': (visitor, target) => D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').createdCallbacks,
    },
    setters: {
      'pointTransformer': (visitor, target, value) {
        final pointTransformerRaw = D4.extractBridgedArgOrNull<dynamic>(value, 'pointTransformer');
        D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController').pointTransformer = (dynamic p0) { return D4.castCallbackResult<dynamic>(D4.callInterpreterCallback(visitor!, pointTransformerRaw, [p0])); };
      },
    },
    methods: {
      'dispatchPointerEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'dispatchPointerEvent');
        final event = D4.getRequiredArg<$flutter_7.PointerEvent>(positional, 0, 'event', 'dispatchPointerEvent');
        return t.dispatchPointerEvent(event);
      },
      'create': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        if (!named.containsKey('size') && !named.containsKey('position')) {
          return t.create();
        }
        if (named.containsKey('size') && !named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          return t.create(size: size);
        }
        if (!named.containsKey('size') && named.containsKey('position')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(position: position);
        }
        if (named.containsKey('size') && named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(size: size, position: position);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        return (t as dynamic).dispose();
      },
      'clearFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        return t.clearFocus();
      },
      'setSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setSize');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'setSize');
        return t.setSize(size);
      },
      'setOffset': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setOffset');
        final off = D4.getRequiredArg<dynamic>(positional, 0, 'off', 'setOffset');
        return t.setOffset(off);
      },
      'sendMotionEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'sendMotionEvent');
        final event = D4.getRequiredArg<$flutter_34.AndroidMotionEvent>(positional, 0, 'event', 'sendMotionEvent');
        return t.sendMotionEvent(event);
      },
      'addOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'addOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('addOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.addOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'removeOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'removeOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('removeOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.removeOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.HybridAndroidViewController>(target, 'HybridAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
    },
    staticMethods: {
      'checkIfSupported': (visitor, positional, named, typeArgs) {
        return $flutter_34.HybridAndroidViewController.checkIfSupported();
      },
    },
    methodSignatures: {
      'dispatchPointerEvent': 'Future<void> dispatchPointerEvent(PointerEvent event)',
      'create': 'Future<void> create({InvalidType size, InvalidType position})',
      'dispose': 'Future<void> dispose()',
      'clearFocus': 'Future<void> clearFocus()',
      'setSize': 'Future<InvalidType> setSize(InvalidType size)',
      'setOffset': 'Future<void> setOffset(InvalidType off)',
      'sendMotionEvent': 'Future<void> sendMotionEvent(AndroidMotionEvent event)',
      'addOnPlatformViewCreatedListener': 'void addOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'removeOnPlatformViewCreatedListener': 'void removeOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'awaitingCreation': 'bool get awaitingCreation',
      'textureId': 'int? get textureId',
      'requiresViewComposition': 'bool get requiresViewComposition',
      'pointTransformer': 'PointTransformer get pointTransformer',
      'isCreated': 'bool get isCreated',
      'createdCallbacks': 'List<PlatformViewCreatedCallback> get createdCallbacks',
    },
    setterSignatures: {
      'pointTransformer': 'set pointTransformer(PointTransformer value)',
    },
    staticMethodSignatures: {
      'checkIfSupported': 'Future<bool> checkIfSupported()',
    },
  );
}

// =============================================================================
// TextureAndroidViewController Bridge
// =============================================================================

BridgedClass _createTextureAndroidViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.TextureAndroidViewController,
    name: 'TextureAndroidViewController',
    isAssignable: (v) => v is $flutter_34.TextureAndroidViewController,
    hierarchyDepth: 2,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').viewId,
      'awaitingCreation': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').awaitingCreation,
      'textureId': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').textureId,
      'requiresViewComposition': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').requiresViewComposition,
      'pointTransformer': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').pointTransformer,
      'isCreated': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').isCreated,
      'createdCallbacks': (visitor, target) => D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').createdCallbacks,
    },
    setters: {
      'pointTransformer': (visitor, target, value) {
        final pointTransformerRaw = D4.extractBridgedArgOrNull<dynamic>(value, 'pointTransformer');
        D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController').pointTransformer = (dynamic p0) { return D4.castCallbackResult<dynamic>(D4.callInterpreterCallback(visitor!, pointTransformerRaw, [p0])); };
      },
    },
    methods: {
      'dispatchPointerEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'dispatchPointerEvent');
        final event = D4.getRequiredArg<$flutter_7.PointerEvent>(positional, 0, 'event', 'dispatchPointerEvent');
        return t.dispatchPointerEvent(event);
      },
      'create': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        if (!named.containsKey('size') && !named.containsKey('position')) {
          return t.create();
        }
        if (named.containsKey('size') && !named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          return t.create(size: size);
        }
        if (!named.containsKey('size') && named.containsKey('position')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(position: position);
        }
        if (named.containsKey('size') && named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(size: size, position: position);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        return (t as dynamic).dispose();
      },
      'clearFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        return t.clearFocus();
      },
      'setSize': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setSize');
        final size = D4.getRequiredArg<dynamic>(positional, 0, 'size', 'setSize');
        return t.setSize(size);
      },
      'setOffset': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setOffset');
        final off = D4.getRequiredArg<dynamic>(positional, 0, 'off', 'setOffset');
        return t.setOffset(off);
      },
      'sendMotionEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'sendMotionEvent');
        final event = D4.getRequiredArg<$flutter_34.AndroidMotionEvent>(positional, 0, 'event', 'sendMotionEvent');
        return t.sendMotionEvent(event);
      },
      'addOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'addOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('addOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.addOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'removeOnPlatformViewCreatedListener': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'removeOnPlatformViewCreatedListener');
        if (positional.isEmpty) {
          throw ArgumentError('removeOnPlatformViewCreatedListener: Missing required argument "listener" at position 0');
        }
        final listenerRaw = positional[0];
        t.removeOnPlatformViewCreatedListener((int p0) async { D4.callInterpreterCallback(visitor!, listenerRaw, [p0]); await Future.delayed(const Duration(milliseconds: 1)); });
        return null;
      },
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.TextureAndroidViewController>(target, 'TextureAndroidViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
    },
    methodSignatures: {
      'dispatchPointerEvent': 'Future<void> dispatchPointerEvent(PointerEvent event)',
      'create': 'Future<void> create({InvalidType size, InvalidType position})',
      'dispose': 'Future<void> dispose()',
      'clearFocus': 'Future<void> clearFocus()',
      'setSize': 'Future<InvalidType> setSize(InvalidType size)',
      'setOffset': 'Future<void> setOffset(InvalidType off)',
      'sendMotionEvent': 'Future<void> sendMotionEvent(AndroidMotionEvent event)',
      'addOnPlatformViewCreatedListener': 'void addOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'removeOnPlatformViewCreatedListener': 'void removeOnPlatformViewCreatedListener(PlatformViewCreatedCallback listener)',
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'awaitingCreation': 'bool get awaitingCreation',
      'textureId': 'int? get textureId',
      'requiresViewComposition': 'bool get requiresViewComposition',
      'pointTransformer': 'PointTransformer get pointTransformer',
      'isCreated': 'bool get isCreated',
      'createdCallbacks': 'List<PlatformViewCreatedCallback> get createdCallbacks',
    },
    setterSignatures: {
      'pointTransformer': 'set pointTransformer(PointTransformer value)',
    },
  );
}

// =============================================================================
// DarwinPlatformViewController Bridge
// =============================================================================

BridgedClass _createDarwinPlatformViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.DarwinPlatformViewController,
    name: 'DarwinPlatformViewController',
    isAssignable: (v) => v is $flutter_34.DarwinPlatformViewController,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'id': (visitor, target) => D4.validateTarget<$flutter_34.DarwinPlatformViewController>(target, 'DarwinPlatformViewController').id,
    },
    methods: {
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.DarwinPlatformViewController>(target, 'DarwinPlatformViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
      'acceptGesture': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.DarwinPlatformViewController>(target, 'DarwinPlatformViewController');
        return t.acceptGesture();
      },
      'rejectGesture': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.DarwinPlatformViewController>(target, 'DarwinPlatformViewController');
        return t.rejectGesture();
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.DarwinPlatformViewController>(target, 'DarwinPlatformViewController');
        return (t as dynamic).dispose();
      },
    },
    methodSignatures: {
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
      'acceptGesture': 'Future<void> acceptGesture()',
      'rejectGesture': 'Future<void> rejectGesture()',
      'dispose': 'Future<void> dispose()',
    },
    getterSignatures: {
      'id': 'int get id',
    },
  );
}

// =============================================================================
// UiKitViewController Bridge
// =============================================================================

BridgedClass _createUiKitViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.UiKitViewController,
    name: 'UiKitViewController',
    isAssignable: (v) => v is $flutter_34.UiKitViewController,
    hierarchyDepth: 1,
    constructors: {
    },
    getters: {
      'id': (visitor, target) => D4.validateTarget<$flutter_34.UiKitViewController>(target, 'UiKitViewController').id,
    },
    methods: {
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.UiKitViewController>(target, 'UiKitViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
      'acceptGesture': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.UiKitViewController>(target, 'UiKitViewController');
        return t.acceptGesture();
      },
      'rejectGesture': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.UiKitViewController>(target, 'UiKitViewController');
        return t.rejectGesture();
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.UiKitViewController>(target, 'UiKitViewController');
        return (t as dynamic).dispose();
      },
    },
    methodSignatures: {
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
      'acceptGesture': 'Future<void> acceptGesture()',
      'rejectGesture': 'Future<void> rejectGesture()',
      'dispose': 'Future<void> dispose()',
    },
    getterSignatures: {
      'id': 'int get id',
    },
  );
}

// =============================================================================
// AppKitViewController Bridge
// =============================================================================

BridgedClass _createAppKitViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.AppKitViewController,
    name: 'AppKitViewController',
    isAssignable: (v) => v is $flutter_34.AppKitViewController,
    hierarchyDepth: 1,
    constructors: {
    },
    getters: {
      'id': (visitor, target) => D4.validateTarget<$flutter_34.AppKitViewController>(target, 'AppKitViewController').id,
    },
    methods: {
      'setLayoutDirection': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AppKitViewController>(target, 'AppKitViewController');
        D4.requireMinArgs(positional, 1, 'setLayoutDirection');
        final layoutDirection = D4.getRequiredArg<dynamic>(positional, 0, 'layoutDirection', 'setLayoutDirection');
        return t.setLayoutDirection(layoutDirection);
      },
      'acceptGesture': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AppKitViewController>(target, 'AppKitViewController');
        return t.acceptGesture();
      },
      'rejectGesture': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AppKitViewController>(target, 'AppKitViewController');
        return t.rejectGesture();
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.AppKitViewController>(target, 'AppKitViewController');
        return (t as dynamic).dispose();
      },
    },
    methodSignatures: {
      'setLayoutDirection': 'Future<void> setLayoutDirection(InvalidType layoutDirection)',
      'acceptGesture': 'Future<void> acceptGesture()',
      'rejectGesture': 'Future<void> rejectGesture()',
      'dispose': 'Future<void> dispose()',
    },
    getterSignatures: {
      'id': 'int get id',
    },
  );
}

// =============================================================================
// PlatformViewController Bridge
// =============================================================================

BridgedClass _createPlatformViewControllerBridge() {
  return BridgedClass(
    nativeType: $flutter_34.PlatformViewController,
    name: 'PlatformViewController',
    isAssignable: (v) => v is $flutter_34.PlatformViewController,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'viewId': (visitor, target) => D4.validateTarget<$flutter_34.PlatformViewController>(target, 'PlatformViewController').viewId,
      'awaitingCreation': (visitor, target) => D4.validateTarget<$flutter_34.PlatformViewController>(target, 'PlatformViewController').awaitingCreation,
    },
    methods: {
      'dispatchPointerEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.PlatformViewController>(target, 'PlatformViewController');
        D4.requireMinArgs(positional, 1, 'dispatchPointerEvent');
        final event = D4.getRequiredArg<$flutter_7.PointerEvent>(positional, 0, 'event', 'dispatchPointerEvent');
        return t.dispatchPointerEvent(event);
      },
      'create': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.PlatformViewController>(target, 'PlatformViewController');
        if (!named.containsKey('size') && !named.containsKey('position')) {
          return t.create();
        }
        if (named.containsKey('size') && !named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          return t.create(size: size);
        }
        if (!named.containsKey('size') && named.containsKey('position')) {
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(position: position);
        }
        if (named.containsKey('size') && named.containsKey('position')) {
          final size = D4.getRequiredNamedArg<dynamic>(named, 'size', 'create');
          final position = D4.getRequiredNamedArg<dynamic>(named, 'position', 'create');
          return t.create(size: size, position: position);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.PlatformViewController>(target, 'PlatformViewController');
        return (t as dynamic).dispose();
      },
      'clearFocus': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_34.PlatformViewController>(target, 'PlatformViewController');
        return t.clearFocus();
      },
    },
    methodSignatures: {
      'dispatchPointerEvent': 'Future<void> dispatchPointerEvent(PointerEvent event)',
      'create': 'Future<void> create({InvalidType size, InvalidType position})',
      'dispose': 'Future<void> dispose()',
      'clearFocus': 'Future<void> clearFocus()',
    },
    getterSignatures: {
      'viewId': 'int get viewId',
      'awaitingCreation': 'bool get awaitingCreation',
    },
  );
}

// =============================================================================
// PredictiveBackEvent Bridge
// =============================================================================

BridgedClass _createPredictiveBackEventBridge() {
  return BridgedClass(
    nativeType: $flutter_35.PredictiveBackEvent,
    name: 'PredictiveBackEvent',
    isAssignable: (v) => v is $flutter_35.PredictiveBackEvent,
    constructors: {
      'fromMap': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'PredictiveBackEvent');
        if (positional.isEmpty) {
          throw ArgumentError('PredictiveBackEvent: Missing required argument "map" at position 0');
        }
        final map = D4.coerceMap<String?, Object?>(positional[0], 'map');
        return $flutter_35.PredictiveBackEvent.fromMap(map);
      },
    },
    getters: {
      'touchOffset': (visitor, target) => D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent').touchOffset,
      'progress': (visitor, target) => D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent').progress,
      'swipeEdge': (visitor, target) => D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent').swipeEdge,
      'isButtonEvent': (visitor, target) => D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent').isButtonEvent,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent').hashCode,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_35.PredictiveBackEvent>(target, 'PredictiveBackEvent');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      'fromMap': 'factory PredictiveBackEvent.fromMap(Map<String?, Object?> map)',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'touchOffset': 'InvalidType get touchOffset',
      'progress': 'double get progress',
      'swipeEdge': 'SwipeEdge get swipeEdge',
      'isButtonEvent': 'bool get isButtonEvent',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// ProcessTextAction Bridge
// =============================================================================

BridgedClass _createProcessTextActionBridge() {
  return BridgedClass(
    nativeType: $flutter_36.ProcessTextAction,
    name: 'ProcessTextAction',
    isAssignable: (v) => v is $flutter_36.ProcessTextAction,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 2, 'ProcessTextAction');
        final id = D4.getRequiredArg<String>(positional, 0, 'id', 'ProcessTextAction');
        final label = D4.getRequiredArg<String>(positional, 1, 'label', 'ProcessTextAction');
        return $flutter_36.ProcessTextAction(id, label);
      },
    },
    getters: {
      'id': (visitor, target) => D4.validateTarget<$flutter_36.ProcessTextAction>(target, 'ProcessTextAction').id,
      'label': (visitor, target) => D4.validateTarget<$flutter_36.ProcessTextAction>(target, 'ProcessTextAction').label,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_36.ProcessTextAction>(target, 'ProcessTextAction').hashCode,
    },
    methods: {
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_36.ProcessTextAction>(target, 'ProcessTextAction');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const ProcessTextAction(String id, String label)',
    },
    getterSignatures: {
      'id': 'String get id',
      'label': 'String get label',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// ProcessTextService Bridge
// =============================================================================

BridgedClass _createProcessTextServiceBridge() {
  return BridgedClass(
    nativeType: $flutter_36.ProcessTextService,
    name: 'ProcessTextService',
    isAssignable: (v) => v is $flutter_36.ProcessTextService,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'queryTextActions': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_36.ProcessTextService>(target, 'ProcessTextService');
        return t.queryTextActions();
      },
      'processTextAction': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_36.ProcessTextService>(target, 'ProcessTextService');
        D4.requireMinArgs(positional, 3, 'processTextAction');
        final id = D4.getRequiredArg<String>(positional, 0, 'id', 'processTextAction');
        final text = D4.getRequiredArg<String>(positional, 1, 'text', 'processTextAction');
        final readOnly = D4.getRequiredArg<bool>(positional, 2, 'readOnly', 'processTextAction');
        return t.processTextAction(id, text, readOnly);
      },
    },
    methodSignatures: {
      'queryTextActions': 'Future<List<ProcessTextAction>> queryTextActions()',
      'processTextAction': 'Future<String?> processTextAction(String id, String text, bool readOnly)',
    },
  );
}

// =============================================================================
// DefaultProcessTextService Bridge
// =============================================================================

BridgedClass _createDefaultProcessTextServiceBridge() {
  return BridgedClass(
    nativeType: $flutter_36.DefaultProcessTextService,
    name: 'DefaultProcessTextService',
    isAssignable: (v) => v is $flutter_36.DefaultProcessTextService,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_36.DefaultProcessTextService();
      },
    },
    methods: {
      'setChannel': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_36.DefaultProcessTextService>(target, 'DefaultProcessTextService');
        D4.requireMinArgs(positional, 1, 'setChannel');
        final newChannel = D4.getRequiredArg<$flutter_33.MethodChannel>(positional, 0, 'newChannel', 'setChannel');
        t.setChannel(newChannel);
        return null;
      },
      'queryTextActions': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_36.DefaultProcessTextService>(target, 'DefaultProcessTextService');
        return t.queryTextActions();
      },
      'processTextAction': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_36.DefaultProcessTextService>(target, 'DefaultProcessTextService');
        D4.requireMinArgs(positional, 3, 'processTextAction');
        final id = D4.getRequiredArg<String>(positional, 0, 'id', 'processTextAction');
        final text = D4.getRequiredArg<String>(positional, 1, 'text', 'processTextAction');
        final readOnly = D4.getRequiredArg<bool>(positional, 2, 'readOnly', 'processTextAction');
        return t.processTextAction(id, text, readOnly);
      },
    },
    constructorSignatures: {
      '': 'DefaultProcessTextService()',
    },
    methodSignatures: {
      'setChannel': 'void setChannel(MethodChannel newChannel)',
      'queryTextActions': 'Future<List<ProcessTextAction>> queryTextActions()',
      'processTextAction': 'Future<String?> processTextAction(String id, String text, bool readOnly)',
    },
  );
}

// =============================================================================
// Scribe Bridge
// =============================================================================

BridgedClass _createScribeBridge() {
  return BridgedClass(
    nativeType: $flutter_39.Scribe,
    name: 'Scribe',
    isAssignable: (v) => v is $flutter_39.Scribe,
    isAbstract: true,
    constructors: {
    },
    staticMethods: {
      'isFeatureAvailable': (visitor, positional, named, typeArgs) {
        return $flutter_39.Scribe.isFeatureAvailable();
      },
      'isStylusHandwritingAvailable': (visitor, positional, named, typeArgs) {
        return $flutter_39.Scribe.isStylusHandwritingAvailable();
      },
      'startStylusHandwriting': (visitor, positional, named, typeArgs) {
        return $flutter_39.Scribe.startStylusHandwriting();
      },
    },
    staticMethodSignatures: {
      'isFeatureAvailable': 'Future<bool> isFeatureAvailable()',
      'isStylusHandwritingAvailable': 'Future<bool> isStylusHandwritingAvailable()',
      'startStylusHandwriting': 'Future<void> startStylusHandwriting()',
    },
  );
}

// =============================================================================
// SensitiveContentService Bridge
// =============================================================================

BridgedClass _createSensitiveContentServiceBridge() {
  return BridgedClass(
    nativeType: $flutter_40.SensitiveContentService,
    name: 'SensitiveContentService',
    isAssignable: (v) => v is $flutter_40.SensitiveContentService,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_40.SensitiveContentService();
      },
    },
    getters: {
      'sensitiveContentChannel': (visitor, target) => D4.validateTarget<$flutter_40.SensitiveContentService>(target, 'SensitiveContentService').sensitiveContentChannel,
    },
    setters: {
      'sensitiveContentChannel': (visitor, target, value) => 
        D4.validateTarget<$flutter_40.SensitiveContentService>(target, 'SensitiveContentService').sensitiveContentChannel = D4.extractBridgedArg<$flutter_33.MethodChannel>(value, 'sensitiveContentChannel'),
    },
    methods: {
      'setContentSensitivity': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_40.SensitiveContentService>(target, 'SensitiveContentService');
        D4.requireMinArgs(positional, 1, 'setContentSensitivity');
        final contentSensitivity = D4.getRequiredArg<$flutter_40.ContentSensitivity>(positional, 0, 'contentSensitivity', 'setContentSensitivity');
        return t.setContentSensitivity(contentSensitivity);
      },
      'getContentSensitivity': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_40.SensitiveContentService>(target, 'SensitiveContentService');
        return t.getContentSensitivity();
      },
      'isSupported': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_40.SensitiveContentService>(target, 'SensitiveContentService');
        return t.isSupported();
      },
    },
    constructorSignatures: {
      '': 'SensitiveContentService()',
    },
    methodSignatures: {
      'setContentSensitivity': 'Future<void> setContentSensitivity(ContentSensitivity contentSensitivity)',
      'getContentSensitivity': 'Future<ContentSensitivity> getContentSensitivity()',
      'isSupported': 'Future<bool> isSupported()',
    },
    getterSignatures: {
      'sensitiveContentChannel': 'MethodChannel get sensitiveContentChannel',
    },
    setterSignatures: {
      'sensitiveContentChannel': 'set sensitiveContentChannel(dynamic value)',
    },
  );
}

// =============================================================================
// SuggestionSpan Bridge
// =============================================================================

BridgedClass _createSuggestionSpanBridge() {
  return BridgedClass(
    nativeType: $flutter_42.SuggestionSpan,
    name: 'SuggestionSpan',
    isAssignable: (v) => v is $flutter_42.SuggestionSpan,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 2, 'SuggestionSpan');
        final range = D4.getRequiredArg<dynamic>(positional, 0, 'range', 'SuggestionSpan');
        if (positional.length <= 1) {
          throw ArgumentError('SuggestionSpan: Missing required argument "suggestions" at position 1');
        }
        final suggestions = D4.coerceList<String>(positional[1], 'suggestions');
        return $flutter_42.SuggestionSpan(range, suggestions);
      },
    },
    getters: {
      'range': (visitor, target) => D4.validateTarget<$flutter_42.SuggestionSpan>(target, 'SuggestionSpan').range,
      'suggestions': (visitor, target) => D4.validateTarget<$flutter_42.SuggestionSpan>(target, 'SuggestionSpan').suggestions,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_42.SuggestionSpan>(target, 'SuggestionSpan').hashCode,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_42.SuggestionSpan>(target, 'SuggestionSpan');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_42.SuggestionSpan>(target, 'SuggestionSpan');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const SuggestionSpan(InvalidType range, List<String> suggestions)',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'range': 'InvalidType get range',
      'suggestions': 'List<String> get suggestions',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// SpellCheckResults Bridge
// =============================================================================

BridgedClass _createSpellCheckResultsBridge() {
  return BridgedClass(
    nativeType: $flutter_42.SpellCheckResults,
    name: 'SpellCheckResults',
    isAssignable: (v) => v is $flutter_42.SpellCheckResults,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 2, 'SpellCheckResults');
        final spellCheckedText = D4.getRequiredArg<String>(positional, 0, 'spellCheckedText', 'SpellCheckResults');
        if (positional.length <= 1) {
          throw ArgumentError('SpellCheckResults: Missing required argument "suggestionSpans" at position 1');
        }
        final suggestionSpans = D4.coerceList<$flutter_42.SuggestionSpan>(positional[1], 'suggestionSpans');
        return $flutter_42.SpellCheckResults(spellCheckedText, suggestionSpans);
      },
    },
    getters: {
      'spellCheckedText': (visitor, target) => D4.validateTarget<$flutter_42.SpellCheckResults>(target, 'SpellCheckResults').spellCheckedText,
      'suggestionSpans': (visitor, target) => D4.validateTarget<$flutter_42.SpellCheckResults>(target, 'SpellCheckResults').suggestionSpans,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_42.SpellCheckResults>(target, 'SpellCheckResults').hashCode,
    },
    methods: {
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_42.SpellCheckResults>(target, 'SpellCheckResults');
        return t.toString();
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_42.SpellCheckResults>(target, 'SpellCheckResults');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    constructorSignatures: {
      '': 'const SpellCheckResults(String spellCheckedText, List<SuggestionSpan> suggestionSpans)',
    },
    methodSignatures: {
      'toString': 'String toString()',
    },
    getterSignatures: {
      'spellCheckedText': 'String get spellCheckedText',
      'suggestionSpans': 'List<SuggestionSpan> get suggestionSpans',
      'hashCode': 'int get hashCode',
    },
  );
}

// =============================================================================
// SpellCheckService Bridge
// =============================================================================

BridgedClass _createSpellCheckServiceBridge() {
  return BridgedClass(
    nativeType: $flutter_42.SpellCheckService,
    name: 'SpellCheckService',
    isAssignable: (v) => v is $flutter_42.SpellCheckService,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'fetchSpellCheckSuggestions': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_42.SpellCheckService>(target, 'SpellCheckService');
        D4.requireMinArgs(positional, 2, 'fetchSpellCheckSuggestions');
        final locale = D4.getRequiredArg<dynamic>(positional, 0, 'locale', 'fetchSpellCheckSuggestions');
        final text = D4.getRequiredArg<String>(positional, 1, 'text', 'fetchSpellCheckSuggestions');
        return t.fetchSpellCheckSuggestions(locale, text);
      },
    },
    methodSignatures: {
      'fetchSpellCheckSuggestions': 'Future<List<SuggestionSpan>?> fetchSpellCheckSuggestions(InvalidType locale, String text)',
    },
  );
}

// =============================================================================
// DefaultSpellCheckService Bridge
// =============================================================================

BridgedClass _createDefaultSpellCheckServiceBridge() {
  return BridgedClass(
    nativeType: $flutter_42.DefaultSpellCheckService,
    name: 'DefaultSpellCheckService',
    isAssignable: (v) => v is $flutter_42.DefaultSpellCheckService,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        return $flutter_42.DefaultSpellCheckService();
      },
    },
    getters: {
      'lastSavedResults': (visitor, target) => D4.validateTarget<$flutter_42.DefaultSpellCheckService>(target, 'DefaultSpellCheckService').lastSavedResults,
      'spellCheckChannel': (visitor, target) => D4.validateTarget<$flutter_42.DefaultSpellCheckService>(target, 'DefaultSpellCheckService').spellCheckChannel,
    },
    setters: {
      'lastSavedResults': (visitor, target, value) => 
        D4.validateTarget<$flutter_42.DefaultSpellCheckService>(target, 'DefaultSpellCheckService').lastSavedResults = D4.extractBridgedArgOrNull<$flutter_42.SpellCheckResults>(value, 'lastSavedResults'),
      'spellCheckChannel': (visitor, target, value) => 
        D4.validateTarget<$flutter_42.DefaultSpellCheckService>(target, 'DefaultSpellCheckService').spellCheckChannel = D4.extractBridgedArg<$flutter_33.MethodChannel>(value, 'spellCheckChannel'),
    },
    methods: {
      'fetchSpellCheckSuggestions': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_42.DefaultSpellCheckService>(target, 'DefaultSpellCheckService');
        D4.requireMinArgs(positional, 2, 'fetchSpellCheckSuggestions');
        final locale = D4.getRequiredArg<dynamic>(positional, 0, 'locale', 'fetchSpellCheckSuggestions');
        final text = D4.getRequiredArg<String>(positional, 1, 'text', 'fetchSpellCheckSuggestions');
        return t.fetchSpellCheckSuggestions(locale, text);
      },
    },
    staticMethods: {
      'mergeResults': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 2, 'mergeResults');
        if (positional.isEmpty) {
          throw ArgumentError('mergeResults: Missing required argument "oldResults" at position 0');
        }
        final oldResults = D4.coerceList<$flutter_42.SuggestionSpan>(positional[0], 'oldResults');
        if (positional.length <= 1) {
          throw ArgumentError('mergeResults: Missing required argument "newResults" at position 1');
        }
        final newResults = D4.coerceList<$flutter_42.SuggestionSpan>(positional[1], 'newResults');
        return $flutter_42.DefaultSpellCheckService.mergeResults(oldResults, newResults);
      },
    },
    constructorSignatures: {
      '': 'DefaultSpellCheckService()',
    },
    methodSignatures: {
      'fetchSpellCheckSuggestions': 'Future<List<SuggestionSpan>?> fetchSpellCheckSuggestions(InvalidType locale, String text)',
    },
    getterSignatures: {
      'lastSavedResults': 'SpellCheckResults? get lastSavedResults',
      'spellCheckChannel': 'MethodChannel get spellCheckChannel',
    },
    setterSignatures: {
      'lastSavedResults': 'set lastSavedResults(dynamic value)',
      'spellCheckChannel': 'set spellCheckChannel(dynamic value)',
    },
    staticMethodSignatures: {
      'mergeResults': 'List<SuggestionSpan> mergeResults(List<SuggestionSpan> oldResults, List<SuggestionSpan> newResults)',
    },
  );
}

// =============================================================================
// SystemChannels Bridge
// =============================================================================

BridgedClass _createSystemChannelsBridge() {
  return BridgedClass(
    nativeType: $flutter_43.SystemChannels,
    name: 'SystemChannels',
    isAssignable: (v) => v is $flutter_43.SystemChannels,
    isAbstract: true,
    constructors: {
    },
    staticGetters: {
      'navigation': (visitor) => $flutter_43.SystemChannels.navigation,
      'backGesture': (visitor) => $flutter_43.SystemChannels.backGesture,
      'platform': (visitor) => $flutter_43.SystemChannels.platform,
      'statusBar': (visitor) => $flutter_43.SystemChannels.statusBar,
      'processText': (visitor) => $flutter_43.SystemChannels.processText,
      'textInput': (visitor) => $flutter_43.SystemChannels.textInput,
      'scribe': (visitor) => $flutter_43.SystemChannels.scribe,
      'spellCheck': (visitor) => $flutter_43.SystemChannels.spellCheck,
      'undoManager': (visitor) => $flutter_43.SystemChannels.undoManager,
      'keyEvent': (visitor) => $flutter_43.SystemChannels.keyEvent,
      'lifecycle': (visitor) => $flutter_43.SystemChannels.lifecycle,
      'system': (visitor) => $flutter_43.SystemChannels.system,
      'accessibility': (visitor) => $flutter_43.SystemChannels.accessibility,
      'platform_views': (visitor) => $flutter_43.SystemChannels.platform_views,
      'platform_views_2': (visitor) => $flutter_43.SystemChannels.platform_views_2,
      'skia': (visitor) => $flutter_43.SystemChannels.skia,
      'mouseCursor': (visitor) => $flutter_43.SystemChannels.mouseCursor,
      'restoration': (visitor) => $flutter_43.SystemChannels.restoration,
      'deferredComponent': (visitor) => $flutter_43.SystemChannels.deferredComponent,
      'localization': (visitor) => $flutter_43.SystemChannels.localization,
      'menu': (visitor) => $flutter_43.SystemChannels.menu,
      'contextMenu': (visitor) => $flutter_43.SystemChannels.contextMenu,
      'keyboard': (visitor) => $flutter_43.SystemChannels.keyboard,
      'sensitiveContent': (visitor) => $flutter_43.SystemChannels.sensitiveContent,
    },
    staticGetterSignatures: {
      'navigation': 'MethodChannel get navigation',
      'backGesture': 'MethodChannel get backGesture',
      'platform': 'MethodChannel get platform',
      'statusBar': 'OptionalMethodChannel get statusBar',
      'processText': 'MethodChannel get processText',
      'textInput': 'MethodChannel get textInput',
      'scribe': 'MethodChannel get scribe',
      'spellCheck': 'MethodChannel get spellCheck',
      'undoManager': 'MethodChannel get undoManager',
      'keyEvent': 'BasicMessageChannel<Object?> get keyEvent',
      'lifecycle': 'BasicMessageChannel<String?> get lifecycle',
      'system': 'BasicMessageChannel<Object?> get system',
      'accessibility': 'BasicMessageChannel<Object?> get accessibility',
      'platform_views': 'MethodChannel get platform_views',
      'platform_views_2': 'MethodChannel get platform_views_2',
      'skia': 'MethodChannel get skia',
      'mouseCursor': 'MethodChannel get mouseCursor',
      'restoration': 'MethodChannel get restoration',
      'deferredComponent': 'MethodChannel get deferredComponent',
      'localization': 'MethodChannel get localization',
      'menu': 'MethodChannel get menu',
      'contextMenu': 'MethodChannel get contextMenu',
      'keyboard': 'MethodChannel get keyboard',
      'sensitiveContent': 'MethodChannel get sensitiveContent',
    },
  );
}

// =============================================================================
// ApplicationSwitcherDescription Bridge
// =============================================================================

BridgedClass _createApplicationSwitcherDescriptionBridge() {
  return BridgedClass(
    nativeType: $flutter_44.ApplicationSwitcherDescription,
    name: 'ApplicationSwitcherDescription',
    isAssignable: (v) => v is $flutter_44.ApplicationSwitcherDescription,
    constructors: {
      '': (visitor, positional, named) {
        final label = D4.getOptionalNamedArg<String?>(named, 'label');
        final primaryColor = D4.getOptionalNamedArg<int?>(named, 'primaryColor');
        return $flutter_44.ApplicationSwitcherDescription(label: label, primaryColor: primaryColor);
      },
    },
    getters: {
      'label': (visitor, target) => D4.validateTarget<$flutter_44.ApplicationSwitcherDescription>(target, 'ApplicationSwitcherDescription').label,
      'primaryColor': (visitor, target) => D4.validateTarget<$flutter_44.ApplicationSwitcherDescription>(target, 'ApplicationSwitcherDescription').primaryColor,
    },
    constructorSignatures: {
      '': 'const ApplicationSwitcherDescription({String? label, int? primaryColor})',
    },
    getterSignatures: {
      'label': 'String? get label',
      'primaryColor': 'int? get primaryColor',
    },
  );
}

// =============================================================================
// SystemUiOverlayStyle Bridge
// =============================================================================

BridgedClass _createSystemUiOverlayStyleBridge() {
  return BridgedClass(
    nativeType: $flutter_44.SystemUiOverlayStyle,
    name: 'SystemUiOverlayStyle',
    isAssignable: (v) => v is $flutter_44.SystemUiOverlayStyle,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        final systemNavigationBarContrastEnforced = D4.getOptionalNamedArg<bool?>(named, 'systemNavigationBarContrastEnforced');
        final systemStatusBarContrastEnforced = D4.getOptionalNamedArg<bool?>(named, 'systemStatusBarContrastEnforced');
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('systemNavigationBarIconBrightness') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'SystemUiOverlayStyle');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'SystemUiOverlayStyle');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'SystemUiOverlayStyle');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'SystemUiOverlayStyle');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'SystemUiOverlayStyle');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'SystemUiOverlayStyle');
          return $flutter_44.SystemUiOverlayStyle(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
    },
    getters: {
      'systemNavigationBarColor': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').systemNavigationBarColor,
      'systemNavigationBarDividerColor': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').systemNavigationBarDividerColor,
      'systemNavigationBarIconBrightness': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').systemNavigationBarIconBrightness,
      'systemNavigationBarContrastEnforced': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').systemNavigationBarContrastEnforced,
      'statusBarColor': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').statusBarColor,
      'statusBarBrightness': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').statusBarBrightness,
      'statusBarIconBrightness': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').statusBarIconBrightness,
      'systemStatusBarContrastEnforced': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').systemStatusBarContrastEnforced,
      'hashCode': (visitor, target) => D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle').hashCode,
    },
    methods: {
      'copyWith': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle');
        final systemNavigationBarContrastEnforced = D4.getOptionalNamedArg<bool?>(named, 'systemNavigationBarContrastEnforced');
        final systemStatusBarContrastEnforced = D4.getOptionalNamedArg<bool?>(named, 'systemStatusBarContrastEnforced');
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && !named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && !named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && !named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && !named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && !named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (!named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        if (named.containsKey('systemNavigationBarColor') && named.containsKey('systemNavigationBarDividerColor') && named.containsKey('statusBarColor') && named.containsKey('statusBarBrightness') && named.containsKey('statusBarIconBrightness') && named.containsKey('systemNavigationBarIconBrightness')) {
          final systemNavigationBarColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarColor', 'copyWith');
          final systemNavigationBarDividerColor = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarDividerColor', 'copyWith');
          final statusBarColor = D4.getRequiredNamedArg<dynamic>(named, 'statusBarColor', 'copyWith');
          final statusBarBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarBrightness', 'copyWith');
          final statusBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'statusBarIconBrightness', 'copyWith');
          final systemNavigationBarIconBrightness = D4.getRequiredNamedArg<dynamic>(named, 'systemNavigationBarIconBrightness', 'copyWith');
          return t.copyWith(systemNavigationBarContrastEnforced: systemNavigationBarContrastEnforced, systemStatusBarContrastEnforced: systemStatusBarContrastEnforced, systemNavigationBarColor: systemNavigationBarColor, systemNavigationBarDividerColor: systemNavigationBarDividerColor, statusBarColor: statusBarColor, statusBarBrightness: statusBarBrightness, statusBarIconBrightness: statusBarIconBrightness, systemNavigationBarIconBrightness: systemNavigationBarIconBrightness);
        }
        throw StateError('Unreachable: all named parameter combinations should be covered');
      },
      'debugFillProperties': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle');
        D4.requireMinArgs(positional, 1, 'debugFillProperties');
        final properties = D4.getRequiredArg<$flutter_4.DiagnosticPropertiesBuilder>(positional, 0, 'properties', 'debugFillProperties');
        (t as dynamic).debugFillProperties(properties);
        return null;
      },
      'toStringShort': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle');
        return t.toStringShort();
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle');
        final minLevel = D4.getNamedArgWithDefault<$flutter_4.DiagnosticLevel>(named, 'minLevel', $flutter_4.DiagnosticLevel.info);
        return t.toString(minLevel: minLevel);
      },
      'toDiagnosticsNode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle');
        final name = D4.getOptionalNamedArg<String?>(named, 'name');
        final style = D4.getOptionalNamedArg<$flutter_4.DiagnosticsTreeStyle?>(named, 'style');
        return t.toDiagnosticsNode(name: name, style: style);
      },
      '==': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_44.SystemUiOverlayStyle>(target, 'SystemUiOverlayStyle');
        // GEN-103: Dart spec — non-null == null is always false.
        if (positional.isEmpty || positional[0] == null) return false;
        final other = D4.getRequiredArg<Object>(positional, 0, 'other', 'operator==');
        return t == other;
      },
    },
    staticGetters: {
      'light': (visitor) => $flutter_44.SystemUiOverlayStyle.light,
      'dark': (visitor) => $flutter_44.SystemUiOverlayStyle.dark,
    },
    constructorSignatures: {
      '': 'const SystemUiOverlayStyle({InvalidType systemNavigationBarColor, InvalidType systemNavigationBarDividerColor, InvalidType systemNavigationBarIconBrightness, bool? systemNavigationBarContrastEnforced, InvalidType statusBarColor, InvalidType statusBarBrightness, InvalidType statusBarIconBrightness, bool? systemStatusBarContrastEnforced})',
    },
    methodSignatures: {
      'copyWith': 'SystemUiOverlayStyle copyWith({InvalidType systemNavigationBarColor, InvalidType systemNavigationBarDividerColor, bool? systemNavigationBarContrastEnforced, InvalidType statusBarColor, InvalidType statusBarBrightness, InvalidType statusBarIconBrightness, bool? systemStatusBarContrastEnforced, InvalidType systemNavigationBarIconBrightness})',
      'debugFillProperties': 'void debugFillProperties(DiagnosticPropertiesBuilder properties)',
      'toStringShort': 'String toStringShort()',
      'toString': 'String toString({DiagnosticLevel minLevel = DiagnosticLevel.info})',
      'toDiagnosticsNode': 'DiagnosticsNode toDiagnosticsNode({String? name, DiagnosticsTreeStyle? style})',
    },
    getterSignatures: {
      'systemNavigationBarColor': 'InvalidType get systemNavigationBarColor',
      'systemNavigationBarDividerColor': 'InvalidType get systemNavigationBarDividerColor',
      'systemNavigationBarIconBrightness': 'InvalidType get systemNavigationBarIconBrightness',
      'systemNavigationBarContrastEnforced': 'bool? get systemNavigationBarContrastEnforced',
      'statusBarColor': 'InvalidType get statusBarColor',
      'statusBarBrightness': 'InvalidType get statusBarBrightness',
      'statusBarIconBrightness': 'InvalidType get statusBarIconBrightness',
      'systemStatusBarContrastEnforced': 'bool? get systemStatusBarContrastEnforced',
      'hashCode': 'int get hashCode',
    },
    staticGetterSignatures: {
      'light': 'SystemUiOverlayStyle get light',
      'dark': 'SystemUiOverlayStyle get dark',
    },
  );
}

// =============================================================================
// SystemChrome Bridge
// =============================================================================

BridgedClass _createSystemChromeBridge() {
  return BridgedClass(
    nativeType: $flutter_44.SystemChrome,
    name: 'SystemChrome',
    isAssignable: (v) => v is $flutter_44.SystemChrome,
    isAbstract: true,
    constructors: {
    },
    staticGetters: {
      'latestStyle': (visitor) => $flutter_44.SystemChrome.latestStyle,
    },
    staticMethods: {
      'setPreferredOrientations': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setPreferredOrientations');
        if (positional.isEmpty) {
          throw ArgumentError('setPreferredOrientations: Missing required argument "orientations" at position 0');
        }
        final orientations = D4.coerceList<$flutter_44.DeviceOrientation>(positional[0], 'orientations');
        return $flutter_44.SystemChrome.setPreferredOrientations(orientations);
      },
      'setApplicationSwitcherDescription': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setApplicationSwitcherDescription');
        final description = D4.getRequiredArg<$flutter_44.ApplicationSwitcherDescription>(positional, 0, 'description', 'setApplicationSwitcherDescription');
        return $flutter_44.SystemChrome.setApplicationSwitcherDescription(description);
      },
      'setEnabledSystemUIMode': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setEnabledSystemUIMode');
        final mode = D4.getRequiredArg<$flutter_44.SystemUiMode>(positional, 0, 'mode', 'setEnabledSystemUIMode');
        final overlays = D4.coerceListOrNull<$flutter_44.SystemUiOverlay>(named['overlays'], 'overlays');
        return $flutter_44.SystemChrome.setEnabledSystemUIMode(mode, overlays: overlays);
      },
      'setSystemUIChangeCallback': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setSystemUIChangeCallback');
        if (positional.isEmpty) {
          throw ArgumentError('setSystemUIChangeCallback: Missing required argument "callback" at position 0');
        }
        final callbackRaw = positional[0];
        final callback = callbackRaw == null ? null : ((bool p0) { return Future.value(D4.callInterpreterCallback(visitor!, callbackRaw, [p0])); }) as Future<void> Function(bool);
        return $flutter_44.SystemChrome.setSystemUIChangeCallback(callback);
      },
      'restoreSystemUIOverlays': (visitor, positional, named, typeArgs) {
        return $flutter_44.SystemChrome.restoreSystemUIOverlays();
      },
      'setSystemUIOverlayStyle': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setSystemUIOverlayStyle');
        final style = D4.getRequiredArg<$flutter_44.SystemUiOverlayStyle>(positional, 0, 'style', 'setSystemUIOverlayStyle');
        return $flutter_44.SystemChrome.setSystemUIOverlayStyle(style);
      },
      'handleAppLifecycleStateChanged': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'handleAppLifecycleStateChanged');
        final state = D4.getRequiredArg<dynamic>(positional, 0, 'state', 'handleAppLifecycleStateChanged');
        return $flutter_44.SystemChrome.handleAppLifecycleStateChanged(state);
      },
    },
    staticMethodSignatures: {
      'setPreferredOrientations': 'Future<void> setPreferredOrientations(List<DeviceOrientation> orientations)',
      'setApplicationSwitcherDescription': 'Future<void> setApplicationSwitcherDescription(ApplicationSwitcherDescription description)',
      'setEnabledSystemUIMode': 'Future<void> setEnabledSystemUIMode(SystemUiMode mode, {List<SystemUiOverlay>? overlays})',
      'setSystemUIChangeCallback': 'Future<void> setSystemUIChangeCallback(SystemUiChangeCallback? callback)',
      'restoreSystemUIOverlays': 'Future<void> restoreSystemUIOverlays()',
      'setSystemUIOverlayStyle': 'void setSystemUIOverlayStyle(SystemUiOverlayStyle style)',
      'handleAppLifecycleStateChanged': 'void handleAppLifecycleStateChanged(InvalidType state)',
    },
    staticGetterSignatures: {
      'latestStyle': 'SystemUiOverlayStyle? get latestStyle',
    },
  );
}

// =============================================================================
// SystemNavigator Bridge
// =============================================================================

BridgedClass _createSystemNavigatorBridge() {
  return BridgedClass(
    nativeType: $flutter_45.SystemNavigator,
    name: 'SystemNavigator',
    isAssignable: (v) => v is $flutter_45.SystemNavigator,
    isAbstract: true,
    constructors: {
    },
    staticMethods: {
      'setFrameworkHandlesBack': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setFrameworkHandlesBack');
        final frameworkHandlesBack = D4.getRequiredArg<bool>(positional, 0, 'frameworkHandlesBack', 'setFrameworkHandlesBack');
        return $flutter_45.SystemNavigator.setFrameworkHandlesBack(frameworkHandlesBack);
      },
      'pop': (visitor, positional, named, typeArgs) {
        final animated = D4.getOptionalNamedArg<bool?>(named, 'animated');
        return $flutter_45.SystemNavigator.pop(animated: animated);
      },
      'selectSingleEntryHistory': (visitor, positional, named, typeArgs) {
        return $flutter_45.SystemNavigator.selectSingleEntryHistory();
      },
      'selectMultiEntryHistory': (visitor, positional, named, typeArgs) {
        return $flutter_45.SystemNavigator.selectMultiEntryHistory();
      },
      'routeInformationUpdated': (visitor, positional, named, typeArgs) {
        final location = D4.getOptionalNamedArg<String?>(named, 'location');
        final uri = D4.getOptionalNamedArg<Uri?>(named, 'uri');
        final state = D4.getOptionalNamedArg<Object?>(named, 'state');
        final replace = D4.getNamedArgWithDefault<bool>(named, 'replace', false);
        return $flutter_45.SystemNavigator.routeInformationUpdated(location: location, uri: uri, state: state, replace: replace);
      },
    },
    staticMethodSignatures: {
      'setFrameworkHandlesBack': 'Future<void> setFrameworkHandlesBack(bool frameworkHandlesBack)',
      'pop': 'Future<void> pop({bool? animated})',
      'selectSingleEntryHistory': 'Future<void> selectSingleEntryHistory()',
      'selectMultiEntryHistory': 'Future<void> selectMultiEntryHistory()',
      'routeInformationUpdated': 'Future<void> routeInformationUpdated({String? location, Uri? uri, Object? state, bool replace = false})',
    },
  );
}

// =============================================================================
// SystemSound Bridge
// =============================================================================

BridgedClass _createSystemSoundBridge() {
  return BridgedClass(
    nativeType: $flutter_46.SystemSound,
    name: 'SystemSound',
    isAssignable: (v) => v is $flutter_46.SystemSound,
    isAbstract: true,
    constructors: {
    },
    staticMethods: {
      'play': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'play');
        final type = D4.getRequiredArg<$flutter_46.SystemSoundType>(positional, 0, 'type', 'play');
        return $flutter_46.SystemSound.play(type);
      },
    },
    staticMethodSignatures: {
      'play': 'Future<void> play(SystemSoundType type)',
    },
  );
}

// =============================================================================
// TextBoundary Bridge
// =============================================================================

BridgedClass _createTextBoundaryBridge() {
  return BridgedClass(
    nativeType: $flutter_47.TextBoundary,
    name: 'TextBoundary',
    isAssignable: (v) => v is $flutter_47.TextBoundary,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'getLeadingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.TextBoundary>(target, 'TextBoundary');
        D4.requireMinArgs(positional, 1, 'getLeadingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getLeadingTextBoundaryAt');
        return t.getLeadingTextBoundaryAt(position);
      },
      'getTrailingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.TextBoundary>(target, 'TextBoundary');
        D4.requireMinArgs(positional, 1, 'getTrailingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTrailingTextBoundaryAt');
        return t.getTrailingTextBoundaryAt(position);
      },
      'getTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.TextBoundary>(target, 'TextBoundary');
        D4.requireMinArgs(positional, 1, 'getTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTextBoundaryAt');
        return t.getTextBoundaryAt(position);
      },
    },
    methodSignatures: {
      'getLeadingTextBoundaryAt': 'int? getLeadingTextBoundaryAt(int position)',
      'getTrailingTextBoundaryAt': 'int? getTrailingTextBoundaryAt(int position)',
      'getTextBoundaryAt': 'InvalidType getTextBoundaryAt(int position)',
    },
  );
}

// =============================================================================
// CharacterBoundary Bridge
// =============================================================================

BridgedClass _createCharacterBoundaryBridge() {
  return BridgedClass(
    nativeType: $flutter_47.CharacterBoundary,
    name: 'CharacterBoundary',
    isAssignable: (v) => v is $flutter_47.CharacterBoundary,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'CharacterBoundary');
        final text = D4.getRequiredArg<String>(positional, 0, '_text', 'CharacterBoundary');
        return $flutter_47.CharacterBoundary(text);
      },
    },
    methods: {
      'getLeadingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.CharacterBoundary>(target, 'CharacterBoundary');
        D4.requireMinArgs(positional, 1, 'getLeadingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getLeadingTextBoundaryAt');
        return t.getLeadingTextBoundaryAt(position);
      },
      'getTrailingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.CharacterBoundary>(target, 'CharacterBoundary');
        D4.requireMinArgs(positional, 1, 'getTrailingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTrailingTextBoundaryAt');
        return t.getTrailingTextBoundaryAt(position);
      },
      'getTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.CharacterBoundary>(target, 'CharacterBoundary');
        D4.requireMinArgs(positional, 1, 'getTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTextBoundaryAt');
        return t.getTextBoundaryAt(position);
      },
    },
    constructorSignatures: {
      '': 'const CharacterBoundary(String _text)',
    },
    methodSignatures: {
      'getLeadingTextBoundaryAt': 'int? getLeadingTextBoundaryAt(int position)',
      'getTrailingTextBoundaryAt': 'int? getTrailingTextBoundaryAt(int position)',
      'getTextBoundaryAt': 'InvalidType getTextBoundaryAt(int position)',
    },
  );
}

// =============================================================================
// LineBoundary Bridge
// =============================================================================

BridgedClass _createLineBoundaryBridge() {
  return BridgedClass(
    nativeType: $flutter_47.LineBoundary,
    name: 'LineBoundary',
    isAssignable: (v) => v is $flutter_47.LineBoundary,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'LineBoundary');
        final textLayout = D4.getRequiredArg<$flutter_52.TextLayoutMetrics>(positional, 0, '_textLayout', 'LineBoundary');
        return $flutter_47.LineBoundary(textLayout);
      },
    },
    methods: {
      'getLeadingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.LineBoundary>(target, 'LineBoundary');
        D4.requireMinArgs(positional, 1, 'getLeadingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getLeadingTextBoundaryAt');
        return t.getLeadingTextBoundaryAt(position);
      },
      'getTrailingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.LineBoundary>(target, 'LineBoundary');
        D4.requireMinArgs(positional, 1, 'getTrailingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTrailingTextBoundaryAt');
        return t.getTrailingTextBoundaryAt(position);
      },
      'getTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.LineBoundary>(target, 'LineBoundary');
        D4.requireMinArgs(positional, 1, 'getTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTextBoundaryAt');
        return t.getTextBoundaryAt(position);
      },
    },
    constructorSignatures: {
      '': 'const LineBoundary(TextLayoutMetrics _textLayout)',
    },
    methodSignatures: {
      'getLeadingTextBoundaryAt': 'int? getLeadingTextBoundaryAt(int position)',
      'getTrailingTextBoundaryAt': 'int? getTrailingTextBoundaryAt(int position)',
      'getTextBoundaryAt': 'InvalidType getTextBoundaryAt(int position)',
    },
  );
}

// =============================================================================
// ParagraphBoundary Bridge
// =============================================================================

BridgedClass _createParagraphBoundaryBridge() {
  return BridgedClass(
    nativeType: $flutter_47.ParagraphBoundary,
    name: 'ParagraphBoundary',
    isAssignable: (v) => v is $flutter_47.ParagraphBoundary,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'ParagraphBoundary');
        final text = D4.getRequiredArg<String>(positional, 0, '_text', 'ParagraphBoundary');
        return $flutter_47.ParagraphBoundary(text);
      },
    },
    methods: {
      'getLeadingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.ParagraphBoundary>(target, 'ParagraphBoundary');
        D4.requireMinArgs(positional, 1, 'getLeadingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getLeadingTextBoundaryAt');
        return t.getLeadingTextBoundaryAt(position);
      },
      'getTrailingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.ParagraphBoundary>(target, 'ParagraphBoundary');
        D4.requireMinArgs(positional, 1, 'getTrailingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTrailingTextBoundaryAt');
        return t.getTrailingTextBoundaryAt(position);
      },
      'getTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.ParagraphBoundary>(target, 'ParagraphBoundary');
        D4.requireMinArgs(positional, 1, 'getTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTextBoundaryAt');
        return t.getTextBoundaryAt(position);
      },
    },
    constructorSignatures: {
      '': 'const ParagraphBoundary(String _text)',
    },
    methodSignatures: {
      'getLeadingTextBoundaryAt': 'int? getLeadingTextBoundaryAt(int position)',
      'getTrailingTextBoundaryAt': 'int? getTrailingTextBoundaryAt(int position)',
      'getTextBoundaryAt': 'InvalidType getTextBoundaryAt(int position)',
    },
  );
}

// =============================================================================
// DocumentBoundary Bridge
// =============================================================================

BridgedClass _createDocumentBoundaryBridge() {
  return BridgedClass(
    nativeType: $flutter_47.DocumentBoundary,
    name: 'DocumentBoundary',
    isAssignable: (v) => v is $flutter_47.DocumentBoundary,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'DocumentBoundary');
        final text = D4.getRequiredArg<String>(positional, 0, '_text', 'DocumentBoundary');
        return $flutter_47.DocumentBoundary(text);
      },
    },
    methods: {
      'getLeadingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.DocumentBoundary>(target, 'DocumentBoundary');
        D4.requireMinArgs(positional, 1, 'getLeadingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getLeadingTextBoundaryAt');
        return t.getLeadingTextBoundaryAt(position);
      },
      'getTrailingTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.DocumentBoundary>(target, 'DocumentBoundary');
        D4.requireMinArgs(positional, 1, 'getTrailingTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTrailingTextBoundaryAt');
        return t.getTrailingTextBoundaryAt(position);
      },
      'getTextBoundaryAt': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_47.DocumentBoundary>(target, 'DocumentBoundary');
        D4.requireMinArgs(positional, 1, 'getTextBoundaryAt');
        final position = D4.getRequiredArg<int>(positional, 0, 'position', 'getTextBoundaryAt');
        return t.getTextBoundaryAt(position);
      },
    },
    constructorSignatures: {
      '': 'const DocumentBoundary(String _text)',
    },
    methodSignatures: {
      'getLeadingTextBoundaryAt': 'int? getLeadingTextBoundaryAt(int position)',
      'getTrailingTextBoundaryAt': 'int? getTrailingTextBoundaryAt(int position)',
      'getTextBoundaryAt': 'InvalidType getTextBoundaryAt(int position)',
    },
  );
}

// =============================================================================
// TextInputFormatter Bridge
// =============================================================================

BridgedClass _createTextInputFormatterBridge() {
  return BridgedClass(
    nativeType: $flutter_50.TextInputFormatter,
    name: 'TextInputFormatter',
    isAssignable: (v) => v is $flutter_50.TextInputFormatter,
    isAbstract: true,
    constructors: {
      'withFunction': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'TextInputFormatter');
        if (positional.isEmpty) {
          throw ArgumentError('TextInputFormatter: Missing required argument "formatFunction" at position 0');
        }
        final formatFunctionRaw = positional[0];
        return $flutter_50.TextInputFormatter.withFunction((($flutter_51.TextEditingValue p0, $flutter_51.TextEditingValue p1) { return D4.extractBridgedArg<$flutter_51.TextEditingValue>(D4.callInterpreterCallback(visitor!, formatFunctionRaw, [p0, p1]), 'callback', visitor) as $flutter_51.TextEditingValue; }) as $flutter_51.TextEditingValue Function($flutter_51.TextEditingValue, $flutter_51.TextEditingValue));
      },
    },
    methods: {
      'formatEditUpdate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_50.TextInputFormatter>(target, 'TextInputFormatter');
        D4.requireMinArgs(positional, 2, 'formatEditUpdate');
        final oldValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'oldValue', 'formatEditUpdate');
        final newValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 1, 'newValue', 'formatEditUpdate');
        return t.formatEditUpdate(oldValue, newValue);
      },
    },
    constructorSignatures: {
      'withFunction': 'const factory TextInputFormatter.withFunction(TextInputFormatFunction formatFunction)',
    },
    methodSignatures: {
      'formatEditUpdate': 'TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue)',
    },
  );
}

// =============================================================================
// FilteringTextInputFormatter Bridge
// =============================================================================

BridgedClass _createFilteringTextInputFormatterBridge() {
  return BridgedClass(
    nativeType: $flutter_50.FilteringTextInputFormatter,
    name: 'FilteringTextInputFormatter',
    isAssignable: (v) => v is $flutter_50.FilteringTextInputFormatter,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'FilteringTextInputFormatter');
        final filterPattern = D4.getRequiredArg<Pattern>(positional, 0, 'filterPattern', 'FilteringTextInputFormatter');
        final allow = D4.getRequiredNamedArg<bool>(named, 'allow', 'FilteringTextInputFormatter');
        final replacementString = D4.getNamedArgWithDefault<String>(named, 'replacementString', '');
        return $flutter_50.FilteringTextInputFormatter(filterPattern, allow: allow, replacementString: replacementString);
      },
      'allow': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'FilteringTextInputFormatter');
        final filterPattern = D4.getRequiredArg<Pattern>(positional, 0, 'filterPattern', 'FilteringTextInputFormatter');
        final replacementString = D4.getNamedArgWithDefault<String>(named, 'replacementString', '');
        return $flutter_50.FilteringTextInputFormatter.allow(filterPattern, replacementString: replacementString);
      },
      'deny': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'FilteringTextInputFormatter');
        final filterPattern = D4.getRequiredArg<Pattern>(positional, 0, 'filterPattern', 'FilteringTextInputFormatter');
        final replacementString = D4.getNamedArgWithDefault<String>(named, 'replacementString', '');
        return $flutter_50.FilteringTextInputFormatter.deny(filterPattern, replacementString: replacementString);
      },
    },
    getters: {
      'filterPattern': (visitor, target) => D4.validateTarget<$flutter_50.FilteringTextInputFormatter>(target, 'FilteringTextInputFormatter').filterPattern,
      'allow': (visitor, target) => D4.validateTarget<$flutter_50.FilteringTextInputFormatter>(target, 'FilteringTextInputFormatter').allow,
      'replacementString': (visitor, target) => D4.validateTarget<$flutter_50.FilteringTextInputFormatter>(target, 'FilteringTextInputFormatter').replacementString,
    },
    methods: {
      'formatEditUpdate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_50.FilteringTextInputFormatter>(target, 'FilteringTextInputFormatter');
        D4.requireMinArgs(positional, 2, 'formatEditUpdate');
        final oldValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'oldValue', 'formatEditUpdate');
        final newValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 1, 'newValue', 'formatEditUpdate');
        return t.formatEditUpdate(oldValue, newValue);
      },
    },
    staticGetters: {
      'singleLineFormatter': (visitor) => $flutter_50.FilteringTextInputFormatter.singleLineFormatter,
      'digitsOnly': (visitor) => $flutter_50.FilteringTextInputFormatter.digitsOnly,
    },
    constructorSignatures: {
      '': 'FilteringTextInputFormatter(Pattern filterPattern, {required bool allow, String replacementString = \'\'})',
      'allow': 'FilteringTextInputFormatter.allow(Pattern filterPattern, {String replacementString = \'\'})',
      'deny': 'FilteringTextInputFormatter.deny(Pattern filterPattern, {String replacementString = \'\'})',
    },
    methodSignatures: {
      'formatEditUpdate': 'TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue)',
    },
    getterSignatures: {
      'filterPattern': 'Pattern get filterPattern',
      'allow': 'bool get allow',
      'replacementString': 'String get replacementString',
    },
    staticGetterSignatures: {
      'singleLineFormatter': 'TextInputFormatter get singleLineFormatter',
      'digitsOnly': 'TextInputFormatter get digitsOnly',
    },
  );
}

// =============================================================================
// LengthLimitingTextInputFormatter Bridge
// =============================================================================

BridgedClass _createLengthLimitingTextInputFormatterBridge() {
  return BridgedClass(
    nativeType: $flutter_50.LengthLimitingTextInputFormatter,
    name: 'LengthLimitingTextInputFormatter',
    isAssignable: (v) => v is $flutter_50.LengthLimitingTextInputFormatter,
    hierarchyDepth: 1,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'LengthLimitingTextInputFormatter');
        final maxLength = D4.getRequiredArg<int?>(positional, 0, 'maxLength', 'LengthLimitingTextInputFormatter');
        final maxLengthEnforcement = D4.getOptionalNamedArg<$flutter_50.MaxLengthEnforcement?>(named, 'maxLengthEnforcement');
        return $flutter_50.LengthLimitingTextInputFormatter(maxLength, maxLengthEnforcement: maxLengthEnforcement);
      },
    },
    getters: {
      'maxLength': (visitor, target) => D4.validateTarget<$flutter_50.LengthLimitingTextInputFormatter>(target, 'LengthLimitingTextInputFormatter').maxLength,
      'maxLengthEnforcement': (visitor, target) => D4.validateTarget<$flutter_50.LengthLimitingTextInputFormatter>(target, 'LengthLimitingTextInputFormatter').maxLengthEnforcement,
    },
    methods: {
      'formatEditUpdate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_50.LengthLimitingTextInputFormatter>(target, 'LengthLimitingTextInputFormatter');
        D4.requireMinArgs(positional, 2, 'formatEditUpdate');
        final oldValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'oldValue', 'formatEditUpdate');
        final newValue = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 1, 'newValue', 'formatEditUpdate');
        return t.formatEditUpdate(oldValue, newValue);
      },
    },
    staticMethods: {
      'getDefaultMaxLengthEnforcement': (visitor, positional, named, typeArgs) {
        final platform = D4.getOptionalArg<$flutter_5.TargetPlatform?>(positional, 0, 'platform');
        return $flutter_50.LengthLimitingTextInputFormatter.getDefaultMaxLengthEnforcement(platform);
      },
      'truncate': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 2, 'truncate');
        final value = D4.getRequiredArg<$flutter_51.TextEditingValue>(positional, 0, 'value', 'truncate');
        final maxLength = D4.getRequiredArg<int>(positional, 1, 'maxLength', 'truncate');
        return $flutter_50.LengthLimitingTextInputFormatter.truncate(value, maxLength);
      },
    },
    constructorSignatures: {
      '': 'LengthLimitingTextInputFormatter(int? maxLength, {MaxLengthEnforcement? maxLengthEnforcement})',
    },
    methodSignatures: {
      'formatEditUpdate': 'TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue)',
    },
    getterSignatures: {
      'maxLength': 'int? get maxLength',
      'maxLengthEnforcement': 'MaxLengthEnforcement? get maxLengthEnforcement',
    },
    staticMethodSignatures: {
      'getDefaultMaxLengthEnforcement': 'MaxLengthEnforcement getDefaultMaxLengthEnforcement([TargetPlatform? platform])',
      'truncate': 'TextEditingValue truncate(TextEditingValue value, int maxLength)',
    },
  );
}

// =============================================================================
// TextLayoutMetrics Bridge
// =============================================================================

BridgedClass _createTextLayoutMetricsBridge() {
  return BridgedClass(
    nativeType: $flutter_52.TextLayoutMetrics,
    name: 'TextLayoutMetrics',
    isAssignable: (v) => v is $flutter_52.TextLayoutMetrics,
    isAbstract: true,
    constructors: {
    },
    methods: {
      'getLineAtOffset': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_52.TextLayoutMetrics>(target, 'TextLayoutMetrics');
        D4.requireMinArgs(positional, 1, 'getLineAtOffset');
        final position = D4.getRequiredArg<dynamic>(positional, 0, 'position', 'getLineAtOffset');
        return t.getLineAtOffset(position);
      },
      'getWordBoundary': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_52.TextLayoutMetrics>(target, 'TextLayoutMetrics');
        D4.requireMinArgs(positional, 1, 'getWordBoundary');
        final position = D4.getRequiredArg<dynamic>(positional, 0, 'position', 'getWordBoundary');
        return t.getWordBoundary(position);
      },
      'getTextPositionAbove': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_52.TextLayoutMetrics>(target, 'TextLayoutMetrics');
        D4.requireMinArgs(positional, 1, 'getTextPositionAbove');
        final position = D4.getRequiredArg<dynamic>(positional, 0, 'position', 'getTextPositionAbove');
        return t.getTextPositionAbove(position);
      },
      'getTextPositionBelow': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_52.TextLayoutMetrics>(target, 'TextLayoutMetrics');
        D4.requireMinArgs(positional, 1, 'getTextPositionBelow');
        final position = D4.getRequiredArg<dynamic>(positional, 0, 'position', 'getTextPositionBelow');
        return t.getTextPositionBelow(position);
      },
    },
    staticMethods: {
      'isWhitespace': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'isWhitespace');
        final codeUnit = D4.getRequiredArg<int>(positional, 0, 'codeUnit', 'isWhitespace');
        return $flutter_52.TextLayoutMetrics.isWhitespace(codeUnit);
      },
      'isLineTerminator': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'isLineTerminator');
        final codeUnit = D4.getRequiredArg<int>(positional, 0, 'codeUnit', 'isLineTerminator');
        return $flutter_52.TextLayoutMetrics.isLineTerminator(codeUnit);
      },
    },
    methodSignatures: {
      'getLineAtOffset': 'TextSelection getLineAtOffset(InvalidType position)',
      'getWordBoundary': 'InvalidType getWordBoundary(InvalidType position)',
      'getTextPositionAbove': 'InvalidType getTextPositionAbove(InvalidType position)',
      'getTextPositionBelow': 'InvalidType getTextPositionBelow(InvalidType position)',
    },
    staticMethodSignatures: {
      'isWhitespace': 'bool isWhitespace(int codeUnit)',
      'isLineTerminator': 'bool isLineTerminator(int codeUnit)',
    },
  );
}

// =============================================================================
// UndoManager Bridge
// =============================================================================

BridgedClass _createUndoManagerBridge() {
  return BridgedClass(
    nativeType: $flutter_53.UndoManager,
    name: 'UndoManager',
    isAssignable: (v) => v is $flutter_53.UndoManager,
    constructors: {
    },
    staticGetters: {
      'client': (visitor) => $flutter_53.UndoManager.client,
    },
    staticMethods: {
      'setChannel': (visitor, positional, named, typeArgs) {
        D4.requireMinArgs(positional, 1, 'setChannel');
        final newChannel = D4.getRequiredArg<$flutter_33.MethodChannel>(positional, 0, 'newChannel', 'setChannel');
        return $flutter_53.UndoManager.setChannel(newChannel);
      },
      'setUndoState': (visitor, positional, named, typeArgs) {
        final canUndo = D4.getNamedArgWithDefault<bool>(named, 'canUndo', false);
        final canRedo = D4.getNamedArgWithDefault<bool>(named, 'canRedo', false);
        return $flutter_53.UndoManager.setUndoState(canUndo: canUndo, canRedo: canRedo);
      },
    },
    staticSetters: {
      'client': (visitor, value) => 
        $flutter_53.UndoManager.client = D4.extractBridgedArgOrNull<$flutter_53.UndoManagerClient>(value, 'client'),
    },
    staticMethodSignatures: {
      'setChannel': 'void setChannel(MethodChannel newChannel)',
      'setUndoState': 'void setUndoState({bool canUndo = false, bool canRedo = false})',
    },
    staticGetterSignatures: {
      'client': 'UndoManagerClient? get client',
    },
    staticSetterSignatures: {
      'client': 'set client(UndoManagerClient? value)',
    },
  );
}

// =============================================================================
// UndoManagerClient Bridge
// =============================================================================

BridgedClass _createUndoManagerClientBridge() {
  return BridgedClass(
    nativeType: $flutter_53.UndoManagerClient,
    name: 'UndoManagerClient',
    isAssignable: (v) => v is $flutter_53.UndoManagerClient,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {
    },
    getters: {
      'canUndo': (visitor, target) => D4.validateTarget<$flutter_53.UndoManagerClient>(target, 'UndoManagerClient').canUndo,
      'canRedo': (visitor, target) => D4.validateTarget<$flutter_53.UndoManagerClient>(target, 'UndoManagerClient').canRedo,
    },
    methods: {
      'handlePlatformUndo': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_53.UndoManagerClient>(target, 'UndoManagerClient');
        D4.requireMinArgs(positional, 1, 'handlePlatformUndo');
        final direction = D4.getRequiredArg<$flutter_53.UndoDirection>(positional, 0, 'direction', 'handlePlatformUndo');
        t.handlePlatformUndo(direction);
        return null;
      },
      'undo': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_53.UndoManagerClient>(target, 'UndoManagerClient');
        t.undo();
        return null;
      },
      'redo': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_53.UndoManagerClient>(target, 'UndoManagerClient');
        t.redo();
        return null;
      },
    },
    methodSignatures: {
      'handlePlatformUndo': 'void handlePlatformUndo(UndoDirection direction)',
      'undo': 'void undo()',
      'redo': 'void redo()',
    },
    getterSignatures: {
      'canUndo': 'bool get canUndo',
      'canRedo': 'bool get canRedo',
    },
  );
}

