// ghissues93 - the bridged library `package:p/kind.dart` of `cases.dart`.
//
// Natively it is the real library the cases import. The interpreters register
// it as bridges: `Kind` as a `BridgedExtensionDefinition` whose adapter
// answers the binding `bindExtensionTypeParametersWithSource` gives, and the
// functions as native top-level functions (`boxKind` answers the binding of
// `T` in `Box<T>` for its argument). tom_ast_generator's
// `tool/write_ghissues93_fixtures.dart` gives it to the analyzer as the
// declaration stub of that bridged library.

/// The issue's extension: an adapter binds `K, V` from `on Map<K, V>`.
extension Kind<K, V> on Map<K, V> {
  String kind() => '$K, $V';
}

/// Binds `T` from `Box<T>` (the cases' script class) for [box]: an
/// interpreted generic instance's type arguments. (A bridged extension on
/// `Object` would be the natural form, but it does not apply to an
/// interpreted instance yet: the todo
/// objext1_algb-extension-on-object-interpreted-instances.)
String boxKind(Object box) => '${box.runtimeType}';

/// A native `Map<dynamic, dynamic>`, as a bridge may return one.
Map<dynamic, dynamic> nativeWide() => <dynamic, dynamic>{'a': 1};

/// A native `Map<String, int>`.
Map<String, int> nativeTyped() => <String, int>{'a': 1};
