import 'package:tom_d4rt_ast/runtime.dart';

/// Invokes a script-supplied callback from inside a native callback.
///
/// This is the single definition of the helper the stdlib bridges share
/// (`io/socket.dart`, `typed_data/uint8_list.dart`, `async/stream.dart`,
/// `async/stream_controller.dart`).
///
/// It returns `T?`: with a null [function] and a non-nullable `T` it yields
/// null rather than throwing a cast error. No call site needs a `FutureOr`:
/// every one either discards the result (`<void>`, `<dynamic>`), compares it
/// (`== true`), or casts it immediately (`as Stream`), and **none awaits it**.
///
/// There is no `try { ... } catch (e) { rethrow; }` around the call: that is a
/// no-op, because `rethrow` preserves the exception and its stack trace.
///
/// Errors propagate. The interpreter's own machinery is what turns an
/// interpreted throw into a script-visible error, and swallowing anything here
/// would hide it from the adapter that knows what operation was in flight.
T? runAction<T>(
  InterpreterVisitor visitor,
  Callable? function,
  List<Object?> args,
) => (function == null
    ? null
    : D4.enterInterpreted(visitor, function, args) as T?);
