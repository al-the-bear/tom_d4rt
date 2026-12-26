// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: TextureAndroidViewController, SurfaceAndroidViewController,
// ExpensiveAndroidViewController, HybridAndroidViewController,
// DarwinPlatformViewController, UiKitViewController, AppKitViewController
// (services).
//
// PlatformViewsService hands out the controller of a platform view. The
// Android ones are plain objects until `create()` asks the platform for the
// native view, so the script builds one of each kind and reads what it
// records and computes; it never creates or disposes the native view. The
// Darwin controllers (UiKitViewController on iOS, AppKitViewController on
// macOS, both DarwinPlatformViewController) are handed out only after
// `initUiKitView` / `initAppKitView` has created the native view on the
// platform, which a test run does not have, so the script names them in type
// positions and checks the Android controllers against them.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

Future<DarwinPlatformViewController> darwinController(bool appKit) async {
  if (appKit) {
    final AppKitViewController view = await PlatformViewsService.initAppKitView(
      id: 9,
      viewType: 'corpus/native-view',
      layoutDirection: TextDirection.ltr,
    );
    return view;
  }
  final UiKitViewController view = await PlatformViewsService.initUiKitView(
    id: 9,
    viewType: 'corpus/native-view',
    layoutDirection: TextDirection.ltr,
  );
  return view;
}

// Passed explicitly with its codec: an omitted creationParams is refused by
// the generated bridge (GEN-142,
// services/android_view_default_creation_params_test.dart).
const creationParams = <String, Object?>{'source': 'corpus'};

dynamic build(BuildContext context) {
  print('=== TextureAndroidViewController ===');
  final texture = PlatformViewsService.initAndroidView(
    id: 1,
    viewType: 'corpus/native-view',
    layoutDirection: TextDirection.ltr,
    creationParams: creationParams,
    creationParamsCodec: const StandardMessageCodec(),
  );
  print(
    'initAndroidView gives a texture controller: '
    '${texture is TextureAndroidViewController}',
  );
  print('texture viewId: ${texture.viewId}, created: ${texture.isCreated}');
  print(
    'texture requiresViewComposition: '
    '${texture.requiresViewComposition}',
  );

  print('=== SurfaceAndroidViewController ===');
  final SurfaceAndroidViewController surface =
      PlatformViewsService.initSurfaceAndroidView(
        id: 2,
        viewType: 'corpus/native-view',
        layoutDirection: TextDirection.rtl,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
      );
  print(
    'surface viewId: ${surface.viewId}, '
    'is texture: ${surface is TextureAndroidViewController}',
  );

  print('=== ExpensiveAndroidViewController ===');
  final ExpensiveAndroidViewController expensive =
      PlatformViewsService.initExpensiveAndroidView(
        id: 3,
        viewType: 'corpus/native-view',
        layoutDirection: TextDirection.ltr,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
      );
  print(
    'expensive requiresViewComposition: '
    '${expensive.requiresViewComposition}',
  );

  print('=== HybridAndroidViewController ===');
  final HybridAndroidViewController hybrid =
      PlatformViewsService.initHybridAndroidView(
        id: 4,
        viewType: 'corpus/native-view',
        layoutDirection: TextDirection.ltr,
        creationParams: creationParams,
        creationParamsCodec: const StandardMessageCodec(),
      );
  print(
    'hybrid viewId: ${hybrid.viewId}, '
    'requiresViewComposition: ${hybrid.requiresViewComposition}',
  );

  print('=== DarwinPlatformViewController ===');
  print(
    'texture is DarwinPlatformViewController: '
    '${texture is DarwinPlatformViewController}',
  );
  print('=== UiKitViewController ===');
  print('hybrid is UiKitViewController: ${hybrid is UiKitViewController}');
  print('=== AppKitViewController ===');
  print('surface is AppKitViewController: ${surface is AppKitViewController}');
  // A function-type test on the async factory reads false in the
  // interpreter (GEN-143, services/async_controller_factory_type_test.dart).
  print('darwin factory is a Function: ${darwinController is Function}');

  return const SizedBox(width: 40, height: 20, child: Text('no native view'));
}
