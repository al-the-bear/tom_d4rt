import 'package:tom_d4rt_ast/runtime.dart';

import '../collection/set_algebra_methods.dart';
import '../cast_views.dart';
import '../written_collection_writes.dart';

class SetCore {
  static BridgedClass get definition => BridgedClass(
    nativeType: Set,
    name: 'Set',
    // Kept although only partly reached (the fraction is pinned by
    // `test/scc24_native_name_coverage_test.dart`): `LinkedHashSet` and the
    // other set bridges shadow nearly everything because they happen to declare
    // it, not because they must. A set whose bridge declares less falls through
    // to here.
    typeParameterCount: 1,
    nativeNames: [
      'UnmodifiableSetView',
      '_UnmodifiableSetView',
      '_SetBase', // Internal Set base type
    ],
    isAssignable: (v) => v is Set,
    constructors: {
      '': (visitor, positionalArgs, namedArgs) {
        return <dynamic>{};
      },
      'from': (visitor, positionalArgs, namedArgs) {
        return Set.from(positionalArgs[0] as Iterable);
      },
      'of': (visitor, positionalArgs, namedArgs) {
        return Set.of(positionalArgs[0] as Iterable);
      },
      'identity': (visitor, positionalArgs, namedArgs) {
        return Set.identity();
      },
      'unmodifiable': (visitor, positionalArgs, namedArgs) {
        return Set.unmodifiable(positionalArgs[0] as Iterable);
      },
    },
    staticMethods: {
      // `Set.castFrom(source, {newSet})` — the optional `newSet` is a
      // *generic* function (`Set<R> Function<R>()`), a value interpreted
      // code cannot construct, so it is rejected explicitly rather than
      // accepted and ignored. Silently dropping it would hand back a view
      // over the wrong set implementation.
      'castFrom': (visitor, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1) {
          throw RuntimeD4rtException(
            'Set.castFrom(source) expects one positional argument.',
          );
        }
        if (namedArgs.containsKey('newSet')) {
          throw RuntimeD4rtException(
            'Set.castFrom does not support the `newSet` argument: its type is '
            '`Set<R> Function<R>()`, a generic function that the callee '
            'instantiates at a type the caller never writes. Interpreted code '
            'cannot express that, and the callable model has no path for a '
            'caller-side type instantiation, so it is rejected rather than '
            'accepted and ignored -- dropping it would return a view over a '
            'LinkedHashSet where the caller asked for, say, a SplayTreeSet, '
            'and the script would misbehave far from this call. Cast the set '
            'yourself if you need a specific implementation: '
            '`SplayTreeSet<T>.of(source.cast<T>())`.',
          );
        }
        // Any OTHER named argument is a different mistake and must not be
        // reported as the `newSet` limitation: `Set.castFrom(s, newFoo: 1)`
        // used to produce the paragraph above, which sends the reader to a
        // limitation that has nothing to do with what they wrote.
        if (namedArgs.isNotEmpty) {
          final names = namedArgs.keys.toList()..sort();
          throw RuntimeD4rtException(
            'Set.castFrom has no named parameter '
            '${names.map((n) => '`$n`').join(', ')}. Its only named parameter '
            'is `newSet`, which is unsupported -- see the error that names it.',
          );
        }
        final source = positionalArgs[0];
        if (source is! Set) {
          throw RuntimeD4rtException(
            'The argument to Set.castFrom must be a Set.',
          );
        }
        return Set.castFrom<dynamic, dynamic>(source);
      },
      'from': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.from', atMost: 1);
        return Set.from(positionalArgs[0] as Iterable);
      },
      'of': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.of', atMost: 1);
        return Set.of(positionalArgs[0] as Iterable);
      },
      'identity': (visitor, positionalArgs, namedArgs, _) {
        return Set.identity();
      },
      'unmodifiable': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.unmodifiable', atMost: 1);
        return Set.unmodifiable(positionalArgs[0] as Iterable);
      },
    },
    methods: {
      'add': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.add', atMost: 1);
        return (target as Set).add(
          checkWrittenElement(visitor, target, 0, positionalArgs[0], 'key'),
        );
      },
      'addAll': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.addAll', atMost: 1);
        (target as Set).addAll(
          checkWrittenElements(
            visitor,
            target,
            0,
            positionalArgs[0] as Iterable,
            'elements',
          ),
        );
        return null;
      },
      'clear': (visitor, target, positionalArgs, namedArgs, _) {
        (target as Set).clear();
        return null;
      },
      'contains': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.contains', atMost: 1);
        return (target as Set).contains(positionalArgs[0]);
      },
      'containsAll': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.containsAll', atMost: 1);
        return (target as Set).containsAll(positionalArgs[0] as Iterable);
      },
      ...setAlgebraMethods('Set', (t) => t as Set),
      'lookup': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.lookup', atMost: 1);
        return (target as Set).lookup(positionalArgs[0]);
      },
      'remove': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.remove', atMost: 1);
        return (target as Set).remove(positionalArgs[0]);
      },
      'removeAll': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.removeAll', atMost: 1);
        (target as Set).removeAll(positionalArgs[0] as Iterable);
        return null;
      },
      'removeWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.removeWhere', atMost: 1);
        final test = positionalArgs[0] as Callable;
        (target as Set).removeWhere((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
        return null;
      },
      'retainAll': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.retainAll', atMost: 1);
        (target as Set).retainAll(positionalArgs[0] as Iterable);
        return null;
      },
      'retainWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.retainWhere', atMost: 1);
        final test = positionalArgs[0] as Callable;
        (target as Set).retainWhere((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
        return null;
      },
      'toSet': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as Set).toSet();
      },
      'toList': (visitor, target, positionalArgs, namedArgs, _) {
        final growable = namedArgs['growable'] as bool? ?? true;
        return (target as Set).toList(growable: growable);
      },
      'forEach': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.forEach', atMost: 1);
        final action = positionalArgs[0] as Callable;
        for (var element in (target as Set)) {
          D4.enterInterpreted(visitor, action, [element]);
        }
        return null;
      },
      'map': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.map', atMost: 1);
        final f = positionalArgs[0] as Callable;
        return (target as Set).map((element) {
          return D4.enterInterpreted(visitor, f, [element]);
        });
      },
      'where': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.where', atMost: 1);
        final test = positionalArgs[0] as Callable;
        return (target as Set).where((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
      },
      'whereType': (visitor, target, positionalArgs, namedArgs, typeArgs) {
        // Mirrors the Iterable / List bridges so that `mySet.whereType<...>()`
        // keeps the elements the per-call type argument accepts, as `is` does.
        return visitor.whereTypeFilter(target as Set, typeArgs);
      },
      'expand': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.expand', atMost: 1);
        final f = positionalArgs[0] as Callable;
        return (target as Set).expand((element) {
          return D4.enterInterpreted(visitor, f, [element]) as Iterable;
        });
      },
      'every': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.every', atMost: 1);
        final test = positionalArgs[0] as Callable;
        return (target as Set).every((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
      },
      'any': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.any', atMost: 1);
        final test = positionalArgs[0] as Callable;
        return (target as Set).any((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
      },
      'firstWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.firstWhere', atMost: 1);
        final test = positionalArgs[0] as Callable;
        final orElse = namedArgs['orElse'] as Callable?;
        return (target as Set).firstWhere(
          (element) => D4.enterInterpreted(visitor, test, [element]) as bool,
          orElse: orElse == null
              ? null
              : () => D4.enterInterpreted(visitor, orElse, []),
        );
      },
      'lastWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.lastWhere', atMost: 1);
        final test = positionalArgs[0] as Callable;
        final orElse = namedArgs['orElse'] as Callable?;
        return (target as Set).lastWhere(
          (element) => D4.enterInterpreted(visitor, test, [element]) as bool,
          orElse: orElse == null
              ? null
              : () => D4.enterInterpreted(visitor, orElse, []),
        );
      },
      'singleWhere': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.singleWhere', atMost: 1);
        final test = positionalArgs[0] as Callable;
        final orElse = namedArgs['orElse'] as Callable?;
        return (target as Set).singleWhere(
          (element) => D4.enterInterpreted(visitor, test, [element]) as bool,
          orElse: orElse == null
              ? null
              : () => D4.enterInterpreted(visitor, orElse, []),
        );
      },
      'elementAt': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.elementAt', atMost: 1);
        return (target as Set).elementAt(positionalArgs[0] as int);
      },
      'take': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.take', atMost: 1);
        return (target as Set).take(positionalArgs[0] as int);
      },
      'skip': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.skip', atMost: 1);
        return (target as Set).skip(positionalArgs[0] as int);
      },
      'takeWhile': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.takeWhile', atMost: 1);
        final test = positionalArgs[0] as Callable;
        return (target as Set).takeWhile((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
      },
      'skipWhile': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.skipWhile', atMost: 1);
        final test = positionalArgs[0] as Callable;
        return (target as Set).skipWhile((element) {
          return D4.enterInterpreted(visitor, test, [element]) as bool;
        });
      },
      'fold': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.fold', atMost: 2);
        final initialValue = positionalArgs[0];
        final combine = positionalArgs[1] as Callable;
        return (target as Set).fold(initialValue, (previousValue, element) {
          return D4.enterInterpreted(visitor, combine, [
            previousValue,
            element,
          ]);
        });
      },
      'reduce': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.reduce', atMost: 1);
        final combine = positionalArgs[0] as Callable;
        return (target as Set).reduce((value, element) {
          return D4.enterInterpreted(visitor, combine, [value, element]);
        });
      },
      'join': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.join', atMost: 1);
        final separator = positionalArgs.isNotEmpty
            ? positionalArgs[0] as String
            : '';
        return (target as Set).join(separator);
      },
      'followedBy': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'Set.followedBy', atMost: 1);
        return (target as Set).followedBy(positionalArgs[0] as Iterable);
      },
      'cast': (visitor, target, positionalArgs, namedArgs, typeArgs) {
        return castSet(visitor, target as Set, typeArgs);
      },
    },
    getters: {
      'length': (visitor, target) => (target as Set).length,
      'isEmpty': (visitor, target) => (target as Set).isEmpty,
      'isNotEmpty': (visitor, target) => (target as Set).isNotEmpty,
      'first': (visitor, target) => (target as Set).first,
      'last': (visitor, target) => (target as Set).last,
      'single': (visitor, target) => (target as Set).single,
      'iterator': (visitor, target) => (target as Set).iterator,
    },
  );
}
