// gen146 - `eval` of source that parses as nothing throws, and never runs a
// function an earlier `eval` left behind.
//
// The REPLs (dcli, dclie) try a line as an expression first, by evaluating a
// wrapper `Object? __repl_expr__() { return <line>; }` and then calling
// `__repl_expr__()`; a declaration such as `var x = 5;` does not parse inside
// `return`, and the REPL falls back to evaluating the line itself. The
// analyzer-free interpreter ran the wrapper's salvaged fragments instead of
// refusing it, so the call reached the `__repl_expr__` of the PREVIOUS line:
// the REPL took that answer for the line's, and the declaration never ran.
// `eval` now runs a wrapper only when it parses, and source that parses as
// neither declarations, an expression nor statements is a
// `SourceCodeD4rtException`, in both interpreters.

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

D4rt _interpreter() => D4rt()..execute(source: 'void main() {}');

void main() {
  group('gen146: eval of unparseable source', () {
    test('G146-1: source that parses as nothing is a '
        'SourceCodeD4rtException [2026-12-29]', () {
      final d4rt = _interpreter();
      expect(
        () => d4rt.eval('Object? f() {\n  return var x = 5;\n}\n'),
        throwsA(isA<SourceCodeD4rtException>()),
      );
    });

    test('G146-2: a function an earlier eval defined is not called in place '
        'of an unparseable one [2026-12-29]', () {
      final d4rt = _interpreter();
      d4rt.eval('Object? f() {\n  return 1;\n}\n');
      expect(d4rt.eval('f()'), 1);
      expect(
        () => d4rt.eval('Object? f() {\n  return var x = 5;\n}\n'),
        throwsA(isA<SourceCodeD4rtException>()),
      );
      // The declaration itself still runs when evaluated on its own.
      expect(d4rt.eval('var x = 5;'), isNull);
      expect(d4rt.eval('x'), 5);
    });

    test('G146-3: an import directive is not an expression [2026-12-29]', () {
      final d4rt = _interpreter();
      expect(
        () => d4rt.eval("import 'dart:math';"),
        throwsA(isA<SourceCodeD4rtException>()),
      );
    });
  });
}
