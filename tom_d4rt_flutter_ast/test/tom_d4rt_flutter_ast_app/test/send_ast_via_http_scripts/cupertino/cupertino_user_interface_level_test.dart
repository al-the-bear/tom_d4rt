// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CupertinoUserInterfaceLevel, CupertinoUserInterfaceLevelData
// (cupertino).
//
// CupertinoUserInterfaceLevel tells a subtree whether it is at the base level
// or elevated (a sheet, a popover), which changes how dynamic colors resolve;
// CupertinoUserInterfaceLevelData is the enum of the two levels. The script
// reads the enum, wraps a subtree in an elevated level, and checks in a nested
// Builder that the level is read back. Output printed there is not captured,
// so a wrong answer throws, which the run reports.
import 'package:cupertino_ui/cupertino_ui.dart';

dynamic build(BuildContext context) {
  print('=== CupertinoUserInterfaceLevelData ===');
  print('values: ${CupertinoUserInterfaceLevelData.values}');
  print('elevated name: ${CupertinoUserInterfaceLevelData.elevated.name}');
  print('base index: ${CupertinoUserInterfaceLevelData.base.index}');

  print('=== CupertinoUserInterfaceLevel ===');
  // The constructor takes `data` through a private named initializing formal
  // (`required this._data`, Dart 3.14), so there is no public getter; the
  // level is compared through updateShouldNotify.
  const elevated = CupertinoUserInterfaceLevel(
    data: CupertinoUserInterfaceLevelData.elevated,
    child: SizedBox.shrink(),
  );
  const base = CupertinoUserInterfaceLevel(
    data: CupertinoUserInterfaceLevelData.base,
    child: SizedBox.shrink(),
  );
  const elevatedAgain = CupertinoUserInterfaceLevel(
    data: CupertinoUserInterfaceLevelData.elevated,
    child: SizedBox.shrink(),
  );
  print('notifies base -> elevated: ${elevated.updateShouldNotify(base)}');
  print(
    'notifies elevated -> elevated: '
    '${elevated.updateShouldNotify(elevatedAgain)}',
  );
  print('is InheritedWidget: ${elevated is InheritedWidget}');

  return CupertinoUserInterfaceLevel(
    data: CupertinoUserInterfaceLevelData.elevated,
    child: Builder(
      builder: (inner) {
        final read = CupertinoUserInterfaceLevel.maybeOf(inner);
        if (read != CupertinoUserInterfaceLevelData.elevated) {
          throw StateError('interface level read back: $read');
        }
        return const Text('elevated');
      },
    ),
  );
}
