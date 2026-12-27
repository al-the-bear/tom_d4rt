// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: DesktopTextSelectionToolbar (material).
//
// On desktop, a text field's context menu is a DesktopTextSelectionToolbar
// placed at the anchor where the user clicked, holding toolbar buttons. The
// script builds one with two buttons, reads its anchor and children, and
// mounts it.
import 'package:material_ui/material_ui.dart';

dynamic build(BuildContext context) {
  print('=== DesktopTextSelectionToolbar ===');
  final toolbar = DesktopTextSelectionToolbar(
    anchor: const Offset(40, 20),
    children: [
      DesktopTextSelectionToolbarButton.text(
        context: context,
        onPressed: () {},
        text: 'Copy',
      ),
      DesktopTextSelectionToolbarButton.text(
        context: context,
        onPressed: () {},
        text: 'Paste',
      ),
    ],
  );
  print('anchor: ${toolbar.anchor}');
  print('children: ${toolbar.children.length}');
  print(
    'children are buttons: '
    '${toolbar.children.every((w) => w is DesktopTextSelectionToolbarButton)}',
  );

  return Material(child: SizedBox(width: 300, height: 200, child: toolbar));
}
