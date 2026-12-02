// vsbrunner2/AST - a static call on a class goes to the instance path when a
// bridge for the interpreter's own `BridgedClass` type is registered, in the
// analyzer-free tree.
//
// The mirror of `tom_d4rt/test/vsbrunner2_static_call_with_runtime_type_bridge_test.dart`.
// A class reference evaluates to the interpreter's own `BridgedClass` object;
// with a bridge for that Dart type registered, `toBridgedInstance` wrapped it
// as an instance and `Wire.fromMap(m)` threw `Bridged class 'BridgedClass'
// has no instance method named 'fromMap'`. The interpreter's own runtime
// types (`RuntimeType`) are now never wrapped as bridged instances by member
// dispatch.
library;

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

class Vsb2AstWire {
  Vsb2AstWire(this.id);
  final String id;

  static String get kind => 'wire';
  static int counter = 0;
}

const _entry = 'package:p/main.dart';

SSimpleIdentifier _id(String n) =>
    SSimpleIdentifier(offset: 0, length: n.length, name: n);

SSimpleStringLiteral _str(String v) =>
    SSimpleStringLiteral(offset: 0, length: v.length + 2, value: v);

SArgumentList _args([List<SExpression> a = const []]) =>
    SArgumentList(offset: 0, length: 0, arguments: a);

/// `<target>.<name>(<arguments>)`
SMethodInvocation _call(
  SExpression? target,
  String name, [
  List<SExpression> arguments = const [],
]) => SMethodInvocation(
  offset: 0,
  length: 0,
  target: target,
  operator: target == null ? null : '.',
  methodName: _id(name),
  argumentList: _args(arguments),
);

/// `<prefix>.<name>`
SPrefixedIdentifier _dot(String prefix, String name) => SPrefixedIdentifier(
  offset: 0,
  length: 0,
  prefix: _id(prefix),
  identifier: _id(name),
);

/// `<target>.id`
SPropertyAccess _idOf(SExpression target) => SPropertyAccess(
  offset: 0,
  length: 0,
  target: target,
  operator: '.',
  propertyName: _id('id'),
);

/// `{'id': <v>}`
SSetOrMapLiteral _map(String v) => SSetOrMapLiteral(
  offset: 0,
  length: 0,
  isMap: true,
  elements: [
    SMapLiteralEntry(offset: 0, length: 0, key: _str('id'), value: _str(v)),
  ],
);

/// The bridge the generator emits for tom_d4rt_ast's own `BridgedClass` type.
BridgedClass _runtimeTypeBridge() => BridgedClass(
  nativeType: BridgedClass,
  name: 'BridgedClass',
  isAssignable: (v) => v is BridgedClass,
  getters: {'name': (visitor, target) => (target as BridgedClass).name},
);

Object? _run(SExpression result, {bool withRuntimeTypeBridge = true}) {
  final runner = D4rtRunner();
  if (withRuntimeTypeBridge) {
    runner.registerBridgedClass(_runtimeTypeBridge(), 'package:g/g.dart');
  }
  runner.registerBridgedClass(
    BridgedClass(
      nativeType: Vsb2AstWire,
      name: 'Vsb2AstWire',
      isAssignable: (v) => v is Vsb2AstWire,
      constructors: {
        '': (visitor, positional, named) =>
            Vsb2AstWire(positional.single as String),
        'named': (visitor, positional, named) => Vsb2AstWire('named'),
      },
      getters: {'id': (visitor, target) => (target as Vsb2AstWire).id},
      staticMethods: {
        'fromMap': (visitor, positional, named, typeArgs) => Vsb2AstWire(
          '${(positional.single as Map<Object?, Object?>)['id']}',
        ),
      },
      staticGetters: {
        'kind': (visitor) => Vsb2AstWire.kind,
        'counter': (visitor) => Vsb2AstWire.counter,
      },
      staticSetters: {
        'counter': (visitor, value) => Vsb2AstWire.counter = value as int,
      },
    ),
    'package:g/g.dart',
  );
  return runner.executeBundle(
    AstBundle(
      entryPointUri: _entry,
      modules: {
        _entry: SCompilationUnit(
          offset: 0,
          length: 0,
          directives: [
            SImportDirective(
              offset: 0,
              length: 0,
              uri: _str('package:g/g.dart'),
            ),
          ],
          declarations: [
            SFunctionDeclaration(
              offset: 0,
              length: 0,
              name: _id('main'),
              functionExpression: SFunctionExpression(
                offset: 0,
                length: 0,
                parameters: SFormalParameterList(offset: 0, length: 0),
                body: SExpressionFunctionBody(
                  offset: 0,
                  length: 0,
                  expression: result,
                ),
              ),
            ),
          ],
        ),
      },
    ),
  );
}

void main() {
  group('vsbrunner2/AST: statics with a BridgedClass bridge registered', () {
    final fromMap = _call(_id('Vsb2AstWire'), 'fromMap', [_map('a')]);

    test('VSB2A-0: the control - without the bridge the call resolves '
        '[2026-12-02]', () {
      expect(_run(_idOf(fromMap), withRuntimeTypeBridge: false), 'a');
    });

    test('VSB2A-1: a static method and a static tear-off of a bridged class '
        '[2026-12-02]', () {
      expect(_run(_idOf(fromMap)), 'a');
      expect(
        _run(
          _idOf(
            SFunctionExpressionInvocation(
              offset: 0,
              length: 0,
              function: _dot('Vsb2AstWire', 'fromMap'),
              argumentList: _args([_map('b')]),
            ),
          ),
        ),
        'b',
      );
    });

    test('VSB2A-2: named and unnamed constructors of a bridged class '
        '[2026-12-02]', () {
      expect(_run(_idOf(_call(_id('Vsb2AstWire'), 'named'))), 'named');
      expect(_run(_idOf(_call(null, 'Vsb2AstWire', [_str('c')]))), 'c');
    });

    test('VSB2A-3: a static getter and a static setter of a bridged class '
        '[2026-12-02]', () {
      expect(_run(_dot('Vsb2AstWire', 'kind')), 'wire');
      _run(
        SAssignmentExpression(
          offset: 0,
          length: 0,
          leftHandSide: _dot('Vsb2AstWire', 'counter'),
          operator: '=',
          rightHandSide: SIntegerLiteral(offset: 0, length: 1, value: 5),
        ),
      );
      expect(Vsb2AstWire.counter, 5);
      expect(_run(_dot('Vsb2AstWire', 'counter')), 5);
    });
  });
}
