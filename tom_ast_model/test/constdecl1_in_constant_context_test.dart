// constdecl1: a list or set/map literal carries whether it sits in a constant
// context (`const List<int> l = [];` makes the `[]` const), mirroring the
// analyzer's `Expression.inConstantContext`. The interpreter makes a literal
// const when it is written `const` (`isConst`) or is in a constant context, so
// the flag must survive the JSON round trip, and a bundle written before the
// field existed must read as "not in a constant context".

import 'package:test/test.dart';
import 'package:tom_ast_model/ast.dart';

T _roundTrip<T extends SAstNode>(T node) =>
    SAstNodeFactory.fromJson(node.toJson()) as T;

void main() {
  group('constdecl1: inConstantContext on typed literals', () {
    test('CDECLM-1: a list literal keeps the flag through JSON '
        '[2026-12-13] (PASS)', () {
      final read = _roundTrip(
        SListLiteral(offset: 0, length: 2, inConstantContext: true),
      );
      expect(read.inConstantContext, isTrue);
      expect(read.isConst, isFalse);
    });

    test('CDECLM-2: a set/map literal keeps the flag through JSON '
        '[2026-12-13] (PASS)', () {
      final read = _roundTrip(
        SSetOrMapLiteral(
          offset: 0,
          length: 2,
          isMap: true,
          inConstantContext: true,
        ),
      );
      expect(read.inConstantContext, isTrue);
      expect(read.isMap, isTrue);
    });

    test('CDECLM-3: JSON written without the key reads as false; false is '
        'not written [2026-12-13] (PASS)', () {
      final json = SListLiteral(offset: 0, length: 2).toJson();
      expect(json.containsKey('inConstantContext'), isFalse);
      expect(
        (SAstNodeFactory.fromJson(json) as SListLiteral).inConstantContext,
        isFalse,
      );
    });
  });
}
