// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: DecorationImagePainter, PlaceholderSpan, WordBoundary
// (painting).
//
// A DecorationImage creates a DecorationImagePainter that paints it into a
// box; a WidgetSpan is a PlaceholderSpan, the inline slot a widget takes in
// text; a laid-out TextPainter answers word boundaries through a WordBoundary.
// The script creates a painter and disposes it, reads the placeholder's
// alignment and plain text, and asks the word boundary around a position. It
// returns a Text.rich with a WidgetSpan.
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== DecorationImagePainter ===');
  final decoration = DecorationImage(
    image: MemoryImage(Uint8List(4)),
    fit: BoxFit.cover,
  );
  final DecorationImagePainter painter = decoration.createPainter(() {});
  print(
    'painter describes its image: '
    '${painter.toString().contains('DecorationImagePainter')}',
  );
  painter.dispose();
  print('decoration fit: ${decoration.fit}');

  print('=== PlaceholderSpan ===');
  final PlaceholderSpan placeholder = const WidgetSpan(
    alignment: PlaceholderAlignment.middle,
    baseline: TextBaseline.alphabetic,
    child: SizedBox(width: 10, height: 10),
  );
  print('alignment: ${placeholder.alignment}');
  print('baseline: ${placeholder.baseline}');
  print(
    'plain text code unit: '
    '${placeholder.toPlainText().codeUnitAt(0).toRadixString(16)}',
  );

  print('=== WordBoundary ===');
  final textPainter = TextPainter(
    text: const TextSpan(text: 'hello brave world'),
    textDirection: TextDirection.ltr,
  )..layout();
  final WordBoundary words = textPainter.wordBoundaries;
  print('word at 8: ${words.getTextBoundaryAt(8)}');
  print(
    'leading at 8: ${words.getLeadingTextBoundaryAt(8)}, '
    'trailing at 8: ${words.getTrailingTextBoundaryAt(8)}',
  );
  textPainter.dispose();

  return const Text.rich(
    TextSpan(
      text: 'icon ',
      children: [WidgetSpan(child: SizedBox(width: 10, height: 10))],
    ),
  );
}
