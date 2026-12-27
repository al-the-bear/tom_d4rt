# Test Priority: services

The hand-maintained tiers of the bridged classes, the input of `tool/testplan_report.dart`. Every row names a class the bridges register (the guard `test/testplan_fresh_test.dart` checks it); a bridged class no priority file names is Hardly Relevant. The counts and coverage are measured in the generated `testplan_*.md` files.

## Essential

Core platform service classes.

| Class | Description |
| --- | --- |
| Clipboard | System clipboard access |
| ClipboardData | Clipboard content |
| SystemChrome | System UI control |
| SystemNavigator | System navigation |
| SystemSound | System sounds |
| HapticFeedback | Vibration feedback |
| AssetBundle | Asset loading |
| MethodChannel | Platform method calls |
| MethodCall | Method invocation |
| TextInputFormatter | Input formatting |
| FilteringTextInputFormatter | Text filtering |
| LengthLimitingTextInputFormatter | Length limits |

## Important

Commonly used service classes.

| Class | Description |
| --- | --- |
| ServicesBinding | Services binding |
| SystemUiOverlayStyle | Status bar styling |
| BasicMessageChannel | Basic messaging |
| EventChannel | Stream events |
| OptionalMethodChannel | Optional methods |
| StandardMethodCodec | Standard codec |
| StandardMessageCodec | Standard messages |
| JSONMethodCodec | JSON codec |
| JSONMessageCodec | JSON messages |
| BinaryCodec | Binary codec |
| StringCodec | String codec |
| KeyboardInsertedContent | Keyboard content |
| HardwareKeyboard | Keyboard events |
| LogicalKeyboardKey | Logical keys |
| PhysicalKeyboardKey | Physical keys |
| MouseCursor | Mouse cursor |
| SystemMouseCursor | System cursors |
| SystemMouseCursors | Cursor constants |
| TextBoundary | Text boundaries |
| CharacterBoundary | Character bounds |
| LineBoundary | Line bounds |
| ParagraphBoundary | Paragraph bounds |
| DocumentBoundary | Document bounds |
| TextEditingDelta | Editing changes |
| SpellCheckResults | Spell check |
| DeviceOrientation | Specifies a particular device orientation |
| TextCapitalization | Configures how the platform keyboard will select an uppercase or lowercase keyboard |
| TextEditingValue | The current text, selection, and composing state for editing a run of text |
| TextInputAction | Text input action |
| TextInputType | The type of information for which to optimize the text input control |

## Secondary

Specialized service classes.

