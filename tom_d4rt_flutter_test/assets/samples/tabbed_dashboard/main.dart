// Entry point for the tabbed_dashboard sample (example #20).
//
// The in-tester harness (`FlutterD4rt.buildMultiFile`) calls
// a top-level `Widget build(BuildContext)` rather than `main()`, so
// this file exposes that contract directly.
import 'package:material_ui/material_ui.dart';

import 'app.dart';

Widget build(BuildContext context) {
  return const TabbedDashboardApp();
}
