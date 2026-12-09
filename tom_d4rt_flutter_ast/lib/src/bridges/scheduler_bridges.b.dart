// D4rt Bridge - Generated file, do not edit
// Sources: 5 files
// Generated: 2026-12-09T21:43:29.143301 by tom_d4rt_generator 1.76.0

// ignore_for_file: unused_import, deprecated_member_use, prefer_function_declarations_over_variables, implementation_imports, sort_child_properties_last, non_constant_identifier_names, avoid_function_literals_in_foreach_calls, invalid_use_of_protected_member, unnecessary_non_null_assertion, invalid_use_of_visible_for_testing_member, unnecessary_cast, unused_local_variable, no_leading_underscores_for_local_identifiers, prefer_is_empty, unnecessary_question_mark, unreachable_switch_case, unintended_html_in_doc_comment, empty_constructor_bodies, prefer_const_constructors_in_immutables, prefer_final_fields, unused_field, must_call_super, no_logic_in_create_state, use_key_in_widget_constructors, annotate_overrides, non_const_argument_for_const_parameter, unnecessary_import

import 'package:tom_d4rt_ast/d4rt.dart';
import 'package:tom_d4rt_ast/tom_d4rt_ast.dart';
import 'dart:async';
import 'dart:developer';
import 'dart:ui' as $dart_ui;
import 'dart:ui';

import 'package:flutter/foundation.dart' as $flutter_1;
import 'package:flutter/foundation.dart' as $flutter_2;
import 'package:flutter/foundation.dart' as $flutter_3;
import 'package:flutter/scheduler.dart' as $flutter_4;
import 'package:flutter/scheduler.dart' as $flutter_5;
import 'package:flutter/scheduler.dart' as $flutter_6;
import 'package:flutter/scheduler.dart' as $flutter_7;
import 'package:flutter/scheduler.dart' as $flutter_8;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/basic_message_channel_user_bridge.dart'
    as $tom_d4rt_flutter_ast_1;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/scene_builder_user_bridge.dart'
    as $tom_d4rt_flutter_ast_2;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/state_user_bridge.dart'
    as $tom_d4rt_flutter_ast_3;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/strut_style_user_bridge.dart'
    as $tom_d4rt_flutter_ast_4;
import 'package:tom_d4rt_flutter_ast/src/d4rt_user_bridges/text_user_bridge.dart'
    as $tom_d4rt_flutter_ast_5;

/// Bridge class for flutter_scheduler module.
class FlutterSchedulerBridge {
  /// Returns all bridge class definitions.
  ///
  /// Eager — building every class. Prefer [bridgeClassThunks] +
  /// [bridgeClassTypes] for lazy registration (Step #17); this remains
  /// for diagnostics and callers that need the full list.
  static List<BridgedClass> bridgeClasses() {
    return [
      _createPriorityBridge(),
      _createPerformanceModeRequestHandleBridge(),
      _createSchedulerBindingBridge(),
      _createTickerBridge(),
    ];
  }

  /// Returns deferred factory thunks keyed by class name.
  ///
  /// Each thunk builds one class's [BridgedClass] on demand. Plugs into
  /// the interpreter's lazy registry via [registerBridges] (Step #17).
  static Map<String, BridgedClass Function()> bridgeClassThunks() {
    return {
      'Priority': _createPriorityBridge,
      'PerformanceModeRequestHandle': _createPerformanceModeRequestHandleBridge,
      'SchedulerBinding': _createSchedulerBindingBridge,
      'Ticker': _createTickerBridge,
    };
  }

  /// Returns native [Type]s keyed by class name, parallel to
  /// [bridgeClassThunks] (Step #17). Used to register the native-type
  /// lookup thunk without building the BridgedClass.
  static Map<String, Type> bridgeClassTypes() {
    return {
      'Priority': $flutter_6.Priority,
      'PerformanceModeRequestHandle': $flutter_4.PerformanceModeRequestHandle,
      'SchedulerBinding': $flutter_4.SchedulerBinding,
      'Ticker': $flutter_8.Ticker,
    };
  }

