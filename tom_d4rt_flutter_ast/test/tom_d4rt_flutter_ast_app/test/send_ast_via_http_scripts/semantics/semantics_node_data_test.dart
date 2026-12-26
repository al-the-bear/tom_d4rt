// ignore_for_file: avoid_print
// D4rt test script: SemanticsNode, SemanticsData (semantics).
//
// A SemanticsNode is one node of the semantics tree assistive technologies
// read; getSemanticsData() snapshots what it would report. The script builds a
// detached parent and child, configures them with SemanticsConfiguration, and
// reads labels, geometry and the child list back from the nodes and their data.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SemanticsNode ===');
  final child = SemanticsNode()..rect = const Rect.fromLTWH(0, 0, 80, 24);
  child.updateWith(
    config: SemanticsConfiguration()
      ..label = 'Save'
      ..hint = 'stores the draft'
      ..textDirection = TextDirection.ltr,
  );
  final parent = SemanticsNode()..rect = const Rect.fromLTWH(0, 0, 200, 100);
  parent.updateWith(
    config: SemanticsConfiguration()..label = 'Toolbar',
    childrenInInversePaintOrder: [child],
  );
  print('child label: ${child.label}');
  print('child hint: ${child.hint}');
  print('parent children: ${parent.childrenCount}');
  print('child parent is parent: ${identical(child.parent, parent)}');
  print('attached: ${parent.attached}');

  print('=== SemanticsData ===');
  final SemanticsData data = child.getSemanticsData();
  print('data label: ${data.label}');
  print('data rect: ${data.rect}');
  print('data textDirection: ${data.textDirection}');
  print('same data twice: ${data == child.getSemanticsData()}');

  return Semantics(
    label: data.label,
    child: Text('semantics: ${parent.label} > ${data.label}'),
  );
}
