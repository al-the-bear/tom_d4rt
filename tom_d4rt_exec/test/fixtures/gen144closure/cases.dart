// gen144closure - a script closure passed to a native function value is
// accepted as the parameter's function type (gen144closure). Each case
// answers as text; test/gen144closure_native_function_callback_test.dart runs
// every case natively (by importing this file) and in the interpreter.
// ignore_for_file: unnecessary_type_check

import 'holder.dart';

final _holder = G144cHolder();

String intCallback() => '${_holder.applyTwice((n) => n + 2)}';
String stringCallback() => _holder.shout((s) => s.toUpperCase());
String doubleCallback() {
  final result = _holder.half((n) => 2);
  return '$result ${result is double}';
}

String classCallback() => '${_holder.boxed((v) => G144cBox(v as int))}';
String looseCallback() => _holder.loose((n) => n * 3);
String namedCallback() => '${_holder.stepped(step: (n) => n + 1)}';

final Map<String, String Function()> cases = {
  'intCallback': intCallback,
  'stringCallback': stringCallback,
  'doubleCallback': doubleCallback,
  'classCallback': classCallback,
  'looseCallback': looseCallback,
  'namedCallback': namedCallback,
};
