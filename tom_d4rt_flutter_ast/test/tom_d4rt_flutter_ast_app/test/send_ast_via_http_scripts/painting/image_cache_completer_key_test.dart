// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ImageCache, ImageCacheStatus, ImageStreamCompleter,
// ResizeImageKey (painting).
//
// The image cache keys loading images by their provider key and reports, per
// key, an ImageCacheStatus (pending, live, kept alive). The script puts the
// ImageStreamCompleter of an image still decoding into a fresh cache, so the
// entry is pending, and reads the cache's sizes and the key's status before
// and after. A ResizeImage over a MemoryImage resolves its ResizeImageKey
// synchronously; the script compares two such keys.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

const onePixelPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNkYAAAAAYAAjCB0C8AAAAASUVORK5CYII=';

dynamic build(BuildContext context) {
  print('=== ImageCache ===');
  final cache = ImageCache()
    ..maximumSize = 10
    ..maximumSizeBytes = 1 << 20;
  print(
    'limits: ${cache.maximumSize} entries, ${cache.maximumSizeBytes} bytes',
  );

  print('=== ImageCacheStatus ===');
  final ImageCacheStatus before = cache.statusForKey('corpus-key');
  print('before: untracked ${before.untracked}, pending ${before.pending}');

  print('=== ImageStreamCompleter ===');
  // A script `Completer<ImageInfo>().future` reaches native code as
  // Future<dynamic> (type arguments do not cross, open issue A.2), so the
  // completer comes from resolving a MemoryImage of a 1x1 PNG.
  final stream = MemoryImage(base64Decode(onePixelPng))
      .resolve(ImageConfiguration.empty);
  final ImageStreamCompleter completer = stream.completer!;
  final listener = ImageStreamListener(
    (ImageInfo image, bool sync) {},
    onError: (Object error, StackTrace? stack) {},
  );
  completer.addListener(listener);
  print('completer has listeners: ${completer.hasListeners}');
  final cached = cache.putIfAbsent('corpus-key', () => completer);
  print('cache returns the completer: ${identical(cached, completer)}');
  final after = cache.statusForKey('corpus-key');
  print('after: pending ${after.pending}, tracked ${after.tracked}');
  print('pending count: ${cache.pendingImageCount}');
  completer.removeListener(listener);
  cache.clear();

  print('=== ResizeImageKey ===');
  final bytes = Uint8List(4);
  final provider = ResizeImage(MemoryImage(bytes), width: 32, height: 16);
  ResizeImageKey? first;
  ResizeImageKey? second;
  provider.obtainKey(ImageConfiguration.empty).then((key) => first = key);
  provider.obtainKey(ImageConfiguration.empty).then((key) => second = key);
  print('keys resolved synchronously: ${first != null && second != null}');
  print(
    'keys equal: ${first == second}, hash equal: '
    '${first.hashCode == second.hashCode}',
  );

  return const SizedBox(width: 80, height: 40, child: Text('image cache'));
}
