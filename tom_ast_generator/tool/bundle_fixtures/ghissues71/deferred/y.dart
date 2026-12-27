import 'z.dart' deferred as z;

Future<String> g() async {
  await z.loadLibrary();
  return z.f();
}
