// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ErrorSummary, ErrorHint (foundation).
//
// A FlutterError is built from diagnostics parts: an ErrorSummary (the one-line
// headline), ErrorDescription paragraphs and ErrorHint suggestions. The script
// builds an error from parts and reads its message, its levels and its parts.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== ErrorSummary ===');
  final summary = ErrorSummary('The box overflowed by 12 pixels.');
  final hint = ErrorHint(
    'Wrap the row in an Expanded or a SingleChildScrollView.',
  );
  print('summary level: ${summary.level}');
  print('summary text: ${summary.toDescription()}');
  print('=== ErrorHint ===');
  print('hint level: ${hint.level}');
  print('hint is DiagnosticsNode: ${hint is DiagnosticsNode}');

  final error = FlutterError.fromParts(<DiagnosticsNode>[
    summary,
    ErrorDescription('The row was 312 pixels wide in a 300 pixel box.'),
    hint,
  ]);
  print('parts: ${error.diagnostics.length}');
  print(
    'first part is the summary: '
    '${identical(error.diagnostics.first, summary)}',
  );
  print('message first line: ${error.message.split('\n').first}');
  print('hints: ${error.diagnostics.whereType<ErrorHint>().length}');

  return Text(error.diagnostics.first.toDescription());
}
