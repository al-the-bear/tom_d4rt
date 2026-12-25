// Entry point for the bouncing-balls D4rt sample (example #9).
//
// The in-tester harness (`FlutterD4rt.buildMultiFile`) calls a
// top-level `Widget build(BuildContext)` rather than `main()`, so
// this file exposes that contract directly. When run as a real
// Flutter app you can wrap it with `runApp((c) => build(c))` from
// a separate launcher.
import 'package:material_ui/material_ui.dart';

import 'home.dart';

Widget build(BuildContext context) {
  return MaterialApp(
    title: 'Bouncing Balls',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: Colors.teal,
        brightness: Brightness.light,
      ),
    ),
    home: const BouncingBallsHome(),
  );
}
