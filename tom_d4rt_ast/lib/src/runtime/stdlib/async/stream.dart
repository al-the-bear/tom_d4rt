import 'dart:async';
import 'package:tom_d4rt_ast/runtime.dart';

import '../error_handler_args.dart';
import '../run_action.dart';
import '../stream_listen.dart';
import '../stream_transformer_arg.dart';

/// Hand [source] to [transformer], coercing the stream's ELEMENT type when the
/// transformer needs one the interpreter never produces.
///
/// A script's streams are natively `Stream<dynamic>` carrying `List<Object?>`
/// chunks: the interpreter's values are dynamically typed and each bridge
/// coerces at its own boundary. So `utf8.decoder` — a
/// `StreamTransformer<List<int>, String>` — rejects a stream a script built,
/// and the rejection arrives as a host `_TypeError` naming the internal
/// `_MultiStream` class, which a script author cannot act on.
///
/// WHY NOT `transformer.cast()`, which is what the two `Socket.transform`
/// adapters use. Those know their target's element type statically
/// (`Stream<Uint8List>`), so the cast is computed against it. Here the target
/// is a bare `Stream`, and a blanket `.cast()` inverts the problem: a
/// genuinely typed stream — `File.openRead()`, an `HttpClientResponse` — then
/// rejects the `CastConverter<List<int>, String, dynamic, dynamic>` it is
/// handed, because `Stream<List<int>>.transform` wants a transformer whose
/// input really is `List<int>`. Measured both ways round.
///
/// Coercing the SOURCE has neither failure: [D4.coerceByteStream] returns an
/// already-correct stream untouched and maps a script's chunks element-wise,
/// which the cast could not do either — a `List<Object?>` holding ints is not
/// a `List<int>` and `cast` fails per chunk at the first event.
///
/// The two element types tested are the two the bridged transformers take:
/// `dart:convert`'s codecs are `List<int>` <-> `String` in both directions.
/// Anything else — a script transformer built from `bind`,
/// `StreamTransformer.fromHandlers`, `WebSocketTransformer` over an
/// `HttpServer` — has an input type the interpreter's own values already
/// satisfy, and goes through untouched.
Stream<Object?> _bindTransformer(
  Stream source,
  StreamTransformer transformer,
  String member,
) {
  if (transformer is StreamTransformer<List<int>, Object?>) {
    return transformer.bind(D4.coerceByteStream(source, member));
  }
  if (transformer is StreamTransformer<String, Object?>) {
    return transformer.bind(
      source is Stream<String> ? source : source.cast<String>(),
    );
  }
  // `bind`, not `source.transform`. `transform` is exactly
  // `transformer.bind(this)`, but its parameter is `StreamTransformer<T, S>`
  // for the SOURCE's `T`, so a natively typed stream (`Stream<Socket>`,
  // `Stream<FileSystemEntity>`) rejected the `StreamTransformer<dynamic,
  // dynamic>` a script builds with `fromHandlers` before any event flowed.
  // `bind` takes the stream as its argument instead, and every stream is a
  // `Stream<dynamic>`. A transformer with a genuinely narrower input still
  // rejects a stream it cannot read — this widens nothing.
  return transformer.bind(source);
}

class StreamAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: Stream,
    name: 'Stream',
    typeParameterCount: 1,
    nativeNames: [
      // Public, unlike every other entry here: `StreamView` has its own
      // bridge for the constructor, but its instances must dispatch to
      // THIS bridge or they lose the whole inherited Stream surface. See
      // [StreamViewAsync] for the reasoning.
      'StreamView',
      // Two native names that are no Stream are deliberately absent. Measured
      // with the SDK: `_StreamIterator` is what `StreamIterator(...)` returns,
      // and `_HandlerEventSink` implements `EventSink`. The first never reaches
      // this bridge, because its name reaches `StreamIterator` first; the
      // second would — it is also on `EventSink`'s list, and registration order
      // would pick this one.
    ],
    constructors: {},
    staticMethods: {
      'value': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.value', atMost: 1);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException('Stream.value requires one argument.');
        }
        return Stream.value(positionalArgs[0]);
      },
      'error': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.error', atMost: 2);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'Stream.error requires at least one argument.',
          );
        }
        final error = positionalArgs[0];
        if (error == null) {
          throw RuntimeD4rtException('Stream.error requires a non-null error.');
        }
        final stackTrace = positionalArgs.length > 1
            ? positionalArgs[1] as StackTrace?
            : null;
        return Stream.error(error, stackTrace);
      },
      'empty': (visitor, positionalArgs, namedArgs, _) {
        final broadcast = namedArgs['broadcast'] as bool? ?? true;
        return Stream.empty(broadcast: broadcast);
      },
      'fromIterable': (visitor, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Iterable) {
          throw RuntimeD4rtException(
            'Stream.fromIterable requires an Iterable argument.',
          );
        }
        return Stream.fromIterable(positionalArgs[0] as Iterable);
      },
      'periodic': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.periodic', atMost: 2);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Duration) {
          throw RuntimeD4rtException(
            'Stream.periodic requires a Duration argument.',
          );
        }
        final callback = positionalArgs.length > 1
            ? positionalArgs[1] as Callable?
            : null;
        return Stream.periodic(
          positionalArgs[0] as Duration,
          callback == null ? null : (i) => runAction(visitor, callback, [i]),
        );
      },
      'fromFuture': (visitor, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Future) {
          throw RuntimeD4rtException(
            'Stream.fromFuture requires a Future argument.',
          );
        }
        return Stream.fromFuture(positionalArgs[0] as Future);
      },
      'fromFutures': (visitor, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Iterable) {
          throw RuntimeD4rtException(
            'Stream.fromFutures requires an Iterable argument.',
          );
        }
        return Stream.fromFutures((positionalArgs[0] as Iterable).cast());
      },
      'multi': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.multi', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.multi requires an onListen function.',
          );
        }
        final onListen = positionalArgs[0] as Callable;
        final isBroadcast = namedArgs['isBroadcast'] as bool? ?? false;
        return Stream.multi(
          (controller) => runAction<void>(visitor, onListen, [controller]),
          isBroadcast: isBroadcast,
        );
      },
      'eventTransformed': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.eventTransformed', atMost: 2);
        if (positionalArgs.length < 2) {
          throw RuntimeD4rtException(
            'Stream.eventTransformed requires source and mapSink.',
          );
        }
        final source = positionalArgs[0] as Stream;
        final mapSink = positionalArgs[1] as Callable;
        return Stream.eventTransformed(source, (sink) {
          runAction<void>(visitor, mapSink, [sink]);
          return sink;
        });
      },
      'castFrom': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.castFrom', atMost: 1);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'Stream.castFrom requires a source stream.',
          );
        }
        return Stream.castFrom(positionalArgs[0] as Stream);
      },
    },
    methods: {
      'listen': (visitor, target, positionalArgs, namedArgs, _) =>
          bridgedStreamListen(
            visitor,
            target as Stream,
            positionalArgs,
            namedArgs,
          ),
      'map': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.map', atMost: 1);
        final mapper = positionalArgs[0];
        if (mapper is! Callable) {
          throw RuntimeD4rtException(
            'Stream.map requires an Function mapper argument.',
          );
        }
        return (target as Stream).map(
          (event) => runAction<dynamic>(visitor, mapper, [event]),
        );
      },
      'where': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.where', atMost: 1);
        final predicate = positionalArgs[0];
        if (predicate is! Callable) {
          throw RuntimeD4rtException(
            'Stream.where requires an Function predicate argument.',
          );
        }
        return (target as Stream).where((event) {
          final result = runAction<dynamic>(visitor, predicate, [event]);
          return result is bool && result;
        });
      },
      'expand': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.expand', atMost: 1);
        final converter = positionalArgs[0];
        if (converter is! Callable) {
          throw RuntimeD4rtException(
            'Stream.expand requires an Function converter argument.',
          );
        }
        return (target as Stream).expand((event) {
          final result = runAction<dynamic>(visitor, converter, [event]);
          return result is Iterable ? result : const [];
        });
      },
      'transform': (visitor, target, positionalArgs, namedArgs, _) {
        final streamTransformer = requireStreamTransformer(
          visitor,
          positionalArgs.firstOrNull,
          'Stream.transform',
        );
        return _bindTransformer(
          target as Stream,
          streamTransformer,
          'Stream.transform',
        );
      },
      'take': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.take', atMost: 1);
        final count = positionalArgs[0];
        if (count is! int) {
          throw RuntimeD4rtException(
            'Stream.take requires an integer count argument.',
          );
        }
        return (target as Stream).take(count);
      },
      'skip': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.skip', atMost: 1);
        final count = positionalArgs[0];
        if (count is! int) {
          throw RuntimeD4rtException(
            'Stream.skip requires an integer count argument.',
          );
        }
        return (target as Stream).skip(count);
      },
      'takeWhile': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.takeWhile', atMost: 1);
        final predicate = positionalArgs[0];
        if (predicate is! Callable) {
          throw RuntimeD4rtException(
            'Stream.takeWhile requires an Function predicate argument.',
          );
        }
        return (target as Stream).takeWhile((event) {
          final result = runAction<dynamic>(visitor, predicate, [event]);
          return result is bool && result;
        });
      },
      'skipWhile': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.skipWhile', atMost: 1);
        final predicate = positionalArgs[0];
        if (predicate is! Callable) {
          throw RuntimeD4rtException(
            'Stream.skipWhile requires an Function predicate argument.',
          );
        }
        return (target as Stream).skipWhile((event) {
          final result = runAction<dynamic>(visitor, predicate, [event]);
          return result is bool && result;
        });
      },
      'distinct': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.distinct', atMost: 1);
        final equals = positionalArgs.isNotEmpty
            ? positionalArgs[0] as Callable?
            : null;
        if (equals == null) {
          return (target as Stream).distinct();
        } else {
          return (target as Stream).distinct((p, n) {
            final result = runAction<dynamic>(visitor, equals, [p, n]);
            return result is bool && result;
          });
        }
      },
      'toList': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as Stream).toList(),
      'toSet': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as Stream).toSet(),
      'join': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.join', atMost: 1);
        final separator = positionalArgs.isNotEmpty
            ? positionalArgs[0] as String? ?? ''
            : '';
        return (target as Stream).join(separator);
      },
      'pipe': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.pipe', atMost: 1);
        // Not `(target as Stream).pipe(...)` — that typed call rejects
        // every consumer a script can hold. See D4.pipeStream.
        return D4.pipeStream(
          target as Stream,
          positionalArgs.isEmpty ? null : positionalArgs[0],
          'Stream.pipe',
        );
      },
      'any': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.any', atMost: 1);
        final predicate = positionalArgs[0];
        if (predicate is! Callable) {
          throw RuntimeD4rtException(
            'Stream.any requires an Function predicate argument.',
          );
        }
        return (target as Stream).any((event) {
          final result = runAction<dynamic>(visitor, predicate, [event]);
          return result is bool && result;
        });
      },
      'contains': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.contains', atMost: 1);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'Stream.contains requires an element argument.',
          );
        }
        return (target as Stream).contains(positionalArgs[0]);
      },
      'every': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.every', atMost: 1);
        final predicate = positionalArgs[0];
        if (predicate is! Callable) {
          throw RuntimeD4rtException(
            'Stream.every requires an Function predicate argument.',
          );
        }
        return (target as Stream).every((event) {
          final result = runAction<dynamic>(visitor, predicate, [event]);
          return result is bool && result;
        });
      },
      'fold': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.fold', atMost: 2);
        if (positionalArgs.length < 2 || positionalArgs[1] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.fold requires initial value and function combine arguments.',
          );
        }
        final initialValue = positionalArgs[0];
        final combine = positionalArgs[1] as Callable;
        return (target as Stream).fold(
          initialValue,
          (previous, element) =>
              runAction<dynamic>(visitor, combine, [previous, element]),
        );
      },
      'reduce': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.reduce', atMost: 1);
        final combine = positionalArgs[0];
        if (combine is! Callable) {
          throw RuntimeD4rtException(
            'Stream.reduce requires an Function combine argument.',
          );
        }
        // Through a `cast<Object?>()` view. A natively typed stream
        // (`Stream<Uint8List>` from a socket) rejects the untyped closure this
        // adapter can build — `reduce` wants `T Function(T, T)` — and threw a
        // host `_TypeError`; the view accepts it and yields the same values.
        return (target as Stream).cast<Object?>().reduce(
          (previous, element) =>
              runAction<dynamic>(visitor, combine, [previous, element]),
        );
      },
      'forEach': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.forEach', atMost: 1);
        final action = positionalArgs[0];
        if (action is! Callable) {
          throw RuntimeD4rtException(
            'Stream.forEach requires an Function action argument.',
          );
        }
        return (target as Stream).forEach(
          (element) => runAction<void>(visitor, action, [element]),
        );
      },
      'asBroadcastStream': (visitor, target, positionalArgs, namedArgs, _) {
        final onListen = namedArgs['onListen'] as Callable?;
        final onCancel = namedArgs['onCancel'] as Callable?;
        return (target as Stream).asBroadcastStream(
          onListen: onListen == null
              ? null
              : (subscription) =>
                    runAction<void>(visitor, onListen, [subscription]),
          onCancel: onCancel == null
              ? null
              : (subscription) =>
                    runAction<void>(visitor, onCancel, [subscription]),
        );
      },
      'asyncMap': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.asyncMap', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.asyncMap requires a convert function.',
          );
        }
        final convert = positionalArgs[0] as Callable;
        return (target as Stream).asyncMap(
          (event) => runAction(visitor, convert, [event]),
        );
      },
      'asyncExpand': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.asyncExpand', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.asyncExpand requires a convert function.',
          );
        }
        final convert = positionalArgs[0] as Callable;
        return (target as Stream).asyncExpand<dynamic>((event) {
          final result = runAction(visitor, convert, [event]);
          return result is Stream ? result : Stream.empty();
        });
      },
      'handleError': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.handleError', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.handleError requires an onError function.',
          );
        }
        final onError = positionalArgs[0] as Callable;
        final test = namedArgs['test'] as Callable?;
        return (target as Stream).handleError(
          (error, stackTrace) {
            // Unwrap InternalInterpreterException to get the original thrown value
            final actualError = error is InternalInterpreterD4rtException
                ? error.originalThrownValue
                : error;
            return runAction<void>(
              visitor,
              onError,
              errorHandlerArgs(onError, actualError, stackTrace),
            );
          },
          test: test == null
              ? null
              : (error) {
                  final actualError = error is InternalInterpreterD4rtException
                      ? error.originalThrownValue
                      : error;
                  return runAction<bool>(visitor, test, [actualError]) == true;
                },
        );
      },
      'timeout': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.timeout', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Duration) {
          throw RuntimeD4rtException('Stream.timeout requires a Duration.');
        }
        final timeLimit = positionalArgs[0] as Duration;
        final onTimeout = namedArgs['onTimeout'] as Callable?;
        return (target as Stream).timeout(
          timeLimit,
          onTimeout: onTimeout == null
              ? null
              : (sink) => runAction<void>(visitor, onTimeout, [sink]),
        );
      },
      'firstWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.firstWhere', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.firstWhere requires a test function.',
          );
        }
        final test = positionalArgs[0] as Callable;
        final orElse = namedArgs['orElse'] as Callable?;
        return (target as Stream).firstWhere(
          (element) => runAction<bool>(visitor, test, [element]) == true,
          orElse: orElse == null ? null : () => runAction(visitor, orElse, []),
        );
      },
      'lastWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.lastWhere', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.lastWhere requires a test function.',
          );
        }
        final test = positionalArgs[0] as Callable;
        final orElse = namedArgs['orElse'] as Callable?;
        return (target as Stream).lastWhere(
          (element) => runAction<bool>(visitor, test, [element]) == true,
          orElse: orElse == null ? null : () => runAction(visitor, orElse, []),
        );
      },
      'singleWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.singleWhere', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Stream.singleWhere requires a test function.',
          );
        }
        final test = positionalArgs[0] as Callable;
        final orElse = namedArgs['orElse'] as Callable?;
        return (target as Stream).singleWhere(
          (element) => runAction<bool>(visitor, test, [element]) == true,
          orElse: orElse == null ? null : () => runAction(visitor, orElse, []),
        );
      },
      'elementAt': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.elementAt', atMost: 1);
        if (positionalArgs.isEmpty || positionalArgs[0] is! int) {
          throw RuntimeD4rtException('Stream.elementAt requires an int index.');
        }
        return (target as Stream).elementAt(positionalArgs[0] as int);
      },
      'drain': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.drain', atMost: 1);
        final futureValue = positionalArgs.isNotEmpty
            ? positionalArgs[0]
            : null;
        // `drain<Object?>`: inferred from the `Object?` variable, `E` would be
        // `Object` and the SDK's `null as E` would throw for `drain()`.
        return (target as Stream).drain<Object?>(futureValue);
      },
      'cast': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as Stream).cast(),
    },
    getters: {
      'isBroadcast': (visitor, target) => (target as Stream).isBroadcast,
      'first': (visitor, target) => (target as Stream).first,
      'last': (visitor, target) => (target as Stream).last,
      'single': (visitor, target) => (target as Stream).single,
      'length': (visitor, target) => (target as Stream).length,
      'isEmpty': (visitor, target) => (target as Stream).isEmpty,
      'hashCode': (visitor, target) => (target as Stream).hashCode,
      'runtimeType': (visitor, target) => (target as Stream).runtimeType,
    },
  );
}

class StreamSubscriptionAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamSubscription,
    name: 'StreamSubscription',
    isAssignable: (v) => v is StreamSubscription,
    typeParameterCount: 1,
    nativeNames: [
      '_ControllerSubscription',
      '_BroadcastSubscription',
      '_StreamSubscriptionWrapper',
      '_SingleSubscription',
    ],
    constructors: {},
    methods: {
      'cancel': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamSubscription).cancel(),
      // Completes with [futureValue] once the stream is done. The value is
      // optional and defaults to null, so an absent argument and an
      // explicit `null` are indistinguishable — which matches the SDK,
      // whose parameter is `[E? futureValue]`.
      'asFuture': (visitor, target, positionalArgs, namedArgs, _) {
        if (positionalArgs.length > 1 || namedArgs.isNotEmpty) {
          throw RuntimeD4rtException(
            'StreamSubscription.asFuture([futureValue]) expects at most '
            'one positional argument.',
          );
        }
        return (target as StreamSubscription).asFuture<Object?>(
          positionalArgs.isNotEmpty ? positionalArgs[0] : null,
        );
      },
      'pause': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Stream.pause', atMost: 1);
        final resumeSignal = positionalArgs.isNotEmpty
            ? positionalArgs[0] as Future?
            : null;
        (target as StreamSubscription).pause(resumeSignal);
        return null;
      },
      'resume': (visitor, target, positionalArgs, namedArgs, _) {
        (target as StreamSubscription).resume();
        return null;
      },
      // METHODS, not setters. The SDK declares
      // `void onData(void Function(T)? handleData)` and the two spellings are
      // not interchangeable in Dart — `sub.onData = h` does not compile. These
      // were registered as setters, so a script written correctly failed with
      // "has no instance method named 'onData'" and only the uncompilable form
      // worked. That is the fabrication shape the gap audit warns about: green
      // in the interpreter, rejected by the Dart analyser.
      'onData': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'StreamSubscription.onData', atMost: 1);
        final callback = positionalArgs.isEmpty
            ? null
            : positionalArgs[0] as Callable?;
        (target as StreamSubscription).onData(
          callback == null
              ? null
              : (data) => runAction<void>(visitor, callback, [data]),
        );
        return null;
      },
      'onError': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'StreamSubscription.onError', atMost: 1);
        final callback = positionalArgs.isEmpty
            ? null
            : positionalArgs[0] as Callable?;
        (target as StreamSubscription).onError(
          callback == null
              ? null
              : (error, stackTrace) => runAction<void>(
                  visitor,
                  callback,
                  errorHandlerArgs(callback, error, stackTrace),
                ),
        );
        return null;
      },
      'onDone': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'StreamSubscription.onDone', atMost: 1);
        final callback = positionalArgs.isEmpty
            ? null
            : positionalArgs[0] as Callable?;
        (target as StreamSubscription).onDone(
          callback == null
              ? null
              : () => runAction<void>(visitor, callback, []),
        );
        return null;
      },
    },
    getters: {
      'isPaused': (visitor, target) => (target as StreamSubscription).isPaused,
    },
    setters: {},
  );
}

