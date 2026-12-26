// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoIconThemeData (cupertino).
//
// CupertinoIconThemeData is the icon theme of the Cupertino library: an
// IconThemeData whose color may be a CupertinoDynamicColor resolved against
// the context. The script builds one, copies it, compares, and themes an icon
// with it.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoIconThemeData ===');
  const theme = CupertinoIconThemeData(
    color: Color(0xFF007AFF),
    size: 28,
    opacity: 0.8,
  );
  print('size: ${theme.size}');
  print('opacity: ${theme.opacity}');
  print('color: ${theme.color!.toARGB32().toRadixString(16)}');
  print('is IconThemeData: ${theme is IconThemeData}');
  final larger = theme.copyWith(size: 36);
  print('copyWith size: ${larger.size}');
  print('copyWith keeps opacity: ${larger.opacity}');
  print(
    'copyWith is CupertinoIconThemeData: '
    '${larger is CupertinoIconThemeData}',
  );
  print('equal to itself copied: ${theme == theme.copyWith()}');

  return IconTheme(data: theme, child: const Icon(CupertinoIcons.heart_fill));
}
