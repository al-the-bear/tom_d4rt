// ignore_for_file: avoid_print, depend_on_referenced_packages
// D4rt test script: DateFormat, NumberFormat (intl).
//
// DateFormat formats and parses dates in a locale's patterns; NumberFormat
// does the same for numbers: grouping, decimals, percentages and compact
// forms. The script formats a fixed date and a few numbers in en_US (whose
// data intl carries built in), parses them back, and returns the formatted
// strings as text. The companion app does not declare intl: scripts reach it
// through the bridges, which register package:intl/intl.dart.
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

dynamic build(BuildContext context) {
  print('=== DateFormat ===');
  final date = DateTime(2026, 12, 27, 14, 5);
  final iso = DateFormat('yyyy-MM-dd HH:mm');
  print('pattern: ${iso.format(date)}');
  print('yMMMd en_US: ${DateFormat.yMMMd('en_US').format(date)}');
  final parsed = iso.parse('2024-02-29 08:30');
  print(
    'parsed: ${parsed.year}-${parsed.month}-${parsed.day} '
    '${parsed.hour}:${parsed.minute}',
  );

  print('=== NumberFormat ===');
  final grouped = NumberFormat('#,##0.00', 'en_US');
  print('grouped: ${grouped.format(1234567.891)}');
  print('percent: ${NumberFormat.percentPattern('en_US').format(0.256)}');
  print('compact: ${NumberFormat.compact(locale: 'en_US').format(1500000)}');
  print('parse: ${grouped.parse('9,876.5')}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [Text(iso.format(date)), Text(grouped.format(42))],
  );
}
