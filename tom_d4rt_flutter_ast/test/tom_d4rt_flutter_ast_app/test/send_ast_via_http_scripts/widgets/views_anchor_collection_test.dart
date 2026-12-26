// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RawView, ViewCollection, ViewAnchor (widgets).
//
// A RawView renders its subtree into a FlutterView, a ViewCollection groups
// views at the top of the tree, and a ViewAnchor attaches a view to a place in
// the tree. The app already renders into its one FlutterView, and a second
// view needs a platform window, so the script builds a RawView and a
// ViewCollection for the app's view without mounting them and reads them back,
// finds the app's own RawView above its context, and mounts a ViewAnchor that
// anchors no view and shows its child.
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== RawView ===');
  final view = View.of(context);
  final raw = RawView(view: view, child: const SizedBox());
  print('raw view keeps the view: ${identical(raw.view, view)}');
  var rawAbove = false;
  context.visitAncestorElements((element) {
    if (element.widget is RawView) {
      rawAbove = true;
      return false;
    }
    return true;
  });
  print('the app renders through a RawView: $rawAbove');

  print('=== ViewCollection ===');
  final collection = ViewCollection(views: [raw]);
  print('collection views: ${collection.views.length}');
  print(
    'collection holds the RawView: '
    '${identical(collection.views.single, raw)}',
  );

  print('=== ViewAnchor ===');
  const anchor = ViewAnchor(child: Text('anchored'));
  print('anchor view: ${anchor.view}');
  print('anchor child is Text: ${anchor.child is Text}');

  return anchor;
}