  /// Returns a map of class names to their canonical source URIs.
  ///
  /// Used for deduplication when the same class is exported through
  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).
  static Map<String, String> classSourceUris() {
    return {
      'Priority': 'package:flutter/src/scheduler/priority.dart',
      'PerformanceModeRequestHandle':
          'package:flutter/src/scheduler/binding.dart',
      'SchedulerBinding': 'package:flutter/src/scheduler/binding.dart',
      'Ticker': 'package:flutter/src/scheduler/ticker.dart',
    };
  }

  /// Returns a map of class names to their flattened (transitive)
  /// native supertype names (superclasses, interfaces and mixins).
  ///
  /// Fed to `BridgedClass.registerSupertypes` so interpreted subclasses
  /// of bridged classes pass `is`/subtype checks against bridged
  /// ancestors and the interface-proxy supertype walk resolves up the
  /// chain.
  static Map<String, List<String>> classSupertypes() {
    return {
      'SchedulerBinding': ['BindingBase'],
    };
  }

  /// Returns a map of type alias names to their target class names.
  ///
  /// Type aliases like `typedef MaterialStateProperty<T> = WidgetStateProperty<T>`
  /// are registered so that code using the alias name can resolve to the
  /// bridged class under its canonical name.
  static Map<String, String> classAliases() {
    return {};
  }

  /// Returns the list of function typedef names declared in this library.
  ///
  /// Function typedefs like `typedef VoidCallback = void Function()` are
  /// registered so that they can be used as type arguments in D4rt scripts.
  static List<String> functionTypedefs() {
    return [
      'FrameCallback',
      'TaskCallback',
      'SchedulingStrategy',
      'TimingsCallback',
      'AsyncCallback',
      'AsyncValueGetter',
      'AsyncValueSetter',
      'ServiceExtensionCallback',
      'TickerCallback',
      'VoidCallback',
    ];
  }

  /// Positional arity of each function typedef in [functionTypedefs].
  static Map<String, ({int required, int max})> functionTypedefArity() {
    return {
      'FrameCallback': (required: 1, max: 1),
      'TaskCallback': (required: 0, max: 0),
      'SchedulingStrategy': (required: 0, max: 0),
      'TimingsCallback': (required: 1, max: 1),
      'AsyncCallback': (required: 0, max: 0),
      'AsyncValueGetter': (required: 0, max: 0),
      'AsyncValueSetter': (required: 1, max: 1),
      'ServiceExtensionCallback': (required: 1, max: 1),
      'TickerCallback': (required: 1, max: 1),
      'VoidCallback': (required: 0, max: 0),
    };
  }

  /// Returns all bridged enum definitions.
  static List<BridgedEnumDefinition> bridgedEnums() {
    return [
      BridgedEnumDefinition<$flutter_4.SchedulerPhase>(
        name: 'SchedulerPhase',
        values: $flutter_4.SchedulerPhase.values,
      ),
      BridgedEnumDefinition<$flutter_7.SchedulerServiceExtensions>(
        name: 'SchedulerServiceExtensions',
        values: $flutter_7.SchedulerServiceExtensions.values,
      ),
    ];
  }

  /// Returns a map of enum names to their canonical source URIs.
  ///
  /// Used for deduplication when the same enum is exported through
  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).
  static Map<String, String> enumSourceUris() {
    return {
      'SchedulerPhase': 'package:flutter/src/scheduler/binding.dart',
      'SchedulerServiceExtensions':
          'package:flutter/src/scheduler/service_extensions.dart',
    };
  }

  /// Returns all bridged extension definitions.
  static List<BridgedExtensionDefinition> bridgedExtensions() {
    return [];
  }

  /// Returns a map of extension identifiers to their canonical source URIs.
  static Map<String, String> extensionSourceUris() {
    return {};
  }

  /// GEN-107: Library re-exports declared by the bridged source
  /// libraries. Each tuple mirrors a Dart `export '…'` directive.
  /// Consumed by `registerBridges` via `D4rt.registerLibraryReExport`
  /// (mirrored on `D4rtRunner` in tom_d4rt_ast).
  static List<
    ({String source, String target, Set<String>? show, Set<String>? hide})
  >
  bridgeReExports() {
    return [
      (
        source: 'package:flutter/scheduler.dart',
        target: 'package:flutter/src/scheduler/binding.dart',
        show: null,
        hide: null,
      ),
      (
        source: 'package:flutter/scheduler.dart',
        target: 'package:flutter/src/scheduler/debug.dart',
        show: null,
        hide: null,
      ),
      (
        source: 'package:flutter/scheduler.dart',
        target: 'package:flutter/src/scheduler/priority.dart',
        show: null,
        hide: null,
      ),
      (
        source: 'package:flutter/scheduler.dart',
        target: 'package:flutter/src/scheduler/service_extensions.dart',
        show: null,
        hide: null,
      ),
      (
        source: 'package:flutter/scheduler.dart',
        target: 'package:flutter/src/scheduler/ticker.dart',
        show: null,
        hide: null,
      ),
      (
        source: 'package:flutter/src/scheduler/binding.dart',
        target: 'dart:ui',
        show: {'AppLifecycleState', 'FrameTiming', 'TimingsCallback'},
        hide: null,
      ),
      (
        source: 'package:flutter/src/scheduler/binding.dart',
        target: 'package:flutter/src/scheduler/priority.dart',
        show: {'Priority'},
        hide: null,
      ),
      (
        source: 'package:flutter/src/scheduler/ticker.dart',
        target: 'dart:ui',
        show: {'VoidCallback'},
        hide: null,
      ),
      (
        source: 'package:flutter/src/scheduler/ticker.dart',
        target: 'package:flutter/foundation.dart',
        show: {'DiagnosticsNode'},
        hide: null,
      ),
    ];
  }

  /// Registers all bridges with an interpreter.
  ///
  /// [importPath] is the package import path that D4rt scripts will use
  /// to access these classes (e.g., 'package:my_package/my_package.dart').
  ///
  /// With [onlyOwnPackage] (a sub-package barrel, [subPackageBarrels]),
  /// only the declarations whose source is in [importPath]'s package are
  /// registered: a script importing that barrel sees what the package
  /// declares, not the whole module. (Without it, a module bridging one
  /// `package:characters` extension would put all of its classes under
  /// `package:characters/characters.dart`, which `widgets.dart` re-exports.)
  static void registerBridges(
    D4rt interpreter,
    String importPath, {
    bool onlyOwnPackage = false,
  }) {
    final String? ownPrefix = onlyOwnPackage
        ? 'package:${importPath.substring('package:'.length).split('/').first}/'
        : null;
    bool include(String? sourceUri) =>
        ownPrefix == null ||
        (sourceUri != null && sourceUri.startsWith(ownPrefix));
    // Step #17 — register deferred factory thunks (not pre-built
    // BridgedClass objects): a script touching N of the M classes
    // materializes ≈N (each thunk builds its class on first resolve).
    final classThunks = bridgeClassThunks();
    final classTypes = bridgeClassTypes();
    final classSources = classSourceUris();
    for (final entry in classThunks.entries) {
      if (!include(classSources[entry.key])) continue;
      interpreter.registerBridgedClassLazy(
        entry.key,
        classTypes[entry.key]!,
        entry.value,
        importPath,
        sourceUri: classSources[entry.key],
      );
    }

    // Register the flattened native supertype table so
    // interpreted subclasses pass subtype checks against bridged
    // ancestors. Idempotent — safe to call per barrel.
    BridgedClass.registerSupertypes(classSupertypes());

    // Register bridged enums with source URIs for deduplication
    final enums = bridgedEnums();
    final enumSources = enumSourceUris();
    for (final enumDef in enums) {
      if (!include(enumSources[enumDef.name])) continue;
      interpreter.registerBridgedEnum(
        enumDef,
        importPath,
        sourceUri: enumSources[enumDef.name],
      );
    }

    // Register global variables
    registerGlobalVariables(interpreter, importPath, include: include);

    // Register global functions with source URIs for deduplication
    final funcs = globalFunctions();
    final funcSources = globalFunctionSourceUris();
    final funcSigs = globalFunctionSignatures();
    for (final entry in funcs.entries) {
      if (!include(funcSources[entry.key])) continue;
      interpreter.registertopLevelFunction(
        entry.key,
        entry.value,
        importPath,
        sourceUri: funcSources[entry.key],
        signature: funcSigs[entry.key],
      );
    }

    // Register function typedefs for type resolution
    final typedefs = functionTypedefs();
    final typedefArity = functionTypedefArity();
    // Function typedefs carry no source; a sub-package barrel gets none.
    for (final name in typedefs) {
      if (ownPrefix != null) break;
      final arity = typedefArity[name];
      interpreter.registerFunctionTypedef(
        name,
        importPath,
        requiredPositional: arity?.required,
        maxPositional: arity?.max,
      );
    }

    // GEN-107: Register library re-exports
    for (final r in bridgeReExports()) {
      interpreter.registerLibraryReExport(
        r.source,
        r.target,
        show: r.show,
        hide: r.hide,
      );
    }
  }

  /// Registers all global variables with the interpreter.
  ///
  /// [importPath] is the package import path for library-scoped registration.
  /// Collects all registration errors and throws a single exception
  /// with all error details if any registrations fail.
  static void registerGlobalVariables(
    D4rt interpreter,
    String importPath, {
    bool Function(String? sourceUri)? include,
  }) {
    final errors = <String>[];

    if (include == null ||
        include('package:flutter/src/scheduler/debug.dart')) {
      try {
        interpreter.registerGlobalVariable(
          'debugPrintBeginFrameBanner',
          $flutter_5.debugPrintBeginFrameBanner,
          importPath,
          sourceUri: 'package:flutter/src/scheduler/debug.dart',
        );
      } catch (e) {
        errors.add(
          'Failed to register variable "debugPrintBeginFrameBanner": $e',
        );
      }
    }
    if (include == null ||
        include('package:flutter/src/scheduler/debug.dart')) {
      try {
        interpreter.registerGlobalVariable(
          'debugPrintEndFrameBanner',
          $flutter_5.debugPrintEndFrameBanner,
          importPath,
          sourceUri: 'package:flutter/src/scheduler/debug.dart',
        );
      } catch (e) {
        errors.add(
          'Failed to register variable "debugPrintEndFrameBanner": $e',
        );
      }
    }
    if (include == null ||
        include('package:flutter/src/scheduler/debug.dart')) {
      try {
        interpreter.registerGlobalVariable(
          'debugPrintScheduleFrameStacks',
          $flutter_5.debugPrintScheduleFrameStacks,
          importPath,
          sourceUri: 'package:flutter/src/scheduler/debug.dart',
        );
      } catch (e) {
        errors.add(
          'Failed to register variable "debugPrintScheduleFrameStacks": $e',
        );
      }
    }
    if (include == null ||
        include('package:flutter/src/scheduler/debug.dart')) {
      try {
        interpreter.registerGlobalVariable(
          'debugTracePostFrameCallbacks',
          $flutter_5.debugTracePostFrameCallbacks,
          importPath,
          sourceUri: 'package:flutter/src/scheduler/debug.dart',
        );
      } catch (e) {
        errors.add(
          'Failed to register variable "debugTracePostFrameCallbacks": $e',
        );
      }
    }
    if (include == null ||
        include('package:flutter/src/scheduler/binding.dart')) {
      interpreter.registerGlobalGetter(
        'timeDilation',
        () => $flutter_4.timeDilation,
        importPath,
        sourceUri: 'package:flutter/src/scheduler/binding.dart',
      );
      interpreter.registerGlobalSetter(
        'timeDilation',
        (v) => $flutter_4.timeDilation = v as double,
        importPath,
        sourceUri: 'package:flutter/src/scheduler/binding.dart',
      );
    }

    if (errors.isNotEmpty) {
      throw StateError(
        'Bridge registration errors (flutter_scheduler):\n${errors.join("\n")}',
      );
    }
  }

  /// Returns a map of global function names to their native implementations.
  static Map<String, NativeFunctionImpl> globalFunctions() {
    return {
      'defaultSchedulingStrategy': (visitor, positional, named, typeArgs) {
        final priority = D4.getRequiredNamedArg<int>(
          named,
          'priority',
          'defaultSchedulingStrategy',
        );
        final scheduler = D4.getRequiredNamedArg<$flutter_4.SchedulerBinding>(
          named,
          'scheduler',
          'defaultSchedulingStrategy',
        );
        return $flutter_4.defaultSchedulingStrategy(
          priority: priority,
          scheduler: scheduler,
        );
      },
      'debugAssertAllSchedulerVarsUnset':
          (visitor, positional, named, typeArgs) {
            D4.requireMinArgs(
              positional,
              1,
              'debugAssertAllSchedulerVarsUnset',
            );
            final reason = D4.getRequiredArg<String>(
              positional,
              0,
              'reason',
              'debugAssertAllSchedulerVarsUnset',
            );
            return $flutter_5.debugAssertAllSchedulerVarsUnset(reason);
          },
    };
  }

  /// Returns a map of global function names to their canonical source URIs.
  ///
  /// Used for deduplication when the same function is exported through
  /// multiple barrels (e.g., tom_core_kernel and tom_core_server).
  static Map<String, String> globalFunctionSourceUris() {
    return {
      'defaultSchedulingStrategy': 'package:flutter/src/scheduler/binding.dart',
      'debugAssertAllSchedulerVarsUnset':
          'package:flutter/src/scheduler/debug.dart',
    };
  }

  /// Returns a map of global function names to their display signatures.
  static Map<String, String> globalFunctionSignatures() {
    return {
      'defaultSchedulingStrategy':
          'bool defaultSchedulingStrategy({required int priority, required SchedulerBinding scheduler})',
      'debugAssertAllSchedulerVarsUnset':
          'bool debugAssertAllSchedulerVarsUnset(String reason)',
    };
  }

  /// Returns the list of canonical source library URIs.
  ///
  /// These are the actual source locations of all elements in this bridge,
  /// used for deduplication when the same libraries are exported through
  /// multiple barrels.
  static List<String> sourceLibraries() {
    return [
      'package:flutter/src/scheduler/binding.dart',
      'package:flutter/src/scheduler/debug.dart',
      'package:flutter/src/scheduler/priority.dart',
      'package:flutter/src/scheduler/service_extensions.dart',
      'package:flutter/src/scheduler/ticker.dart',
    ];
  }

  /// Returns the import statement needed for D4rt scripts.
  ///
  /// Use this in your D4rt initialization script to make all
  /// bridged classes available to scripts.
  static String getImportBlock() {
    return "import 'package:flutter/scheduler.dart';";
  }

  /// Returns barrel import URIs for sub-packages discovered through re-exports.
  ///
  /// When a module follows re-exports into sub-packages (e.g., dcli re-exports
  /// dcli_core), D4rt scripts may import those sub-packages directly.
  /// These barrels need to be registered with the interpreter separately
  /// so that module resolution finds content for those URIs.
  static List<String> subPackageBarrels() {
    return [];
  }

  /// Returns a list of bridged enum names.
  static List<String> get enumNames => [
    'SchedulerPhase',
    'SchedulerServiceExtensions',
  ];
}

