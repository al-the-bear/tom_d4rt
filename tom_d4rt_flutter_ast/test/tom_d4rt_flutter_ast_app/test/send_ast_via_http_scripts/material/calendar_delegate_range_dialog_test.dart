// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: CalendarDelegate, DateRangePickerDialog (material).
//
// The date pickers compute months and days through a CalendarDelegate, the
// Gregorian one by default; DateRangePickerDialog is the dialog behind
// showDateRangePicker. The script asks the Gregorian delegate for days in a
// month, month arithmetic and day comparisons, builds a range dialog that uses
// it, reads the dialog's range, and mounts the dialog.
import 'package:material_ui/material_ui.dart';

dynamic build(BuildContext context) {
  print('=== CalendarDelegate ===');
  const CalendarDelegate<DateTime> calendar = GregorianCalendarDelegate();
  print('days in February 2024: ${calendar.getDaysInMonth(2024, 2)}');
  print('days in February 2025: ${calendar.getDaysInMonth(2025, 2)}');
  final later = calendar.addMonthsToMonthDate(DateTime(2024, 11), 3);
  print('November 2024 plus 3 months: ${later.year}-${later.month}');
  print(
    'same day: '
    '${calendar.isSameDay(DateTime(2024, 5, 1, 8), DateTime(2024, 5, 1, 20))}',
  );

  print('=== DateRangePickerDialog ===');
  final dialog = DateRangePickerDialog(
    firstDate: DateTime(2024, 1, 1),
    lastDate: DateTime(2024, 12, 31),
    initialDateRange: DateTimeRange(
      start: DateTime(2024, 3, 4),
      end: DateTime(2024, 3, 10),
    ),
    initialEntryMode: DatePickerEntryMode.input,
    calendarDelegate: calendar,
  );
  print('range: ${dialog.initialDateRange!.duration.inDays} days');
  print('entry mode: ${dialog.initialEntryMode}');
  print('delegate kept: ${identical(dialog.calendarDelegate, calendar)}');

  return SizedBox(width: 400, height: 600, child: dialog);
}