/// The `StreamConsumer` half of the sink hierarchy.
///
/// Abstract interface — no constructor. Scripts never build one; they receive
/// one (a `StreamController`, its `sink`, or an `IOSink`) and either annotate
/// against it or type-test it.
///
/// Deliberately carries **no `isAssignable`**. That closure is consulted by
/// [Environment.toBridgedInstance] when deciding which bridge owns a native
/// object, and `StreamConsumer` is a supertype of both `StreamController` and
/// `StreamSink`. Claiming assignability here would have entered this bridge
/// into that contest as an equally-ranked match — every hand-written stdlib
/// bridge has `hierarchyDepth == 0`, so the tie breaks on registration order —
/// and could have quietly stolen dispatch from the two concrete bridges.
/// Instead the hierarchy is declared via [BridgedClass.registerSupertypes] in
/// [AsyncStreamStdlib.register], which feeds `isSubtypeOf` (so `is` answers
/// correctly) without touching dispatch.
class StreamConsumerAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamConsumer,
    name: 'StreamConsumer',
    typeParameterCount: 1,
    constructors: {},
    methods: {
      'addStream': (visitor, target, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Stream) {
          throw RuntimeD4rtException(
            'StreamConsumer.addStream requires a Stream argument.',
          );
        }
        return (target as StreamConsumer).addStream(
          positionalArgs[0] as Stream,
        );
      },
      'close': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamConsumer).close(),
    },
  );
}

class StreamSinkAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamSink,
    name: 'StreamSink',
    typeParameterCount: 1,
    nativeNames: [
      // What `StreamController.sink` actually hands out, for both the
      // single-subscription and broadcast flavours. Without this entry the
      // wrapper reached no bridge at all and every member — including
      // `close()` — failed as "undefined property or method".
      '_StreamSinkWrapper',
    ],
    constructors: {},
    methods: {
      'add': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'StreamSink.add', atMost: 1);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'StreamSink.add requires an event argument.',
          );
        }
        (target as StreamSink).add(positionalArgs[0]);
        return null;
      },
      'addError': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'StreamSink.addError', atMost: 2);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'StreamSink.addError requires an error argument.',
          );
        }
        final error = positionalArgs[0];
        if (error == null) {
          throw RuntimeD4rtException(
            'StreamSink.addError requires a non-null error.',
          );
        }
        final stackTrace = positionalArgs.length > 1
            ? positionalArgs[1] as StackTrace?
            : null;
        (target as StreamSink).addError(error, stackTrace);
        return null;
      },
      'close': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamSink).close(),
      // Inherited from StreamConsumer in the SDK. Dispatch is per-bridge
      // rather than hierarchical, so the member has to be present here too
      // or it is unreachable on the concrete type scripts actually hold.
      'addStream': (visitor, target, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Stream) {
          throw RuntimeD4rtException(
            'StreamSink.addStream requires a Stream argument.',
          );
        }
        return (target as StreamSink).addStream(positionalArgs[0] as Stream);
      },
    },
    getters: {'done': (visitor, target) => (target as StreamSink).done},
  );
}

class StreamTransformerAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamTransformer,
    name: 'StreamTransformer',
    typeParameterCount: 2,
    // What each StreamTransformer factory actually returns, measured against
    // the SDK: `fromHandlers` -> _StreamHandlerTransformer, the
    // unnamed constructor -> _StreamSubscriptionTransformer, `fromBind` ->
    // _StreamBindTransformer, `cast` / `castFrom` -> CastStreamTransformer.
    // None of them is a Stream. The first three are named here because no
    // suffix rule reaches them; CastStreamTransformer is not, because its name
    // already ends with this bridge's. `_StreamHandlerTransformer` must not be
    // listed on the STREAM bridge: on the analyzer-free line, which resolves a
    // bare native by its runtime name alone, `t.cast<int, int>()` would then
    // dispatch to Stream.cast and fail "is not a subtype of type
    // 'Stream<dynamic>'".
    nativeNames: [
      '_StreamHandlerTransformer',
      '_StreamSubscriptionTransformer',
      '_StreamBindTransformer',
    ],
    constructors: {
      '': (visitor, positionalArgs, namedArgs) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'StreamTransformer(onListen) requires one function argument.',
          );
        }
        final onListen = positionalArgs[0] as Callable;
        // The callback is handed the native stream and must give back the
        // subscription it opened on it, which a script does by returning the
        // result of `stream.listen(...)`.
        return StreamTransformer<dynamic, dynamic>(
          (stream, cancelOnError) => D4.unwrapAs<StreamSubscription<dynamic>>(
            runAction<Object?>(visitor, onListen, [stream, cancelOnError]),
          ),
        );
      },
      'fromHandlers': (visitor, positionalArgs, namedArgs) {
        final handleData = namedArgs['handleData'] as Callable?;
        final handleError = namedArgs['handleError'] as Callable?;
        final handleDone = namedArgs['handleDone'] as Callable?;

        return StreamTransformer.fromHandlers(
          handleData: handleData == null
              ? null
              : (data, sink) =>
                    runAction<void>(visitor, handleData, [data, sink]),
          handleError: handleError == null
              ? null
              : (error, stackTrace, sink) => runAction<void>(
                  visitor,
                  handleError,
                  [error, stackTrace, sink],
                ),
          handleDone: handleDone == null
              ? null
              : (sink) => runAction<void>(visitor, handleDone, [sink]),
        );
      },
      'fromBind': (visitor, positionalArgs, namedArgs) {
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'StreamTransformer.fromBind requires a bind function.',
          );
        }
        final bind = positionalArgs[0] as Callable;
        return StreamTransformer.fromBind(
          (stream) => runAction<Stream>(visitor, bind, [stream]) as Stream,
        );
      },
      'castFrom': (visitor, positionalArgs, namedArgs) {
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'StreamTransformer.castFrom requires a source.',
          );
        }
        return StreamTransformer.castFrom(
          positionalArgs[0] as StreamTransformer,
        );
      },
    },
    staticMethods: {},
    methods: {
      'bind': (visitor, target, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Stream) {
          throw RuntimeD4rtException(
            'StreamTransformer.bind requires a Stream argument.',
          );
        }
        return (target as StreamTransformer).bind(positionalArgs[0] as Stream);
      },
      'cast': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamTransformer).cast(),
    },
    getters: {},
  );
}

class StreamIteratorAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamIterator,
    name: 'StreamIterator',
    isAssignable: (v) => v is StreamIterator,
    typeParameterCount: 1,
    constructors: {
      '': (visitor, positionalArgs, namedArgs) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Stream) {
          throw RuntimeD4rtException(
            'StreamIterator constructor requires a Stream argument.',
          );
        }
        return StreamIterator(positionalArgs[0] as Stream);
      },
    },
    methods: {
      'moveNext': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamIterator).moveNext(),
      'cancel': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamIterator).cancel(),
    },
    getters: {
      'current': (visitor, target) => (target as StreamIterator).current,
    },
  );
}

/// `StreamView<T>` — the SDK's canonical way to hand out a stream while
/// keeping its controller private.
///
/// Deliberately carries **no `isAssignable`**, and instead registers its native
/// name on the `Stream` bridge (see [StreamAsync]'s `nativeNames`). The reason
/// is dispatch: bridge member lookup is per-bridge, not hierarchical, so a
/// `StreamView` that resolved to *this* bridge would expose only the members
/// declared here and lose the ~60-method `Stream` surface it inherits. Routing
/// the native object to the `Stream` bridge gives it that surface for free,
/// which is what a script wrapping a stream actually wants.
///
/// `v is StreamView` survives this anyway: the value's bridge is `Stream`,
/// which is not a subtype of `StreamView`, but `visitIsExpression` then falls
/// back to resolving the *native* object's runtime type by name and finds this
/// bridge. Both directions are pinned by
/// `test/stdlib/async/stream_view_async_error_test.dart`, because the answer
/// depends on that fallback rather than on anything declared here.
class StreamViewAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamView,
    name: 'StreamView',
    typeParameterCount: 1,
    constructors: {
      '': (visitor, positionalArgs, namedArgs) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! Stream) {
          throw RuntimeD4rtException(
            'StreamView constructor requires a Stream argument.',
          );
        }
        return StreamView(positionalArgs[0] as Stream);
      },
    },
    methods: {},
    getters: {},
  );
}

