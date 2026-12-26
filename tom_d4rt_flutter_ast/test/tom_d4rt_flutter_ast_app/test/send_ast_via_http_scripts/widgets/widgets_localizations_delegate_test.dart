// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: DefaultWidgetsLocalizations, LocalizationsDelegate
// (widgets).
//
// A LocalizationsDelegate loads the localized resources of one type for a
// locale; DefaultWidgetsLocalizations.delegate loads the widgets library's
// default (US English) WidgetsLocalizations. The script asks the delegate what
// it supports, loads it, and provides it through a Localizations widget.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== LocalizationsDelegate ===');
  final LocalizationsDelegate<WidgetsLocalizations> delegate =
      DefaultWidgetsLocalizations.delegate;
  print('type: ${delegate.type}');
  print('supports en: ${delegate.isSupported(const Locale('en'))}');
  print('supports de: ${delegate.isSupported(const Locale('de'))}');
  print('shouldReload: ${delegate.shouldReload(delegate)}');

  print('=== DefaultWidgetsLocalizations ===');
  const localizations = DefaultWidgetsLocalizations();
  print('textDirection: ${localizations.textDirection}');
  print('reorderItemUp: ${localizations.reorderItemUp}');
  print('is WidgetsLocalizations: ${localizations is WidgetsLocalizations}');

  return Localizations(
    locale: const Locale('en'),
    delegates: <LocalizationsDelegate<dynamic>>[delegate],
    child: const Text('localized'),
  );
}
