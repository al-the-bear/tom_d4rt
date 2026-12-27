// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
// cbtimer1 — a bridged void callback leaves no timer pending.
//
// With `yieldVoidCallbacks` on, the generator wraps every void bridged
// callback in an `async` closure. It ended with
// `await Future.delayed(const Duration(milliseconds: 1))`, so a callback the
// framework fired while a widget test pumped (a `FocusNode` listener from
// `ChangeNotifier.notifyListeners`, `Dismissible`'s `onResize`) left a 1 ms
// timer behind, and flutter_test failed the test with "A Timer is still
// pending even after the widget tree was disposed". The wrapper now ends with
// a microtask (`voidCallbackYieldStatement` of tom_d4rt_generator).
//
// CBT1-1 pumps a script whose `FocusNode` listener runs through the generated
// `FocusNode.addListener` bridge: flutter_test's own invariant fails it while a
// wrapper still schedules a timer. CBT1-2 holds every committed bridge to the
// microtask form.

import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstBundler;
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

const _script = r'''
import 'package:flutter/widgets.dart';

class _Probe extends StatefulWidget {
  const _Probe();
  @override
  State<_Probe> createState() => _ProbeState();
}

class _ProbeState extends State<_Probe> {
  final FocusNode node = FocusNode();
  String log = '';

  @override
  void initState() {
    super.initState();
    node.addListener(() {
      if (mounted) setState(() => log = '${log}focus=${node.hasFocus};');
    });
  }

  @override
  void dispose() {
    node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Focus(focusNode: node, autofocus: true, child: Text('log $log')),
  );
}

Object? main() => const _Probe();
''';

Future<Widget> _run() async {
  final d4rt = FlutterD4rt();
  final bundle = await AstBundler(
    bridgedLibraries: d4rt.interpreter.bridgedLibraryUris,
  ).createFromSource(_script);
  return await d4rt.executeAsync<Widget>(bundle);
}

/// The yield the generator used to append, which schedules a timer.
const _timerYield = 'Future.delayed(const Duration(milliseconds: 1))';

void main() {
  group('cbtimer1: bridged void callbacks leave no timer pending', () {
    testWidgets(
      'CBT1-1: a FocusNode listener fired through the bridge leaves no timer '
      'after the tree is disposed [2026-12-25]',
      (tester) async {
        final widget = await tester.runAsync(_run);
        await tester.pumpWidget(widget!);
        await tester.pump();
        expect(
          find.text('log focus=true;'),
          findsOneWidget,
          reason: 'the listener ran through the bridge',
        );
        await tester.pumpWidget(const SizedBox());
        // No pump advances fake time from here: a timer a wrapper scheduled
        // is still pending, and flutter_test's post-test invariant fails.
      },
    );

    test('CBT1-2: no committed bridge appends a timer to a void callback '
        '[2026-12-25]', () {
      final offenders = <String>[];
      for (final file in Directory('lib/src/bridges').listSync()) {
        if (file is! File || !file.path.endsWith('.b.dart')) continue;
        final count = _timerYield.allMatches(file.readAsStringSync()).length;
        if (count > 0) offenders.add('${file.path}: $count');
      }
      offenders.sort();
      expect(
        offenders,
        isEmpty,
        reason:
            'void callback wrappers scheduling a 1 ms timer (${offenders.length} '
            'files): regenerate with tom_d4rt_generator >= 1.85.0\n'
            '${offenders.join('\n')}',
      );
    });
  });
}
