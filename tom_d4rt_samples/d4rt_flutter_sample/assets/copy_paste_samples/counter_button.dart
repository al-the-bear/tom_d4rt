// Copy-paste snippet: a script-defined StatefulWidget whose `setState`
// drives a real Flutter rebuild through the interpreter.
// ignore: deprecated_member_use - tom_d4rt_flutter 2.1.0, which this sample resolves, bridges the in-SDK library; the sample moves to material_ui with the release that bridges it.
import 'package:flutter/material.dart';

Widget build(BuildContext context) => const CounterDemo();

class CounterDemo extends StatefulWidget {
  const CounterDemo({super.key});

  @override
  State<CounterDemo> createState() => _CounterDemoState();
}

class _CounterDemoState extends State<CounterDemo> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: Center(
        child: Text('Count: $_count', style: const TextStyle(fontSize: 28)),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _count = _count + 1),
        child: const Icon(Icons.add),
      ),
    );
  }
}
