// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: TextFieldTapRegion, TextSelectionGestureDetector,
// ContentInsertionConfiguration, SelectionOverlay, TextSelectionOverlay
// (widgets).
//
// An EditableText sits in a TextFieldTapRegion (taps inside its group do not
// unfocus it), may accept inserted content (images from a keyboard) through a
// ContentInsertionConfiguration, and creates a TextSelectionOverlay, built on a
// SelectionOverlay, when a selection shows handles. The script reads the
// configuration of each widget and the overlays' timing in build, mounts an
// EditableText with them, and a later Builder checks that the field has no
// selection overlay before it is focused (output printed there is not
// captured, so a wrong value throws).
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== TextFieldTapRegion ===');
  const region = TextFieldTapRegion(child: SizedBox());
  print('groupId is EditableText: ${region.groupId == EditableText}');
  print('consumeOutsideTaps: ${region.consumeOutsideTaps}');

  print('=== TextSelectionGestureDetector ===');
  final taps = <String>[];
  final detector = TextSelectionGestureDetector(
    behavior: HitTestBehavior.opaque,
    onSingleTapUp: (details) => taps.add('up'),
    child: const SizedBox(width: 40, height: 20),
  );
  print('behavior: ${detector.behavior}');
  print('has onSingleTapUp: ${detector.onSingleTapUp != null}');

  print('=== ContentInsertionConfiguration ===');
  final insertion = ContentInsertionConfiguration(
    onContentInserted: (KeyboardInsertedContent content) {},
  );
  print(
    'accepts image/png: '
    '${insertion.allowedMimeTypes.contains('image/png')}',
  );
  print('allowed mime types: ${insertion.allowedMimeTypes.length}');

  print('=== SelectionOverlay ===');
  print('fadeDuration: ${SelectionOverlay.fadeDuration}');
  print('=== TextSelectionOverlay ===');
  print('checked in the Builder after the field');

  final fieldKey = GlobalKey<EditableTextState>();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      detector,
      SizedBox(
        width: 200,
        child: TextFieldTapRegion(
          child: EditableText(
            key: fieldKey,
            controller: TextEditingController(text: 'hello'),
            focusNode: FocusNode(),
            style: const TextStyle(fontSize: 14),
            cursorColor: const Color(0xFF000000),
            backgroundCursorColor: const Color(0xFF808080),
            contentInsertionConfiguration: insertion,
          ),
        ),
      ),
      Builder(
        builder: (inner) {
          final state = fieldKey.currentState;
          if (state == null) throw StateError('no EditableTextState');
          final TextSelectionOverlay? overlay = state.selectionOverlay;
          if (overlay != null) {
            throw StateError('selection overlay before focus');
          }
          return const Text('field checked');
        },
      ),
    ],
  );
}