// =============================================================================
// Priority Bridge
// =============================================================================

BridgedClass _createPriorityBridge() {
  return BridgedClass(
    nativeType: $flutter_6.Priority,
    name: 'Priority',
    isAssignable: (v) => v is $flutter_6.Priority,
    constructors: {},
    getters: {
      'value': (visitor, target) =>
          D4.validateTarget<$flutter_6.Priority>(target, 'Priority').value,
    },
    methods: {
      '+': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_6.Priority>(target, 'Priority');
        final other = D4.getRequiredArg<int>(
          positional,
          0,
          'other',
          'operator+',
        );
        return t + other;
      },
      '-': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_6.Priority>(target, 'Priority');
        final other = D4.getRequiredArg<int>(
          positional,
          0,
          'other',
          'operator-',
        );
        return t - other;
      },
    },
    staticGetters: {
      'idle': (visitor) => $flutter_6.Priority.idle,
      'animation': (visitor) => $flutter_6.Priority.animation,
      'touch': (visitor) => $flutter_6.Priority.touch,
      'kMaxOffset': (visitor) => $flutter_6.Priority.kMaxOffset,
    },
    getterSignatures: {'value': 'int get value'},
    staticGetterSignatures: {
      'idle': 'Priority get idle',
      'animation': 'Priority get animation',
      'touch': 'Priority get touch',
      'kMaxOffset': 'int get kMaxOffset',
    },
  );
}

