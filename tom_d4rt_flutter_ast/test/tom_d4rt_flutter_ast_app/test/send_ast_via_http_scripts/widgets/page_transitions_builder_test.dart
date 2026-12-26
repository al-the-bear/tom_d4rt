// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: PageTransitionsBuilder (widgets).
//
// A PageTransitionsBuilder supplies the transition a page route plays when
// it is pushed and popped; the widgets library has the fade-upwards and
// open-upwards ones. The script reads their durations and lets one build the
// transition of a PageRouteBuilder around a child, which it returns.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== PageTransitionsBuilder ===');
  const builders = <String, PageTransitionsBuilder>{
    'fadeUpwards': FadeUpwardsPageTransitionsBuilder(),
    'openUpwards': OpenUpwardsPageTransitionsBuilder(),
  };
  for (final entry in builders.entries) {
    print(
      '${entry.key}: ${entry.value.transitionDuration.inMilliseconds} ms '
      '/ ${entry.value.reverseTransitionDuration.inMilliseconds} ms',
    );
  }
  print(
    'all PageTransitionsBuilder: '
    '${builders.values.every((b) => b is PageTransitionsBuilder)}',
  );

  final route = PageRouteBuilder<void>(
    pageBuilder: (context, animation, secondaryAnimation) => const Text('page'),
  );
  final transition = builders['fadeUpwards']!.buildTransitions<void>(
    route,
    context,
    const AlwaysStoppedAnimation<double>(1.0),
    const AlwaysStoppedAnimation<double>(0.0),
    const Text('transition child'),
  );
  print('transition is Widget: ${transition is Widget}');
  return SizedBox(width: 200, height: 60, child: transition);
}
