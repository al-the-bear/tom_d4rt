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
  ghissues85ResolverTests();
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

SSimpleIdentifier _id(String name) =>
    SSimpleIdentifier(offset: 0, length: name.length, name: name);

SCaseClause _finalBinding(String name) => SCaseClause(
  offset: 0,
  length: 0,
  guardedPattern: SGuardedPattern(
    offset: 0,
    length: 0,
    pattern: SDeclaredVariablePattern(
      offset: 0,
      length: 0,
      keyword: 'final',
      name: name,
    ),
  ),
);

/// `Object? f() { var c = 1; var d = 2; <statements>; return d; }`, resolved.
SFunctionDeclaration _resolved(
  List<SStatement> statements,
  SSimpleIdentifier d,
) {
  SVariableDeclarationStatement local(String name, int value) =>
      SVariableDeclarationStatement(
        offset: 0,
        length: 0,
        variables: SVariableDeclarationList(
          offset: 0,
          length: 0,
          variables: [
            SVariableDeclaration(
              offset: 0,
              length: 0,
              name: _id(name),
              initializer: SIntegerLiteral(offset: 0, length: 1, value: value),
            ),
          ],
        ),
      );
  final function = SFunctionDeclaration(
    offset: 0,
    length: 0,
    name: _id('f'),
    functionExpression: SFunctionExpression(
      offset: 0,
      length: 0,
      parameters: SFormalParameterList(offset: 0, length: 0),
      body: SBlockFunctionBody(
        offset: 0,
        length: 0,
        block: SBlock(
          offset: 0,
          length: 0,
          statements: [
            local('c', 1),
            local('d', 2),
            ...statements,
            SReturnStatement(offset: 0, length: 0, expression: d),
          ],
        ),
      ),
    ),
  );
  StaticResolver().resolve([function]);
  return function;
}

void ghissues85ResolverTests() {
  group('ghissues85: the scope resolver models the if-case scope', () {
    test('GHI85M-4: a read of an if-case statement\'s binding that shadows a '
        'local gets no slot; another local keeps its own [2026-12-02]', () {
      // var c = 1; var d = 2; if (2 case final c) return c; return d;
      final read = _id('c');
      final d = _id('d');
      _resolved([
        SIfStatement(
          offset: 0,
          length: 0,
          condition: SIntegerLiteral(offset: 0, length: 1, value: 2),
          caseClause: _finalBinding('c'),
          thenStatement: SReturnStatement(
            offset: 0,
            length: 0,
            expression: read,
          ),
        ),
      ], d);
      expect(read.resolvedSlot, isNull);
      expect(d.resolvedSlot, isNotNull, reason: 'control');
    });

    test('GHI85M-5: the same for an if-case element [2026-12-02]', () {
      // var c = 1; var d = 2; [if (2 case final c) c]; return d;
      final read = _id('c');
      final d = _id('d');
      _resolved([
        SExpressionStatement(
          offset: 0,
          length: 0,
          expression: SListLiteral(
            offset: 0,
            length: 0,
            elements: [
              SIfElement(
                offset: 0,
                length: 0,
                condition: SIntegerLiteral(offset: 0, length: 1, value: 2),
                caseClause: _finalBinding('c'),
                thenElement: read,
              ),
            ],
          ),
        ),
      ], d);
      expect(read.resolvedSlot, isNull);
      expect(d.resolvedSlot, isNotNull, reason: 'control');
    });

    test('GHI85M-6: opensLexicalFrame names an if-case statement and element, '
        'not a plain if [2026-12-02]', () {
      expect(
        opensLexicalFrame(
          SIfElement(offset: 0, length: 0, caseClause: _finalBinding('c')),
        ),
        isTrue,
      );
      expect(
        opensLexicalFrame(
          SIfStatement(offset: 0, length: 0, caseClause: _finalBinding('c')),
        ),
        isTrue,
      );
      expect(opensLexicalFrame(SIfElement(offset: 0, length: 0)), isFalse);
    });
  });
}
