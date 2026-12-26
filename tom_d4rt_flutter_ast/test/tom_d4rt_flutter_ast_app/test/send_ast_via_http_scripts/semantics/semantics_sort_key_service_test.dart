// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SemanticsSortKey, SemanticsService (semantics).
//
// SemanticsSortKey orders semantics nodes for traversal; OrdinalSortKey is its
// numeric form, and keys of different names do not compare. SemanticsService
// sends messages to the platform's assistive technology. The script compares
// sort keys, gives one to a Semantics widget, and sends an announcement.
import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SemanticsSortKey ===');
  final SemanticsSortKey first = const OrdinalSortKey(1.0, name: 'toolbar');
  const second = OrdinalSortKey(2.0, name: 'toolbar');
  print('first is SemanticsSortKey: ${first is SemanticsSortKey}');
  print('first name: ${first.name}');
  print('first vs second: ${first.compareTo(second)}');
  print('second vs first: ${second.compareTo(first)}');
  print(
    'equal order: ${first.compareTo(const OrdinalSortKey(1.0, name: 'toolbar'))}',
  );

  print('=== SemanticsService ===');
  final Future<void> sent = SemanticsService.sendAnnouncement(
    View.of(context),
    'Draft saved',
    TextDirection.ltr,
  );
  print('announcement is a Future: ${sent is Future<void>}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Semantics(sortKey: second, child: const Text('second')),
      Semantics(sortKey: first, child: const Text('first')),
    ],
  );
}
