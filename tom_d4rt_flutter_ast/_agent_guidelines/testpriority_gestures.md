# Test Priority: gestures

The hand-maintained tiers of the bridged classes, the input of `tool/testplan_report.dart`. Every row names a class the bridges register (the guard `test/testplan_fresh_test.dart` checks it); a bridged class no priority file names is Hardly Relevant. The counts and coverage are measured in the generated `testplan_*.md` files.

## Essential

Core gesture classes used commonly.

| Class | Description |
| --- | --- |
| TapDownDetails | Tap down info |
| TapUpDetails | Tap up info |
| DragEndDetails | Drag end info |
| DragUpdateDetails | Drag update info |
| LongPressStartDetails | Long press start |
| LongPressEndDetails | Long press end |
| LongPressMoveUpdateDetails | Long press move |
| ScaleStartDetails | Scale gesture start |
| ScaleUpdateDetails | Scale gesture update |
| ScaleEndDetails | Scale gesture end |

## Important

Commonly used gesture recognizers.

| Class | Description |
| --- | --- |
| HorizontalDragGestureRecognizer | Horizontal drag |
| VerticalDragGestureRecognizer | Vertical drag |
| PanGestureRecognizer | Pan gesture |
| ScaleGestureRecognizer | Scale/pinch gesture |
| LongPressGestureRecognizer | Long press |
| DoubleTapGestureRecognizer | Double tap |
| ForcePressGestureRecognizer | Force press (3D Touch) |
| ForcePressDetails | Force press info |
| Velocity | Movement velocity |
| GestureBinding | Gesture binding |
| PointerRouter | Event routing |
| HitTestResult | Hit testing result |
| HitTestEntry | Hit test entry |
| HitTestTarget | Hit test target |
| GestureArenaManager | Gesture disambiguation |
| GestureArenaEntry | Arena entry |
| GestureArenaMember | Arena member |
| GestureArenaTeam | Arena team |
| DragStartDetails | Details object for callbacks that use GestureDragStartCallback |
| TapGestureRecognizer | Recognizes taps |

## Secondary

Specialized gesture classes.

| Class | Description |
| --- | --- |
| DragGestureRecognizer | Base drag recognizer |
| MultiDragGestureRecognizer | Multi-pointer drag |
| MultiDragPointerState | Multi-drag state |
| ImmediateMultiDragGestureRecognizer | Immediate multi-drag |
| HorizontalMultiDragGestureRecognizer | Horizontal multi-drag |
| VerticalMultiDragGestureRecognizer | Vertical multi-drag |
| DelayedMultiDragGestureRecognizer | Delayed multi-drag |
| MultiTapGestureRecognizer | Multi-tap |
| TapAndPanGestureRecognizer | Tap and pan |
| TapAndHorizontalDragGestureRecognizer | Tap and horizontal |
| SerialTapGestureRecognizer | Serial taps |
| SerialTapDownDetails | Serial tap down |
| SerialTapUpDetails | Serial tap up |
| SerialTapCancelDetails | Serial tap cancel |
| BaseTapAndDragGestureRecognizer | Base tap+drag |
| TapDragDownDetails | Tap drag down |
| TapDragStartDetails | Tap drag start |
| TapDragUpdateDetails | Tap drag update |
| TapDragEndDetails | Tap drag end |
| TapDragUpDetails | Tap drag up |
| EagerGestureRecognizer | Eager recognizer |
| Drag | Drag callback |
| DeviceGestureSettings | Device settings |
| LongPressDownDetails | Long press down |
| PositionedGestureDetails | Positioned details |
| DragDownDetails | Details object for callbacks that use GestureDragDownCallback |
| DragStartBehavior | Configuration of offset passed to DragStartDetails |
| GestureRecognizer | The base class that all gesture recognizers inherit from |
| OneSequenceGestureRecognizer | Base class for gesture recognizers that can only recognize one gesture at a time |
| PointerEnterEvent | The pointer has moved with respect to the device while the pointer is or is not in... |
| PointerExitEvent | The pointer has moved with respect to the device while the pointer is or is not in... |
| PointerHoverEvent | The pointer has moved with respect to the device while the pointer is not in contact... |
| PointerMoveEvent | The pointer has moved with respect to the device while the pointer is in contact with... |
| PointerScrollEvent | The pointer issued a scroll event |
| VelocityEstimate | A two dimensional velocity estimate |
| VelocityTracker | Computes a pointer's velocity based on data from PointerMoveEvents |

## Hardly Relevant

Internal/low-level classes.

| Class | Description |
| --- | --- |
| PointerEvent | Base pointer event |
| PointerDownEvent | Pointer down |
| PointerUpEvent | Pointer up |
| PointerCancelEvent | Pointer cancel |
| PointerSignalEvent | Pointer signal |
| PointerPanZoomStartEvent | Pan zoom start |
| PointerEventConverter | Event conversion |
| PointerEventResampler | Event resampling |
| PointerSignalResolver | Signal resolution |
| SamplingClock | Sampling clock |
| LeastSquaresSolver | Math solver |
| PolynomialFit | Polynomial fitting |
| FlutterErrorDetailsForPointerEventDispatcher | Error details |
| BaseTapGestureRecognizer | A base class for gesture recognizers that recognize taps |
| GestureDisposition | Whether the gesture was accepted or rejected |
| GestureRecognizerState | The possible states of a PrimaryPointerGestureRecognizer |
| HitTestDispatcher | An object that can dispatch events |
| HitTestable | An object that can hit-test pointers |
| IOSScrollViewFlingVelocityTracker | A VelocityTracker subclass that provides a close approximation of iOS scroll view's... |
| MacOSScrollViewFlingVelocityTracker | A VelocityTracker subclass that provides a close approximation of macOS scroll view's... |
| MultitouchDragStrategy | Configuration of multi-finger drag strategy on multi-touch devices |
| NativeHitTestTarget | Native hit test target |
| OffsetPair | A container for a local and global Offset pair |
| PointerAddedEvent | The device has started tracking the pointer |
| PointerPanZoomEndEvent | The pan/zoom on this pointer has ended |
| PointerPanZoomUpdateEvent | The active pan/zoom on this pointer has updated |
| PointerRemovedEvent | The device is no longer tracking the pointer |
| PointerScaleEvent | The pointer issued a scale event |
| PointerScrollInertiaCancelEvent | The pointer issued a scroll-inertia cancel event |
| PrimaryPointerGestureRecognizer | A base class for gesture recognizers that track a single primary pointer |
| TapMoveDetails | Details object for callbacks that use GestureTapMoveCallback |
