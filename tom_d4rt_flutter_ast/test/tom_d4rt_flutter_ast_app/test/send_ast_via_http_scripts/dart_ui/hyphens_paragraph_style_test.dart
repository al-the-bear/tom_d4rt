// ignore_for_file: avoid_print
// D4rt test script: Hyphens (dart:ui).
//
// Hyphens says what a soft hyphen (U+00AD) looks like where a line breaks at
// it: a visible hyphen (manual) or nothing (hidden). It is set on a
// paragraph style. The script lists the values, builds paragraph styles with
// each through TextStyle.getParagraphStyle, compares them, and returns a
// narrow text with soft hyphens.
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== Hyphens ===');
  print('values: ${ui.Hyphens.values.map((h) => h.name).join(', ')}');
  const style = TextStyle(fontSize: 14);
  final manual = style.getParagraphStyle(hyphens: ui.Hyphens.manual);
  final hidden = style.getParagraphStyle(hyphens: ui.Hyphens.hidden);
  print(
    'manual style names it: ${manual.toString().contains('hyphens: Hyphens.manual')}',
  );
  print(
    'hidden style names it: ${hidden.toString().contains('hyphens: Hyphens.hidden')}',
  );
  print('manual == hidden: ${manual == hidden}');
  print(
    'manual == manual again: '
    '${manual == style.getParagraphStyle(hyphens: ui.Hyphens.manual)}',
  );

  return const SizedBox(width: 60, child: Text('hy­phen­ation', style: style));
}
