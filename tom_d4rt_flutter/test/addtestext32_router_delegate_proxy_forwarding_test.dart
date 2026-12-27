// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
// The hand-written RouterDelegate proxy in d4rt_runtime_registrations.dart
// (cluster E11) forwarded setNewRoutePath, popRoute, build and the listener
// methods to a script subclass, but not currentConfiguration,
// setInitialRoutePath or setRestoredRoutePath. A script override of those
// was ignored natively: the Router read currentConfiguration as null, so a
// script router never reported its route to the platform, and initial or
// restored routes went to the default setNewRoutePath path only by accident.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tom_d4rt_flutter/tom_d4rt_flutter.dart';

const _delegateScript = r'''
import 'package:flutter/widgets.dart';

class PathDelegate extends RouterDelegate<String> with ChangeNotifier {
  String path = '/home';
  final List<String> calls = <String>[];

  @override
  String get currentConfiguration => path;

  @override
  Future<void> setInitialRoutePath(String configuration) async {
    calls.add('initial');
    path = configuration;
  }

  @override
  Future<void> setRestoredRoutePath(String configuration) async {
    calls.add('restored');
    path = 'restored:$configuration';
  }

  @override
  Future<void> setNewRoutePath(String configuration) async {
    calls.add('new');
    path = configuration;
  }

  @override
  Future<bool> popRoute() async => false;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

RouterDelegate<Object> main() => PathDelegate();
''';

void main() {
  group('addtestext32: the RouterDelegate proxy forwards every override', () {
    test('currentConfiguration reaches native code [2026-12-27]', () {
      final delegate = FlutterD4rt().execute<RouterDelegate<Object>>(
        _delegateScript,
      );
      expect(delegate.currentConfiguration, '/home');
    });

    test('setInitialRoutePath and setRestoredRoutePath run the script '
        'overrides [2026-12-27]', () async {
      final delegate = FlutterD4rt().execute<RouterDelegate<Object>>(
        _delegateScript,
      );
      await delegate.setInitialRoutePath('/start');
      expect(delegate.currentConfiguration, '/start');
      await delegate.setRestoredRoutePath('/saved');
      expect(delegate.currentConfiguration, 'restored:/saved');
    });
  });
}
