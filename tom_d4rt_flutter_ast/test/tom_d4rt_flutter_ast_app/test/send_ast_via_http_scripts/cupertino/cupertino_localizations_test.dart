// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoLocalizations (cupertino).
//
// CupertinoLocalizations holds the strings and formats the Cupertino widgets
// show (picker labels, alert labels, "Today"). DefaultCupertinoLocalizations is
// its US English implementation. The script reads labels and formatted values
// from it and provides it to a subtree through a Localizations widget.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoLocalizations ===');
  const CupertinoLocalizations l10n = DefaultCupertinoLocalizations();
  print('is CupertinoLocalizations: ${l10n is CupertinoLocalizations}');
  print('datePickerYear(2026): ${l10n.datePickerYear(2026)}');
  print('datePickerMonth(3): ${l10n.datePickerMonth(3)}');
  print('timerPickerHour(2): ${l10n.timerPickerHour(2)}');
  print('todayLabel: ${l10n.todayLabel}');
  print('alertDialogLabel: ${l10n.alertDialogLabel}');
  print(
    'delegate supports en: '
    '${DefaultCupertinoLocalizations.delegate.isSupported(const Locale('en'))}',
  );

  return Localizations(
    locale: const Locale('en'),
    delegates: const <LocalizationsDelegate<dynamic>>[
      DefaultCupertinoLocalizations.delegate,
      DefaultWidgetsLocalizations.delegate,
    ],
    child: Text(l10n.todayLabel),
  );
}
