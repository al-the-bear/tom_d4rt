// ghissues85 (GitHub #27): collection `if` elements with a case clause.
//
// Run natively by tom_d4rt's ghissues85 test (the expected values), from
// source by tom_d4rt, and bundled for tom_d4rt_ast by tom_ast_generator's
// `tool/write_ghissues85_fixtures.dart`. Every case returns its value as a
// string, so the three runs compare as lists.

/// [value], hidden from flow analysis, so a case tests the pattern rather
/// than a promotion the analyzer could already see.
T _opaque<T>(T value) => value;

/// The issue's two shapes and the rest of the element forms, synchronous.
List<String> syncCases() {
  const text = 'abc';
  final three = _opaque<Object?>(3);
  final five = _opaque<Object?>(5);
  final maybe = _opaque<String?>('q');
  final m = {'k': 1};
  final points = [(1, 2), (3, 4)];
  var c = 'outer';
  final scoped = [if ('in' case final c) c];
  return [
    // 1 the issue: a binding read in the element
    '${<String>[if (text case final candidate) candidate]}',
    // 2 the issue: a wildcard, the scrutinee is no boolean
    '${<String>[if (text case _) 'matched']}',
    // 3 no match, no element
    '${[if (three case String s) s, 'end']}',
    // 4 a guard, inside a for element
    '${[
      for (final n in [1, 2, 3, 4])
        if (n case int x when x.isEven) x,
    ]}',
    // 5 an else element
    '${[if (three case String s) s else 'no']}',
    // 6 a record pattern inside a for element
    '${[for (final p in points)
      if (p case (final a, final b)) a + b]}',
    // 7 a set literal
    '${<int>{if (five case int n) n, 5}}',
    // 8 a map literal with a map pattern
    '${{if (m case {'k': final x}) 'k': x}}',
    // 9 a map entry in the else branch
    '${{if (three case String s) s: 1 else 'none': 0}}',
    // 10 the binding is scoped to the element
    '${[scoped, c]}',
    // 11 nested if-case elements
    '${[if (three case int x)
      if (five case int y) x + y]}',
    // 12 a null-check pattern (the case under test, not `?maybe`)
    // ignore: use_null_aware_elements
    '${[if (maybe case final v?) v]}',
    // 13 a spread in the then element
    '${[
      if (points case [final first, ...]) ...[first.$1, first.$2],
    ]}',
    // 14 control: plain boolean conditions still work
    '${[if (_opaque(true)) 1, if (_opaque(false)) 2 else 3]}',
  ];
}

Future<String> _later(String value) async => value;

Future<bool> _isOdd(int n) async => n.isOdd;

/// The same in an async function, with an await in the scrutinee and in the
/// guard.
Future<List<String>> asyncCases() async {
  const text = 'x';
  return [
    // 15 an if-case element in an async function
    '${[if (text case final c) c]}',
    // 16 an await in the scrutinee
    '${[if (await _later('y') case final c) c]}',
    // 17 an await in the guard
    '${[
      for (final n in [1, 2, 3])
        if (n case final x when await _isOdd(x)) x,
    ]}',
    // 18 an await in the then element
    '${[if (text case final c) await _later('$c!')]}',
    // 19 a map literal, awaiting in the scrutinee
    '${{if (await _later('k') case final k) k: 1}}',
  ];
}

/// If-case statements whose binding shadows a local (found with this issue:
/// the analyzer-based interpreter resolved the read to the outer local's slot
/// when no block opened a frame of its own).
List<String> statementCases() {
  var c = 1;
  final out = <String>[];
  // 20 no block around the then statement
  if (_opaque<Object?>(2) case final int c) out.add('$c');
  // 21 a block
  if (_opaque<Object?>(3) case final int c) {
    out.add('$c');
  }
  // 22 the else branch sees the outer binding
  if (_opaque<Object?>('s') case final int c) {
    out.add('$c');
  } else {
    out.add('else $c');
  }
  // 23 the scrutinee reads the outer binding
  if (c case final int c when c > 0) out.add('guard $c');
  out.add('after $c');
  return out;
}
