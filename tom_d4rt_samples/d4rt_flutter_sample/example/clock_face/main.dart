// Entry point for the clock_face sample (example #25).
//
// The in-tester harness (`SourceFlutterD4rt.buildMultiFile`) invokes
// a top-level `Widget build(BuildContext)`; this file exposes that
// contract.
// ignore: deprecated_member_use - tom_d4rt_flutter 2.1.0, which this sample resolves, bridges the in-SDK library; the sample moves to material_ui with the release that bridges it.
import 'package:flutter/material.dart';

import 'home.dart';

Widget build(BuildContext context) {
  return const ClockFaceApp();
}
