// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: BindingBase (foundation), ServicesBinding (services).
//
// BindingBase is the base of every binding; ServicesBinding adds the platform
// channels, the keyboard and the restoration manager. The script reaches the
// running bindings through `.instance` and reads their state, changing none.
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== BindingBase ===');
  final BindingBase base = WidgetsBinding.instance;
  print('widgets binding is BindingBase: ${base is BindingBase}');
  print('is ServicesBinding: ${base is ServicesBinding}');
  print('locked: ${base.locked}');
  print(
    'platformDispatcher is PlatformDispatcher: '
    '${base.platformDispatcher is PlatformDispatcher}',
  );

  print('=== ServicesBinding ===');
  final services = ServicesBinding.instance;
  print('same instance: ${identical(services, base)}');
  print(
    'keyboard is HardwareKeyboard: '
    '${services.keyboard is HardwareKeyboard}',
  );
  print(
    'messenger is BinaryMessenger: '
    '${services.defaultBinaryMessenger is BinaryMessenger}',
  );
  print(
    'restorationManager is RestorationManager: '
    '${services.restorationManager is RestorationManager}',
  );

  return Text('bindings: ${base is ServicesBinding}');
}
