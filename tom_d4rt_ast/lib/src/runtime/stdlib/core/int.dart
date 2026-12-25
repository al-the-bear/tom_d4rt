import 'package:tom_d4rt_ast/runtime.dart';

class IntCore {
  static BridgedClass get definition => BridgedClass(
    nativeType: int,
    name: 'int',
    isAssignable: (v) => v is int,
    typeParameterCount: 0,
    constructors: {},
    staticMethods: {
      'parse': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.parse', atMost: 1);
        final source = positionalArgs[0] as String;
        final radix = namedArgs['radix'] as int?;
        return int.parse(source, radix: radix);
      },
      'tryParse': (visitor, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.tryParse', atMost: 1);
        final source = positionalArgs[0] as String;
        final radix = namedArgs['radix'] as int?;
        return int.tryParse(source, radix: radix);
      },
      'fromEnvironment': (visitor, positionalArgs, namedArgs, _) {
        if (positionalArgs.length != 1 || positionalArgs[0] is! String) {
          throw RuntimeD4rtException(
            'int.fromEnvironment expects one String argument for the name.',
          );
        }
        return int.fromEnvironment(
          positionalArgs[0] as String,
          defaultValue: namedArgs['defaultValue'] as int? ?? 0,
        );
      },
    },
    methods: {
      'abs': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).abs();
      },
      'ceil': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).ceil();
      },
      'floor': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).floor();
      },
      'round': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).round();
      },
      'truncate': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).truncate();
      },
      'ceilToDouble': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).ceilToDouble();
      },
      'floorToDouble': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).floorToDouble();
      },
      'roundToDouble': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).roundToDouble();
      },
      'truncateToDouble': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).truncateToDouble();
      },
      'toDouble': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).toDouble();
      },
      'toInt': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).toInt();
      },
      'toString': (visitor, target, positionalArgs, namedArgs, _) {
        return (target as int).toString();
      },
      'toStringAsFixed': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.toStringAsFixed', atMost: 1);
        return (target as int).toStringAsFixed(positionalArgs[0] as int);
      },
      'toStringAsExponential': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.toStringAsExponential', atMost: 1);
        final fractionDigits = positionalArgs.isNotEmpty
            ? positionalArgs[0] as int?
            : null;
        return (target as int).toStringAsExponential(fractionDigits);
      },
      'toStringAsPrecision': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.toStringAsPrecision', atMost: 1);
        return (target as int).toStringAsPrecision(positionalArgs[0] as int);
      },
      'toRadixString': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.toRadixString', atMost: 1);
        return (target as int).toRadixString(positionalArgs[0] as int);
      },
      'compareTo': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.compareTo', atMost: 1);
        return (target as int).compareTo(positionalArgs[0] as num);
      },
      'clamp': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.clamp', atMost: 2);
        return (target as int).clamp(
          positionalArgs[0] as num,
          positionalArgs[1] as num,
        );
      },
      'remainder': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.remainder', atMost: 1);
        return (target as int).remainder(positionalArgs[0] as num);
      },
      'gcd': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.gcd', atMost: 1);
        return (target as int).gcd(positionalArgs[0] as int);
      },
      'modInverse': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.modInverse', atMost: 1);
        return (target as int).modInverse(positionalArgs[0] as int);
      },
      'modPow': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.modPow', atMost: 2);
        return (target as int).modPow(
          positionalArgs[0] as int,
          positionalArgs[1] as int,
        );
      },
      'toSigned': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.toSigned', atMost: 1);
        return (target as int).toSigned(positionalArgs[0] as int);
      },
      'toUnsigned': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.toUnsigned', atMost: 1);
        return (target as int).toUnsigned(positionalArgs[0] as int);
      },
      '+': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.+', atMost: 1);
        return (target as int) + (positionalArgs[0] as num);
      },
      '-': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.-', atMost: 1);
        return (target as int) - (positionalArgs[0] as num);
      },
      '*': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.*', atMost: 1);
        return (target as int) * (positionalArgs[0] as num);
      },
      '/': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int./', atMost: 1);
        return (target as int) / (positionalArgs[0] as num);
      },
      '~/': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.~/', atMost: 1);
        return (target as int) ~/ (positionalArgs[0] as num);
      },
      '%': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.%', atMost: 1);
        return (target as int) % (positionalArgs[0] as num);
      },
      '<<': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.<<', atMost: 1);
        return (target as int) << (positionalArgs[0] as int);
      },
      '>>': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.>>', atMost: 1);
        return (target as int) >> (positionalArgs[0] as int);
      },
      '&': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.&', atMost: 1);
        return (target as int) & (positionalArgs[0] as int);
      },
      '|': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.|', atMost: 1);
        return (target as int) | (positionalArgs[0] as int);
      },
      '^': (visitor, target, positionalArgs, namedArgs, _) {
        D4.checkArity(positionalArgs, 'int.^', atMost: 1);
        return (target as int) ^ (positionalArgs[0] as int);
      },
      'unary-': (visitor, target, positionalArgs, namedArgs, _) {
        return -(target as int);
      },
      '~': (visitor, target, positionalArgs, namedArgs, _) {
        return ~(target as int);
      },
    },
    getters: {
      'hashCode': (visitor, target) => (target as int).hashCode,
      'runtimeType': (visitor, target) => (target as int).runtimeType,
      'bitLength': (visitor, target) => (target as int).bitLength,
      'oneBitCount': (visitor, target) => (target as int).oneBitCount,
      'trailingZeroBitCount': (visitor, target) =>
          (target as int).trailingZeroBitCount,
      'sign': (visitor, target) => (target as int).sign,
      'isEven': (visitor, target) => (target as int).isEven,
      'isOdd': (visitor, target) => (target as int).isOdd,
      'isFinite': (visitor, target) => (target as int).isFinite,
      'isInfinite': (visitor, target) => (target as int).isInfinite,
      'isNaN': (visitor, target) => (target as int).isNaN,
      'isNegative': (visitor, target) => (target as int).isNegative,
    },
  );
}

