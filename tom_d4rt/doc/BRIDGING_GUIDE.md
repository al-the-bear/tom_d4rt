# d4rt Bridging Guide

> **Recommendation:** Most users should use the [Bridge Generator](../../tom_d4rt_generator/doc/bridgegenerator_user_guide.md) to automate this process. Use this guide for writing *User Bridges* (overrides) or understanding the low-level API.

This guide provides a comprehensive overview of how to *manually* bridge your native Dart classes and enums. Bridging allows interpreted code to interact seamlessly with your application's existing Dart logic.

## Table of Contents

- [Introduction to Bridging](#introduction-to-bridging)
- [Bridging Enums](#bridging-enums)
  - [Basic Enum Bridging](#basic-enum-bridging)
  - [Advanced Enum Bridging (with Getters and Methods)](#advanced-enum-bridging-with-getters-and-methods)
- [Bridging Classes](#bridging-classes)
  - [Core Concepts: `BridgedClass`](#core-concepts-bridgedclass)
  - [Registering Bridged Classes](#registering-bridged-classes)
  - [Same-Named Classes from Two Libraries](#same-named-classes-from-two-libraries)
  - [Bridging Constructors](#bridging-constructors)
    - [Default Constructor](#default-constructor)
    - [Named Constructors](#named-constructors)
    - [Argument Handling and Validation](#argument-handling-and-validation)
  - [Bridging Static Members](#bridging-static-members)
    - [Static Getters](#static-getters)
    - [Static Setters](#static-setters)
    - [Static Methods](#static-methods)
  - [Bridging Instance Members](#bridging-instance-members)
    - [Instance Getters](#instance-getters)
    - [Instance Setters](#instance-setters)
    - [Instance Methods](#instance-methods)
  - [Bridging Asynchronous Methods](#bridging-asynchronous-methods)
  - [Advanced Scenarios](#advanced-scenarios)
    - [Passing Bridged Instances as Arguments](#passing-bridged-instances-as-arguments)
    - [Returning Bridged Instances from Methods](#returning-bridged-instances-from-methods)
    - [State Management and Native Errors](#state-management-and-native-errors)
- [Bridging Extensions](#bridging-extensions)
  - [Registering a Bridged Extension](#registering-a-bridged-extension)
  - [Binding the Extension's Type Parameters](#binding-the-extensions-type-parameters)
  - [Telling the Fallback from a Written Type](#telling-the-fallback-from-a-written-type)
- [Interactions with Interpreted Code](#interactions-with-interpreted-code)
  - [Extending Bridged Classes](#extending-bridged-classes)
  - [Accessing the Native Object](#accessing-the-native-object)
  - [Using `interpreter.invoke()`](#using-interpreterinvoke)
- [Advanced Feature: Native Names Mapping](#advanced-feature-native-names-mapping)
  - [Understanding `nativeNames`](#understanding-nativenames)
  - [The Problem](#the-problem)
  - [The Solution: `nativeNames`](#the-solution-nativenames)
  - [How It Works](#how-it-works)
  - [When to Use `nativeNames`](#when-to-use-nativenames)
  - [Real-World Examples](#real-world-examples)
  - [Best Practices for `nativeNames`](#best-practices-for-nativenames)
- [Global Variables and Getters](#global-variables-and-getters)
  - [Registering Global Variables](#registering-global-variables)
  - [Registering Global Getters (Lazy Evaluation)](#registering-global-getters-lazy-evaluation)
  - [Registering Global Setters](#registering-global-setters)
  - [When to Use Getters vs Variables](#when-to-use-getters-vs-variables)
  - [Registration Order](#registration-order)
- [Best Practices](#best-practices)
- [User Bridges (Overrides)](#user-bridges-overrides)

---

## Introduction to Bridging

Bridging in d4rt is the mechanism that exposes your application's native Dart code (classes, enums, functions) to the d4rt interpreter. This allows scripts running within the interpreter to create instances of your classes, call their methods, access their properties, and use your enums as if they were defined directly in the script.

This is essential for:
- Providing a controlled API to scripted parts of your application.
- Allowing scripts to manipulate native application state.
- Building powerful plugin systems or dynamic logic execution.

---

## Bridging Enums

Enums are a common way to represent a fixed number of constant values. d4rt allows you to bridge your native Dart enums so they can be used in interpreted scripts.

### Basic Enum Bridging

To bridge a simple Dart enum, you use `BridgedEnumDefinition`.

**Native Dart Enum:**

```dart
// Native Dart code
enum NativeColor { red, green, blue }
```

**Bridge Definition and Registration:**

```dart
// Bridge setup code
import 'package:tom_d4rt/d4rt.dart';
// Assume NativeColor is defined in the same scope or imported

// 1. Define the bridge
final colorDefinition = BridgedEnumDefinition<NativeColor>(
  name: 'BridgedColor', // How the enum will be known in the script
  values: NativeColor.values, // Provide the native enum's values
);

// 2. Register with the interpreter
// The library URI is used for import statements in the script.
interpreter.registerBridgedEnum(colorDefinition, 'package:myapp/custom_types.dart');
```

**Usage in d4rt Script:**

```dart
// d4rt script
import 'package:myapp/custom_types.dart'; // Import the library where BridgedColor was registered

main() {
  var myColor = BridgedColor.green;
  print(myColor.name);   // Accesses the 'name' property (e.g., "green")
  print(myColor.index);  // Accesses the 'index' property (e.g., 1)
  print(myColor);        // Calls toString(), e.g., "BridgedColor.green"

  if (myColor == BridgedColor.green) {
    print('It is green!');
  }
  return myColor.name;
}
```

Running this script would output "green".

### Advanced Enum Bridging (with Getters and Methods)

Dart enums can have fields, getters, and methods. You can expose these to the interpreter by providing adapters in the `BridgedEnumDefinition`.

**Native Dart Enum with Members:**

```dart
// Native Dart code
enum ComplexEnum {
  itemA('Data A', 10),
  itemB('Data B', 20);

  final String data;
  final int number;
  const ComplexEnum(this.data, this.number);

  String get info => '$data-$number (native)';
  int multiply(int factor) => number * factor;
  bool isItemA() => this == ComplexEnum.itemA;

  @override
  String toString() => "NativeComplexEnum.$name"; // Native toString
}
```

**Bridge Definition and Registration:**

```dart
// Bridge setup code
final complexEnumDefinition = BridgedEnumDefinition<ComplexEnum>(
  name: 'MyComplexEnum',
  values: ComplexEnum.values,
  getters: {
    'data': (visitor, target) => (target as ComplexEnum).data,
    'number': (visitor, target) => (target as ComplexEnum).number,
    'info': (visitor, target) => (target as ComplexEnum).info, // Bridge the native getter
  },
  methods: {
    'multiply': (visitor, target, positionalArgs, namedArgs, typeArgs) {
      if (target is ComplexEnum && positionalArgs.length == 1 && positionalArgs[0] is int) {
        return target.multiply(positionalArgs[0] as int);
      }
      throw ArgumentError('Invalid arguments for multiply');
    },
    'isItemA': (visitor, target, positionalArgs, namedArgs, typeArgs) {
      if (target is ComplexEnum && positionalArgs.isEmpty && namedArgs.isEmpty) {
        return target.isItemA();
      }
      throw ArgumentError('Invalid arguments for isItemA');
    },
    // Optionally, override toString behavior for the bridged enum value
    'toString': (visitor, target, positionalArgs, namedArgs, typeArgs) {
      if (target is ComplexEnum) {
        return 'MyComplexEnum.${target.name} (bridged)';
      }
      throw ArgumentError('Invalid target for toString');
    },
  },
);

interpreter.registerBridgedEnum(complexEnumDefinition, 'package:myapp/complex_types.dart');
```

**Usage in d4rt Script:**

```dart
// d4rt script
import 'package:myapp/complex_types.dart';

main() {
  var item = MyComplexEnum.itemA;
  print(item.data);        // "Data A"
  print(item.number);      // 10
  print(item.info);        // "Data A-10 (native)"
  print(item.multiply(3)); // 30
  print(item.isItemA());   // true
  print(item);             // "MyComplexEnum.itemA (bridged)"
  return item.info;
}
```

---

## Bridging Classes

Bridging classes allows your interpreted scripts to instantiate and interact with your native Dart objects.

### Core Concepts: `BridgedClass`

The `BridgedClass` is the cornerstone for bridging classes. It describes how a native Dart class should be exposed to the interpreter, including its constructors, static members, and instance members.

Key properties of `BridgedClass`:
- `nativeType`: The `Type` object of the native Dart class (e.g., `MyNativeClass`).
- `name`: The name by which the class will be known in the d4rt script (e.g., `'MyBridgedClass'`).
- `constructors`: A map of constructor adapters.
- `staticGetters`, `staticSetters`, `staticMethods`: Maps for static member adapters.
- `getters`, `setters`, `methods`: Maps for instance member adapters.

### Registering Bridged Classes

Similar to enums, bridged classes are registered with an interpreter instance, typically associated with a library URI for script imports.

```dart
// Bridge setup code
// Assume NativeCounter class is defined
final counterDefinition = BridgedClass(
  nativeType: NativeCounter,
  name: 'Counter',
  // ... constructor and member definitions ...
);

interpreter.registerBridgedClass(counterDefinition, 'package:myapp/native_utils.dart');
```

**Usage in d4rt Script:**

```dart
// d4rt script
import 'package:myapp/native_utils.dart';

main() {
  var myCounter = Counter(10); // Using a bridged constructor
  myCounter.increment();
  return myCounter.value;
}
```

### Same-Named Classes from Two Libraries

Two packages can each bridge a class with the same simple name — say
`MarkdownParser` in `tom_doc_scanner` and in `tom_md2latex`. Register each
with its declaring `sourceUri`; that URI is what lets the interpreter tell the
two apart:

```dart
interpreter.registerBridgedClass(scannerParser,
    'package:tom_doc_scanner/tom_doc_scanner.dart',
    sourceUri: 'package:tom_doc_scanner/src/markdown_parser.dart');
interpreter.registerBridgedClass(latexParser,
    'package:tom_md2latex/tom_md2latex.dart',
    sourceUri: 'package:tom_md2latex/src/markdown_parser.dart');
```

The bare name then follows Dart's import rules, judged over what the
**script** imports:

- A script that imports one of the two libraries gets that library's class.
- A script that imports both cannot use the bare name: it fails with an
  `AmbiguousBridgedNameException` naming both candidates. Qualify it with the
  package name — `tom_doc_scanner.MarkdownParser` — which works whether or not
  the script declared an import prefix.
- A `dart:*` declaration loses to a `package:` one without any ambiguity, as in
  Dart: `TextStyle` under both `dart:ui` and `package:flutter/painting.dart`
  means painting's. The platform class stays reachable as `ui.TextStyle`.
- Without a `sourceUri` the two cannot be told apart, and the last registration
  wins.

Only classes follow these rules so far. A same-named bridged enum, top-level
function or variable from two packages is still resolved by registration order.

### Bridging Constructors

You can expose one or more constructors of your native class.

#### Default Constructor
The default (unnamed) constructor is bridged using an empty string `''` as the key in the `constructors` map.

```dart
// Native Class
class NativeLogger {
  String prefix;
  NativeLogger(this.prefix);
  void log(String message) => print('$prefix: $message');
}

// Bridge Definition
final loggerDefinition = BridgedClass(
  nativeType: NativeLogger,
  name: 'Logger',
  constructors: {
    '': (visitor, positionalArgs, namedArgs) {
      if (positionalArgs.length == 1 && positionalArgs[0] is String) {
        return NativeLogger(positionalArgs[0] as String);
      }
      throw ArgumentError('Logger constructor expects one string argument (prefix).');
    },
  },
  // ... methods ...
);
```

**Script Usage:**

```dart
var logger = Logger('MyScript'); // Calls the bridged default constructor
```

#### Named Constructors
Named constructors are bridged using their name as the key.

```dart
// Native Class
class User {
  String name;
  int age;
  User(this.name, this.age);
  User.guest() : name = 'Guest', age = 0;
}

// Bridge Definition
final userDefinition = BridgedClass(
  nativeType: User,
  name: 'User',
  constructors: {
    '': (visitor, positionalArgs, namedArgs) { /* ... default constructor ... */ },
    'guest': (visitor, positionalArgs, namedArgs) {
      if (positionalArgs.isEmpty && namedArgs.isEmpty) {
        return User.guest();
      }
      throw ArgumentError('User.guest constructor expects no arguments.');
    },
  },
  // ... members ...
);
```

**Script Usage:**

```dart
var guestUser = User.guest();
```

#### Argument Handling and Validation
Constructor adapters receive:
- `InterpreterVisitor visitor`: Provides context if needed for complex argument evaluation (rarely used directly in simple adapters).
- `List<Object?> positionalArgs`: A list of evaluated positional arguments from the script.
- `Map<String, Object?> namedArgs`: A map of evaluated named arguments from the script.

It's crucial to validate the number and types of arguments within your adapter and throw `ArgumentError` or similar if they don't match expectations.

```dart
// Example from NativeCounter constructor in tests:
// Counter.withId(id, initialValue: 0)
'withId': (visitor, positionalArgs, namedArgs) {
  if (positionalArgs.length != 1 || positionalArgs[0] is! String) {
    throw ArgumentError('Named constructor \'withId\' expects 1 String positional arg (id)');
  }
  final id = positionalArgs[0] as String;

  int initialValue = 0;
  if (namedArgs.containsKey('initialValue')) {
    if (namedArgs['initialValue'] is! int?) { // Allows int or null
      throw ArgumentError('Named arg \'initialValue\' must be an int?');
    }
    initialValue = namedArgs['initialValue'] as int? ?? 0; // Handle null
  }
  return NativeCounter.withId(id, initialValue: initialValue);
}
```

### Bridging Static Members

Static members belong to the class itself, not instances.

#### Static Getters

```dart
// Native: static int NativeCounter.staticValue;
staticGetters: {
  'staticValue': (visitor) => NativeCounter.staticValue,
}
// Script: var val = Counter.staticValue;
```

#### Static Setters

```dart
// Native: static set NativeCounter.staticValue(int v);
staticSetters: {
  'staticValue': (visitor, value) {
    if (value is! int) throw ArgumentError('staticValue requires an int');
    NativeCounter.staticValue = value;
  },
}
// Script: Counter.staticValue = 100;
```

#### Static Methods

```dart
// Native: static String NativeCounter.staticMethod(String prefix);
staticMethods: {
  'staticMethod': (visitor, positionalArgs, namedArgs, typeArgs) {
    if (positionalArgs.length == 1 && positionalArgs[0] is String) {
      return NativeCounter.staticMethod(positionalArgs[0] as String);
    }
    throw ArgumentError('staticMethod expects 1 string argument');
  },
}
// Script: var result = Counter.staticMethod('INFO');
```

### Bridging Instance Members

Instance members operate on an instance of the class. Adapters for instance members receive the `target` object (the native instance).

#### Instance Getters
The `visitor` argument in instance getter/setter adapters is often optional (`InterpreterVisitor? visitor`) if not directly used.

```dart
// Native: int NativeCounter.value; (getter)
getters: {
  'value': (visitor, target) {
    if (target is NativeCounter) return target.value;
    throw TypeError(); // Or a more specific error
  },
}
// Script: var count = myCounter.value;
```

#### Instance Setters

```dart
// Native: set NativeCounter.value(int v);
setters: {
  'value': (visitor, target, value) {
    if (target is NativeCounter && value is int) {
      target.value = value;
    } else {
      throw ArgumentError('Setter expects NativeCounter target and int value');
    }
  },
}
// Script: myCounter.value = 50;
```

#### Instance Methods

```dart
// Native: void NativeCounter.increment([int amount = 1]);
methods: {
  'increment': (visitor, target, positionalArgs, namedArgs, typeArgs) {
    if (target is NativeCounter) {
      if (positionalArgs.isEmpty) {
        target.increment();
      } else if (positionalArgs.length == 1 && positionalArgs[0] is int) {
        target.increment(positionalArgs[0] as int);
      } else {
        throw ArgumentError('increment expects 0 or 1 int argument');
      }
      return null; // For void methods
    }
    throw TypeError();
  },
}
// Script: myCounter.increment(); myCounter.increment(5);
```

**Special Method Names for Operators:**
Index operators `[]` and `[]=` are bridged as instance methods with special names:
- `operator[]`: Bridge as a method named `'[]'`.

    ```dart
    // For Uint8List[]
    '[]': (visitor, target, positionalArgs, namedArgs, typeArgs) {
       if (target is Uint8List && positionalArgs.length == 1 && positionalArgs[0] is int) {
        return target[positionalArgs[0] as int];
      }
      throw ArgumentError("Invalid arguments for Uint8List[index]");
    }
    ```

- `operator[] =`: Bridge as a method named `'[]='`.

    ```dart
    // For Uint8List[]=
    '[]=': (visitor, target, positionalArgs, namedArgs, typeArgs) {
      if (target is Uint8List && positionalArgs.length == 2 && 
          positionalArgs[0] is int && positionalArgs[1] is int) {
        final index = positionalArgs[0] as int;
        final value = positionalArgs[1] as int;
        target[index] = value;
        return value; // Dart's []= operator returns the assigned value.
      }
      throw ArgumentError("Invalid arguments for Uint8List[index] = value.");
    }
    ```

### Bridging Asynchronous Methods

A bridged method, static method or top-level function may return a native `Future`. The adapter returns the `Future` as it is, and a script `await`s it like any other: the awaited value is wrapped exactly like a synchronous result (a bridged type comes back as a bridged instance the script can use), and a `Future` that fails raises its error in the script, where `try`/`catch` and `on <Type> catch` catch it.

```dart
// Native class
class AsyncService {
  Future<String> fetchData(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    return 'Data for $id';
  }

  Future<NativeCounter> createCounterAsync(int value) async =>
      NativeCounter(value);

  Future<int> failLater() async => throw StateError('no row');
}

// Bridge definition (partial)
final asyncServiceDefinition = BridgedClass(
  nativeType: AsyncService,
  name: 'AsyncService',
  constructors: {'': (visitor, positional, named) => AsyncService()},
  methods: {
    'fetchData': (visitor, target, positional, named, typeArgs) =>
        (target as AsyncService).fetchData(positional[0] as String),
    'createCounterAsync': (visitor, target, positional, named, typeArgs) =>
        (target as AsyncService).createCounterAsync(positional[0] as int),
    'failLater': (visitor, target, positional, named, typeArgs) =>
        (target as AsyncService).failLater(),
  },
);
```

**Script usage:**

```dart
import 'package:myapp/services.dart'; // where AsyncService is registered

Future<String> main() async {
  final service = AsyncService();

  final data = await service.fetchData('user123'); // 'Data for user123'

  final counter = await service.createCounterAsync(50); // a bridged NativeCounter
  counter.increment();
  print(counter.value); // 51

  try {
    await service.failLater();
  } on StateError catch (e) {
    print('caught: ${e.message}'); // caught: no row
  }
  return data;
}
```

The same holds for `Future.wait` over several bridged Futures, and for a Future a top-level function registered with `registertopLevelFunction` returns.

#### Running an async entry point from the host

`execute` returns what the entry point returns, so an `async main` comes back as a `Future`. The async entry points settle it for you and hand back the final native value:

| Method | Runs | Returns |
| --- | --- | --- |
| `executeAsync(...)` | `execute(...)` | `Future<Object?>`: the settled value, native |
| `executeAsAsync<T>(...)` | `execute(...)` | `Future<T>`, unwrapped by `D4.unwrapAs<T>` (a bridged value, or an interpreted instance implementing a bridged interface, comes back as a native `T`) |
| `executeProgramAsync(program, ...)` | `executeProgram(program, ...)` | `Future<Object?>` |

They take the same arguments as their synchronous counterparts, return a synchronous entry point's value unchanged, and fail with the script's error — thrown synchronously or by the Future — as the synchronous call would have thrown it.

```dart
final d4rt = D4rt()..registerBridgedClass(asyncServiceDefinition, 'package:myapp/services.dart');
final data = await d4rt.executeAsync(source: script); // 'Data for user123'
```

The typed variant unwraps with the visitor of **its own** run, captured before the await. The interpreter's `visitor` getter belongs to whichever run started last, and another run may start on the same interpreter while this one's Future is pending. The analyzer-free runner (`tom_d4rt_ast`'s `D4rtRunner`) has the same `executeAsync` / `executeAsAsync<T>` for `execute(ast: ...)`, and `executeBundleAsAsync<T>` follows the same rule.

#### Across an isolate boundary

A script run by `tom_d4rt_host` runs in a worker isolate, away from the application's services. A bridge there returns the Future of `D4rtWorkerRun.request(tag, data)`: the host answers it in the caller's zone and the script awaits the answer as above. See `tom_d4rt_host`'s README, "Async bridges over `request`".

### Advanced Scenarios

#### Passing Bridged Instances as Arguments
You can pass instances of bridged classes (obtained in the script) as arguments to other bridged methods. The adapter will receive the argument. It might be a `BridgedInstance` wrapper or, in some cases, the unwrapped native object. Your adapter should be prepared to handle this, often by checking the type or attempting to access `nativeObject` if it's a `BridgedInstance`.

```dart
// Native: bool NativeCounter.isSame(NativeCounter other);
// Bridge Adapter for 'isSame':
'isSame': (visitor, target, positionalArgs, namedArgs, typeArgs) {
  if (target is NativeCounter && positionalArgs.length == 1) {
    final arg = positionalArgs[0];
    NativeCounter? otherNative;

    if (arg is BridgedInstance && arg.nativeObject is NativeCounter) {
      otherNative = arg.nativeObject as NativeCounter;
    } else if (arg is NativeCounter) { // If already unwrapped
      otherNative = arg;
    }

    if (otherNative != null) {
      return target.isSame(otherNative);
    }
    throw ArgumentError('Invalid argument for isSame: Expected Counter, got \${arg?.runtimeType}');
  }
  throw ArgumentError('Invalid arguments for isSame');
}

// Script:
// var c1 = Counter(10);
// var c2 = Counter(10);
// print(c1.isSame(c2)); // true
```

#### Returning Bridged Instances from Methods
If a native bridged method (synchronous or asynchronous) returns an instance of another (or the same) bridged type, d4rt will automatically attempt to wrap the returned native object into a `BridgedInstance` that can be used in the script.

```dart
// Native: NativeCounter AsyncProcessor.createCounterSync(int val, String id);
// Adapter:
'createCounterSync': (visitor, target, positionalArgs, namedArgs, typeArgs) {
  if (target is AsyncProcessor && positionalArgs.length == 2 && 
      positionalArgs[0] is int && positionalArgs[1] is String) {
    return target.createCounterSync(positionalArgs[0] as int, positionalArgs[1] as String); 
    // Returns NativeCounter, d4rt wraps it.
  }
  throw ArgumentError('Invalid args');
}

// Script:
// var processor = AsyncProcessor();
// var counter = processor.createCounterSync(100, 'sync-id'); // counter is a usable bridged Counter
// counter.increment();
// print(counter.value); // 101
```

#### State Management and Native Errors
If your native class methods can throw exceptions (e.g., `StateError` if an object is used after being disposed), these exceptions will typically be caught by the d4rt bridge layer and re-thrown as a `RuntimeError` within the script, often containing the original error's message.

```dart
// Native:
// void NativeCounter.dispose() { _isDisposed = true; }
// int get value { if (_isDisposed) throw StateError('Instance disposed'); return _value; }

// Script:
// var c = Counter(1);
// c.dispose();
// try {
//   print(c.value); 
// } catch (e) {
//   print('Error: \$e'); // Error: RuntimeError: Unexpected error: Bad state: Instance disposed
// }
```

---

## Bridging Extensions

A native extension (`extension Kind<K, V> on Map<K, V> { ... }`) is bridged
as a `BridgedExtensionDefinition`: its name, the name of the type it is on,
and an adapter per getter, setter and method. Each adapter receives the
receiver as `target`.

### Registering a Bridged Extension

```dart
interpreter.registerBridgedExtension(
  BridgedExtensionDefinition(
    name: 'Kind',
    onTypeName: 'Map',
    methods: {
      'kind': (visitor, target, positional, named, typeArgs) =>
          (target as Map).length,
    },
  ),
  'package:my_app/kind.dart',
);
```

The extension applies implicitly (`m.kind()`) where a script imports its
library, as Dart's scope rules have it (`show` / `hide` and exports
included), and by name as an override (`Kind(m).kind()`).

An adapter's `target` is typed `Object?` (`BridgedExtensionGetterAdapter`,
`BridgedExtensionSetterAdapter`, `BridgedExtensionMethodAdapter`): cast it
before using it, as the generated adapters do. It is null only for an
extension on a nullable type, which says so with `onTypeNullable: true`
(`onTypeName` names the type without the `?`); such an extension also applies
to a null receiver, as in Dart:

```dart
interpreter.registerBridgedExtension(
  BridgedExtensionDefinition(
    name: 'OrEmpty',
    onTypeName: 'String',
    onTypeNullable: true, // extension OrEmpty on String? { ... }
    methods: {
      'orEmpty': (visitor, target, positional, named, typeArgs) =>
          (target as String?).orEmpty(),
    },
  ),
  'package:my_app/or_empty.dart',
);
```

### Binding the Extension's Type Parameters

The interpreter does not know an extension's own type parameters for a
bridged member: the adapter binds them when it needs them, from the `on`
type it bridges:

```dart
// tom_d4rt: an analyzer TypeAnnotation of `Map<K, V>`, parsed once.
final onMap = (parseString(content: 'Map<K, V> x;').unit.declarations.single
        as TopLevelVariableDeclaration)
    .variables
    .type!;

'kind': (visitor, target, positional, named, typeArgs) {
  final types = visitor.bindExtensionTypeParameters(['K', 'V'], onMap, target);
  return types['K']!.name; // 'String' for a Map<String, int> receiver
},
```

In tom_d4rt_ast the `on` type is the mirror AST's `STypeAnnotation`
(`SNamedType(name: SSimpleIdentifier(name: 'Map'), typeArguments: ...)`).
The types come from, in this order: an extension override's type arguments
(`Kind<String, int>(m)`), a resolved bundle's static facts (tom_d4rt_ast),
the receiver's written type (a typed local, parameter or field), the
receiver's runtime type arguments, and otherwise `dynamic`
([Lim-13](d4rt_limitations.md#lim-13-extension-type-parameters-without-static-types)).
Read the binding once per call: it consumes the receiver the interpreter
noted for the access.

### Telling the Fallback from a Written Type

A written `Map<dynamic, dynamic>` and an untyped `{'a': null}` both bind
`K = dynamic`. An adapter that must not act on a guessed type asks where
each binding came from with `bindExtensionTypeParametersWithSource`, which
returns an `ExtensionTypeBinding`: the same `types`, the
`ExtensionTypeSource` of each in `sources`, and `isExact`:

```dart
'encode': (visitor, target, positional, named, typeArgs) {
  final binding = visitor.bindExtensionTypeParametersWithSource(
    ['K', 'V'],
    onMap,
    target,
  );
  if (binding.sources['K'] == ExtensionTypeSource.fallback) {
    throw StateError('The key type of this map is not known: $binding');
  }
  return encodeWithKeyType(target as Map, binding.types['K']!);
},
```

| Source | Where the type came from | Example receiver |
| --- | --- | --- |
| `explicit` | an extension override's type arguments | `Kind<String, int>(m)` |
| `staticFact` | a resolved bundle's static fact for this access (tom_d4rt_ast) | any receiver, `AstBundlerConfig(resolve: true)` |
| `writtenType` | the receiver's written type | `Map<dynamic, dynamic> wide = m;` then `wide.kind()` |
| `runtimeTypeArguments` | the receiver's runtime type arguments | `<String, int>{}`, `Box<int>()`, a native `Map<String, int>` |
| `fallback` | nothing above: the interpreter's `dynamic` guess | `{'a': null}`, a call result, `Box()` |

The fallback is conservative:

- A `dynamic` or `Object?` type argument of a native object counts as the
  fallback, so a bridge's own `Map<dynamic, dynamic>` reads as one too: it
  cannot be told from the erased `Map<Object?, Object?>` a script's untyped
  literal is.
- The `dynamic` a script class's type parameter gets when its construction
  writes no type argument (`Box()`) is the fallback; a written
  `Box<dynamic>()` is not. `isUnwrittenTypeArgument(type)` tells the two
  apart.
- A parameter the `on` type leaves unmatched is the fallback.

`bindExtensionTypeParameters` returns the same types without the sources.

---

## Interactions with Interpreted Code

### Extending Bridged Classes
Interpreted Dart code can extend classes that have been bridged from native Dart.

```dart
// d4rt script
import 'package:myapp/native_utils.dart'; // Where 'Counter' is bridged

class ScriptCounter extends Counter {
  String scriptId;

  // Call super constructor (default or named)
  ScriptCounter(int initialValue, String nativeId, this.scriptId) 
    : super(initialValue, nativeId); // Calls Counter(value, id)

  ScriptCounter.special(String nativeId, this.scriptId, {int val = 0})
    : super.withId(nativeId, initialValue: val); // Calls Counter.withId(...)

  // Override a bridged method
  @override
  void increment([int amount = 1]) {
    super.value = super.value + (amount * 2); // Custom logic, using super.value
    print('ScriptCounter incremented!');
  }

  String getInfo() {
    return "ScriptCounter(\$scriptId) with native id \$id and value \$value";
    // Accesses 'id' and 'value' from bridged 'Counter' superclass
  }
}

main() {
  var sc = ScriptCounter(10, 'native-A', 'script-X');
  sc.increment(3); // Calls overridden increment. 10 + (3*2) = 16
  print(sc.value);     // 16
  print(sc.getInfo()); // "ScriptCounter(script-X) with native id native-A and value 16"
  
  var sc2 = ScriptCounter.special('native-B', 'script-Y', val: 5);
  print(sc2.value);    // 5
  return sc.value;
}
```

- Constructors in the script class can call `super(...)` to invoke bridged constructors of the native superclass.
- Overridden methods can use `super.methodName(...)` to call the original bridged method or access bridged getters/setters via `super.propertyName`.

### Accessing the Native Object
For an interpreted instance that extends a bridged class, you might sometimes need to access the underlying native object. d4rt provides mechanisms for this, though it's a more advanced use case.
The `bridgedSuperObject` property on an `InterpretedInstance` (if it extends a bridged class) can give access to the native part of the object.

```dart
// (From test/bridge/bridged_class_test.dart)
// NativeCounter nativeCounter = interpretedInstance.bridgedSuperObject as NativeCounter;
// nativeCounter.increment(2); // Calls the *actual* native method, bypassing overrides
```

This is useful for scenarios where you specifically need to interact with the non-overridden native behavior.

### Using `interpreter.invoke()`
The `interpreter.invoke(String methodName, List<Object?> positionalArgs, [Map<String, Object?> namedArgs = const {}])` method allows you to call methods or getters on the *last successfully evaluated expression or returned instance* from an `interpreter.execute()` call that resulted in an instance.

This is particularly useful for:
- Testing or interacting with an instance when you don't want to write a full script just to call one method.
- Invoking methods that might be overridden in an interpreted class.

```dart
// Setup
final source = '''
  class MyWidget {
    String _label = "Initial";
    String get label => _label;
    void updateLabel(String newLabel) { _label = newLabel; }
    String format(String prefix) => prefix + ": " + _label;
  }
  main() => MyWidget(); // Script returns an instance
''';
final instance = interpreter.execute(source: source) as InterpretedInstance;

// Invoke getter 'label'
var label = interpreter.invoke('label', []);
print(label); // "Initial"

// Invoke method 'updateLabel'
interpreter.invoke('updateLabel', ['New Value']);

// Invoke getter again to see change
label = interpreter.invoke('label', []);
print(label); // "New Value"

// Invoke method with arguments
var formatted = interpreter.invoke('format', ['INFO']);
print(formatted); // "INFO: New Value"
```

If `interpreter.execute()` returns an instance of an interpreted class that overrides methods from a bridged superclass, `interpreter.invoke()` will call the *overridden* versions.

---

## Advanced Feature: Native Names Mapping

### Understanding `nativeNames`

When working with complex Dart libraries, you may encounter a situation where the interpreter fails to recognize certain native objects with errors like:

```text
RuntimeError: No registered bridged class found for native type _MultiStream
```

This happens because many Dart classes have internal implementation classes that are not directly exposed in the public API, but are used internally by the Dart runtime. For example, the `Stream` class has many internal implementations:

- `_MultiStream` (created by `Stream.fromIterable()`)
- `_ControllerStream` (created by `StreamController`)
- `_BroadcastStream` (created by broadcast streams)
- `_AsBroadcastStream` (created by `stream.asBroadcastStream()`)
- And many more...

### The Problem

When your d4rt script creates a Stream using native methods, the actual object returned might be one of these internal implementations. The interpreter tries to bridge this object, but finds no registered bridge for `_MultiStream` - it only knows about `Stream`.

### The Solution: `nativeNames`

The `nativeNames` parameter in `BridgedClass` solves this by providing a list of alternative class names that should be mapped to the same bridge:

```dart
// Example from Stream bridging
class StreamAsync {
  static BridgedClass get definition => BridgedClass(
    nativeType: Stream,
    name: 'Stream',
    // Map all these internal Stream implementations to the same Stream bridge
    nativeNames: [
      '_MultiStream',
      '_ControllerStream', 
      '_BroadcastStream',
      '_AsBroadcastStream',
      '_StreamHandlerTransformer',
      '_BoundSinkStream',
      '_ForwardingStream',
      '_MapStream',
      '_WhereStream',
      '_ExpandStream',
      '_TakeStream',
      '_SkipStream',
      '_DistinctStream',
    ],
    methods: {
      // ... your stream methods
    },
  );
}
```

### How It Works

When the interpreter encounters a native object:

1. **First attempt**: Look for an exact match by `nativeType`
2. **Second attempt**: If no exact match, check if the runtime type name starts with `_` (indicating internal class)
3. **Third attempt**: Search through all registered bridges and check their `nativeNames` lists
4. **Fallback**: If still no match, check for generic type patterns

This is implemented in `Environment.toBridgedClass()`:

### When to Use `nativeNames`

You should consider using `nativeNames` when:

1. **Library Integration**: You're bridging classes from complex Dart libraries (like `dart:async`, `dart:collection`, `dart:io`)

2. **Runtime Errors**: You see "No registered bridged class found" errors for types starting with `_`

3. **Generic Classes**: You're working with generic classes that have multiple internal implementations

4. **Abstract Classes**: You're bridging abstract classes that have concrete implementations

### Real-World Examples

#### Stream Example

```dart
// Without nativeNames: 
// RuntimeError: No registered bridged class found for native type _MultiStream

// With nativeNames:
static BridgedClass get definition => BridgedClass(
  nativeType: Stream,
  name: 'Stream',
  nativeNames: ['_MultiStream', '_ControllerStream', /* ... */],
  // Now Stream.fromIterable([1,2,3]).toList() works in scripts!
);
```

### Best Practices for `nativeNames`

1. **Research the Library**: Use `runtimeType.toString()` to discover internal class names when testing

2. **Be Comprehensive**: Include all common internal implementations you encounter

3. **Stay Updated**: Internal class names may change between Dart versions

4. **Document Your Mappings**: Comment why specific `nativeNames` are needed

5. **Test Thoroughly**: Verify that methods work correctly on all mapped types

```dart
// Good example with documentation
static BridgedClass get definition => BridgedClass(
  nativeType: Stream,
  name: 'Stream',
  // Internal Stream implementations discovered through testing:
  // _MultiStream: Stream.fromIterable()
  // _ControllerStream: StreamController().stream  
  // _BroadcastStream: broadcast streams
  nativeNames: [
    '_MultiStream',      // fromIterable, fromFuture
    '_ControllerStream', // StreamController
    '_BroadcastStream',  // broadcast streams
    // ... add more as discovered
  ],
  methods: {
    'toList': (visitor, target) => (target as Stream).toList(),
    // This now works for ALL the mapped internal types!
  },
);
```

This feature is essential for creating robust bridges that work with the full ecosystem of Dart's internal implementations, ensuring your interpreted scripts can seamlessly interact with complex native objects.

---

## Global Variables and Getters

D4rt can expose native Dart values to interpreted code as top-level members of
a library. They are registered on the `D4rt` instance before `execute()`.

**A global belongs to a library, and the script must import that library.**
Every registration takes the library URI as its third argument, and the member
is only added to the environment when a script imports that URI — exactly as a
real top-level declaration would be. A script that does not import it fails
with `Undefined variable: <name>`.

```dart
const lib = 'package:my_app/my_app.dart';

final d4rt = D4rt();
d4rt.registerGlobalVariable('appName', 'MyApp', lib);

d4rt.execute(source: '''
  import '$lib';
  main() => print(appName);   // MyApp
''');
```

Note the two shapes this implies for every example below: `execute` takes its
script as the named `source:` argument, and the script needs a `main()` —
a body of bare statements is a parse error.

**A global that holds a native object still needs that object's class bridged.**
Registering the value binds the *name*; it does not teach the interpreter the
object's shape. Strings, numbers, booleans, `List` and `Map` are usable as they
stand, but reaching a member of any other native instance requires its class to
be registered as a `BridgedClass` under the same library — otherwise the access
fails with `Cannot access property '<name>' on target of type <Type>`. Each
example below that touches a member assumes its class was bridged as described
earlier in this guide.

### Registering Global Variables

Use `registerGlobalVariable` for a value that is captured once, at registration
time:

```dart
const lib = 'package:my_app/my_app.dart';
final d4rt = D4rt();

d4rt.registerGlobalVariable('appVersion', '1.0.0', lib);       // primitive
d4rt.registerGlobalVariable('limits', {'maxRetries': 3}, lib); // plain Map

// A native instance: bridge the class, then register the value.
d4rt.registerBridgedClass(myAppConfigDefinition, lib);
d4rt.registerGlobalVariable('config', MyAppConfig(), lib);

d4rt.execute(source: '''
  import '$lib';
  main() {
    print(appVersion);            // 1.0.0
    print(limits['maxRetries']);  // 3
    print(config.someSetting);    // needs myAppConfigDefinition
  }
''');
```

**Important:** the value is captured when you register it. A mutable object
registered this way will show later changes to its own state, but re-assigning
the Dart variable you passed in does not reach the script. Use a getter for
that.

### Registering Global Getters (Lazy Evaluation)

Use `registerGlobalGetter` when the value should be evaluated afresh on each
access. This is essential for:

- Values that may not be initialized at registration time (like singletons)
- Values that may change between accesses
- Expensive computations that should be deferred

```dart
const lib = 'package:my_app/my_app.dart';
final d4rt = D4rt();

// Singleton - the getter runs when accessed, not at registration
d4rt.registerGlobalGetter('logger', () => Logger.instance, lib);

// Dynamic value - fresh on each access
d4rt.registerGlobalGetter('currentTime', () => DateTime.now(), lib);

// Deferred initialization
late MyService service;
d4rt.registerGlobalGetter('service', () => service, lib);

service = MyService();   // initialized after registration

d4rt.execute(source: '''
  import '$lib';
  main() {
    logger.log('Message');   // Logger.instance evaluated here
    print(currentTime);      // current timestamp
    service.doSomething();   // service evaluated here
  }
''');
```

Because the getter re-runs on each access, a later change on the native side is
visible to the script:

```dart
var n = 1;
d4rt.registerGlobalGetter('n', () => n, lib);
d4rt.execute(source: "import '$lib';\nmain() => n;");   // 1
n = 99;
d4rt.eval('n');                                          // 99
```

### Registering Global Setters

`registerGlobalSetter` pairs with a getter to make a global assignable from the
script, giving the native variable full read-write access:

```dart
int _counter = 0;

d4rt.registerGlobalGetter('counter', () => _counter, lib);
d4rt.registerGlobalSetter('counter', (v) => _counter = v as int, lib);

d4rt.execute(source: '''
  import '$lib';
  main() { counter = 7; }
''');

print(_counter);   // 7
```

### When to Use Getters vs Variables

| Scenario | Use | Reason |
| ---------- | ----- | -------- |
| Constant values (`'1.0.0'`, `42`) | `registerGlobalVariable` | Value never changes |
| Already initialized objects | `registerGlobalVariable` | Object exists at registration time |
| Singletons accessed via getter | `registerGlobalGetter` | Instance may not exist at registration |
| Top-level getters | `registerGlobalGetter` | Preserves lazy evaluation semantics |
| Mutable state that may change | `registerGlobalGetter` | Get current value on each access |
| Script must assign to it | `registerGlobalSetter` (+ getter) | Assignment writes back to native state |

**Example - Singleton Pattern:**

```dart
// This pattern is common in Dart applications:
class MyApp {
  static MyApp? _instance;
  static MyApp get instance => _instance!;

  static void initialize() {
    _instance = MyApp._();
  }

  MyApp._();
}

// WRONG - crashes if called before initialize()
// d4rt.registerGlobalVariable('app', MyApp.instance, lib);

// CORRECT - evaluates when accessed
d4rt.registerGlobalGetter('app', () => MyApp.instance, lib);

// Later...
MyApp.initialize();
d4rt.execute(source: "import '$lib';\nmain() => print(app);");  // Works!
```

### Registration Order

Register a library's globals **before** the `execute()` whose script imports it.
Anything registered before that point stays visible to later `eval()` calls on
the same instance:

```dart
d4rt.registerGlobalVariable('counter', 42, lib);
d4rt.execute(source: "import '$lib';\nmain() => counter;");
d4rt.eval('counter + 10');   // 52
```

Registering a library's *first* member after `execute()` does not work: the
import in the earlier script has nothing to resolve, and that `execute()`
itself fails with `Package module source not preloaded for URI: <lib>`. Register
first, execute second.

---

## Best Practices

- **Clear Naming:** Use distinct and clear names for your bridged types in the `name` property of definitions to avoid confusion in scripts.
- **Robust Adapters:**
  - Thoroughly validate argument counts and types in your adapter functions. Throw `ArgumentError` for mismatches.
  - Handle potential `null` values for arguments carefully.
  - Ensure your adapters correctly map script types to native types and vice-versa.
- **Error Handling:** Native methods called by adapters might throw exceptions. While d4rt often wraps these in `RuntimeError`, consider if specific error handling or type conversion is needed within the adapter itself for clarity in the script.
- **Keep Adapters Lean:** Adapters should primarily focus on the "bridging" aspect (type conversion, argument forwarding). Avoid putting complex business logic directly into adapter functions; keep that in your native classes.
- **Documentation:** Document your bridged APIs (available methods, properties, constructor arguments) for script writers.
- **Testing:** Thoroughly test your bridges with various valid and invalid inputs from the script side to ensure they behave as expected.

---

## User Bridges (Overrides)

When using the `tom_d4rt_generator`, you may sometimes need to provide custom implementations for specific methods while keeping the rest auto-generated. This is done via **User Bridges**.

To create a user bridge:
1. Create a class that extends `D4UserBridge`.
2. Implement static methods to handle specific native calls.
3. The generator will detect this class (if placed naming conventions are followed) and delegate to it.

```dart
import 'package:tom_d4rt/d4rt.dart';
import 'package:native_package/native_package.dart';

class MyClassUserBridge extends D4UserBridge {
  // Override logic for specific methods...
  // See Generator documentation for signature details.
}
```

See the [Generator User Bridge Design](../../tom_d4rt_generator/doc/userbridge_override_design.md) for full architectural details.

This guide covers the main aspects of bridging in d4rt. Refer to the example files in the d4rt repository (especially under `test/bridge/`) for more detailed and specific examples of these concepts in action. 