// =============================================================================
// PerformanceModeRequestHandle Bridge
// =============================================================================

BridgedClass _createPerformanceModeRequestHandleBridge() {
  return BridgedClass(
    nativeType: $flutter_4.PerformanceModeRequestHandle,
    name: 'PerformanceModeRequestHandle',
    isAssignable: (v) => v is $flutter_4.PerformanceModeRequestHandle,
    constructors: {},
    methods: {
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.PerformanceModeRequestHandle>(
          target,
          'PerformanceModeRequestHandle',
        );
        (t as dynamic).dispose();
        return null;
      },
    },
    methodSignatures: {'dispose': 'void dispose()'},
  );
}

// =============================================================================
// SchedulerBinding Bridge
// =============================================================================

BridgedClass _createSchedulerBindingBridge() {
  return BridgedClass(
    nativeType: $flutter_4.SchedulerBinding,
    name: 'SchedulerBinding',
    isAssignable: (v) => v is $flutter_4.SchedulerBinding,
    hierarchyDepth: 1,
    canBeUsedAsMixin: true,
    isAbstract: true,
    constructors: {},
    getters: {
      'schedulingStrategy': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .schedulingStrategy,
      'lifecycleState': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .lifecycleState,
      'transientCallbackCount': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .transientCallbackCount,
      'endOfFrame': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .endOfFrame,
      'hasScheduledFrame': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .hasScheduledFrame,
      'schedulerPhase': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .schedulerPhase,
      'framesEnabled': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .framesEnabled,
      'currentFrameTimeStamp': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .currentFrameTimeStamp,
      'currentSystemFrameTimeStamp': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .currentSystemFrameTimeStamp,
      'window': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .window,
      'platformDispatcher': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .platformDispatcher,
      'locked': (visitor, target) => D4
          .validateTarget<$flutter_4.SchedulerBinding>(
            target,
            'SchedulerBinding',
          )
          .locked,
    },
    setters: {
      'schedulingStrategy': (visitor, target, value) {
        final schedulingStrategyRaw = D4.extractBridgedArgOrNull<dynamic>(
          value,
          'schedulingStrategy',
        );
        D4
                .validateTarget<$flutter_4.SchedulerBinding>(
                  target,
                  'SchedulerBinding',
                )
                .schedulingStrategy =
            ({
              required int priority,
              required $flutter_4.SchedulerBinding scheduler,
            }) {
              return D4.callInterpreterCallback(
                    visitor!,
                    schedulingStrategyRaw,
                    [],
                    {'priority': priority, 'scheduler': scheduler},
                  )
                  as bool;
            };
      },
    },
    methods: {
      'initInstances': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.initInstances();
        return null;
      },
      'addTimingsCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'addTimingsCallback');
        if (positional.isEmpty) {
          throw ArgumentError(
            'addTimingsCallback: Missing required argument "callback" at position 0',
          );
        }
        final callbackRaw = positional[0];
        t.addTimingsCallback((List<FrameTiming> p0) async {
          D4.callInterpreterCallback(visitor!, callbackRaw, [p0]);
          await Future.delayed(const Duration(milliseconds: 1));
        });
        return null;
      },
      'removeTimingsCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'removeTimingsCallback');
        if (positional.isEmpty) {
          throw ArgumentError(
            'removeTimingsCallback: Missing required argument "callback" at position 0',
          );
        }
        final callbackRaw = positional[0];
        t.removeTimingsCallback((List<FrameTiming> p0) async {
          D4.callInterpreterCallback(visitor!, callbackRaw, [p0]);
          await Future.delayed(const Duration(milliseconds: 1));
        });
        return null;
      },
      'initServiceExtensions': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        (t as dynamic).initServiceExtensions();
        return null;
      },
      'resetInternalState': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.resetInternalState();
        return null;
      },
      'handleAppLifecycleStateChanged':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            D4.requireMinArgs(positional, 1, 'handleAppLifecycleStateChanged');
            final state = D4.getRequiredArg<AppLifecycleState>(
              positional,
              0,
              'state',
              'handleAppLifecycleStateChanged',
            );
            t.handleAppLifecycleStateChanged(state);
            return null;
          },
      'scheduleTask': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 2, 'scheduleTask');
        if (positional.isEmpty) {
          throw ArgumentError(
            'scheduleTask: Missing required argument "task" at position 0',
          );
        }
        final taskRaw = positional[0];
        final priority = D4.getRequiredArg<$flutter_6.Priority>(
          positional,
          1,
          'priority',
          'scheduleTask',
        );
        final debugLabel = D4.getOptionalNamedArg<String?>(named, 'debugLabel');
        final flow = D4.getOptionalNamedArg<Flow?>(named, 'flow');
        return t.scheduleTask<Object?>(
          (() {
                return D4.castCallbackResult<FutureOr<Object?>>(
                  D4.callInterpreterCallback(visitor!, taskRaw, []),
                );
              })
              as FutureOr<Object?> Function(),
          priority,
          debugLabel: debugLabel,
          flow: flow,
        );
      },
      'unlocked': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        (t as dynamic).unlocked();
        return null;
      },
      'handleEventLoopCallback':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            return t.handleEventLoopCallback();
          },
      'scheduleFrameCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'scheduleFrameCallback');
        if (positional.isEmpty) {
          throw ArgumentError(
            'scheduleFrameCallback: Missing required argument "callback" at position 0',
          );
        }
        final callbackRaw = positional[0];
        final rescheduling = D4.getNamedArgWithDefault<bool>(
          named,
          'rescheduling',
          false,
        );
        final scheduleNewFrame = D4.getNamedArgWithDefault<bool>(
          named,
          'scheduleNewFrame',
          true,
        );
        return t.scheduleFrameCallback(
          (Duration p0) async {
            D4.callInterpreterCallback(visitor!, callbackRaw, [p0]);
            await Future.delayed(const Duration(milliseconds: 1));
          },
          rescheduling: rescheduling,
          scheduleNewFrame: scheduleNewFrame,
        );
      },
      'cancelFrameCallbackWithId':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            D4.requireMinArgs(positional, 1, 'cancelFrameCallbackWithId');
            final id = D4.getRequiredArg<int>(
              positional,
              0,
              'id',
              'cancelFrameCallbackWithId',
            );
            t.cancelFrameCallbackWithId(id);
            return null;
          },
      'debugAssertNoTransientCallbacks':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            D4.requireMinArgs(positional, 1, 'debugAssertNoTransientCallbacks');
            final reason = D4.getRequiredArg<String>(
              positional,
              0,
              'reason',
              'debugAssertNoTransientCallbacks',
            );
            return t.debugAssertNoTransientCallbacks(reason);
          },
      'debugAssertNoPendingPerformanceModeRequests':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            D4.requireMinArgs(
              positional,
              1,
              'debugAssertNoPendingPerformanceModeRequests',
            );
            final reason = D4.getRequiredArg<String>(
              positional,
              0,
              'reason',
              'debugAssertNoPendingPerformanceModeRequests',
            );
            return t.debugAssertNoPendingPerformanceModeRequests(reason);
          },
      'debugAssertNoTimeDilation':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            D4.requireMinArgs(positional, 1, 'debugAssertNoTimeDilation');
            final reason = D4.getRequiredArg<String>(
              positional,
              0,
              'reason',
              'debugAssertNoTimeDilation',
            );
            return t.debugAssertNoTimeDilation(reason);
          },
      'addPersistentFrameCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'addPersistentFrameCallback');
        if (positional.isEmpty) {
          throw ArgumentError(
            'addPersistentFrameCallback: Missing required argument "callback" at position 0',
          );
        }
        final callbackRaw = positional[0];
        t.addPersistentFrameCallback((Duration p0) async {
          D4.callInterpreterCallback(visitor!, callbackRaw, [p0]);
          await Future.delayed(const Duration(milliseconds: 1));
        });
        return null;
      },
      'addPostFrameCallback': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'addPostFrameCallback');
        if (positional.isEmpty) {
          throw ArgumentError(
            'addPostFrameCallback: Missing required argument "callback" at position 0',
          );
        }
        final callbackRaw = positional[0];
        final debugLabel = D4.getNamedArgWithDefault<String>(
          named,
          'debugLabel',
          'callback',
        );
        t.addPostFrameCallback((Duration p0) async {
          D4.callInterpreterCallback(visitor!, callbackRaw, [p0]);
          await Future.delayed(const Duration(milliseconds: 1));
        }, debugLabel: debugLabel);
        return null;
      },
      'ensureFrameCallbacksRegistered':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            t.ensureFrameCallbacksRegistered();
            return null;
          },
      'ensureVisualUpdate': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.ensureVisualUpdate();
        return null;
      },
      'scheduleFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.scheduleFrame();
        return null;
      },
      'scheduleForcedFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.scheduleForcedFrame();
        return null;
      },
      'scheduleWarmUpFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.scheduleWarmUpFrame();
        return null;
      },
      'resetEpoch': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.resetEpoch();
        return null;
      },
      'handleBeginFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'handleBeginFrame');
        final rawTimeStamp = D4.getRequiredArg<Duration?>(
          positional,
          0,
          'rawTimeStamp',
          'handleBeginFrame',
        );
        t.handleBeginFrame(rawTimeStamp);
        return null;
      },
      'requestPerformanceMode': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'requestPerformanceMode');
        final mode = D4.getRequiredArg<DartPerformanceMode>(
          positional,
          0,
          'mode',
          'requestPerformanceMode',
        );
        return t.requestPerformanceMode(mode);
      },
      'debugGetRequestedPerformanceMode':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            return t.debugGetRequestedPerformanceMode();
          },
      'handleDrawFrame': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        t.handleDrawFrame();
        return null;
      },
      'debugCheckZone': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'debugCheckZone');
        final entryPoint = D4.getRequiredArg<String>(
          positional,
          0,
          'entryPoint',
          'debugCheckZone',
        );
        return t.debugCheckZone(entryPoint);
      },
      'lockEvents': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 1, 'lockEvents');
        if (positional.isEmpty) {
          throw ArgumentError(
            'lockEvents: Missing required argument "callback" at position 0',
          );
        }
        final callbackRaw = positional[0];
        return t.lockEvents(
          (() {
                return Future.value(
                  D4.callInterpreterCallback(visitor!, callbackRaw, []),
                );
              })
              as Future<void> Function(),
        );
      },
      'reassembleApplication': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        return t.reassembleApplication();
      },
      'performReassemble': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        return t.performReassemble();
      },
      'registerSignalServiceExtension':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            final name = D4.getRequiredNamedArg<String>(
              named,
              'name',
              'registerSignalServiceExtension',
            );
            if (!named.containsKey('callback') || named['callback'] == null) {
              throw ArgumentError(
                'registerSignalServiceExtension: Missing required named argument "callback"',
              );
            }
            final callbackRaw = named['callback'];
            t.registerSignalServiceExtension(
              name: name,
              callback:
                  (() {
                        return Future.value(
                          D4.callInterpreterCallback(visitor!, callbackRaw, []),
                        );
                      })
                      as Future<void> Function(),
            );
            return null;
          },
      'registerBoolServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        final name = D4.getRequiredNamedArg<String>(
          named,
          'name',
          'registerBoolServiceExtension',
        );
        if (!named.containsKey('getter') || named['getter'] == null) {
          throw ArgumentError(
            'registerBoolServiceExtension: Missing required named argument "getter"',
          );
        }
        final getterRaw = named['getter'];
        if (!named.containsKey('setter') || named['setter'] == null) {
          throw ArgumentError(
            'registerBoolServiceExtension: Missing required named argument "setter"',
          );
        }
        final setterRaw = named['setter'];
        t.registerBoolServiceExtension(
          name: name,
          getter:
              (() {
                    return Future.value(
                      D4.callInterpreterCallback(visitor!, getterRaw, []),
                    ).then((v) => v as bool);
                  })
                  as Future<bool> Function(),
          setter:
              ((bool p0) {
                    return Future.value(
                      D4.callInterpreterCallback(visitor!, setterRaw, [p0]),
                    );
                  })
                  as Future<void> Function(bool),
        );
        return null;
      },
      'registerNumericServiceExtension':
          (visitor, target, positional, named, typeArgs) {
            final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
              target,
              'SchedulerBinding',
            );
            final name = D4.getRequiredNamedArg<String>(
              named,
              'name',
              'registerNumericServiceExtension',
            );
            if (!named.containsKey('getter') || named['getter'] == null) {
              throw ArgumentError(
                'registerNumericServiceExtension: Missing required named argument "getter"',
              );
            }
            final getterRaw = named['getter'];
            if (!named.containsKey('setter') || named['setter'] == null) {
              throw ArgumentError(
                'registerNumericServiceExtension: Missing required named argument "setter"',
              );
            }
            final setterRaw = named['setter'];
            t.registerNumericServiceExtension(
              name: name,
              getter:
                  (() {
                        return Future.value(
                          D4.callInterpreterCallback(visitor!, getterRaw, []),
                        ).then((v) => v as double);
                      })
                      as Future<double> Function(),
              setter:
                  ((double p0) {
                        return Future.value(
                          D4.callInterpreterCallback(visitor!, setterRaw, [p0]),
                        );
                      })
                      as Future<void> Function(double),
            );
            return null;
          },
      'postEvent': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        D4.requireMinArgs(positional, 2, 'postEvent');
        final eventKind = D4.getRequiredArg<String>(
          positional,
          0,
          'eventKind',
          'postEvent',
        );
        if (positional.length <= 1) {
          throw ArgumentError(
            'postEvent: Missing required argument "eventData" at position 1',
          );
        }
        final eventData = D4.coerceMap<String, dynamic>(
          positional[1],
          'eventData',
        );
        t.postEvent(eventKind, eventData);
        return null;
      },
      'registerStringServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        final name = D4.getRequiredNamedArg<String>(
          named,
          'name',
          'registerStringServiceExtension',
        );
        if (!named.containsKey('getter') || named['getter'] == null) {
          throw ArgumentError(
            'registerStringServiceExtension: Missing required named argument "getter"',
          );
        }
        final getterRaw = named['getter'];
        if (!named.containsKey('setter') || named['setter'] == null) {
          throw ArgumentError(
            'registerStringServiceExtension: Missing required named argument "setter"',
          );
        }
        final setterRaw = named['setter'];
        t.registerStringServiceExtension(
          name: name,
          getter:
              (() {
                    return Future.value(
                      D4.callInterpreterCallback(visitor!, getterRaw, []),
                    ).then((v) => v as String);
                  })
                  as Future<String> Function(),
          setter:
              ((String p0) {
                    return Future.value(
                      D4.callInterpreterCallback(visitor!, setterRaw, [p0]),
                    );
                  })
                  as Future<void> Function(String),
        );
        return null;
      },
      'registerServiceExtension': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        final name = D4.getRequiredNamedArg<String>(
          named,
          'name',
          'registerServiceExtension',
        );
        if (!named.containsKey('callback') || named['callback'] == null) {
          throw ArgumentError(
            'registerServiceExtension: Missing required named argument "callback"',
          );
        }
        final callbackRaw = named['callback'];
        t.registerServiceExtension(
          name: name,
          callback:
              ((Map<String, String> p0) {
                    return Future.value(
                      D4.callInterpreterCallback(visitor!, callbackRaw, [p0]),
                    ).then((v) => v as Map<String, dynamic>);
                  })
                  as Future<Map<String, dynamic>> Function(Map<String, String>),
        );
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_4.SchedulerBinding>(
          target,
          'SchedulerBinding',
        );
        return t.toString();
      },
    },
    staticGetters: {
      'instance': (visitor) => $flutter_4.SchedulerBinding.instance,
    },
    staticMethods: {
      'debugPrintTransientCallbackRegistrationStack':
          (visitor, positional, named, typeArgs) {
            return $flutter_4
                .SchedulerBinding.debugPrintTransientCallbackRegistrationStack();
          },
    },
    methodSignatures: {
      'initInstances': 'void initInstances()',
      'addTimingsCallback': 'void addTimingsCallback(TimingsCallback callback)',
      'removeTimingsCallback':
          'void removeTimingsCallback(TimingsCallback callback)',
      'initServiceExtensions': 'void initServiceExtensions()',
      'resetInternalState': 'void resetInternalState()',
      'handleAppLifecycleStateChanged':
          'void handleAppLifecycleStateChanged(AppLifecycleState state)',
      'scheduleTask':
          'Future<T> scheduleTask(TaskCallback<T> task, Priority priority, {String? debugLabel, Flow? flow})',
      'unlocked': 'void unlocked()',
      'handleEventLoopCallback': 'bool handleEventLoopCallback()',
      'scheduleFrameCallback':
          'int scheduleFrameCallback(FrameCallback callback, {bool rescheduling = false, bool scheduleNewFrame = true})',
      'cancelFrameCallbackWithId': 'void cancelFrameCallbackWithId(int id)',
      'debugAssertNoTransientCallbacks':
          'bool debugAssertNoTransientCallbacks(String reason)',
      'debugAssertNoPendingPerformanceModeRequests':
          'bool debugAssertNoPendingPerformanceModeRequests(String reason)',
      'debugAssertNoTimeDilation':
          'bool debugAssertNoTimeDilation(String reason)',
      'addPersistentFrameCallback':
          'void addPersistentFrameCallback(FrameCallback callback)',
      'addPostFrameCallback':
          'void addPostFrameCallback(FrameCallback callback, {String debugLabel = \'callback\'})',
      'ensureFrameCallbacksRegistered': 'void ensureFrameCallbacksRegistered()',
      'ensureVisualUpdate': 'void ensureVisualUpdate()',
      'scheduleFrame': 'void scheduleFrame()',
      'scheduleForcedFrame': 'void scheduleForcedFrame()',
      'scheduleWarmUpFrame': 'void scheduleWarmUpFrame()',
      'resetEpoch': 'void resetEpoch()',
      'handleBeginFrame': 'void handleBeginFrame(Duration? rawTimeStamp)',
      'requestPerformanceMode':
          'PerformanceModeRequestHandle? requestPerformanceMode(DartPerformanceMode mode)',
      'debugGetRequestedPerformanceMode':
          'DartPerformanceMode? debugGetRequestedPerformanceMode()',
      'handleDrawFrame': 'void handleDrawFrame()',
      'debugCheckZone': 'bool debugCheckZone(String entryPoint)',
      'lockEvents': 'Future<void> lockEvents(Future<void> Function() callback)',
      'reassembleApplication': 'Future<void> reassembleApplication()',
      'performReassemble': 'Future<void> performReassemble()',
      'registerSignalServiceExtension':
          'void registerSignalServiceExtension({required String name, required AsyncCallback callback})',
      'registerBoolServiceExtension':
          'void registerBoolServiceExtension({required String name, required AsyncValueGetter<bool> getter, required AsyncValueSetter<bool> setter})',
      'registerNumericServiceExtension':
          'void registerNumericServiceExtension({required String name, required AsyncValueGetter<double> getter, required AsyncValueSetter<double> setter})',
      'postEvent':
          'void postEvent(String eventKind, Map<String, dynamic> eventData)',
      'registerStringServiceExtension':
          'void registerStringServiceExtension({required String name, required AsyncValueGetter<String> getter, required AsyncValueSetter<String> setter})',
      'registerServiceExtension':
          'void registerServiceExtension({required String name, required ServiceExtensionCallback callback})',
      'toString': 'String toString()',
    },
    getterSignatures: {
      'schedulingStrategy': 'SchedulingStrategy get schedulingStrategy',
      'lifecycleState': 'AppLifecycleState? get lifecycleState',
      'transientCallbackCount': 'int get transientCallbackCount',
      'endOfFrame': 'Future<void> get endOfFrame',
      'hasScheduledFrame': 'bool get hasScheduledFrame',
      'schedulerPhase': 'SchedulerPhase get schedulerPhase',
      'framesEnabled': 'bool get framesEnabled',
      'currentFrameTimeStamp': 'Duration get currentFrameTimeStamp',
      'currentSystemFrameTimeStamp': 'Duration get currentSystemFrameTimeStamp',
      'window': 'SingletonFlutterWindow get window',
      'platformDispatcher': 'PlatformDispatcher get platformDispatcher',
      'locked': 'bool get locked',
    },
    setterSignatures: {
      'schedulingStrategy': 'set schedulingStrategy(dynamic value)',
    },
    staticMethodSignatures: {
      'debugPrintTransientCallbackRegistrationStack':
          'void debugPrintTransientCallbackRegistrationStack()',
    },
    staticGetterSignatures: {'instance': 'SchedulerBinding get instance'},
  );
}

