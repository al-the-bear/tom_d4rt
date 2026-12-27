// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RouterConfig, OverlayState (widgets).
//
// RouterConfig bundles what a Router needs (its delegate and, optionally, a
// route information provider and parser); Router.withConfig builds from it.
// OverlayState is the state of an Overlay, which entries are inserted into.
// The script builds a RouterConfig around a script RouterDelegate and reads it
// back, and returns a Router from that config whose page holds an Overlay. An
// overlay entry checks the OverlayState it finds, throwing a StateError when
// it is wrong (prints there are not captured).
import 'package:flutter/widgets.dart';

class PathDelegate extends RouterDelegate<String> with ChangeNotifier {
  String path = '/home';

  @override
  String get currentConfiguration => path;

  @override
  Future<void> setNewRoutePath(String configuration) async {
    path = configuration;
  }

  @override
  Future<bool> popRoute() async => false;

  @override
  Widget build(BuildContext context) => Overlay(
    initialEntries: [
      OverlayEntry(builder: (BuildContext context) => overlayCheck(context)),
    ],
  );
}

Widget overlayCheck(BuildContext context) {
  final Object state = Overlay.of(context);
  if (state is! OverlayState) {
    throw StateError('Overlay.of gave ${state.runtimeType}');
  }
  if (!state.mounted) throw StateError('OverlayState is not mounted');
  return const Center(child: Text('Overlay page'));
}

dynamic build(BuildContext context) {
  print('=== RouterConfig ===');
  final delegate = PathDelegate();
  // No type argument on RouterConfig: type arguments do not reach native code
  // (interpreter_unfixable.md, E3), so the proxy for a script delegate is not
  // a RouterDelegate<String> and an explicit RouterConfig<String> refuses it.
  final config = RouterConfig(routerDelegate: delegate);
  print('delegate kept: ${identical(config.routerDelegate, delegate)}');
  print(
    'provider: ${config.routeInformationProvider}, '
    'parser: ${config.routeInformationParser}',
  );
  print('current configuration: ${config.routerDelegate.currentConfiguration}');

  print('=== OverlayState ===');
  return SizedBox(
    width: 240,
    height: 120,
    child: Router.withConfig(config: config),
  );
}
