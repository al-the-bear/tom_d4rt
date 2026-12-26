// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ListWheelElement (widgets).
//
// A ListWheelViewport mounts a ListWheelElement, which builds the wheel's
// items on demand from its child delegate. The context the delegate's builder
// gets is that element; the builder checks it and the child count it reports
// (output printed there is not captured, so a wrong value throws). The script
// prints what the delegate itself computes in build.
import 'package:flutter/widgets.dart';

Widget wheelItem(BuildContext context, int index) {
  if (context is! ListWheelElement) {
    throw StateError('wheel builder context: ${context.runtimeType}');
  }
  final ListWheelElement element = context;
  if (element.childCount != 5) {
    throw StateError('childCount: ${element.childCount}');
  }
  return Text('item $index');
}

dynamic build(BuildContext context) {
  print('=== ListWheelElement ===');
  final delegate = ListWheelChildBuilderDelegate(
    builder: wheelItem,
    childCount: 5,
  );
  print('delegate estimatedChildCount: ${delegate.estimatedChildCount}');
  print('delegate trueIndexOf(7): ${delegate.trueIndexOf(7)}');
  print('checked in the wheel builder');

  return SizedBox(
    height: 120,
    child: ListWheelScrollView.useDelegate(
      itemExtent: 30,
      childDelegate: delegate,
    ),
  );
}
