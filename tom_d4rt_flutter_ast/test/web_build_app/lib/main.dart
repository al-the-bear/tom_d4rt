// The web build probe of tom_d4rt_flutter_ast: an app that creates the interpreter, so
// `flutter build web` compiles every generated bridge with dart2js.
import 'package:flutter/widgets.dart';
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

void main() {
  final d4rt = FlutterD4rt();
  runApp(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Text('${d4rt.runtimeType}'),
    ),
  );
}
