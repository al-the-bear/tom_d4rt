class Box<T> {}
class Pair<A, B> {}
class Plain {}
class N<T extends num> {}

Object printed() => [
  Box<int>().runtimeType.toString(),
  '${Box<String>().runtimeType}',
  Pair<int, String?>().runtimeType.toString(),
  Box<List<int>>().runtimeType.toString(),
  N<int>().runtimeType.toString(),
];

Object compared() {
  final m = <Type, String>{};
  m[Box<int>().runtimeType] = 'int box';
  return [
    Box<int>().runtimeType == Box<int>().runtimeType,
    Box<int>().runtimeType == Box<String>().runtimeType,
    Box<int>().runtimeType == Box,
    N<int>().runtimeType == N<num>().runtimeType,
    Box<int>().runtimeType is Type,
    m[Box<int>().runtimeType],
    m[Box<String>().runtimeType],
    {Box<int>().runtimeType, Box<int>().runtimeType, Box<String>().runtimeType}
        .length,
    Box<int>().runtimeType.hashCode == Box<int>().runtimeType.hashCode,
  ];
}

Object raw() => [
  Plain().runtimeType == Plain,
  Plain().runtimeType.toString(),
  Box().runtimeType == Box,
  Box<dynamic>().runtimeType == Box,
  N().runtimeType == N,
  Box().runtimeType.toString(),
];
