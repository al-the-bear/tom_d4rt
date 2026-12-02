// ghissues85 (GitHub #27): the converter copies a collection `if` element's
// case clause into the mirror AST.
//
// `[if (x case final int c when c > 0) c else 0]` - the analyzer's `IfElement`
// holds the case clause, and `SIfElement` carries it since tom_ast_model
// 0.3.4. The converter set it for `SIfStatement` only, so a bundle lost the
// pattern and the guard, and tom_d4rt_ast tested the scrutinee as a boolean.

import 'package:test/test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart';

import 'test_helpers.dart';

class _IfElements extends SAstVisitor<void> {
  final found = <SIfElement>[];

  @override
  void visitNode(SAstNode node) => node.visitChildren(this);

  @override
  void visitIfElement(SIfElement node) {
    found.add(node);
    node.visitChildren(this);
  }
}

List<SIfElement> _ifElementsOf(String source) {
  final collector = _IfElements();
  parseSource(source).accept(collector);
  return collector.found;
}

void main() {
  group('ghissues85: SIfElement.caseClause', () {
    test('GHI85G-1: an if-case element keeps its pattern and guard '
        '[2026-12-02]', () {
      final element = _ifElementsOf(
        'Object f(Object x) => [if (x case final int c when c > 0) c else 0];',
      ).single;
      final clause = element.caseClause;
      expect(clause, isNotNull);
      final pattern = clause!.guardedPattern.pattern;
      expect(pattern, isA<SDeclaredVariablePattern>());
      expect((pattern as SDeclaredVariablePattern).name, 'c');
      expect(clause.guardedPattern.whenClause, isNotNull);
      expect(element.condition, isA<SSimpleIdentifier>());
      expect(element.elseElement, isNotNull);
    });

    test('GHI85G-2: a plain condition has no case clause, and a nested '
        'if-case element inside a for element keeps its own [2026-12-02]', () {
      final elements = _ifElementsOf(
        'Object f(List<Object> xs, bool b) => '
        '[if (b) 1, for (final x in xs) if (x case int n) n];',
      );
      expect(elements, hasLength(2));
      expect(elements.first.caseClause, isNull);
      expect(elements.last.caseClause, isNotNull);
    });
  });
}
