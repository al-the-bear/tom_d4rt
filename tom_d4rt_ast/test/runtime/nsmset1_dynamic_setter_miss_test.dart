// nsmset1 - an assignment through `dynamic` to a name nothing declares calls
// noSuchMethod, as native Dart does: Object's throws NoSuchMethodError, a
// declared or inherited one (interpreted, from a mixin, or a bridged
// superclass's) answers with a setter Invocation. Declared fields and setters
// are assigned as before, and a `super.x` parameter is still kept on an
// instance with no native super-object (Bug-96b). The AST twin of tom_d4rt's
// `test/nsmset1_dynamic_setter_miss_test.dart`.
//
// The cases are tom_d4rt's `test/fixtures/nsmset1/cases.dart`, bundled
// parse-only and resolved by tom_ast_generator's
// `tool/write_nsmset1_fixtures.dart`. [_native] is what native Dart answers
// for each case (tom_d4rt's test asserts the same by importing the fixture).

import 'dart:convert';
import 'dart:io';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

abstract class Nsm1Sentinel {
  const Nsm1Sentinel();

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('sentinel: ${_describe(invocation)}');
}

class Nsm1NativeSentinel extends Nsm1Sentinel {
  const Nsm1NativeSentinel();
}

abstract class Nsm1Labelled {
  const Nsm1Labelled({this.label});

  final String? label;
}

String _describe(Invocation i) {
  final kind = i.isSetter ? 'setter' : (i.isGetter ? 'getter' : 'method');
  return '$kind ${i.memberName} ${i.positionalArguments}';
}

AstBundle _bundle(String mode) => AstBundle.fromBytes(
  AstBundle.fromJson(
    jsonDecode(
          File(
            'test/runtime/fixtures/nsmset1_$mode.bundle.json',
          ).readAsStringSync(),
        )
        as Map<String, dynamic>,
  ).toBytes(),
);

D4rtRunner _runner() => D4rtRunner()
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Nsm1Sentinel,
      name: 'Nsm1Sentinel',
      isAbstract: true,
      constructors: {
        '': (visitor, positional, named) => const Nsm1NativeSentinel(),
      },
      methods: {
        'noSuchMethod': (visitor, target, positional, named, typeArgs) =>
            (target as Nsm1Sentinel).noSuchMethod(
              positional.single as Invocation,
            ),
      },
    ),
    'package:p/sentinel.dart',
  )
  ..registerBridgedClass(
    BridgedClass(
      nativeType: Nsm1Labelled,
      name: 'Nsm1Labelled',
      isAbstract: true,
      getters: {'label': (visitor, target) => (target as Nsm1Labelled).label},
    ),
    'package:p/sentinel.dart',
  );

const Map<String, String> _native = {
  'objectWrite': 'NoSuchMethodError',
  'objectWriteGetterOnly': 'NoSuchMethodError',
  'objectCascade': 'NoSuchMethodError',
  'objectCompound': 'NoSuchMethodError',
  'objectNullAware': 'NoSuchMethodError',
  'objectWriteThenRead': 'NoSuchMethodError; NoSuchMethodError',
  'declaredWrite': 'setter Symbol("other=") [5]',
  'declaredCascade':
      'setter Symbol("other=") [1]; setter Symbol("another=") [2]',
  'declaredCompound': 'getter Symbol("other") []; setter Symbol("other=") [11]',
  'inheritedInterpreted': 'setter Symbol("other=") [3]',
  'fromMixin': 'setter Symbol("other=") [4]',
  'bridgedSuperclass': 'sentinel: setter Symbol("other=") [1]',
  'declaredMembers': '2 3 4 10 6 7',
  'superParameterKept': 'label=a',
};

void main() {
  test('NSM1A-00: both bundles name every case function the expected answers '
      'list [2026-12-09]', () {
    expect(_native, hasLength(14));
    for (final mode in ['parse_only', 'resolved']) {
      final json = File(
        'test/runtime/fixtures/nsmset1_$mode.bundle.json',
      ).readAsStringSync();
      for (final name in _native.keys) {
        expect(json, contains('"$name"'), reason: '$mode bundle lacks $name');
      }
    }
  });

  for (final mode in ['parse_only', 'resolved']) {
    group('nsmset1/AST ($mode): a dynamic write to an undeclared name calls '
        'noSuchMethod', () {
      final bundle = _bundle(mode);
      var n = 0;
      for (final MapEntry(key: name, value: expected) in _native.entries) {
        n++;
        test('NSM1A-${n.toString().padLeft(2, '0')}: $name answers native '
            "Dart's result [2026-12-09]", () {
          final runner = _runner();
          try {
            expect(runner.executeBundle(bundle, name: name), expected);
          } finally {
            runner.dispose();
          }
        });
      }
    });
  }
}
