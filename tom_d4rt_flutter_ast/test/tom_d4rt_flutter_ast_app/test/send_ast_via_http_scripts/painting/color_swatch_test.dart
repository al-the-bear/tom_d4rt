// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ColorSwatch (painting).
//
// A ColorSwatch is a primary color with shades looked up by key, as in the
// Material palettes. The script builds a swatch keyed by shade, reads shades
// and keys, compares swatches, and paints a row of its shades.
import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ColorSwatch ===');
  const swatch = ColorSwatch<int>(0xFF2196F3, <int, Color>{
    50: Color(0xFFE3F2FD),
    500: Color(0xFF2196F3),
    900: Color(0xFF0D47A1),
  });
  print('primary: ${swatch.toARGB32().toRadixString(16)}');
  print('shade 50: ${swatch[50]!.toARGB32().toRadixString(16)}');
  print('shade 900: ${swatch[900]!.toARGB32().toRadixString(16)}');
  print('missing shade: ${swatch[300]}');
  print('keys: ${swatch.keys.toList()}');
  print('is Color: ${swatch is Color}');
  const same = ColorSwatch<int>(0xFF2196F3, <int, Color>{
    50: Color(0xFFE3F2FD),
    500: Color(0xFF2196F3),
    900: Color(0xFF0D47A1),
  });
  print('equal swatches: ${swatch == same}');

  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final key in swatch.keys)
        SizedBox(width: 30, height: 30, child: ColoredBox(color: swatch[key]!)),
    ],
  );
}
