import 'package:tom_d4rt_ast/runtime.dart';

class FunctionCore {
  static BridgedClass get definition => BridgedClass(
    nativeType: Function,
    name: 'Function',
    // KEPT. Native closures reach these members: a function value resolves to
    // this bridge rather than to the one named like its return type. Calling a
    // native closure does not come through `call` below, which serves
    // interpreted Callables; the invocation site calls a native function
    // directly, with its arguments coerced.
    // `is Function` is the ordinary way a script asks whether a value can be
    // CALLED — a plugin registry, a callback table, `if (x is Function) x()`.
    // Without this predicate it would answer true for a script function or
    // closure and false for every native one: a bridged method tear-off
    // (`'abc'.substring`), a bridged static (`int.parse`), a constructor
    // tear-off (`Object.new`) and a bridged top-level (`json.decode`) would all
    // read as not-a-Function.
    //
    // And `f(1)` on that same tear-off WORKS, so the guard would reject a value
    // the interpreter is perfectly able to call, and a script written the Dart
    // way would silently take the else-branch for every native callable.
    //
    // `Callable` is the interpreter's own "can be invoked" interface and every
    // tear-off shape implements it — `BridgedMethodCallable`,
    // `InterpretedFunction`, `NativeFunction`. Answering with it makes the
    // type test agree with what invocation already does, which is the only
    // consistency a script can act on.
    //
    // It answers the BARE form. `x is String Function(int)` goes through the
    // structural `GenericFunctionType` path, which compares against a
    // callable's runtime type, and that stays false for a bridged tear-off —
    // see `doc/d4rt_limitations.md`, which records both that and the
    // `runtimeType` half.
    isAssignable: (v) => v is Function || v is Callable,
    typeParameterCount: 0,
    constructors: {},
    staticMethods: {
      'apply': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Function.apply', atMost: 3);
        if (positionalArgs.isEmpty || positionalArgs[0] is! Callable) {
          throw RuntimeD4rtException(
            'Function.apply requires a Callable as the first argument.',
          );
        }
        final functionToApply = positionalArgs[0] as Callable;
        // Both argument lists are nullable in the SDK signature, and `null`
        // means "none" rather than being an error.
        final rawPositional = positionalArgs.length > 1
            ? positionalArgs[1]
            : null;
        final argumentsToPass = rawPositional == null
            ? const <Object?>[]
            : D4.coerceList<Object?>(rawPositional, 'positionalArguments');
        final namedArgumentsToPass = positionalArgs.length > 2
            ? _namedArgumentsFromSymbolKeys(positionalArgs[2])
            // `Function.apply` declares no named parameters of its own, so
            // this adapter's `namedArgs` is always empty; say so rather than
            // forwarding it and implying it could carry something.
            : const <String, Object?>{};

        return D4.enterInterpreted(visitor, functionToApply,
          argumentsToPass,
          namedArgumentsToPass,
        );
      },
    },
    methods: {
      'call': (visitor, target, positionalArgs, namedArgs, _) {
        if (target is Callable) {
          return D4.enterInterpreted(visitor, target, positionalArgs, namedArgs);
        }
        throw RuntimeD4rtException('Cannot call non-Callable Function');
      },
      'toString': (visitor, target, positionalArgs, namedArgs, _) =>
          (target as Function).toString(),
    },
    getters: {
      'hashCode': (visitor, target) => (target as Function).hashCode,
      'runtimeType': (visitor, target) => (target as Function).runtimeType,
    },
  );

  /// Translates the SDK's `Map<Symbol, dynamic>` named-argument map into the
  /// name-keyed map [Callable.call] takes.
  ///
  /// The adapter coerces rather than casts, and translates here so that the
  /// legal spelling is the working one: the SDK declares
  /// `Map<Symbol, dynamic>?`, so `{#b: 2}` is the only spelling the analyzer
  /// accepts, while d4rt uses name keys internally.
  ///
  /// String keys are rejected rather than accepted alongside Symbols: d4rt
  /// matches the SDK per construct, so that a script ported from Dart behaves
  /// the same and a script written against d4rt still compiles as Dart.
  static Map<String, Object?> _namedArgumentsFromSymbolKeys(Object? raw) {
    if (raw == null) return const <String, Object?>{};
    if (raw is! Map) {
      throw ArgumentD4rtException(
        'Invalid parameter "namedArguments": expected '
        'Map<Symbol, dynamic>, got ${raw.runtimeType}',
      );
    }
    final result = <String, Object?>{};
    for (final entry in raw.entries) {
      final key = entry.key;
      if (key is! Symbol) {
        final wrote = key is String ? "{'$key': ...}" : '{$key: ...}';
        throw ArgumentD4rtException(
          'Invalid parameter "namedArguments": named arguments are keyed by '
          'Symbol, not ${key.runtimeType} - write {#${key is String ? key : 'name'}: ...} '
          'rather than $wrote',
        );
      }
      result[_symbolName(key)] = entry.value;
    }
    return result;
  }

  /// Reads a [Symbol]'s name without `dart:mirrors`, which the analyzer-free
  /// twin cannot import.
  ///
  /// `Symbol('b').toString()` is `Symbol("b")`. Minification is the usual
  /// reason not to trust that, and it does not apply: every Symbol a script
  /// can produce is built at run time by the interpreter — from a symbol
  /// literal, or through the `Symbol` bridge constructor — so its name is
  /// always the spelling in the source.
  static String _symbolName(Symbol symbol) {
    final text = symbol.toString();
    const prefix = 'Symbol("';
    if (text.startsWith(prefix) && text.endsWith('")')) {
      return text.substring(prefix.length, text.length - 2);
    }
    throw ArgumentD4rtException(
      'Invalid parameter "namedArguments": cannot read the name of $text, '
      'so it cannot be matched to a named parameter',
    );
  }
}
