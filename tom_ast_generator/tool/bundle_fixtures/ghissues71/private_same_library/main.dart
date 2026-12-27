class A {
  int get x => 1;
  void _hidden() {}
}

class B implements A {
  int get x => 2;
}

Object main() => B().x;