// =============================================================================
// Ticker Bridge
// =============================================================================

BridgedClass _createTickerBridge() {
  return BridgedClass(
    nativeType: $flutter_8.Ticker,
    name: 'Ticker',
    isAssignable: (v) => v is $flutter_8.Ticker,
    constructors: {
      '': (visitor, positional, named) {
        D4.requireMinArgs(positional, 1, 'Ticker');
        if (positional.isEmpty) {
          throw ArgumentError(
            'Ticker: Missing required argument "_onTick" at position 0',
          );
        }
        final onTickRaw = positional[0];
        final debugLabel = D4.getOptionalNamedArg<String?>(named, 'debugLabel');
        return $flutter_8.Ticker((Duration p0) async {
          D4.callInterpreterCallback(visitor!, onTickRaw, [p0]);
          await Future.delayed(const Duration(milliseconds: 1));
        }, debugLabel: debugLabel);
      },
    },
    getters: {
      'forceFrames': (visitor, target) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').forceFrames,
      'debugLabel': (visitor, target) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').debugLabel,
      'muted': (visitor, target) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').muted,
      'isTicking': (visitor, target) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').isTicking,
      'isActive': (visitor, target) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').isActive,
      'scheduled': (visitor, target) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').scheduled,
      'shouldScheduleTick': (visitor, target) => D4
          .validateTarget<$flutter_8.Ticker>(target, 'Ticker')
          .shouldScheduleTick,
    },
    setters: {
      'forceFrames': (visitor, target, value) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').forceFrames =
              D4.extractBridgedArg<bool>(value, 'forceFrames'),
      'muted': (visitor, target, value) =>
          D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker').muted = D4
              .extractBridgedArg<bool>(value, 'muted'),
    },
    methods: {
      'start': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        return t.start();
      },
      'describeForError': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        D4.requireMinArgs(positional, 1, 'describeForError');
        final name = D4.getRequiredArg<String>(
          positional,
          0,
          'name',
          'describeForError',
        );
        return t.describeForError(name);
      },
      'stop': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        final canceled = D4.getNamedArgWithDefault<bool>(
          named,
          'canceled',
          false,
        );
        t.stop(canceled: canceled);
        return null;
      },
      'scheduleTick': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        final rescheduling = D4.getNamedArgWithDefault<bool>(
          named,
          'rescheduling',
          false,
        );
        t.scheduleTick(rescheduling: rescheduling);
        return null;
      },
      'unscheduleTick': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        t.unscheduleTick();
        return null;
      },
      'absorbTicker': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        D4.requireMinArgs(positional, 1, 'absorbTicker');
        final originalTicker = D4.getRequiredArg<$flutter_8.Ticker>(
          positional,
          0,
          'originalTicker',
          'absorbTicker',
        );
        t.absorbTicker(originalTicker);
        return null;
      },
      'dispose': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        (t as dynamic).dispose();
        return null;
      },
      'toString': (visitor, target, positional, named, typeArgs) {
        final t = D4.validateTarget<$flutter_8.Ticker>(target, 'Ticker');
        final debugIncludeStack = D4.getNamedArgWithDefault<bool>(
          named,
          'debugIncludeStack',
          false,
        );
        return t.toString(debugIncludeStack: debugIncludeStack);
      },
    },
    constructorSignatures: {
      '': 'Ticker(TickerCallback _onTick, {String? debugLabel})',
    },
    methodSignatures: {
      'start': 'TickerFuture start()',
      'describeForError': 'DiagnosticsNode describeForError(String name)',
      'stop': 'void stop({bool canceled = false})',
      'scheduleTick': 'void scheduleTick({bool rescheduling = false})',
      'unscheduleTick': 'void unscheduleTick()',
      'absorbTicker': 'void absorbTicker(Ticker originalTicker)',
      'dispose': 'void dispose()',
      'toString': 'String toString({bool debugIncludeStack = false})',
    },
    getterSignatures: {
      'forceFrames': 'bool get forceFrames',
      'debugLabel': 'String? get debugLabel',
      'muted': 'bool get muted',
      'isTicking': 'bool get isTicking',
      'isActive': 'bool get isActive',
      'scheduled': 'bool get scheduled',
      'shouldScheduleTick': 'bool get shouldScheduleTick',
    },
    setterSignatures: {
      'forceFrames': 'set forceFrames(dynamic value)',
      'muted': 'set muted(bool value)',
    },
  );
}
