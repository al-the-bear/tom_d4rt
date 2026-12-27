import 'dart:collection';

class PathMap<V> extends MapView<String?, V> {
  PathMap() : super({});
}

Object readWrite() {
  final m = PathMap<int>();
  m['a'] = 1;
  m.putIfAbsent('b', () => 2);
  return [m['a'], m.length, m.keys.toList(), m.containsKey('b'), '$m'];
}

Object views() {
  final source = {'k': 2};
  final view = MapView(source);
  view['j'] = 3;
  final m = PathMap<int>();
  return [
    source,
    view is Map,
    UnmodifiableMapView(source) is MapView,
    m is MapView,
    m is Map,
    m is Map<String?, int>,
  ];
}
