// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: WidgetsApp, Title, SharedAppData (widgets).
//
// WidgetsApp is the app shell: it puts a Title (the name the platform shows)
// and a SharedAppData store, among others, above what its builder returns. The
// script reads a WidgetsApp's and a Title's configuration in build, then
// mounts a small WidgetsApp whose builder reads a SharedAppData value with its
// initializer and finds the Title above it (output printed there is not
// captured, so a wrong value throws).
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== Title ===');
  final title = Title(
    title: 'corpus',
    color: Color(0xFF2196F3),
    child: SizedBox(),
  );
  print('title: ${title.title}');
  print('color: ${title.color}');

  print('=== WidgetsApp ===');
  print('default shortcuts: ${WidgetsApp.defaultShortcuts.isNotEmpty}');
  print('default actions: ${WidgetsApp.defaultActions.isNotEmpty}');

  print('=== SharedAppData ===');
  print('checked in the WidgetsApp builder');

  return SizedBox(
    width: 200,
    height: 80,
    child: WidgetsApp(
      title: 'inner app',
      color: const Color(0xFF4CAF50),
      builder: (inner, child) => Builder(
        builder: (scoped) {
          final value = SharedAppData.getValue<String, String>(
            scoped,
            'greeting',
            () => 'hello',
          );
          if (value != 'hello') throw StateError('shared value: $value');
          Title? found;
          scoped.visitAncestorElements((element) {
            final widget = element.widget;
            if (widget is Title) {
              found = widget;
              return false;
            }
            return true;
          });
          if (found?.title != 'inner app') {
            throw StateError('Title above: ${found?.title}');
          }
          return SharedAppData(child: Text(value));
        },
      ),
    ),
  );
}
