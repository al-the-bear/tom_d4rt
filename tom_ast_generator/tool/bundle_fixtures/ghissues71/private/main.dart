import 'i.dart';

class B implements A {
  int get x => 2;
}

Object main() => B().x;
