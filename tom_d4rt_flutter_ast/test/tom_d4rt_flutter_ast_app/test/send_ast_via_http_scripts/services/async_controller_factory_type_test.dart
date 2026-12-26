// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: an async function tested against a function type with a
// Future return type (services).
//
// In Dart an async function declared `Future<T> f(...)` has the type
// `Future<T> Function(...)`, so `f is Future<T> Function(...)` is true.
// Cluster GEN-143: the interpreter answers false for an async function whose
// return type is a Future, for bridged and script element types alike; a
// non-async function matches its function type.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class Token {}

Future<DarwinPlatformViewController> darwinController(bool appKit) async {
  final UiKitViewController view = await PlatformViewsService.initUiKitView(
    id: 9,
    viewType: 'corpus/native-view',
    layoutDirection: TextDirection.ltr,
  );
  return view;
}

Future<Token> makeToken(bool ready) async => Token();

Token makeTokenNow(bool ready) => Token();

dynamic build(BuildContext context) {
  print('=== async function types ===');
  print(
    'darwin factory type: '
    '${darwinController is Future<DarwinPlatformViewController> Function(bool)}',
  );
  print(
    'script async factory type: '
    '${makeToken is Future<Token> Function(bool)}',
  );
  print('script sync factory type: ${makeTokenNow is Token Function(bool)}');

  return const SizedBox(width: 40, height: 20, child: Text('types'));
}
