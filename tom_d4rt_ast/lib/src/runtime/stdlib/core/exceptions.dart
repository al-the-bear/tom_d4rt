import 'package:tom_d4rt_ast/runtime.dart';

/// Declares the `dart:core` **exception** chain to the subtype registry.
///
/// The sibling of `ErrorHierarchyCore`. Without it
/// `FormatException('x') is Exception` answers `false`, and so does the same
/// question about every other bridged exception in the workspace.
///
/// The place scripts ask it most — `on Exception catch (e)` — goes through the
/// type test like every other catch clause, so without these edges
/// `on Exception` would not catch a thrown `FormatException`.
///
/// Registry edges are the whole fix — no `isAssignable` is added to the
/// `Exception` bridge. That distinction is load-bearing. `isAssignable` decides
/// which bridge *owns* a native object, so putting one on a root type makes the
/// root match every value in its hierarchy and steal member dispatch from its
/// own subtypes (the failure `ConvertHierarchyConvert` documents for
/// `ChunkedConversionSink`). The registry feeds `isSubtypeOf` only, so
/// `FormatException` keeps its `message` / `source` / `offset` getters and
/// merely gains a truthful answer about its supertype.
///
/// Each edge is declared ONCE, as the SDK declares it; the closure is computed
/// by the registry walk.
class ExceptionHierarchyCore {
  static void register() {
    BridgedClass.registerSupertypes(const {
      'FormatException': ['Exception'],
      'TimeoutException': ['Exception'],
      'IsolateSpawnException': ['Exception'],

      // The `dart:io` chain. It is declared here rather than in
      // `IoHierarchyIo` because `IOException` is where it meets `dart:core`,
      // and splitting a hierarchy across two registrars is how an edge goes
      // missing. `IOException` itself carries an `isAssignable` (see
      // `IOExceptionIo`) — safe only because every leaf below declares its hop
      // up, which is what lets `_filterToMostSpecific` keep preferring the leaf.
      'IOException': ['Exception'],
      'FileSystemException': ['IOException'],
      'SocketException': ['IOException'],
      'HttpException': ['IOException'],
      // `class WebSocketException implements IOException`. A sibling of
      // `HttpException` rather than a child of it, despite arriving through the
      // same `dart:_http` re-export: a failed upgrade is not an HTTP error, and
      // declaring the extra hop would make `on HttpException` swallow it.
      'WebSocketException': ['IOException'],
      // `class RedirectException implements HttpException` — one hop, not two.
      // The reach to `IOException` and `Exception` is the registry walk's job.
      'RedirectException': ['HttpException'],
      'PathAccessException': ['FileSystemException'],
      'PathExistsException': ['FileSystemException'],
      'PathNotFoundException': ['FileSystemException'],
    });
  }
}

class ExceptionCore {
  static BridgedClass get definition => BridgedClass(
    nativeType: Exception,
    name: 'Exception',
    // Kept although only partly reached (the fraction is pinned by
    // `test/scc24_native_name_coverage_test.dart`), and fully reached for
    // `Exception('x')`, whose `_Exception` has no bridge of its own.
    typeParameterCount: 0,
    constructors: {
      '': (visitor, positionalArgs, namedArgs) {
        final message = positionalArgs.isNotEmpty
            ? positionalArgs[0] as String?
            : null;
        return Exception(message);
      },
    },
    methods: {
      'toString': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as Exception).toString();
      },
    },
    getters: {
      'hashCode': (visitor, target) => (target as Exception).hashCode,
      'runtimeType': (visitor, target) => (target as Exception).runtimeType,
    },
  );
}

class FormatExceptionCore {
  static BridgedClass get definition => BridgedClass(
    nativeType: FormatException,
    name: 'FormatException',
    isAssignable: (v) => v is FormatException,
    typeParameterCount: 0,
    constructors: {
      // `FormatException([String message = "", this.source,
      // this.offset])` — three POSITIONAL parameters, none of them named. This
      // adapter used to read `source` and `offset` out of `namedArgs`, so the
      // only spelling that could set them was one Dart does not accept, and the
      // legal spelling silently dropped both. Extra positional arguments are
      // discarded rather than reported as an arity error, so
      // `FormatException('bad', 'src', 2)` produced an exception that looked
      // right until something read `.offset`.
      //
      // Passing them through also restores `toString()`, which the SDK builds
      // from all three: `FormatException: bad (at character 3)` followed by the
      // source line and a caret. With the arguments dropped it could only ever
      // print the message.
      '': (visitor, positionalArgs, namedArgs) {
        final message = positionalArgs.isNotEmpty
            ? positionalArgs[0] as String
            : '';
        final source = positionalArgs.length > 1 ? positionalArgs[1] : null;
        final offset = positionalArgs.length > 2
            ? positionalArgs[2] as int?
            : null;
        return FormatException(message, source, offset);
      },
    },
    methods: {
      'toString': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as FormatException).toString();
      },
    },
    getters: {
      'message': (visitor, target) => (target as FormatException).message,
      'source': (visitor, target) => (target as FormatException).source,
      'offset': (visitor, target) => (target as FormatException).offset,
      'hashCode': (visitor, target) => (target as FormatException).hashCode,
      'runtimeType': (visitor, target) =>
          (target as FormatException).runtimeType,
    },
  );
}
