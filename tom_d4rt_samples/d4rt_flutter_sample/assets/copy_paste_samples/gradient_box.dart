// Copy-paste snippet: a full-screen gradient with centered text.
// ignore: deprecated_member_use - tom_d4rt_flutter 2.1.0, which this sample resolves, bridges the in-SDK library; the sample moves to material_ui with the release that bridges it.
import 'package:flutter/material.dart';

Widget build(BuildContext context) {
  return Scaffold(
    body: Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.indigo, Colors.purple, Colors.pink],
        ),
      ),
      child: const Center(
        child: Text(
          'Gradient',
          style: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
    ),
  );
}
