// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoSheetRoute, CupertinoScrollBehavior (cupertino).
//
// CupertinoSheetRoute is the iOS sheet: a page route that slides a card up
// over the page below, which stays visible. CupertinoScrollBehavior is the
// scroll behavior CupertinoApp installs: bouncing physics on every platform.
// The script builds a sheet route and reads what it reports to the navigator,
// asks the scroll behavior for its physics, and returns a list scrolling
// under that behavior.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoSheetRoute ===');
  final route = CupertinoSheetRoute<String>(
    scrollableBuilder: (BuildContext context, ScrollController controller) =>
        ListView(controller: controller, children: const [Text('Sheet')]),
    showDragHandle: true,
  );
  print('opaque: ${route.opaque}, maintainState: ${route.maintainState}');
  print('barrierDismissible: ${route.barrierDismissible}');
  print('transitionDuration: ${route.transitionDuration}');
  print('enableDrag: ${route.enableDrag}, '
      'showDragHandle: ${route.showDragHandle}');

  print('=== CupertinoScrollBehavior ===');
  const behavior = CupertinoScrollBehavior();
  final physics = behavior.getScrollPhysics(context);
  print('physics is BouncingScrollPhysics: '
      '${physics is BouncingScrollPhysics}');

  return SizedBox(
    width: 300,
    height: 200,
    child: ScrollConfiguration(
      behavior: behavior,
      child: ListView(
        children: [for (var i = 0; i < 20; i++) Text('Row $i')],
      ),
    ),
  );
}
