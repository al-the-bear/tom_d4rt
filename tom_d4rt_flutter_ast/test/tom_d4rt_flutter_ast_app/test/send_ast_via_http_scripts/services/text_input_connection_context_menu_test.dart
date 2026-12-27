// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: TextInputConnection, SystemContextMenuController
// (services).
//
// A TextInputConnection is what TextInput.attach hands a TextInputClient: the
// open channel to the platform keyboard. It exists only while a text field
// holds the platform keyboard, so the script names it in a parameter type and
// reads what can be read without one (no connection is attached).
// SystemContextMenuController shows the iOS system context menu; creating one
// registers it as the binding's context-menu client. The script creates one,
// reads its diagnostics, disposes it and clears the binding's client again,
// so no global state outlives the script.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

bool connected(TextInputConnection? connection) =>
    connection?.attached ?? false;

dynamic build(BuildContext context) {
  print('=== TextInputConnection ===');
  print('no connection is attached: ${!connected(null)}');

  print('=== SystemContextMenuController ===');
  var hidden = 0;
  final controller = SystemContextMenuController(onSystemHide: () => hidden++);
  print(
    'is a SystemContextMenuClient: ${controller is SystemContextMenuClient}',
  );
  for (final property in controller.toDiagnosticsNode().getProperties()) {
    print('property ${property.name}: ${property.value}');
  }
  print(
    'onSystemHide set: ${controller.onSystemHide != null}, hidden: $hidden',
  );
  controller.dispose();
  // Creating the controller made it the binding's context-menu client, and a
  // controller never shown does not clear itself on dispose. The binding has
  // only a setter, and the corpus app shows no system menu, so no other client
  // was registered: clear it so nothing outlives the script.
  ServicesBinding.systemContextMenuClient = null;

  return const SizedBox(width: 120, height: 20, child: Text('no keyboard'));
}
