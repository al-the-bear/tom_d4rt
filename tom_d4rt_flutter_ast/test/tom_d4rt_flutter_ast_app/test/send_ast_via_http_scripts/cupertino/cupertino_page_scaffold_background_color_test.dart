// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoPageScaffoldBackgroundColor (cupertino).
//
// CupertinoPageScaffoldBackgroundColor is the inherited widget through which
// a CupertinoPageScaffold tells its descendants its background color. The
// script builds it with two colors, compares them through updateShouldNotify,
// and checks in a nested Builder that maybeOf reads the color back. Output
// printed there is not captured, so a wrong answer throws, which the run
// reports.
import 'package:cupertino_ui/cupertino_ui.dart';

const _sky = Color(0xFF87CEEB);
const _sand = Color(0xFFF4E1C1);

dynamic build(BuildContext context) {
  print('=== CupertinoPageScaffoldBackgroundColor ===');
  const sky = CupertinoPageScaffoldBackgroundColor(
    color: _sky,
    child: SizedBox.shrink(),
  );
  const sand = CupertinoPageScaffoldBackgroundColor(
    color: _sand,
    child: SizedBox.shrink(),
  );
  print('sky color: ${sky.color.toARGB32().toRadixString(16)}');
  print('notifies sky -> sand: ${sand.updateShouldNotify(sky)}');
  print('notifies sky -> sky: ${sky.updateShouldNotify(sky)}');
  print('is InheritedWidget: ${sky is InheritedWidget}');

  return CupertinoPageScaffoldBackgroundColor(
    color: _sand,
    child: Builder(
      builder: (inner) {
        final read = CupertinoPageScaffoldBackgroundColor.maybeOf(inner);
        if (read != _sand) {
          throw StateError('background color read back: $read');
        }
        return ColoredBox(color: read!, child: const Text('sand'));
      },
    ),
  );
}
