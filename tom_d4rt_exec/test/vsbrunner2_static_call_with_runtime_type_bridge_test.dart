// vsbrunner2 - a static call on a class goes to the instance path when a
// bridge for the interpreter's own `BridgedClass` type is registered.
//
// A package whose public API holds a `BridgedClass` value (tom_vscode_bridge
// exported `final BridgedClass vsCodeBridgeDefinition`) gets a generated
// bridge whose native type is tom_d4rt's `BridgedClass`. A class reference in
// a script evaluates to the interpreter's own `BridgedClass` (or
// `InterpretedClass`) object, and `toBridgedInstance` wrapped that object as
// an instance of the `BridgedClass` bridge before the static branch was
// reached: `Wire.fromMap(m)` threw `Bridged class 'BridgedClass' has no
// instance method named 'fromMap'`. The interpreter's own runtime types
// (`RuntimeType`) are now never wrapped as bridged instances. The AST twin:
// `tom_d4rt_ast/test/runtime/vsbrunner2_static_call_with_runtime_type_bridge_test.dart`.
library;

import 'package:test/test.dart';
import 'package:tom_d4rt_exec/d4rt.dart';

class Vsb2Wire {
  Vsb2Wire(this.id);
  final String id;

  static Vsb2Wire fromMap(Map<Object?, Object?> m) => Vsb2Wire('${m['id']}');
  static String get kind => 'wire';
  static int counter = 0;
}

enum Vsb2Mode { a, b }

/// The bridge the generator emits for tom_d4rt's own `BridgedClass` type.
BridgedClass _runtimeTypeBridge() => BridgedClass(
  nativeType: BridgedClass,
  name: 'BridgedClass',
  isAssignable: (v) => v is BridgedClass,
  getters: {'name': (visitor, target) => (target as BridgedClass).name},
);

Object? _run(String body, {bool withRuntimeTypeBridge = true}) {
  final d4rt = D4rt();
  if (withRuntimeTypeBridge) {
    d4rt.registerBridgedClass(_runtimeTypeBridge(), 'package:g/g.dart');
  }
  d4rt
    ..registerBridgedClass(
      BridgedClass(
        nativeType: Vsb2Wire,
        name: 'Vsb2Wire',
        isAssignable: (v) => v is Vsb2Wire,
        constructors: {
          '': (visitor, positional, named) =>
              Vsb2Wire(positional.single as String),
          'named': (visitor, positional, named) => Vsb2Wire('named'),
        },
        getters: {'id': (visitor, target) => (target as Vsb2Wire).id},
        staticMethods: {
          'fromMap': (visitor, positional, named, typeArgs) =>
              Vsb2Wire.fromMap(positional.single as Map<Object?, Object?>),
        },
        staticGetters: {
          'kind': (visitor) => Vsb2Wire.kind,
          'counter': (visitor) => Vsb2Wire.counter,
        },
        staticSetters: {
          'counter': (visitor, value) => Vsb2Wire.counter = value as int,
        },
      ),
      'package:g/g.dart',
    )
    ..registerBridgedEnum(
      BridgedEnumDefinition<Vsb2Mode>(name: 'Vsb2Mode', values: Vsb2Mode.values),
      'package:g/g.dart',
    );
  return d4rt.execute(
    library: 'package:p/main.dart',
    sources: {
      'package:p/main.dart':
          "import 'package:g/g.dart';\n\n"
          'class Local {\n'
          '  static int twice(int x) => x * 2;\n'
          "  static String get tag => 'local';\n"
          '  Local.named();\n'
          '}\n\n'
          'Object? main() {\n$body\n}\n',
    },
  );
}

void main() {
  group('vsbrunner2: statics with a BridgedClass bridge registered', () {
    test('VSB2-0: the control - without the bridge the calls resolve '
        '[2026-12-02]', () {
      expect(
        _run(
          "  return Vsb2Wire.fromMap({'id': 'a'}).id;",
          withRuntimeTypeBridge: false,
        ),
        'a',
      );
    });

    test('VSB2-1: a static method and a static tear-off of a bridged class '
        '[2026-12-02]', () {
      expect(_run("  return Vsb2Wire.fromMap({'id': 'a'}).id;"), 'a');
      expect(
        _run("  final f = Vsb2Wire.fromMap;\n  return f({'id': 'b'}).id;"),
        'b',
      );
    });

    test('VSB2-2: named and unnamed constructors of a bridged class '
        '[2026-12-02]', () {
      expect(_run('  return Vsb2Wire.named().id;'), 'named');
      expect(_run("  return Vsb2Wire('c').id;"), 'c');
    });

    test('VSB2-3: a static getter and a static setter of a bridged class '
        '[2026-12-02]', () {
      expect(_run('  return Vsb2Wire.kind;'), 'wire');
      expect(
        _run('  Vsb2Wire.counter = 5;\n  return Vsb2Wire.counter;'),
        5,
      );
    });

    test('VSB2-4: a class reference held in a variable compares equal '
        '[2026-12-02]', () {
      expect(
        _run('  final t = Vsb2Wire;\n  return t == Vsb2Wire;'),
        isTrue,
      );
    });

    test('VSB2-5: an interpreted class and a bridged enum are unaffected '
        '[2026-12-02]', () {
      expect(_run('  return Local.twice(4);'), 8);
      expect(_run('  return Local.tag;'), 'local');
      expect(_run('  return Local.named() is Local;'), isTrue);
      expect(_run('  return Vsb2Mode.values.length;'), 2);
      expect(_run('  return Vsb2Mode.b.name;'), 'b');
    });
  });
}
