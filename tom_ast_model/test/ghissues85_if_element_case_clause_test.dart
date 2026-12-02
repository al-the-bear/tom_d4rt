// ghissues85 (GitHub #27): a collection `if` element carries its case clause.
//
// The analyzer's `IfElement` has a `caseClause` (`[if (x case final c) c]`),
// as its `IfStatement` does; the mirror's `SIfStatement` held it, but
// `SIfElement` did not, so a bundle could not represent an if-case element
// and tom_d4rt_ast tested the scrutinee as a boolean. `SIfElement.caseClause`
// is that field: optional, so a bundle without it reads as before.

import 'package:test/test.dart';
import 'package:tom_ast_model/ast.dart';

/// `if (text case final c when c != '') c`
SIfElement ifCaseElement() => SIfElement(
  offset: 1,
  length: 30,
  condition: SSimpleIdentifier(offset: 5, length: 4, name: 'text'),
  caseClause: SCaseClause(
    offset: 10,
    length: 16,
    guardedPattern: SGuardedPattern(
      offset: 15,
      length: 11,
      pattern: SDeclaredVariablePattern(
        offset: 15,
        length: 7,
        keyword: 'final',
        name: 'c',
      ),
      whenClause: SWhenClause(
        offset: 23,
        length: 3,
        expression: SSimpleIdentifier(offset: 28, length: 1, name: 'c'),
      ),
    ),
  ),
  thenElement: SSimpleIdentifier(offset: 30, length: 1, name: 'c'),
);

class _Collector extends SAstVisitor<void> {
  final seen = <String>[];

  @override
  void visitNode(SAstNode node) {
    seen.add(node.nodeType);
    node.visitChildren(this);
  }
}

void main() {
  group('ghissues85: SIfElement.caseClause', () {
    test('GHI85M-1: survives a JSON round trip through SAstNodeFactory '
        '[2026-12-02]', () {
      final json = ifCaseElement().toJson();
      expect(json['caseClause'], isA<Map<String, dynamic>>());
      final back = SAstNodeFactory.fromJson(json) as SIfElement;
      final pattern =
          back.caseClause!.guardedPattern.pattern as SDeclaredVariablePattern;
      expect(pattern.name, 'c');
      expect(back.caseClause!.guardedPattern.whenClause, isNotNull);
      expect(back.toJson(), json);
    });

    test('GHI85M-2: an if element without a case clause writes no key and '
        'reads back with none [2026-12-02]', () {
      final plain = SIfElement(
        offset: 0,
        length: 10,
        condition: SBooleanLiteral(offset: 4, length: 4, value: true),
        thenElement: SIntegerLiteral(offset: 9, length: 1, value: 1),
      );
      expect(plain.toJson().containsKey('caseClause'), isFalse);
      expect(
        (SAstNodeFactory.fromJson(plain.toJson()) as SIfElement).caseClause,
        isNull,
      );
    });

    test('GHI85M-3: visitChildren reaches the case clause, last as on '
        'SIfStatement [2026-12-02]', () {
      final collector = _Collector();
      ifCaseElement().visitChildren(collector);
      expect(collector.seen.first, 'SimpleIdentifier');
      expect(collector.seen, contains('CaseClause'));
      expect(collector.seen, contains('DeclaredVariablePattern'));
    });
  });
}
