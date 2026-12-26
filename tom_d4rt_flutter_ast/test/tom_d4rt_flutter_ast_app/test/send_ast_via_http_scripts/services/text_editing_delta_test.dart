// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: TextEditingDelta (services).
//
// A TextEditingDelta is one change the platform reports to a text field:
// an insertion, a deletion, a replacement or a non-text update. The script
// builds an insertion and a deletion, applies them to a TextEditingValue, and
// decodes a replacement from the platform's JSON form.
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== TextEditingDelta ===');
  const start = TextEditingValue(
    text: 'helo world',
    selection: TextSelection.collapsed(offset: 3),
  );
  final TextEditingDelta insertion = TextEditingDeltaInsertion(
    oldText: 'helo world',
    textInserted: 'l',
    insertionOffset: 3,
    selection: const TextSelection.collapsed(offset: 4),
    composing: TextRange.empty,
  );
  final inserted = insertion.apply(start);
  print('insertion: ${inserted.text} @ ${inserted.selection.baseOffset}');

  final TextEditingDelta deletion = TextEditingDeltaDeletion(
    oldText: inserted.text,
    deletedRange: const TextRange(start: 5, end: 11),
    selection: const TextSelection.collapsed(offset: 5),
    composing: TextRange.empty,
  );
  final deleted = deletion.apply(inserted);
  print('deletion: "${deleted.text}"');
  print('deletion oldText: ${deletion.oldText}');

  final decoded = TextEditingDelta.fromJSON(<String, dynamic>{
    'oldText': 'hello',
    'deltaText': 'Hi',
    'deltaStart': 0,
    'deltaEnd': 5,
    'selectionBase': 2,
    'selectionExtent': 2,
    'selectionAffinity': 'TextAffinity.downstream',
    'selectionIsDirectional': false,
    'composingBase': -1,
    'composingExtent': -1,
  });
  print('decoded is replacement: ${decoded is TextEditingDeltaReplacement}');
  print(
    'decoded applied: ${decoded.apply(const TextEditingValue(text: 'hello')).text}',
  );

  return Text('${inserted.text} / ${deleted.text}');
}
