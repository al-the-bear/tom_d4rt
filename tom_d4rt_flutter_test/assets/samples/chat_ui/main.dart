// Entry point for the chat_ui sample (example #22).
//
// The in-tester harness (`FlutterD4rt.buildMultiFile`) calls a
// top-level `Widget build(BuildContext)` directly, so this file
// exposes that contract.
import 'package:material_ui/material_ui.dart';

import 'home.dart';

Widget build(BuildContext context) {
  return const ChatUiApp();
}
