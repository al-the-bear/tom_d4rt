// ghissues93 - GitHub #18 follow-up: the receivers a bridged extension
// adapter binds its type parameters for, one case per source of the binding.
//
// Run natively (imported by tom_d4rt's test), by tom_d4rt from source and by
// tom_d4rt_ast from the bundles tom_ast_generator's
// `tool/write_ghissues93_fixtures.dart` writes. `kind.dart` is the bridged
// library: in the interpreters `kind()` and `boxKind()` answer the binding
// and where it came from, natively the bound types.

import 'kind.dart';

/// A script generic class: its instances carry their type arguments.
class Box<T> {}

/// The interpreted path: an extension the script declares binds its type
/// parameters through `bindExtensionTypeParameters`, unchanged.
extension SourceKind<K, V> on Map<K, V> {
  String sourceKind() => '$K, $V';
}

Map<String, int> _make() => {'a': 1};

String _kindOf(Map<String, int> m) => m.kind();

/// The issue's `probe()`: one map, an untyped and a written view.
List<String> probe() {
  final inferred = {'a': null};
  Map<dynamic, dynamic> explicitWide = inferred;
  return [inferred.kind(), explicitWide.kind()];
}

String inferred() {
  final m = {'a': null};
  return m.kind();
}

String explicitWide() {
  final inferred = {'a': null};
  Map<dynamic, dynamic> explicitWide = inferred;
  return explicitWide.kind();
}

String typedLiteral() {
  final m = <String, int>{};
  return m.kind();
}

String typedLocal() {
  final Map<String, int> m = {};
  return m.kind();
}

String typedParameter() => _kindOf({'a': 1});

String override() {
  final m = {'a': null};
  return Kind<String, Null>(m).kind();
}

String callResult() => _make().kind();

String nativeWideMap() {
  final m = nativeWide();
  return m.kind();
}

String nativeTypedMap() {
  final m = nativeTyped();
  return m.kind();
}

String boxUnwritten() => boxKind(Box());

String boxWritten() => boxKind(Box<int>());

String boxWrittenDynamic() => boxKind(Box<dynamic>());

List<String> sourceExtension() {
  final inferred = {'a': null};
  Map<dynamic, dynamic> wide = inferred;
  final typed = <String, int>{};
  return [inferred.sourceKind(), wide.sourceKind(), typed.sourceKind()];
}

/// Every case by name, in this order in the tests.
const Map<String, Object? Function()> cases = {
  'probe': probe,
  'inferred': inferred,
  'explicitWide': explicitWide,
  'typedLiteral': typedLiteral,
  'typedLocal': typedLocal,
  'typedParameter': typedParameter,
  'override': override,
  'callResult': callResult,
  'nativeWideMap': nativeWideMap,
  'nativeTypedMap': nativeTypedMap,
  'boxUnwritten': boxUnwritten,
  'boxWritten': boxWritten,
  'boxWrittenDynamic': boxWrittenDynamic,
  'sourceExtension': sourceExtension,
};
