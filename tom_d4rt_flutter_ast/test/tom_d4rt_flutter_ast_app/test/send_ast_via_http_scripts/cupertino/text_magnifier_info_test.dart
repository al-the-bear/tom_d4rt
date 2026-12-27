// ignore_for_file: avoid_print
// D4rt test script: CupertinoTextMagnifier (cupertino).
//
// CupertinoTextMagnifier is the loupe iOS shows above a text field while the
// caret is dragged. It positions itself from a MagnifierInfo notifier (the
// gesture position, the caret and the field's bounds) and is shown and hidden
// through a MagnifierController. The script builds one with its own
// thresholds, reads them back, and mounts it in a Stack, where its animated
// position places it.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoTextMagnifier ===');
  final info = ValueNotifier<MagnifierInfo>(
    const MagnifierInfo(
      globalGesturePosition: Offset(100, 100),
      caretRect: Rect.fromLTWH(98, 90, 2, 20),
      fieldBounds: Rect.fromLTWH(0, 80, 300, 40),
      currentLineBoundaries: Rect.fromLTWH(0, 90, 300, 20),
    ),
  );
  final magnifier = CupertinoTextMagnifier(
    controller: MagnifierController(),
    magnifierInfo: info,
    dragResistance: 6,
    hideBelowThreshold: 40,
    horizontalScreenEdgePadding: 8,
  );
  print('dragResistance: ${magnifier.dragResistance}');
  print('hideBelowThreshold: ${magnifier.hideBelowThreshold}');
  print('horizontalScreenEdgePadding: '
      '${magnifier.horizontalScreenEdgePadding}');
  print('caret height: ${magnifier.magnifierInfo.value.caretRect.height}');

  return SizedBox(
    width: 300,
    height: 200,
    child: Stack(children: [magnifier]),
  );
}
