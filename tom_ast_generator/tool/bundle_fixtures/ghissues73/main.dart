class P {}
class Q extends P {}

String t(void Function() f) {
  try {
    f();
    return 'ok';
  } on TypeError catch (e) {
    return 'TypeError: $e';
  }
}

Object rejected() {
  final l = <String>['a'];
  final s = <int>{};
  final m = <String, int>{};
  final p = <P>[];
  return [
    t(() => (l as dynamic).add(1)),
    t(() => (l as dynamic).insert(0, 1)),
    t(() => (l as dynamic)[0] = 1),
    t(() => (l as dynamic).add(null)),
    t(() => (l as dynamic).addAll(<Object>['s'])),
    t(() => (s as dynamic).add('x')),
    t(() => (m as dynamic)['k'] = 'v'),
    t(() => (m as dynamic)[1] = 2),
    t(() => (p as dynamic).add('x')),
    t(() {
      final x = <String>['a'];
      (x as dynamic)..[0] = 5;
    }),
  ];
}

Object rejectedByValue() {
  final l = <String>[];
  final m = <String, int>{};
  return [
    t(() => (l as dynamic).addAll([1])),
    t(() => (m as dynamic).putIfAbsent('a', () => 'v')),
    t(() => (m as dynamic).addAll({'b': 'v'})),
    t(() => (m as dynamic).addEntries([MapEntry('z', 'bad')])),
  ];
}

Object accepted() {
  final l = <String>['a'];
  final n = <String?>[];
  final p = <P>[];
  final m = <String, int>{};
  final u = [];
  final um = {};
  (u as dynamic).add(1);
  um[1] = 'x';
  l.add('b');
  (l as dynamic).addAll(['c']);
  l[0] = 'z';
  (n as dynamic).add(null);
  (p as dynamic).add(Q());
  m['k'] = 1;
  m.putIfAbsent('j', () => 2);
  m.update('k', (v) => v + 1);
  final d = <double>[];
  d.add(1);
  return ['$l', '$n', p.length, '$m', '$u', '$um', '$d'];
}