/// `StreamTransformerBase<S, T>` — the SDK's base class for user-written
/// transformers. Abstract and constructor-only in the SDK (`const
/// StreamTransformerBase()`), its entire purpose is to be extended, so the
/// bridge exists to make `class X extends StreamTransformerBase<S, T>` legal
/// rather than to wrap native instances.
///
/// No `isAssignable`: nothing native is ever a bare `StreamTransformerBase`
/// (it is abstract), and claiming assignability would put this bridge into the
/// dispatch contest against `StreamTransformer` for every native transformer.
/// The `StreamTransformer` edge is declared in the supertype registry instead,
/// which is what makes `x is StreamTransformer` answer correctly.
///
/// `cast` is the one member the SDK actually implements on this class; `bind`
/// is left abstract for the subclass, which is why it is absent here.
class StreamTransformerBaseAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: StreamTransformerBase,
    name: 'StreamTransformerBase',
    typeParameterCount: 2,
    constructors: {
      // Present so `super()` in an interpreted subclass resolves. The SDK
      // constructor is const and takes nothing; there is no native object
      // to build, because the instance the script holds is the
      // InterpretedInstance of its own subclass.
      '': (visitor, positionalArgs, namedArgs) => null,
    },
    methods: {
      'cast': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as StreamTransformerBase).cast(),
    },
    getters: {},
  );
}

class MultiStreamControllerAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: MultiStreamController,
    name: 'MultiStreamController',
    isAssignable: (v) => v is MultiStreamController,
    typeParameterCount: 1,
    constructors: {},
    methods: {
      'add': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'MultiStreamController.add', atMost: 1);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'MultiStreamController.add requires an event argument.',
          );
        }
        (target as MultiStreamController).add(positionalArgs[0]);
        return null;
      },
      'addSync': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(
          positionalArgs,
          'MultiStreamController.addSync',
          atMost: 1,
        );
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'MultiStreamController.addSync requires an event argument.',
          );
        }
        (target as MultiStreamController).addSync(positionalArgs[0]);
        return null;
      },
      'addError': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(
          positionalArgs,
          'MultiStreamController.addError',
          atMost: 2,
        );
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'MultiStreamController.addError requires an error argument.',
          );
        }
        final error = positionalArgs[0];
        if (error == null) {
          throw RuntimeD4rtException(
            'MultiStreamController.addError requires a non-null error.',
          );
        }
        final stackTrace = positionalArgs.length > 1
            ? positionalArgs[1] as StackTrace?
            : null;
        (target as MultiStreamController).addError(error, stackTrace);
        return null;
      },
      'addErrorSync': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(
          positionalArgs,
          'MultiStreamController.addErrorSync',
          atMost: 2,
        );
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'MultiStreamController.addErrorSync requires an error argument.',
          );
        }
        final error = positionalArgs[0];
        if (error == null) {
          throw RuntimeD4rtException(
            'MultiStreamController.addErrorSync requires a non-null error.',
          );
        }
        final stackTrace = positionalArgs.length > 1
            ? positionalArgs[1] as StackTrace?
            : null;
        (target as MultiStreamController).addErrorSync(error, stackTrace);
        return null;
      },
      'close': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as MultiStreamController).close(),
      'closeSync': (visitor, target, positionalArgs, namedArgs, _) {
        (target as MultiStreamController).closeSync();
        return null;
      },
      'addStream': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(
          positionalArgs,
          'MultiStreamController.addStream',
          atMost: 1,
        );
        if (positionalArgs.isEmpty || positionalArgs[0] is! Stream) {
          throw RuntimeD4rtException(
            'MultiStreamController.addStream requires a Stream argument.',
          );
        }
        return (target as MultiStreamController).addStream(
          positionalArgs[0] as Stream,
        );
      },
    },
    getters: {
      'stream': (visitor, target) => (target as MultiStreamController).stream,
      'sink': (visitor, target) => (target as MultiStreamController).sink,
      'done': (visitor, target) => (target as MultiStreamController).done,
      'isClosed': (visitor, target) =>
          (target as MultiStreamController).isClosed,
      'isPaused': (visitor, target) =>
          (target as MultiStreamController).isPaused,
      'hasListener': (visitor, target) =>
          (target as MultiStreamController).hasListener,
    },
    setters: {
      'onListen': (visitor, target, value) {
        final callback = value as Callable?;
        (target as MultiStreamController).onListen = callback == null
            ? null
            : () => runAction<void>(visitor!, callback, []);
      },
      'onPause': (visitor, target, value) {
        final callback = value as Callable?;
        (target as MultiStreamController).onPause = callback == null
            ? null
            : () => runAction<void>(visitor!, callback, []);
      },
      'onResume': (visitor, target, value) {
        final callback = value as Callable?;
        (target as MultiStreamController).onResume = callback == null
            ? null
            : () => runAction<void>(visitor!, callback, []);
      },
      'onCancel': (visitor, target, value) {
        final callback = value as Callable?;
        (target as MultiStreamController).onCancel = callback == null
            ? null
            : () => runAction<void>(visitor!, callback, []);
      },
    },
  );
}

class EventSinkAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: EventSink,
    name: 'EventSink',
    typeParameterCount: 1,
    nativeNames: ['_EventSinkWrapper'],
    constructors: {},
    staticMethods: {},
    methods: {
      'add': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'EventSink.add', atMost: 1);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'EventSink.add requires a value argument.',
          );
        }
        (target as EventSink).add(positionalArgs[0]);
        return null;
      },
      'addError': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'EventSink.addError', atMost: 2);
        if (positionalArgs.isEmpty) {
          throw RuntimeD4rtException(
            'EventSink.addError requires an error argument.',
          );
        }
        final error = positionalArgs[0] as Object;
        final stackTrace = positionalArgs.length > 1
            ? positionalArgs[1] as StackTrace?
            : null;
        (target as EventSink).addError(error, stackTrace);
        return null;
      },
      'close': (visitor, target, positionalArgs, namedArgs, _) {
        // Forward the native result, as `Sink.close` does — see there.
        return (target as dynamic).close();
      },
    },
    getters: {},
    setters: {},
  );
}

class AsyncStreamStdlib {
  static void register(Environment environment) {
    environment.defineBridge(StreamAsync.definition);
    environment.defineBridge(StreamSubscriptionAsync.definition);
    environment.defineBridge(StreamConsumerAsync.definition);
    environment.defineBridge(StreamSinkAsync.definition);
    environment.defineBridge(StreamTransformerAsync.definition);
    environment.defineBridge(StreamTransformerBaseAsync.definition);
    environment.defineBridge(StreamIteratorAsync.definition);
    environment.defineBridge(StreamViewAsync.definition);
    environment.defineBridge(MultiStreamControllerAsync.definition);
    environment.defineBridge(EventSinkAsync.definition);

    // The sink hierarchy, as the SDK declares it:
    //   abstract class StreamSink<S> implements EventSink<S>, StreamConsumer<S>
    //   abstract class StreamController<T> implements StreamSink<T>, ...
    //
    // `isSubtypeOf` consults this registry, so declaring the edges is what
    // makes `x is StreamConsumer` true for the concrete types scripts hold.
    // The `StreamController` edge is declared here rather than next to that
    // bridge because it only became meaningful once `StreamConsumer` existed;
    // the registry is keyed by name and the call is idempotent, so it does not
    // matter which registrar runs first.
    BridgedClass.registerSupertypes({
      // `abstract class EventSink<T> implements Sink<T>`. Without this edge the
      // chain stops at `EventSink`, so `c.sink is Sink` answers false for a
      // value that plainly is one, which is worse than the name being
      // unresolvable because it looks like an answer. One edge is enough: the
      // registry closes transitively, so `StreamSink` and `StreamController`
      // inherit it below without being named again.
      'EventSink': ['Sink'],
      'StreamSink': ['EventSink', 'StreamConsumer'],
      // `abstract interface class StreamController<T> implements
      // StreamSink<T>`. One edge: `EventSink` and `StreamConsumer` are reached
      // through `StreamSink` on the line above, and restating them here was a
      // second copy of a closure that is already written down two lines up.
      'StreamController': ['StreamSink'],
      'MultiStreamController': ['StreamController'],
      // `class StreamView<T> extends Stream<T>`. Recorded for completeness of
      // the registry even though StreamView instances dispatch to the `Stream`
      // bridge (so `is Stream` is already true by identity) — a later change
      // that gives StreamView its own dispatch must not silently lose the edge.
      'StreamView': ['Stream'],
      // `abstract class StreamTransformerBase<S, T>
      //      implements StreamTransformer<S, T>`. This edge is load-bearing:
      // it is what makes an interpreted `extends StreamTransformerBase`
      // subclass answer `true` to `is StreamTransformer`.
      'StreamTransformerBase': ['StreamTransformer'],
    });
  }
}