| Class | Description |
| --- | --- |
| PlatformViewsService | Platform views |
| PlatformViewsRegistry | View registry |
| PlatformViewController | View controller |
| AndroidViewController | Android views |
| UiKitViewController | iOS views |
| AppKitViewController | macOS views |
| SurfaceAndroidViewController | Surface Android |
| TextureAndroidViewController | Texture Android |
| ExpensiveAndroidViewController | Expensive Android |
| HybridAndroidViewController | Hybrid Android |
| DarwinPlatformViewController | Darwin views |
| RestorationManager | State restoration |
| AutofillConfiguration | Autofill config |
| AutofillScope | Autofill scope |
| FontLoader | Font loading |
| AssetManifest | Asset manifest |
| AssetMetadata | Asset metadata |
| PlatformAssetBundle | Platform assets |
| NetworkAssetBundle | Network assets |
| CachingAssetBundle | Cached assets |
| SpellCheckService | Spell checking |
| DefaultSpellCheckService | Default spell check |
| ProcessTextService | Text processing |
| DefaultProcessTextService | Default processing |
| ProcessTextAction | Process action |
| LiveText | Live text |
| UndoManager | Undo system |
| UndoManagerClient | Undo client |
| Scribe | Text scribe |
| PredictiveBackEvent | Predictive back |
| BrowserContextMenu | Browser menu |
| SystemChannels | System channels |
| FlutterVersion | Flutter version |
| SuggestionSpan | Suggestion span |
| TextLayoutMetrics | Text metrics |
| AutofillHints | A collection of commonly used autofill hint strings on different platforms |
| KeyDownEvent | An event indicating that the user has pressed a key down on the keyboard |
| KeyEvent | Defines the interface for keyboard key events |
| KeyRepeatEvent | An event indicating that the user has been holding a key on the keyboard and causing... |
| KeyUpEvent | An event indicating that the user has released a key on the keyboard |
| MaxLengthEnforcement | Mechanisms for enforcing maximum length limits |
| SelectionChangedCause | Indicates what triggered the change in selected text (including changes to the cursor... |
| SmartDashesType | Indicates how to handle the intelligent replacement of dashes in text input |
| SmartQuotesType | Indicates how to handle the intelligent replacement of quotes in text input |
| SystemContextMenuController | Allows access to the system context menu |
| SystemSoundType | A sound provided by the system |
| SystemUiMode | Describes different display configurations for both Android and iOS |
| SystemUiOverlay | Specifies a system overlay at a particular location |
| TextEditingDeltaDeletion | A structure representing the deletion of a single/or contiguous sequence of characters... |
| TextEditingDeltaInsertion | A structure representing an insertion of a single/or contiguous sequence of characters... |
| TextEditingDeltaReplacement | A structure representing a replacement of a range of characters with a new sequence of... |
| TextInputConfiguration | Controls the visual appearance of the text input control |
| TextInputConnection | An interface for interacting with a text input control |
| TextSelectionDelegate | A mixin for manipulating the selection, provided for toolbar or shortcut keys |

## Hardly Relevant

Internal/low-level classes.

| Class | Description |
| --- | --- |
| BinaryMessenger | Binary messaging |
| MessageCodec | Message codec base |
| MethodCodec | Method codec base |
| MissingPluginException | Plugin error |
| PlatformException | Platform error |
| DeferredComponent | Deferred loading |
| SensitiveContentService | Sensitive content |
| ApplicationSwitcherDescription | App switcher |
| SystemContextMenuClient | Context menu |
| MouseCursorManager | Cursor manager |
| MouseCursorSession | Cursor session |
| MouseTrackerAnnotation | Mouse tracking |
| AndroidMotionEvent | Android motion |
| AndroidPointerCoords | Android coords |
| AndroidPointerProperties | Android properties |
| TextSelection | Text selection |
| AutofillClient | An object that represents an autofillable input field in the autofill workflow |
| AutofillScopeMixin | A partial implementation of AutofillScope |
| ContentSensitivity | The possible values for a widget tree's content sensitivity |
| DeltaTextInputClient | An interface to receive granular information from TextInput |
| FloatingCursorDragState | The state of a "floating cursor" drag on an iOS soft keyboard |
| IOSSystemContextMenuItemData | Describes a context menu button that will be rendered in the system context menu |
| IOSSystemContextMenuItemDataCopy | An IOSSystemContextMenuItemData for the system's built-in copy button |
| IOSSystemContextMenuItemDataCustom | An IOSSystemContextMenuItemData for custom action buttons defined by the developer |
| IOSSystemContextMenuItemDataCut | An IOSSystemContextMenuItemData for the system's built-in cut button |
| IOSSystemContextMenuItemDataLiveText | An IOSSystemContextMenuItemData for the system's built-in Live Text (OCR) button |
| IOSSystemContextMenuItemDataLookUp | An IOSSystemContextMenuItemData for the system's built-in look up button |
| IOSSystemContextMenuItemDataPaste | An IOSSystemContextMenuItemData for the system's built-in paste button |
| IOSSystemContextMenuItemDataSearchWeb | An IOSSystemContextMenuItemData for the system's built-in search web button |
| IOSSystemContextMenuItemDataSelectAll | An IOSSystemContextMenuItemData for the system's built-in select all button |
| IOSSystemContextMenuItemDataShare | An IOSSystemContextMenuItemData for the system's built-in share button |
| KeyboardKey | A base class for all keyboard key types |
| KeyboardLockMode | Represents a lock mode of a keyboard, such as KeyboardLockMode.capsLock |
| RawFloatingCursorPoint | The current state and position of the floating cursor |
| RestorationBucket | A RestorationBucket holds pieces of the restoration data that a part of the... |
| ScribbleClient | An interface into iOS's stylus handwriting text input |
| SelectionRect | Represents a selection rect for a character and it's position in the text |
| ServicesServiceExtensions | Service extension constants for the services library |
| SwipeEdge | Enum representing the edge from which a swipe starts in a back gesture |
| TextEditingDeltaNonTextUpdate | A structure representing changes to the selection and/or composing regions of an... |
| TextInput | An low-level interface to the system's text input control |
| TextInputClient | An interface to receive information from TextInput |
| TextInputControl | An interface for implementing text input controls that receive text editing state... |
| TextInputStyle | Text styling information for the current input client |
| UiKitViewGestureBlockingPolicy | How touch event callbacks and gesture recognizers of a platform view are blocked |
| UndoDirection | The direction in which an undo action should be performed, whether undo or redo |
