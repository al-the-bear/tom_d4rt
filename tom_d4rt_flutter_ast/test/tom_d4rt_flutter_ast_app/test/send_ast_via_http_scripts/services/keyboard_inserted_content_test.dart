// ignore_for_file: avoid_print
// D4rt test script: KeyboardInsertedContent (services).
//
// KeyboardInsertedContent is the rich content (an image, a GIF) a soft
// keyboard inserts into a text field: a MIME type, a URI and optional bytes.
// The script builds it directly and from the platform's JSON, and compares.
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== KeyboardInsertedContent ===');
  final bytes = Uint8List.fromList(<int>[137, 80, 78, 71]);
  final content = KeyboardInsertedContent(
    mimeType: 'image/png',
    uri: 'content://keyboard/sticker.png',
    data: bytes,
  );
  print('mimeType: ${content.mimeType}');
  print('uri: ${content.uri}');
  print('hasData: ${content.hasData}');
  print('data length: ${content.data?.length}');
  const bare = KeyboardInsertedContent(
    mimeType: 'image/gif',
    uri: 'content://keyboard/wave.gif',
  );
  print('bare hasData: ${bare.hasData}');
  final fromJson = KeyboardInsertedContent.fromJson(<String, dynamic>{
    'mimeType': 'image/gif',
    'uri': 'content://keyboard/wave.gif',
  });
  print('fromJson == bare: ${fromJson == bare}');
  print('fromJson == content: ${fromJson == content}');

  return Text('inserted ${content.mimeType} (${content.data?.length} bytes)');
}
