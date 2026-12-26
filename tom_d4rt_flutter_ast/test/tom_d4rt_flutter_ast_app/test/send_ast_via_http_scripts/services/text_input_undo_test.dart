// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: TextLayoutMetrics, BrowserContextMenu, LiveText, Scribe,
// UndoManager, UndoManagerClient, AutofillScope (services).
//
// The services behind text input. TextLayoutMetrics' character classes,
// BrowserContextMenu's state and UndoManager's current client are read in
// build. LiveText and Scribe only ask the platform (an iOS camera input, an
// Android stylus) through a method channel a test run does not answer, so the
// script keeps their entry points as tear-offs without calling them. Below,
// Builders check the AutofillScope an AutofillGroup gives its fields, that an
// EditableText's RenderEditable is TextLayoutMetrics, and that an UndoHistory's
// state is an UndoManagerClient (output printed there is not captured, so a
// wrong value throws).
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

Element? statefulAbove(BuildContext context, bool Function(State) test) {
  Element? found;
  context.visitAncestorElements((element) {
    if (element is StatefulElement && test(element.state)) {
      found = element;
      return false;
    }
    return true;
  });
  return found;
}

dynamic build(BuildContext context) {
  print('=== TextLayoutMetrics ===');
  print('space is whitespace: ${TextLayoutMetrics.isWhitespace(0x20)}');
  print('x is whitespace: ${TextLayoutMetrics.isWhitespace(0x78)}');
  print(
    'newline is line terminator: '
    '${TextLayoutMetrics.isLineTerminator(0x0A)}',
  );

  print('=== BrowserContextMenu ===');
  print('browser context menu enabled: ${BrowserContextMenu.enabled}');

  print('=== LiveText ===');
  final Future<bool> Function() liveTextCheck =
      LiveText.isLiveTextInputAvailable;
  print('live text check kept: ${liveTextCheck is Function}');
  print('=== Scribe ===');
  final Future<bool> Function() scribeCheck = Scribe.isFeatureAvailable;
  print('scribe check kept: ${scribeCheck is Function}');

  print('=== UndoManager ===');
  final UndoManagerClient? current = UndoManager.client;
  print(
    'undo client is absent or a client: '
    '${current == null || current is UndoManagerClient}',
  );

  print('=== UndoManagerClient ===');
  print('=== AutofillScope ===');
  print('checked in the Builders below');

  final fieldKey = GlobalKey<EditableTextState>();
  final focusNode = FocusNode();
  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AutofillGroup(
        child: Builder(
          builder: (inner) {
            final AutofillScope? scope = AutofillGroup.maybeOf(inner);
            if (scope == null) throw StateError('no AutofillScope');
            if (scope.getAutofillClient('corpus-missing') != null) {
              throw StateError('client for a missing id');
            }
            return const Text('autofill');
          },
        ),
      ),
      SizedBox(
        width: 200,
        child: EditableText(
          key: fieldKey,
          controller: TextEditingController(text: 'hello world'),
          focusNode: focusNode,
          style: const TextStyle(fontSize: 14),
          cursorColor: const Color(0xFF000000),
          backgroundCursorColor: const Color(0xFF808080),
        ),
      ),
      Builder(
        builder: (inner) {
          final state = fieldKey.currentState;
          if (state == null) throw StateError('no EditableTextState');
          final TextLayoutMetrics metrics = state.renderEditable;
          if (metrics is! RenderBox) {
            throw StateError('TextLayoutMetrics is not a RenderBox');
          }
          return const Text('metrics');
        },
      ),
      UndoHistory<String>(
        value: ValueNotifier<String>('draft'),
        onTriggered: (String value) {},
        focusNode: FocusNode(),
        child: Builder(
          builder: (inner) {
            final history = statefulAbove(
              inner,
              (state) => state is UndoManagerClient,
            );
            if (history == null) {
              throw StateError('no UndoManagerClient above');
            }
            return const Text('undo');
          },
        ),
      ),
    ],
  );
}
