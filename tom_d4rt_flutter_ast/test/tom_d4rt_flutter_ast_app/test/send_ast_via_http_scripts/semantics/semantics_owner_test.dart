// ignore_for_file: avoid_print
// D4rt test script: SemanticsOwner (semantics).
//
// A SemanticsOwner manages a semantics tree and sends its changes to the
// engine as a SemanticsUpdate. The script creates its own owner with a root
// node and one child, sends an update to its own callback, and looks the nodes
// up by id.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SemanticsOwner ===');
  var updates = 0;
  final owner = SemanticsOwner(
    onSemanticsUpdate: (update) {
      updates += 1;
      update.dispose();
    },
  );
  final root = SemanticsNode.root(owner: owner)
    ..rect = const Rect.fromLTWH(0, 0, 300, 200);
  final item = SemanticsNode()..rect = const Rect.fromLTWH(10, 10, 100, 40);
  item.updateWith(
    config: SemanticsConfiguration()
      ..label = 'Item'
      ..textDirection = TextDirection.ltr,
  );
  root.updateWith(
    config: SemanticsConfiguration(),
    childrenInInversePaintOrder: [item],
  );
  print(
    'root is rootSemanticsNode: ${identical(owner.rootSemanticsNode, root)}',
  );
  print('item attached: ${item.attached}');
  print('item owner is owner: ${identical(item.owner, owner)}');
  print('lookup by id: ${owner.getSemanticsNode(item.id)?.label}');
  owner.sendSemanticsUpdate();
  print('updates sent: $updates');
  owner.dispose();
  return Text('SemanticsOwner sent $updates update(s)');
}
