// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SelectionRegistrar, Selectable, SelectedContent
// (rendering).
//
// A SelectableRegion gives the text below it a SelectionRegistrar, and each
// paragraph registers Selectables with it. The script reads the registrar from
// a Builder below a SelectableRegion (printed output there is not captured, so a
// missing registrar throws), builds a SelectedContent as a selection reports
// it, and reads the Selectable list of a selection container delegate before
// anything registered.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SelectedContent ===');
  const content = SelectedContent(plainText: 'hello world');
  print('plainText: ${content.plainText}');
  print('length: ${content.plainText.length}');

  print('=== Selectable ===');
  final delegate = StaticSelectionContainerDelegate();
  final List<Selectable> selectables = delegate.selectables;
  print('selectables before registration: ${selectables.length}');
  print('value without selectables: ${delegate.value.hasContent}');
  delegate.dispose();

  print('=== SelectionRegistrar ===');
  print('checked in the Builder below the SelectableRegion');

  return SelectableRegion(
    selectionControls: emptyTextSelectionControls,
    child: Builder(
      builder: (inner) {
        final SelectionRegistrar? registrar = SelectionContainer.maybeOf(inner);
        if (registrar == null) {
          throw StateError('no SelectionRegistrar below the SelectableRegion');
        }
        if (registrar is! SelectionRegistrar) {
          throw StateError('registrar: ${registrar.runtimeType}');
        }
        return const Text('selectable text');
      },
    ),
  );
}
