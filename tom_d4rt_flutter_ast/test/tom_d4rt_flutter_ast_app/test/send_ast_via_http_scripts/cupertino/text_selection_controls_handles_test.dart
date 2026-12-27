// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoTextSelectionControls (cupertino).
//
// CupertinoTextSelectionControls draws the iOS selection handles and toolbar
// for a text field. The script asks it how large a handle is for a line of
// text, where each kind of handle anchors on the selection, builds the left
// and collapsed handles, and returns a CupertinoTextField that uses the
// controls next to the built handles.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoTextSelectionControls ===');
  final controls = CupertinoTextSelectionControls();
  print('is TextSelectionControls: ${controls is TextSelectionControls}');
  print('handle size for 20: ${controls.getHandleSize(20)}');
  print(
    'left anchor: '
    '${controls.getHandleAnchor(TextSelectionHandleType.left, 20)}',
  );
  print(
    'right anchor: '
    '${controls.getHandleAnchor(TextSelectionHandleType.right, 20)}',
  );
  print(
    'collapsed anchor: '
    '${controls.getHandleAnchor(TextSelectionHandleType.collapsed, 20)}',
  );
  final left = controls.buildHandle(context, TextSelectionHandleType.left, 20);
  final collapsed = controls.buildHandle(
    context,
    TextSelectionHandleType.collapsed,
    20,
  );
  print(
    'left handle is SizedBox: ${left is SizedBox}, '
    'collapsed handle is SizedBox: ${collapsed is SizedBox}',
  );

  return SizedBox(
    width: 300,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CupertinoTextField(
          controller: TextEditingController(text: 'Select me'),
          selectionControls: controls,
        ),
        Row(children: [left, collapsed]),
      ],
    ),
  );
}
