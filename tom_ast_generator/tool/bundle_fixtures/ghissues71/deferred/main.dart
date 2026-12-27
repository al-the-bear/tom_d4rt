import 'z.dart' deferred as z;
import 'y.dart';

Future<Object> loaded() async {
  await z.loadLibrary();
  return [z.f(), z.v, z.C().n];
}

Object callBefore() => z.f();

Object valueBefore() => z.v;

Object classBefore() => z.C();

Object caught() {
  try {
    return z.f();
  } catch (e) {
    return '$e'.contains('Deferred library z was not loaded.');
  }
}

Future<Object> fromLibrary() => g();
