// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ObstructingPreferredSizeWidget (cupertino).
//
// CupertinoPageScaffold takes its navigation bar as an
// ObstructingPreferredSizeWidget: a preferred-size widget that also says
// whether it fully hides the content behind it. An opaque bar does, so the
// content starts below it; a translucent bar does not, so the content runs
// underneath. The script asks an opaque and a translucent
// CupertinoNavigationBar through that interface and returns a page scaffold
// with the opaque one.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== ObstructingPreferredSizeWidget ===');
  const ObstructingPreferredSizeWidget opaque = CupertinoNavigationBar(
    middle: Text('Opaque'),
    backgroundColor: Color(0xFFEEEEEE),
  );
  const ObstructingPreferredSizeWidget translucent = CupertinoNavigationBar(
    middle: Text('Translucent'),
    backgroundColor: Color(0x80EEEEEE),
  );
  print('is PreferredSizeWidget: ${opaque is PreferredSizeWidget}');
  print('preferred height: ${opaque.preferredSize.height}');
  print('opaque fully obstructs: ${opaque.shouldFullyObstruct(context)}');
  print(
    'translucent fully obstructs: '
    '${translucent.shouldFullyObstruct(context)}',
  );

  return SizedBox(
    width: 320,
    height: 240,
    child: CupertinoPageScaffold(
      navigationBar: opaque,
      child: const Center(child: Text('Content')),
    ),
  );
}
