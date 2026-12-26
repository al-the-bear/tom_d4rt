// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SystemChrome, SystemNavigator, SystemSound (services).
//
// These classes send requests to the platform: system UI styling, navigation
// history and system sounds. The script reads SystemChrome's latest style,
// asks it to restore the system overlays, plays a click and reports a route to
// the platform's history; the style it wants goes through an AnnotatedRegion,
// so no global style outlives the script. It never pops the route (that closes
// the app) and swallows the error a platform without the handler returns.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

void quiet(Future<void> request, List<String> log, String name) {
  request.then(
    (_) {
      log.add('$name done');
    },
    onError: (Object error) {
      log.add('$name unsupported');
    },
  );
}

dynamic build(BuildContext context) {
  print('=== SystemChrome ===');
  final latest = SystemChrome.latestStyle;
  print(
    'latestStyle readable: ${latest == null || latest is SystemUiOverlayStyle}',
  );
  final Future<void> restored = SystemChrome.restoreSystemUIOverlays();
  print(
    'restoreSystemUIOverlays returns a Future: ${restored is Future<void>}',
  );
  const style = SystemUiOverlayStyle(
    statusBarColor: Color(0xFF204060),
    statusBarBrightness: Brightness.dark,
  );

  final log = <String>[];
  quiet(restored, log, 'restore');
  print('=== SystemSound ===');
  final Future<void> click = SystemSound.play(SystemSoundType.click);
  print('play returns a Future: ${click is Future<void>}');
  quiet(click, log, 'click');

  print('=== SystemNavigator ===');
  final Future<void> reported = SystemNavigator.routeInformationUpdated(
    uri: Uri.parse('/corpus/system'),
  );
  print(
    'routeInformationUpdated returns a Future: '
    '${reported is Future<void>}',
  );
  quiet(reported, log, 'route');

  return AnnotatedRegion<SystemUiOverlayStyle>(
    value: style,
    child: const Text('system services requested'),
  );
}
