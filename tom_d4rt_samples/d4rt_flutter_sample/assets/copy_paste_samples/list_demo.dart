// Copy-paste snippet: a scrollable list built from a Dart collection.
// ignore: deprecated_member_use - tom_d4rt_flutter 2.1.0, which this sample resolves, bridges the in-SDK library; the sample moves to material_ui with the release that bridges it.
import 'package:flutter/material.dart';

Widget build(BuildContext context) {
  final fruits = <String>['Apple', 'Banana', 'Cherry', 'Date', 'Elderberry'];
  return Scaffold(
    appBar: AppBar(title: const Text('List')),
    body: ListView.builder(
      itemCount: fruits.length,
      itemBuilder: (context, i) => ListTile(
        leading: CircleAvatar(child: Text('${i + 1}')),
        title: Text(fruits[i]),
      ),
    ),
  );
}
