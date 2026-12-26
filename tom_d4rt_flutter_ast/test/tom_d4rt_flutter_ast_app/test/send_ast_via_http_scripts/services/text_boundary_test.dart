// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: TextBoundary, LineBoundary (services).
//
// A TextBoundary finds the edges of a unit of text around a position:
// a character, a paragraph, the document, or a line of laid-out text
// (LineBoundary, which reads the line metrics of a TextLayoutMetrics). The
// script queries the string-based boundaries in build. LineBoundary needs a
// laid-out RenderEditable, which only a mounted EditableText has, so it is
// asked in the build after the first frame (and throws on a wrong answer); the
// lines are set by newlines, not by width.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _text = 'first line\nsecond line\nthird';

class LineProbe extends StatefulWidget {
  const LineProbe({super.key});

  @override
  State<LineProbe> createState() => LineProbeState();
}

class LineProbeState extends State<LineProbe> {
  final editableKey = GlobalKey<EditableTextState>();
  final controller = TextEditingController(text: _text);
  final focusNode = FocusNode();

  var laidOut = false;

  @override
  void initState() {
    super.initState();
    // The RenderEditable is laid out only after the first frame; the second
    // build reads it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => laidOut = true);
    });
  }

  void checkLines() {
    // Output printed after the script's build is not captured, so a wrong
    // answer throws, which the run reports. Native Dart passes all three.
    final RenderEditable editable = editableKey.currentState!.renderEditable;
    final TextBoundary lines = LineBoundary(editable);
    if (lines is! TextBoundary) {
      throw StateError('LineBoundary is not a TextBoundary');
    }
    final second = lines.getTextBoundaryAt(13);
    final secondText = _text.substring(second.start, second.end).trim();
    if (secondText != 'second line') {
      throw StateError('line at 13: $secondText');
    }
    final third = lines.getTextBoundaryAt(26);
    final thirdText = _text.substring(third.start, third.end);
    if (thirdText != 'third') {
      throw StateError('line at 26: $thirdText');
    }
  }

  @override
  void dispose() {
    controller.dispose();
    focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (laidOut) checkLines();
    return SizedBox(
      width: 400,
      child: EditableText(
        key: editableKey,
        controller: controller,
        focusNode: focusNode,
        style: const TextStyle(fontSize: 14, color: Color(0xFF000000)),
        cursorColor: const Color(0xFF000000),
        backgroundCursorColor: const Color(0xFF808080),
        maxLines: null,
      ),
    );
  }
}

dynamic build(BuildContext context) {
  print('=== TextBoundary ===');
  final boundaries = <String, TextBoundary>{
    'character': CharacterBoundary(_text),
    'paragraph': ParagraphBoundary(_text),
    'document': DocumentBoundary(_text),
  };
  for (final entry in boundaries.entries) {
    final range = entry.value.getTextBoundaryAt(13);
    print('${entry.key} at 13: ${range.start}..${range.end}');
  }
  print(
    'paragraph leading at 13: '
    '${boundaries['paragraph']!.getLeadingTextBoundaryAt(13)}',
  );
  return const LineProbe();
}
