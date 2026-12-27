// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: AppBarThemeData, ButtonStyleButton (material).
//
// AppBarThemeData holds the app bar values a ThemeData carries; an app bar
// reads it through AppBarTheme.of. ButtonStyleButton is the base of the
// Material buttons (ElevatedButton, TextButton, ...): it merges the button's
// own style with its theme's and its defaults, and offers static helpers for
// building styles. The script fills a theme with app bar data, reads it back
// through ThemeData, reads an ElevatedButton through the ButtonStyleButton
// type (enabled, its style), calls the static helpers, and returns an app bar and
// the button under that theme.
import 'package:material_ui/material_ui.dart';

dynamic build(BuildContext context) {
  print('=== AppBarThemeData ===');
  const appBarData = AppBarThemeData(
    backgroundColor: Color(0xFF3366CC),
    elevation: 3,
    centerTitle: true,
    toolbarHeight: 64,
    titleSpacing: 12,
  );
  final theme = ThemeData(appBarTheme: appBarData);
  final AppBarThemeData read = theme.appBarTheme;
  print('toolbarHeight: ${read.toolbarHeight}, elevation: ${read.elevation}');
  print('centerTitle: ${read.centerTitle}, titleSpacing: ${read.titleSpacing}');
  print(
    'backgroundColor kept: '
    '${read.backgroundColor == const Color(0xFF3366CC)}',
  );

  print('=== ButtonStyleButton ===');
  final ButtonStyleButton button = ElevatedButton(
    onPressed: () {},
    style: ElevatedButton.styleFrom(minimumSize: const Size(120, 44)),
    child: const Text('Save'),
  );
  print('enabled: ${button.enabled}');
  print(
    'style minimumSize: '
    '${button.style?.minimumSize?.resolve(<WidgetState>{})}',
  );
  final colors = ButtonStyleButton.defaultColor(
    const Color(0xFF000000),
    const Color(0xFF888888),
  );
  print(
    'defaultColor disabled: '
    '${colors?.resolve(<WidgetState>{WidgetState.disabled}) == const Color(0xFF888888)}',
  );
  final elevation = ButtonStyleButton.allOrNull<double>(4);
  print('allOrNull(4): ${elevation?.resolve(<WidgetState>{})}');
  print(
    'allOrNull(null) is null: '
    '${ButtonStyleButton.allOrNull<double>(null) == null}',
  );
  final padding = ButtonStyleButton.scaledPadding(
    const EdgeInsets.all(8),
    const EdgeInsets.all(4),
    const EdgeInsets.all(2),
    1,
  );
  print('scaledPadding at 1x: $padding');

  return Theme(
    data: theme,
    child: SizedBox(
      width: 320,
      height: 160,
      child: Column(
        children: [
          AppBar(title: const Text('Themed')),
          button,
        ],
      ),
    ),
  );
}
