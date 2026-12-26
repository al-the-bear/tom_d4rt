// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RouteInformationProvider (widgets).
//
// A RouteInformationProvider feeds a Router the route the platform asks for
// and records the route the Router reports back; PlatformRouteInformationProvider
// is the platform-backed one. The script creates one with an initial route,
// reads its value, reports a new route, and reads the value again.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== RouteInformationProvider ===');
  final RouteInformationProvider provider = PlatformRouteInformationProvider(
    initialRouteInformation: RouteInformation(uri: Uri.parse('/inbox?id=3')),
  );
  print(
    'is RouteInformationProvider: '
    '${provider is RouteInformationProvider}',
  );
  print('initial path: ${provider.value.uri.path}');
  print('initial query id: ${provider.value.uri.queryParameters['id']}');
  provider.routerReportsNewRouteInformation(
    RouteInformation(uri: Uri.parse('/inbox/settings')),
    type: RouteInformationReportingType.navigate,
  );
  print('reported path: ${provider.value.uri.path}');
  final path = provider.value.uri.path;
  (provider as PlatformRouteInformationProvider).dispose();
  return Text('route: $path');
}
