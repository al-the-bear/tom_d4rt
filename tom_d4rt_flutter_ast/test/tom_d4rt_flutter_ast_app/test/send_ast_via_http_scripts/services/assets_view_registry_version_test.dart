// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: PlatformViewsRegistry, PlatformAssetBundle,
// CachingAssetBundle, AssetMetadata, AssetManifest, FlutterVersion (services).
//
// The platform views registry hands out view ids; the app's root bundle is a
// PlatformAssetBundle, a CachingAssetBundle that keeps loaded strings; an
// AssetManifest lists the bundle's assets and their variants (AssetMetadata);
// FlutterVersion reports the SDK the app was built with. The script reads
// each in build; the manifest loads asynchronously, so a FutureBuilder checks
// it when it arrives (output printed there is not captured, so a wrong value
// throws).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== PlatformViewsRegistry ===');
  final PlatformViewsRegistry registry = platformViewsRegistry;
  final first = registry.getNextPlatformViewId();
  final second = registry.getNextPlatformViewId();
  print('ids are consecutive: ${second == first + 1}');

  print('=== PlatformAssetBundle ===');
  print(
    'rootBundle is PlatformAssetBundle: '
    '${rootBundle is PlatformAssetBundle}',
  );
  final own = PlatformAssetBundle();
  print('=== CachingAssetBundle ===');
  print(
    'PlatformAssetBundle is CachingAssetBundle: '
    '${own is CachingAssetBundle}',
  );

  print('=== AssetMetadata ===');
  const variant = AssetMetadata(
    key: 'images/2.0x/logo.png',
    targetDevicePixelRatio: 2.0,
    main: false,
  );
  print(
    'variant: ${variant.key} at ${variant.targetDevicePixelRatio}x, '
    'main ${variant.main}',
  );

  print('=== FlutterVersion ===');
  print('version known: ${FlutterVersion.version != null}');
  print('dart version known: ${FlutterVersion.dartVersion != null}');

  print('=== AssetManifest ===');
  print('checked when the manifest loads');

  return FutureBuilder<AssetManifest>(
    future: AssetManifest.loadFromAssetBundle(rootBundle),
    builder: (inner, snapshot) {
      if (snapshot.hasError) {
        throw StateError('manifest failed: ${snapshot.error}');
      }
      final manifest = snapshot.data;
      if (manifest == null) return const Text('loading manifest');
      final assets = manifest.listAssets();
      if (manifest.getAssetVariants('corpus/missing.png') != null) {
        throw StateError('variants for a missing asset');
      }
      return Text('assets: ${assets.length}');
    },
  );
}
