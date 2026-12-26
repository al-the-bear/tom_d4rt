// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: GlyphInfo (dart_ui).
//
// GlyphInfo describes one grapheme cluster of laid-out text: its bounds, the
// code units it covers and its writing direction. The script builds one
// directly and asks a laid-out TextPainter for the glyphs at a few offsets.
// Bounds depend on the font, so only ranges and directions are printed.
import 'dart:ui';

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== GlyphInfo ===');
  final made = GlyphInfo(
    const Rect.fromLTWH(0, 0, 8, 14),
    const TextRange(start: 2, end: 3),
    TextDirection.rtl,
  );
  print('made range: ${made.graphemeClusterCodeUnitRange}');
  print('made direction: ${made.writingDirection}');
  print('made width: ${made.graphemeClusterLayoutBounds.width}');

  final painter = TextPainter(
    text: const TextSpan(text: 'abc', style: TextStyle(fontSize: 20)),
    textDirection: TextDirection.ltr,
  )..layout();
  final first = painter.getClosestGlyphForOffset(const Offset(1, 5));
  print('first glyph range: ${first?.graphemeClusterCodeUnitRange}');
  print('first glyph direction: ${first?.writingDirection}');
  final last = painter.getClosestGlyphForOffset(Offset(painter.width - 1, 5));
  print('last glyph range: ${last?.graphemeClusterCodeUnitRange}');
  print('is GlyphInfo: ${first is GlyphInfo}');
  painter.dispose();

  return const Text('abc', style: TextStyle(fontSize: 20));
}
