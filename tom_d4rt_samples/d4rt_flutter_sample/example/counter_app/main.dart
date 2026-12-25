// Minimal counter — verifies the multi-file sample pipeline + the
// script-side `State.setState` rebuild path end-to-end. The increment
// proves GEN-112 (RC-9 fallback routes through `nativeStateProxy`)
// and GEN-110 (MethodInvocation Function-arg dispatch + Callable
// wrapping) are both wired correctly.
// ignore: deprecated_member_use - tom_d4rt_flutter 2.1.0, which this sample resolves, bridges the in-SDK library; the sample moves to material_ui with the release that bridges it.
import 'package:flutter/material.dart';

import 'counter.dart';

Widget build(BuildContext context) {
  return MaterialApp(
    title: 'Counter',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true),
    home: const CounterHome(),
  );
}
