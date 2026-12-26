// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ChildSemanticsConfigurationsResultBuilder,
// ChildSemanticsConfigurationsResult, SemanticsLabelBuilder (semantics).
//
// A render object that decides how its children's semantics merge collects
// the decision with a ChildSemanticsConfigurationsResultBuilder and hands back
// the ChildSemanticsConfigurationsResult it builds: which configurations merge
// up into the parent and which form sibling merge groups. A
// SemanticsLabelBuilder joins label parts for one node. The script builds both
// and reads them back; it returns a Semantics widget with a composed label.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ChildSemanticsConfigurationsResultBuilder ===');
  final first = SemanticsConfiguration()..label = 'first';
  final second = SemanticsConfiguration()..label = 'second';
  final third = SemanticsConfiguration()..label = 'third';
  final builder = ChildSemanticsConfigurationsResultBuilder()
    ..markAsMergeUp(first)
    ..markAsSiblingMergeGroup([second, third]);

  print('=== ChildSemanticsConfigurationsResult ===');
  final ChildSemanticsConfigurationsResult result = builder.build();
  print('merge up: ${result.mergeUp.map((c) => c.label).join(',')}');
  print(
    'sibling groups: ${result.siblingMergeGroups.length}, '
    'first group: ${result.siblingMergeGroups.first.map((c) => c.label).join(',')}',
  );

  print('=== SemanticsLabelBuilder ===');
  final label = SemanticsLabelBuilder(separator: ', ')
    ..addPart('Save')
    ..addPart('document');
  print('parts: ${label.length}, empty: ${label.isEmpty}');
  final composed = label.build();
  print('label: $composed');
  print('new builder is empty: ${SemanticsLabelBuilder().isEmpty}');

  return Semantics(
    label: composed,
    child: const SizedBox(width: 80, height: 40, child: Text('save')),
  );
}
