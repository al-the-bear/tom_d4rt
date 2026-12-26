// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: LocalKey (foundation).
//
// LocalKey is the kind of key that only has to be unique among siblings:
// ValueKey, ObjectKey and UniqueKey are LocalKeys, GlobalKey is not. The
// script compares keys of each kind, uses them as map keys, and keys the rows
// of a Column with them.
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== LocalKey ===');
  final keys = <LocalKey>[
    const ValueKey<int>(3),
    const ValueKey<String>('three'),
    ObjectKey(Object()),
    UniqueKey(),
  ];
  print('all LocalKey: ${keys.every((k) => k is LocalKey)}');
  print('ValueKey equal: ${const ValueKey<int>(3) == const ValueKey<int>(3)}');
  print(
    'ValueKey types differ: '
    '${const ValueKey<int>(3) == const ValueKey<num>(3)}',
  );
  print('UniqueKey equal: ${UniqueKey() == UniqueKey()}');
  print('GlobalKey is LocalKey: ${GlobalKey() is LocalKey}');
  final labels = <LocalKey, String>{
    const ValueKey<int>(3): 'three',
    const ValueKey<int>(4): 'four',
  };
  print('lookup: ${labels[const ValueKey<int>(4)]}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (final entry in labels.entries) Text(entry.value, key: entry.key),
    ],
  );
}
