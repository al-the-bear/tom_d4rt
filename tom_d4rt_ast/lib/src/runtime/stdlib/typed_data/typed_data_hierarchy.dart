import 'package:tom_d4rt_ast/runtime.dart';

/// Supertype edges for the whole `dart:typed_data` hierarchy.
///
/// Bridges are registered flat and dispatch is per-bridge, so without these
/// edges a typed-data view knows nothing about the interfaces it implements:
///
///   * **`is TypedData`** needs the root bridge, [TypedDataTypedData], plus the
///     edges here; without the root the test raises
///     `Undefined variable: TypedData` instead of answering.
///   * **`is Iterable` would answer false** on all eleven views without the
///     edges.
///   * **`is List` answers TRUE even with no edge.** This is the part worth
///     understanding before touching this file, because a "fix" aimed at
///     `is List` would be aimed at nothing. `BridgedClass.isSubtypeOf` falls
///     back to asking the *target's* `isAssignable` about the native value, and
///     the `List` bridge carries `isAssignable: (v) => v is List`. A native
///     `Uint8List` is a native `List`, so the fallback answers true.
///     `Iterable`'s bridge has no predicate, which is the entire reason the two
///     behave differently.
///
/// `-> List` is therefore declared here for correctness, not for behaviour: it
/// makes the hierarchy readable on its own terms instead of depending on the
/// `List` bridge keeping a predicate it is under no obligation to keep.
///
/// Expressed as registry edges and deliberately NOT by widening any
/// `isAssignable`, for the reason spelled out on `CollectionHierarchyCollection`
/// — the predicate decides bridge *ownership*, so a supertype claiming
/// assignability could quietly steal dispatch from the concrete views.
///
/// One edge per SDK `implements`, and `Iterable` is NOT among them: it is
/// reached by following `List -> Iterable`, which `CoreHierarchyCore` declares
/// because the `dart:core` types it describes live there. A script importing
/// only `dart:typed_data` therefore reaches `Iterable` without any view
/// restating the closure, because `isSubtypeOf` reads the full closure.
///
/// `ByteData` is the member of this hierarchy that is NOT a list — it
/// implements `TypedData` and nothing else — which is what makes it the case
/// that proves these are real edges rather than the `List` fallback in
/// disguise. `ByteBuffer` and `BytesBuilder` are deliberately absent: neither
/// implements `TypedData`, however much they look like they should.
///
/// The registry keys on NAME, so `register()` must run after the bridges that
/// these names refer to are defined.
class TypedDataHierarchyTypedData {
  static void register() {
    BridgedClass.registerSupertypes(const {
      // The eleven list views. `abstract class Uint8List implements List<int>,
      // TypedData` — two edges, and `Iterable` is reached by following
      // `List -> Iterable` in `CoreHierarchyCore` rather than being restated.
      'Uint8List': ['TypedData', 'List'],
      'Uint8ClampedList': ['TypedData', 'List'],
      'Uint16List': ['TypedData', 'List'],
      'Uint32List': ['TypedData', 'List'],
      'Uint64List': ['TypedData', 'List'],
      'Int8List': ['TypedData', 'List'],
      'Int16List': ['TypedData', 'List'],
      'Int32List': ['TypedData', 'List'],
      'Int64List': ['TypedData', 'List'],
      'Float32List': ['TypedData', 'List'],
      'Float64List': ['TypedData', 'List'],
      // `ByteData` implements `TypedData` without implementing `List`.
      'ByteData': ['TypedData'],
    });
  }
}
