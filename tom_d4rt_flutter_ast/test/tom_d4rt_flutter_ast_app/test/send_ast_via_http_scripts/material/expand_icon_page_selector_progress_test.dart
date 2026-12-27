// ignore_for_file: avoid_print
// D4rt test script: ExpandIcon, TabPageSelector, ProgressIndicator,
// RestorableTimeOfDay (material).
//
// ExpandIcon is the rotating chevron of expansion panels; TabPageSelector
// draws one dot per tab of a TabController; ProgressIndicator is the base of
// the linear and circular indicators; RestorableTimeOfDay keeps a TimeOfDay
// across state restoration as a list of primitives. The script reads each
// one's values, restores a time of day from primitives, and returns the
// widgets in a column under a DefaultTabController.
import 'package:material_ui/material_ui.dart';

dynamic build(BuildContext context) {
  print('=== ExpandIcon ===');
  final expand = ExpandIcon(
    isExpanded: true,
    size: 32,
    onPressed: (bool isExpanded) {},
  );
  print('isExpanded: ${expand.isExpanded}, size: ${expand.size}');
  print('padding: ${expand.padding}');

  print('=== TabPageSelector ===');
  const selector = TabPageSelector(
    indicatorSize: 10,
    borderStyle: BorderStyle.none,
  );
  print(
    'indicatorSize: ${selector.indicatorSize}, '
    'borderStyle: ${selector.borderStyle}',
  );

  print('=== ProgressIndicator ===');
  const ProgressIndicator progress = LinearProgressIndicator(
    value: 0.4,
    semanticsLabel: 'Upload',
  );
  print('value: ${progress.value}, semanticsLabel: ${progress.semanticsLabel}');

  print('=== RestorableTimeOfDay ===');
  final restorable = RestorableTimeOfDay(const TimeOfDay(hour: 7, minute: 15));
  final initial = restorable.createDefaultValue();
  print('default: ${initial.hour}:${initial.minute}');
  final restored = restorable.fromPrimitives(<Object?>[45, 18]);
  print('from [45, 18]: ${restored.hour}:${restored.minute}');

  return DefaultTabController(
    length: 3,
    child: SizedBox(
      width: 300,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [expand, selector, progress],
      ),
    ),
  );
}
