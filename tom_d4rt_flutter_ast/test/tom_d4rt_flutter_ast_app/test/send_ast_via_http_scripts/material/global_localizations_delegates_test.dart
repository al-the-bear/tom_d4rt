// ignore_for_file: avoid_print
// D4rt test script: GlobalMaterialLocalizations,
// GlobalCupertinoLocalizations (material, cupertino).
//
// GlobalMaterialLocalizations and GlobalCupertinoLocalizations supply the
// Material and Cupertino strings for every supported locale through their
// delegates, the list an app passes to MaterialApp.localizationsDelegates.
// The script asks the delegates which locales they support and returns a
// German Localizations scope built from them. The strings load
// asynchronously, so a nested Builder checks them once loaded, throwing a
// StateError when a value is wrong (prints there are not captured).
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';

Widget germanCheck(BuildContext context) {
  final material = MaterialLocalizations.of(context);
  if (material is! GlobalMaterialLocalizations) {
    throw StateError('material localizations: ${material.runtimeType}');
  }
  if (material.cancelButtonLabel != 'Abbrechen') {
    throw StateError('cancelButtonLabel: ${material.cancelButtonLabel}');
  }
  final cupertino = CupertinoLocalizations.of(context);
  if (cupertino is! GlobalCupertinoLocalizations) {
    throw StateError('cupertino localizations: ${cupertino.runtimeType}');
  }
  if (cupertino.pasteButtonLabel != 'Einsetzen') {
    throw StateError('pasteButtonLabel: ${cupertino.pasteButtonLabel}');
  }
  return const Text('Deutsch');
}

dynamic build(BuildContext context) {
  print('=== GlobalMaterialLocalizations ===');
  const materialDelegate = GlobalMaterialLocalizations.delegate;
  print('delegates: ${GlobalMaterialLocalizations.delegates.length}');
  print(
    'supports de: ${materialDelegate.isSupported(const Locale('de'))}, '
    'supports xx: ${materialDelegate.isSupported(const Locale('xx'))}',
  );

  print('=== GlobalCupertinoLocalizations ===');
  const cupertinoDelegate = GlobalCupertinoLocalizations.delegate;
  print('delegates: ${GlobalCupertinoLocalizations.delegates.length}');
  print('supports fr: ${cupertinoDelegate.isSupported(const Locale('fr'))}');

  return Localizations(
    locale: const Locale('de'),
    delegates: GlobalMaterialLocalizations.delegates,
    child: const Builder(builder: germanCheck),
  );
}
