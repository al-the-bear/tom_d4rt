// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: PlatformViewsService.initAndroidView without
// creationParams (services).
//
// `creationParams` is an optional `dynamic` named parameter without a default,
// so a caller may leave it out. Cluster GEN-142: the generated bridge reads a
// `dynamic` parameter without `?` as non-nullable and requires it, so leaving
// it out (or passing null) fails before the controller is built.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== initAndroidView without creationParams ===');
  final controller = PlatformViewsService.initAndroidView(
    id: 11,
    viewType: 'corpus/native-view',
    layoutDirection: TextDirection.ltr,
  );
  print('viewId: ${controller.viewId}');
  print('created: ${controller.isCreated}');
  print('is texture controller: ${controller is TextureAndroidViewController}');

  return const SizedBox(width: 40, height: 20, child: Text('no native view'));
}
