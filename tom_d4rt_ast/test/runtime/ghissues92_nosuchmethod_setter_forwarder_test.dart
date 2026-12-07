// ghissues92 - GitHub #13 (setter follow-up): an interface setter a class
// does not implement reaches the noSuchMethod it declares or inherits, in
// tom_d4rt_ast.
//
// The twin of tom_d4rt's `test/ghissues92_nosuchmethod_setter_forwarder_test.dart`
// (the cause and the fix are described there). The cases are tom_d4rt's
// `test/fixtures/ghissues92/cases.dart`, bundled parse-only and resolved by
// tom_ast_generator's `tool/write_ghissues92_fixtures.dart`; their
// `sentinel.dart` is the bridged `Gh92Sentinel` below, registered under
// `package:p/sentinel.dart`. The expected answers are native Dart's
// (2026-12-07), the ones tom_d4rt's test takes from importing the fixture.

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

/// tom_d4rt's `test/fixtures/ghissues92/sentinel.dart`, the same class.
abstract class Gh92Sentinel {
  const Gh92Sentinel();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('sentinel: ${_describe(invocation)}');
}

class Gh92NativeSentinel extends Gh92Sentinel {
  const Gh92NativeSentinel();
}

String _describe(Invocation i) {
  final kind = i.isSetter ? 'setter' : (i.isGetter ? 'getter' : 'method');
  return '$kind ${i.memberName} ${i.positionalArguments}';
}

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/ghissues92_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Gh92Sentinel,
      name: 'Gh92Sentinel',
      isAbstract: true,
      constructors: {
        '': (visitor, positional, named) => const Gh92NativeSentinel(),
      },
      methods: {
        'noSuchMethod': (visitor, target, positional, named, typeArgs) =>
            (target as Gh92Sentinel).noSuchMethod(
              positional.single as Invocation,
            ),
      },
    ),
    'package:p/sentinel.dart',
  );

const Map<String, String> _native = {
  'methodRead': 'sentinel: method Symbol("read") []',
  'getterRead': 'sentinel: getter Symbol("amount") []',
  'setterWrite': 'sentinel: setter Symbol("amount=") [1]',
  'compoundWrite': 'sentinel: getter Symbol("amount") []',
  'cascadeWrite': 'sentinel: setter Symbol("amount=") [1]',
  'throughInterfaceType': 'sentinel: setter Symbol("amount=") [2]',
  'ownSetter': 'setter Symbol("amount=") [1]',
  'ownCascadeNullAwareCompound':
      'setter Symbol("amount=") [2]; getter Symbol("slot") []; setter Symbol("slot=") [3]; getter Symbol("amount") []; setter Symbol("amount=") [6]',
  'ownAssignmentValue': '4; setter Symbol("amount=") [4]',
  'inheritedInterpretedSetter': 'setter Symbol("amount=") [6]',
  'abstractSuperSetter':
      'setter Symbol("width=") [3]; setter Symbol("width=") [4]',
  'interfaceFieldSetter': 'sentinel: setter Symbol("count=") [1]',
  'superInterfaceSetter': 'sentinel: setter Symbol("amount=") [2]',
  'mixinAbstractSetter': 'sentinel: setter Symbol("mode=") [5]',
  'declaredField': '3',
  'declaredSetter': 'set 7; set 8',
  'inheritedField': '9',
  'abstractMixinOverConcreteSuper': 'base set 3; base set 4; get 1; base touch',
  'abstractMixinOverConcreteSuperWithNoSuchMethod':
      'base set 3; base set 4; get 1; base touch',
};

void main() {
  test('GH92A-00: both bundles name every case function the expected answers '
      'list [2026-12-07]', () {
    expect(_native, hasLength(19));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/ghissues92_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group(
      'ghissues92/AST ($mode): an interface setter reaches noSuchMethod',
      () {
        final bundle = _bundle(mode);
        var n = 0;
        for (final MapEntry(key: name, value: expected) in _native.entries) {
          n++;
          test('GH92A-${n.toString().padLeft(2, '0')}: $name answers native '
              "Dart's result [2026-12-07]", () {
            final runner = _runner();
            try {
              expect(runner.executeBundle(bundle, name: name), expected);
            } finally {
              runner.dispose();
            }
          });
        }
      },
    );
  }

  test("GH92A-20: Object's noSuchMethod satisfies no interface setter - the "
      'class is still refused at construction [2026-12-07]', () {
    final runner = _runner();
    try {
      expect(
        () => runner.executeBundle(_bundle('object_only')),
        throwsA(
          predicate(
            (Object e) =>
                e.toString().contains('Missing concrete implementation'),
            'refused as incomplete',
          ),
        ),
      );
    } finally {
      runner.dispose();
    }
  });
}
