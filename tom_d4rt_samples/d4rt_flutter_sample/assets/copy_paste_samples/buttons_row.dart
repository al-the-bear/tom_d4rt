// Copy-paste snippet: three button styles, each showing a SnackBar.
// ignore: deprecated_member_use - tom_d4rt_flutter 2.1.0, which this sample resolves, bridges the in-SDK library; the sample moves to material_ui with the release that bridges it.
import 'package:flutter/material.dart';

Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(title: const Text('Buttons')),
    body: Center(
      child: Wrap(
        spacing: 12,
        children: [
          ElevatedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Elevated tapped')),
            ),
            child: const Text('Elevated'),
          ),
          OutlinedButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Outlined tapped')),
            ),
            child: const Text('Outlined'),
          ),
          FilledButton(
            onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Filled tapped')),
            ),
            child: const Text('Filled'),
          ),
        ],
      ),
    ),
  );
}
