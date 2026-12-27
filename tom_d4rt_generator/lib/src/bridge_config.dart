/// D4rt Bridge Configuration
///
/// Represents the configuration for generating D4rt bridges from a JSON file.
library;

import 'dart:convert';
import 'dart:io';

import 'deprecation_version.dart';

/// The `package:` URI a D4rt script imports for the barrel [path] of
/// [packageName].
///
/// A URI (`package:`, `dart:`) is returned as written. A path is the barrel's
/// location in the package: `lib/x.dart` (relative to the package root, the
/// form `barrelFiles` documents) and `x.dart` (relative to `lib/`, the form
/// `barrelImport` takes) both resolve to `package:<packageName>/x.dart`. Only
/// files under `lib/` can be imported, so there is no other form.
String barrelImportUri(String path, String packageName) {
  if (path.startsWith('package:') || path.startsWith('dart:')) return path;
  var libRelative = path.replaceAll(r'\', '/');
  if (libRelative.startsWith('./')) libRelative = libRelative.substring(2);
  if (libRelative.startsWith('lib/')) libRelative = libRelative.substring(4);
  return 'package:$packageName/$libRelative';
}

/// Configuration for a single module within a project.
class ModuleConfig {
  /// The name of the module.
  final String name;

  /// List of barrel files to process for this module, each a `package:` URI or
  /// a path relative to the package root (`lib/my_package.dart`).
  final List<String> barrelFiles;

  /// Output path for the generated bridge file.
  final String outputPath;

  /// Optional import a script uses for this module: a `package:` URI or a path
  /// relative to `lib/`. Defaults to the first of [barrelFiles].
  final String? barrelImport;

  /// Patterns to exclude from processing.
  final List<String> excludePatterns;

  /// Specific class names to exclude from processing.
  final List<String> excludeClasses;

  /// Specific enum names to exclude from processing.
  final List<String> excludeEnums;

  /// Specific global function names to exclude from processing.
  final List<String> excludeFunctions;

  /// Specific constructors to exclude from processing, qualified by class.
  ///
  /// Each entry is `ClassName.constructorName` (e.g. `Image.file`). Use
  /// `ClassName.new` to target the unnamed/default constructor. The class
  /// itself is still bridged — only the listed constructor is dropped.
  ///
  /// This is the mechanism for keeping a widely-used class while pruning a
  /// single constructor that drags in an unwanted dependency (e.g. dropping
  /// `Image.file`, which takes a `dart:io` `File`, from the web-safe bridges).
  final List<String> excludeConstructors;

  /// Specific global variable names to exclude from processing.
  final List<String> excludeVariables;

  /// Glob patterns for source URIs to exclude.
  ///
  /// These patterns are matched against the source URI of classes, enums,
  /// functions, and variables (e.g., `package:dcli/src/shell/shell.dart`).
  ///
  /// Patterns may also include element selectors after '#', to exclude only
  /// specific symbols from a source file:
  /// - `package:dcli_core/src/functions/backup.dart#backupFile,restoreFile`
  /// - `package:dcli_core/src/util/file.dart#*Temp*`
  ///
  /// Example patterns:
  /// - `package:dcli/src/shell/**` - exclude all files in dcli's shell folder
  /// - `package:*/src/internal/*` - exclude internal folders from any package
  /// - `package:some_pkg/**` - exclude entire package
  final List<String> excludeSourcePatterns;

  /// Whether to follow all re-exports from external packages by default.
  ///
  /// When true (default), the generator will follow `export 'package:...'`
  /// directives and generate bridges for classes in those packages.
  /// Use [skipReExports] to exclude specific packages from being followed.
  ///
  /// When false, only packages listed in [followReExports] will be followed.
  final bool followAllReExports;

  /// List of external packages to skip when following re-exports.
  ///
  /// Only used when [followAllReExports] is true. Package names in this list
  /// will not be followed even if they appear in export directives.
  ///
  /// Example: `['some_large_package', 'internal_only']`
  final List<String> skipReExports;

  /// List of external packages to follow re-exports from.
  ///
  /// Only used when [followAllReExports] is false.
  /// When a barrel file re-exports from an external package (e.g.,
  /// `export 'package:tom_basics/tom_basics.dart';`), only packages
  /// in this list will be followed for generating bridges.
  ///
  /// Example: `['tom_basics', 'tom_crypto']`
  final List<String> followReExports;

  /// Optional show clause for the generated import statement.
  ///
  /// When specified, the generated import in getImportBlock() will include
  /// `show ClassName1, ClassName2, ...` to limit what symbols are visible
  /// to D4rt scripts from this module.
  ///
  /// Example: `['TomService', 'TomEnvironment']`
  final List<String> importShowClause;

  /// Optional hide clause for the generated import statement.
  ///
  /// When specified, the generated import in getImportBlock() will include
  /// `hide functionName, ClassName, ...` to exclude specific symbols
  /// from being visible to D4rt scripts from this module.
  ///
  /// This is useful for resolving duplicate global function/variable names
  /// when multiple modules export the same symbol.
  ///
  /// Example: `['prettyJson', 'mergeMapsOneSided']`
  final List<String> importHideClause;

  /// Whether to generate bridges for deprecated elements.
  ///
  /// When false (default), classes, methods, functions, and variables
  /// marked with @deprecated or @Deprecated() are skipped during generation.
  /// A summary of skipped elements is printed at the end of generation.
  ///
  /// When true, deprecated elements are included in the generated bridges.
  /// The generated file will include `deprecated_member_use` in ignore_for_file.
  final bool generateDeprecatedElements;

  /// A.5: per-symbol opt-in for `@Deprecated` elements.
  ///
  /// When [generateDeprecatedElements] is false (the default), a deprecated
  /// element is still emitted if its simple name appears in this list. This
  /// allows whitelisting a handful of deprecated SDK symbols a script depends
  /// on without flipping the whole module to include every deprecated member.
  /// Empty by default ⇒ no symbols opted in (fully back-compatible).
  final List<String> deprecatedAllowlist;

  /// GitHub #30: this module's `strictNamedArgs` setting,
  /// overriding [BridgeConfig.strictNamedArgs]; null inherits it. Resolve it
  /// with [BridgeConfig.strictNamedArgsFor].
  final bool? strictNamedArgs;

  const ModuleConfig({
    required this.name,
    required this.barrelFiles,
    required this.outputPath,
    this.barrelImport,
    this.excludePatterns = const [],
    this.excludeClasses = const [],
    this.excludeEnums = const [],
    this.excludeFunctions = const [],
    this.excludeConstructors = const [],
    this.excludeVariables = const [],
    this.excludeSourcePatterns = const [],
    this.followAllReExports = true,
    this.skipReExports = const [],
    this.followReExports = const [],
    this.importShowClause = const [],
    this.importHideClause = const [],
    this.generateDeprecatedElements = false,
    this.deprecatedAllowlist = const [],
    this.strictNamedArgs,
  });

  factory ModuleConfig.fromJson(Map<String, dynamic> json) {
    final barrelImport = json['barrelImport'] as String?;
    final barrelFilesList = json['barrelFiles'] as List?;
    // Default barrelFiles to [barrelImport] if not provided
    final barrelFiles =
        barrelFilesList?.cast<String>() ??
        (barrelImport != null ? [barrelImport] : <String>[]);

    return ModuleConfig(
      name: json['name'] as String,
      barrelFiles: barrelFiles,
      outputPath: json['outputPath'] as String,
      barrelImport: barrelImport,
      excludePatterns: (json['excludePatterns'] as List?)?.cast<String>() ?? [],
      excludeClasses: (json['excludeClasses'] as List?)?.cast<String>() ?? [],
      excludeEnums: (json['excludeEnums'] as List?)?.cast<String>() ?? [],
      excludeFunctions:
          (json['excludeFunctions'] as List?)?.cast<String>() ?? [],
      excludeConstructors:
          (json['excludeConstructors'] as List?)?.cast<String>() ?? [],
      excludeVariables:
          (json['excludeVariables'] as List?)?.cast<String>() ?? [],
      excludeSourcePatterns:
          (json['excludeSourcePatterns'] as List?)?.cast<String>() ?? [],
      followAllReExports: json['followAllReExports'] as bool? ?? true,
      skipReExports: (json['skipReExports'] as List?)?.cast<String>() ?? [],
      followReExports: (json['followReExports'] as List?)?.cast<String>() ?? [],
      importShowClause:
          (json['importShowClause'] as List?)?.cast<String>() ?? [],
      importHideClause:
          (json['importHideClause'] as List?)?.cast<String>() ?? [],
      generateDeprecatedElements:
          json['generateDeprecatedElements'] as bool? ?? false,
      deprecatedAllowlist:
          (json['deprecatedAllowlist'] as List?)?.cast<String>() ?? [],
      strictNamedArgs: json['strictNamedArgs'] as bool?,
    );
  }

  /// This module with its own `strictNamedArgs` setting replaced by [value]
  /// (null inherits the global one).
  ModuleConfig withStrictNamedArgs(bool? value) => ModuleConfig(
    name: name,
    barrelFiles: barrelFiles,
    outputPath: outputPath,
    barrelImport: barrelImport,
    excludePatterns: excludePatterns,
    excludeClasses: excludeClasses,
    excludeEnums: excludeEnums,
    excludeFunctions: excludeFunctions,
    excludeConstructors: excludeConstructors,
    excludeVariables: excludeVariables,
    excludeSourcePatterns: excludeSourcePatterns,
    followAllReExports: followAllReExports,
    skipReExports: skipReExports,
    followReExports: followReExports,
    importShowClause: importShowClause,
    importHideClause: importHideClause,
    generateDeprecatedElements: generateDeprecatedElements,
    deprecatedAllowlist: deprecatedAllowlist,
    strictNamedArgs: value,
  );

  /// The import a D4rt script uses for this module, as a `package:` URI:
  /// [barrelImport], else the first of [barrelFiles], through
  /// [barrelImportUri]. The bridges are registered under it.
  String scriptImport(String packageName) =>
      barrelImportUri(barrelImport ?? barrelFiles.first, packageName);

  /// Every import a D4rt script may use for this module: [scriptImport] first,
  /// then each of [barrelFiles] as a `package:` URI, without duplicates.
  List<String> scriptImports(String packageName) => {
    scriptImport(packageName),
    for (final barrel in barrelFiles) barrelImportUri(barrel, packageName),
  }.toList();

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'barrelFiles': barrelFiles,
      'outputPath': outputPath,
      if (barrelImport != null) 'barrelImport': barrelImport,
      if (excludePatterns.isNotEmpty) 'excludePatterns': excludePatterns,
      if (excludeClasses.isNotEmpty) 'excludeClasses': excludeClasses,
      if (excludeEnums.isNotEmpty) 'excludeEnums': excludeEnums,
      if (excludeFunctions.isNotEmpty) 'excludeFunctions': excludeFunctions,
      if (excludeConstructors.isNotEmpty)
        'excludeConstructors': excludeConstructors,
      if (excludeVariables.isNotEmpty) 'excludeVariables': excludeVariables,
      if (excludeSourcePatterns.isNotEmpty)
        'excludeSourcePatterns': excludeSourcePatterns,
      if (!followAllReExports) 'followAllReExports': followAllReExports,
      if (skipReExports.isNotEmpty) 'skipReExports': skipReExports,
      if (followReExports.isNotEmpty) 'followReExports': followReExports,
      if (importShowClause.isNotEmpty) 'importShowClause': importShowClause,
      if (importHideClause.isNotEmpty) 'importHideClause': importHideClause,
      if (generateDeprecatedElements)
        'generateDeprecatedElements': generateDeprecatedElements,
      if (deprecatedAllowlist.isNotEmpty)
        'deprecatedAllowlist': deprecatedAllowlist,
      if (strictNamedArgs != null) 'strictNamedArgs': strictNamedArgs,
    };
  }
}

/// Configuration for an imported bridge package.
///
/// This allows the generated dartscript.dart to import and call registration
/// methods from external bridge packages.
class ImportedBridgeConfig {
  /// The import path for the bridge package (e.g., 'package:tom_d4rt_dcli/dartscript.b.dart').
  final String import;

  /// The registration class name (e.g., 'TomD4rtDcliBridge').
  final String className;

  const ImportedBridgeConfig({required this.import, required this.className});

  factory ImportedBridgeConfig.fromJson(Map<String, dynamic> json) {
    return ImportedBridgeConfig(
      import: json['import'] as String,
      className: json['class'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {'import': import, 'class': className};
  }
}

/// Configuration for a proxy class to be generated.
///
/// Proxy classes are adapter subclasses of abstract classes that delegate
/// abstract methods to callback `Function` parameters. This enables D4rt
/// scripts to provide implementations of abstract delegates like
/// `CustomPainter`, `CustomClipper`, etc.
class ProxyClassConfig {
  /// The fully qualified class name to generate a proxy for (e.g., 'CustomPainter').
  final String className;

  /// Optional custom name for the generated proxy class.
  /// Defaults to 'D4rt{className}' (e.g., 'D4rtCustomPainter').
  final String? proxyName;

  /// Bridged mixin names for which a *declared-variant* native proxy class
  /// should be generated in addition to the plain proxy.
  ///
  /// Some bridged base classes (notably `State` and `RenderBox`) need a
  /// native proxy that *actually mixes in* a real Flutter mixin
  /// (`SingleTickerProviderStateMixin`, `RestorationMixin`,
  /// `AutomaticKeepAliveClientMixin`, …) because the mixin's overrides must
  /// run natively — Dart cannot add a mixin to a class at runtime. Rather
  /// than hand-writing one near-verbatim proxy class per mixin, the generator
  /// emits one variant per name here from a single parameterized template
  /// (the re-entrancy-guarded lifecycle set plus a per-mixin extra-override
  /// slot). The empty default keeps the feature dormant.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   proxyClasses:
  ///     - className: State
  ///       mixinVariants:
  ///         - SingleTickerProviderStateMixin
  ///         - TickerProviderStateMixin
  ///         - RestorationMixin
  ///         - AutomaticKeepAliveClientMixin
  /// ```
  final List<String> mixinVariants;

  /// Generic type-argument variants for which a typed native proxy class
  /// should be generated, plus a `registerInterfaceProxy` selector switch
  /// that picks the variant matching the script's reified bridged-super type
  /// argument.
  ///
  /// An invariant generic delegate such as `CustomClipper<T>` cannot be
  /// satisfied by a single `CustomClipper<Path>` proxy: Flutter's downstream
  /// `clipper.getClip(size) as RRect` cast fails when the script declared
  /// `extends CustomClipper<RRect>`. So one typed proxy per concrete type
  /// argument is needed, each returning a non-null fallback of its own `T`.
  /// Rather than hand-write four near-verbatim classes plus the selector,
  /// the generator emits them from this allow-list. The type-arg name is
  /// analyzer-validatable; the per-variant [TypeArgProxyVariant.defaultExpr]
  /// is the only extra human input (there is no generic non-null default for
  /// an arbitrary `T`). The empty default keeps the feature dormant.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   proxyClasses:
  ///     - className: CustomClipper
  ///       typeArgVariants:
  ///         - typeArg: Path           # first entry is the default arm
  ///           defaultExpr: Path()
  ///         - typeArg: Rect
  ///           defaultExpr: Offset.zero & size
  ///         - typeArg: RRect
  ///           defaultExpr: RRect.fromRectAndCorners(Offset.zero & size)
  /// ```
  final List<TypeArgProxyVariant> typeArgVariants;

  /// Default value expressions for *required* super-constructor formals, keyed
  /// by formal name.
  ///
  /// Some bridged base classes (`BoxScrollView`, `TwoDimensionalScrollView`,
  /// `TwoDimensionalViewport`, `RenderTwoDimensionalViewport`) have **required**
  /// super-constructor parameters. The generator strips the abstract ctor, so a
  /// script subclass's `super(...)` call has nowhere to land natively — the
  /// proxy must re-read the captured `super(...)` args off the
  /// `InterpretedInstance` (`_readSuperArg<T>(instance, 'name', visitor)`) and
  /// forward them to the real native super-constructor. The generator already
  /// knows the super-formal list and types from the analyzer; the only human
  /// input is a sane **default** for each required formal the script might omit
  /// (e.g. `scrollDirection` → `Axis.vertical`). Script-supplied `super(...)`
  /// args always win — the default is only used when the captured arg is null.
  /// The empty default keeps the feature dormant.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   proxyClasses:
  ///     - className: BoxScrollView
  ///       superArgDefaults:
  ///         scrollDirection: Axis.vertical
  ///         reverse: 'false'
  ///         clipBehavior: Clip.hardEdge
  /// ```
  final Map<String, String> superArgDefaults;

  /// Concrete type-argument tuples for which a named, fully instantiated
  /// proxy should be emitted in addition to the generic one.
  ///
  /// Each tuple produces a `typedef D4rt<Base><Args> = D4rt<Base><Args...>;`
  /// alias and one arm of the `registerInterfaceProxy` factory, selected by the
  /// script's reified `extends Base<...>` type arguments. A script subclass of
  /// an invariant generic base therefore gets a native proxy whose reified type
  /// matches what it declared, rather than the `<Object>` fallback.
  ///
  /// Normally filled from `@D4rtUserProxy` directives (see
  /// `proxyClassesForDirectives`), but also readable from buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   proxyClasses:
  ///     - className: TomFormList
  ///       instantiations:
  ///         - [Customer, CustomerForm]
  /// ```
  final List<List<String>> instantiations;

  /// The library declaring [className], when it is known and may not be
  /// exported by any module barrel — a `@D4rtUserProxy` directive names it.
  /// Searched before the module barrels.
  final String? libraryPath;

  const ProxyClassConfig({
    required this.className,
    this.proxyName,
    this.mixinVariants = const [],
    this.typeArgVariants = const [],
    this.superArgDefaults = const {},
    this.instantiations = const [],
    this.libraryPath,
  });

  factory ProxyClassConfig.fromJson(Map<String, dynamic> json) {
    if (json case {'className': final String name}) {
      return ProxyClassConfig(
        className: name,
        proxyName: json['proxyName'] as String?,
        mixinVariants:
            (json['mixinVariants'] as List?)?.cast<String>() ?? const [],
        typeArgVariants:
            (json['typeArgVariants'] as List?)
                ?.map((e) => TypeArgProxyVariant.fromYaml(e as Object))
                .toList() ??
            const [],
        superArgDefaults:
            (json['superArgDefaults'] as Map?)?.map(
              (k, v) => MapEntry(k.toString(), v.toString()),
            ) ??
            const {},
        instantiations:
            (json['instantiations'] as List?)
                ?.map((e) => (e as List).map((a) => a.toString()).toList())
                .toList() ??
            const [],
        libraryPath: json['libraryPath'] as String?,
      );
    }
    throw ArgumentError('ProxyClassConfig requires className: $json');
  }

  /// Parse from a simple string (just the class name) or a map.
  factory ProxyClassConfig.fromYaml(Object value) {
    if (value is String) {
      return ProxyClassConfig(className: value);
    }
    if (value is Map) {
      return ProxyClassConfig.fromJson(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    throw ArgumentError('ProxyClassConfig expects String or Map, got: $value');
  }

  Map<String, dynamic> toJson() {
    return {
      'className': className,
      if (proxyName != null) 'proxyName': proxyName,
      if (mixinVariants.isNotEmpty) 'mixinVariants': mixinVariants,
      if (typeArgVariants.isNotEmpty)
        'typeArgVariants': typeArgVariants.map((v) => v.toJson()).toList(),
      if (superArgDefaults.isNotEmpty) 'superArgDefaults': superArgDefaults,
      if (instantiations.isNotEmpty) 'instantiations': instantiations,
      if (libraryPath != null) 'libraryPath': libraryPath,
    };
  }

  /// The name of the generated proxy class.
  String get effectiveProxyName => proxyName ?? 'D4rt$className';

  /// The name of the alias emitted for one of [instantiations]:
  /// [effectiveProxyName] followed by each type argument with everything that
  /// is not an identifier character dropped — `[Customer, CustomerForm]` gives
  /// `D4rtTomFormListCustomerCustomerForm`, `[List<int>]` gives
  /// `D4rtBoxListint`.
  String instantiationProxyName(List<String> typeArgs) =>
      effectiveProxyName +
      typeArgs.map((a) => a.replaceAll(RegExp(r'[^A-Za-z0-9_$]'), '')).join();
}

/// A single generic type-argument variant of a [ProxyClassConfig].
///
/// Drives one typed native proxy class (e.g. `_InterpretedCustomClipperRRect`)
/// and one arm of the `registerInterfaceProxy` selector switch.
class TypeArgProxyVariant {
  /// The concrete type argument this variant specialises for (e.g. `RRect`).
  /// Analyzer-validatable — must name a real type reachable from the proxy
  /// file's imports.
  final String typeArg;

  /// The non-null fallback expression returned when the script does not
  /// implement the abstract method (or it throws). There is no generic
  /// non-null default for an arbitrary `T`, so this is supplied per variant
  /// (e.g. `Path()`, `Offset.zero & size`,
  /// `RRect.fromRectAndCorners(Offset.zero & size)`). The expression may
  /// reference the abstract method's parameter (`size`).
  final String defaultExpr;

  const TypeArgProxyVariant({required this.typeArg, required this.defaultExpr});

  factory TypeArgProxyVariant.fromJson(Map<String, dynamic> json) {
    if (json case {
      'typeArg': final String typeArg,
      'defaultExpr': final String defaultExpr,
    }) {
      return TypeArgProxyVariant(typeArg: typeArg, defaultExpr: defaultExpr);
    }
    throw ArgumentError(
      'TypeArgProxyVariant requires typeArg + defaultExpr: $json',
    );
  }

  factory TypeArgProxyVariant.fromYaml(Object value) {
    if (value is Map) {
      return TypeArgProxyVariant.fromJson(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    throw ArgumentError('TypeArgProxyVariant expects a Map, got: $value');
  }

  Map<String, dynamic> toJson() => {
    'typeArg': typeArg,
    'defaultExpr': defaultExpr,
  };
}

/// Declarative spec for a generic method/static interceptor whose adapter drops
/// the script-supplied `<T>` at the bridge boundary.
///
/// A handful of Flutter lookups (e.g. `RadioGroup.maybeOf<T>(context)`,
/// `ThemeData.extension<T>()`) are keyed by the *exact* reified type argument.
/// The generated bridge adapter forwards them without `<T>`, so the native call
/// resolves to `<dynamic>` and misses. The interpreter exposes an interceptor
/// hook (`D4.findBridgedMethodInterceptor` / `findBridgedStaticMethodInterceptor`)
/// at the top of these adapters; the previously **hand-written** interceptor
/// bodies re-dispatched the generic over an allow-list of common type-arg names:
///
/// ```dart
/// final byType = switch (typeName) {
///   'String' => RadioGroup.maybeOf<String>(ctx),
///   'int' => RadioGroup.maybeOf<int>(ctx),
///   ...
///   _ => null,
/// };
/// ```
///
/// This config templates exactly that re-dispatch half. The ancestor-walk
/// fallback for script-defined `<T>` stays hand-written: when [fallbackExpr]
/// is supplied the generated body ends with
/// `if (byType != null) return byType;` followed by `return $fallbackExpr;`,
/// otherwise it simply returns the switch result.
///
/// YAML form:
/// ```yaml
/// d4rtgen:
///   genericInterceptors:
///     - className: RadioGroup
///       methodName: maybeOf
///       isStatic: true
///       typeArgVariants: [String, int, double, num, bool, Object]
///       fallbackExpr: _radioGroupMaybeOfFallback(visitor, positional, named, typeArgs)
/// ```
class GenericInterceptorConfig {
  /// The conceptual owner class — both the runtime registry key and the
  /// receiver of a static re-dispatch (e.g. `RadioGroup`). For instance
  /// methods the receiver is the validated `target` instead.
  final String className;

  /// The intercepted method name (e.g. `maybeOf`).
  final String methodName;

  /// Whether the method is static. Static interceptors are registered via
  /// `D4.registerBridgedStaticMethodInterceptor` and receive
  /// `(visitor, positional, named, typeArgs)`; instance interceptors use
  /// `D4.registerBridgedMethodInterceptor` and receive
  /// `(visitor, target, positional, named, typeArgs)`.
  final bool isStatic;

  /// The allow-list of concrete type-arg names to re-dispatch over, in switch
  /// order (e.g. `['String', 'int', 'double', 'num', 'bool', 'Object']`). Each
  /// becomes one `case`/arm calling `receiver.methodName<TypeArg>(ctx)`.
  final List<String> typeArgVariants;

  /// Zero-based index of the positional argument carrying the `BuildContext`
  /// (the single argument forwarded to the generic call). Defaults to `0`.
  final int contextArgIndex;

  /// The expected static type of the forwarded context argument, used for the
  /// `is!` guard. Defaults to `BuildContext`.
  final String contextArgType;

  /// Optional hand-written fallback expression evaluated when the re-dispatch
  /// switch returns null (the hand-written ancestor-walk half). When
  /// null the generated body returns the switch result directly.
  final String? fallbackExpr;

  const GenericInterceptorConfig({
    required this.className,
    required this.methodName,
    this.isStatic = false,
    this.typeArgVariants = const [],
    this.contextArgIndex = 0,
    this.contextArgType = 'BuildContext',
    this.fallbackExpr,
  });

  factory GenericInterceptorConfig.fromJson(Map<String, dynamic> json) {
    final className = json['className'];
    final methodName = json['methodName'];
    if (className is! String || methodName is! String) {
      throw ArgumentError(
        'GenericInterceptorConfig requires className + methodName: $json',
      );
    }
    return GenericInterceptorConfig(
      className: className,
      methodName: methodName,
      isStatic: json['isStatic'] as bool? ?? false,
      typeArgVariants:
          (json['typeArgVariants'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      contextArgIndex: json['contextArgIndex'] as int? ?? 0,
      contextArgType: json['contextArgType'] as String? ?? 'BuildContext',
      fallbackExpr: json['fallbackExpr'] as String?,
    );
  }

  factory GenericInterceptorConfig.fromYaml(Object value) {
    if (value is Map) {
      return GenericInterceptorConfig.fromJson(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    throw ArgumentError('GenericInterceptorConfig expects a Map, got: $value');
  }

  Map<String, dynamic> toJson() => {
    'className': className,
    'methodName': methodName,
    if (isStatic) 'isStatic': isStatic,
    if (typeArgVariants.isNotEmpty) 'typeArgVariants': typeArgVariants,
    if (contextArgIndex != 0) 'contextArgIndex': contextArgIndex,
    if (contextArgType != 'BuildContext') 'contextArgType': contextArgType,
    if (fallbackExpr != null) 'fallbackExpr': fallbackExpr,
  };
}

/// Which generated body shape a [GenericConstructorConfig] templates.
/// The two real shapes in the flutter-material corpus diverge enough that
/// a single template can't cover both without a discriminator.
enum GenericConstructorKind {
  /// Forwards a fixed set of named arguments to `Class<T>(named…)` for each
  /// allow-listed `T`; the default arm constructs the unparameterized,
  /// **non-null** `Class(named…)`. Models `GlobalKey` (the only `debugLabel`
  /// passthrough case).
  namedPassthrough,

  /// Reads `positional[0]` as `value` and, for each allow-listed `T`, emits the
  /// nullable-aware `value is T ? Class<T>(value) : Class<T?>(value as T?)`; the
  /// default arm returns `null` so the type-erased bridge constructor infers
  /// `T` from the runtime value. Models `ValueKey` and `ValueNotifier`. With
  /// [GenericConstructorConfig.includeDynamicArm] a leading
  /// `'dynamic' || 'Object' || 'Object?' => Class<dynamic>(value)` arm is added.
  nullableValue,
}

/// One named argument forwarded by a [GenericConstructorKind.namedPassthrough]
/// generic constructor (e.g. `debugLabel` of `GlobalKey`).
class GenericCtorNamedArg {
  /// The named-parameter name (the `named[...]` key and the forwarded label).
  final String name;

  /// The extracted Dart type, used for the `D4.extractBridgedArgOrNull<T>`
  /// type argument (e.g. `String`).
  final String type;

  const GenericCtorNamedArg({required this.name, required this.type});

  factory GenericCtorNamedArg.fromJson(Map<String, dynamic> json) {
    final name = json['name'];
    final type = json['type'];
    if (name is! String || type is! String) {
      throw ArgumentError('GenericCtorNamedArg requires name + type: $json');
    }
    return GenericCtorNamedArg(name: name, type: type);
  }

  Map<String, dynamic> toJson() => {'name': name, 'type': type};
}

/// Configuration for a templated generic constructor factory.
///
/// Reifies a script's explicit type argument (`GlobalKey<NavigatorState>()`,
/// `ValueKey<String>('k')`) into a concrete native generic, which the
/// interpreter's type-erased constructor boundary otherwise can't do (R3). The
/// generator emits a `D4.registerGenericConstructor(className, '', …)` whose
/// body is a `switch (typeName)` over [typeArgVariants]; the body shape is
/// selected by [kind].
///
/// Dormant by default ([BridgeConfig.genericConstructors] is empty), so until a
/// `buildkit.yaml` declares one the generated `registerGenericConstructors()`
/// is byte-identical.
///
/// YAML form:
/// ```yaml
/// d4rtgen:
///   genericConstructors:
///     - className: GlobalKey
///       kind: namedPassthrough
///       namedArgs:
///         - name: debugLabel
///           type: String
///       typeArgVariants: [NavigatorState, FormState, ScaffoldState]
///     - className: ValueNotifier
///       kind: nullableValue
///       includeDynamicArm: true
///       typeArgVariants: [String, int, double, bool]
/// ```
class GenericConstructorConfig {
  /// The bridged class whose generic constructor is reified (e.g. `GlobalKey`).
  final String className;

  /// Which body shape to emit (see [GenericConstructorKind]).
  final GenericConstructorKind kind;

  /// The allow-list of concrete type-arg names, in switch order. For
  /// [GenericConstructorKind.namedPassthrough] these are the reified subtypes
  /// (`NavigatorState`); for [GenericConstructorKind.nullableValue] the value
  /// types (`String`, `int`).
  final List<String> typeArgVariants;

  /// The named arguments forwarded to every arm. Used only by
  /// [GenericConstructorKind.namedPassthrough]; empty for `nullableValue`.
  final List<GenericCtorNamedArg> namedArgs;

  /// Whether to prepend the `'dynamic' || 'Object' || 'Object?'` arm mapping to
  /// `Class<dynamic>(value)`. Used only by [GenericConstructorKind.nullableValue]
  /// (true for `ValueNotifier`, false for `ValueKey`).
  final bool includeDynamicArm;

  const GenericConstructorConfig({
    required this.className,
    required this.kind,
    this.typeArgVariants = const [],
    this.namedArgs = const [],
    this.includeDynamicArm = false,
  });

  factory GenericConstructorConfig.fromJson(Map<String, dynamic> json) {
    final className = json['className'];
    if (className is! String) {
      throw ArgumentError('GenericConstructorConfig requires className: $json');
    }
    final kindName = json['kind'] as String? ?? 'nullableValue';
    final kind = GenericConstructorKind.values.firstWhere(
      (k) => k.name == kindName,
      orElse: () => throw ArgumentError(
        'GenericConstructorConfig unknown kind "$kindName" '
        '(expected one of ${GenericConstructorKind.values.map((k) => k.name).toList()})',
      ),
    );
    return GenericConstructorConfig(
      className: className,
      kind: kind,
      typeArgVariants:
          (json['typeArgVariants'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      namedArgs:
          (json['namedArgs'] as List?)
              ?.map(
                (e) => GenericCtorNamedArg.fromJson(
                  (e as Map).map((k, v) => MapEntry(k.toString(), v)),
                ),
              )
              .toList() ??
          const [],
      includeDynamicArm: json['includeDynamicArm'] as bool? ?? false,
    );
  }

  factory GenericConstructorConfig.fromYaml(Object value) {
    if (value is Map) {
      return GenericConstructorConfig.fromJson(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    throw ArgumentError('GenericConstructorConfig expects a Map, got: $value');
  }

  Map<String, dynamic> toJson() => {
    'className': className,
    'kind': kind.name,
    if (typeArgVariants.isNotEmpty) 'typeArgVariants': typeArgVariants,
    if (namedArgs.isNotEmpty)
      'namedArgs': namedArgs.map((a) => a.toJson()).toList(),
    if (includeDynamicArm) 'includeDynamicArm': includeDynamicArm,
  };
}

/// Configuration for a class to include in reduced relaxer and generic
/// constructor generation.
///
/// Used only when [BridgeConfig.generateAllRelaxers] is `false`. Each entry
/// names a concrete bridged class that should remain an eligible generic
/// type-argument in the reduced relaxer factory and generic constructor
/// switches, on top of the type-args discovered from real extraction sites.
///
/// Accepts a bare string (just the class name) or a map, mirroring
/// [ProxyClassConfig.fromYaml]:
/// ```yaml
/// d4rtgen:
///   generateAllRelaxers: false
///   relaxerClasses:
///     - AlertDialog
///     - className: SnackBar
/// ```
class RelaxerClassConfig {
  /// The class name to keep as an eligible relaxer and generic constructor
  /// type argument.
  final String className;

  const RelaxerClassConfig({required this.className});

  factory RelaxerClassConfig.fromJson(Map<String, dynamic> json) {
    if (json case {'className': final String name}) {
      return RelaxerClassConfig(className: name);
    }
    throw ArgumentError('RelaxerClassConfig requires className: $json');
  }

  /// Parse from a simple string (just the class name) or a map.
  factory RelaxerClassConfig.fromYaml(Object value) {
    if (value is String) {
      return RelaxerClassConfig(className: value);
    }
    if (value is Map<String, dynamic>) {
      return RelaxerClassConfig.fromJson(value);
    }
    throw ArgumentError(
      'RelaxerClassConfig expects String or Map, got: $value',
    );
  }

  Map<String, dynamic> toJson() => {'className': className};
}

/// Configuration for a single-type-parameter widget that must be **re-created**
/// (rather than relaxer-wrapped) with a script-supplied type argument.
///
/// Some immutable Flutter widgets — `DropdownMenuItem<T>`,
/// `DropdownMenuEntry<T>`, `ButtonSegment<T>` — cannot be wrapped by a
/// `$Relaxed` subclass (they are immutable and drive complex rendering).
/// Instead the generator emits a `D4.registerGenericTypeWrapper` re-creator
/// that reconstructs the widget with the correct `<T>` by reading the
/// constructor parameters back from the same-named instance getters.
///
/// Each entry lists the [className] and the concrete [innerTypes] for which a
/// `switch` arm is emitted (in addition to the always-present
/// `dynamic`/`Object` arm). Used by the relaxer generator's re-creator
/// emitter (`recreatorClasses`).
///
/// Example in buildkit.yaml:
/// ```yaml
/// d4rtgen:
///   recreatorClasses:
///     - DropdownMenuItem
///     - className: ButtonSegment
///       innerTypes: [String, int]
/// ```
class RecreatorClassConfig {
  /// The widget class name to emit a re-creator for.
  final String className;

  /// The concrete inner type arguments to emit `switch` arms for.
  final List<String> innerTypes;

  /// Default inner types when none are specified — mirrors the hand-written
  /// re-creators they replace.
  static const List<String> defaultInnerTypes = [
    'String',
    'int',
    'double',
    'bool',
    'num',
  ];

  const RecreatorClassConfig({
    required this.className,
    this.innerTypes = defaultInnerTypes,
  });

  factory RecreatorClassConfig.fromJson(Map<String, dynamic> json) {
    if (json case {'className': final String name}) {
      final inner = (json['innerTypes'] as List?)?.cast<String>();
      return RecreatorClassConfig(
        className: name,
        innerTypes: inner ?? defaultInnerTypes,
      );
    }
    throw ArgumentError('RecreatorClassConfig requires className: $json');
  }

  /// Parse from a simple string (just the class name) or a map.
  factory RecreatorClassConfig.fromYaml(Object value) {
    if (value is String) {
      return RecreatorClassConfig(className: value);
    }
    if (value is Map) {
      return RecreatorClassConfig.fromJson(
        value.map((k, v) => MapEntry(k.toString(), v)),
      );
    }
    throw ArgumentError(
      'RecreatorClassConfig expects String or Map, got: $value',
    );
  }

  Map<String, dynamic> toJson() => {
    'className': className,
    if (!_isDefaultInnerTypes) 'innerTypes': innerTypes,
  };

  bool get _isDefaultInnerTypes {
    if (innerTypes.length != defaultInnerTypes.length) return false;
    for (var i = 0; i < innerTypes.length; i++) {
      if (innerTypes[i] != defaultInnerTypes[i]) return false;
    }
    return true;
  }
}

/// Complete bridge configuration for a project.
class BridgeConfig {
  final String name;
  final List<ModuleConfig> modules;
  final String? helpersImport;

  /// Import path for the core D4rt runtime package.
  ///
  /// Defaults to `package:tom_d4rt/d4rt.dart` when not specified.
  /// Override this when using an alternative D4rt runtime package
  /// such as `package:tom_d4rt_exec/d4rt.dart`.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   d4rtImport: package:tom_d4rt_exec/d4rt.dart
  /// ```
  final String? d4rtImport;
  final bool generateBarrel;
  final String? barrelPath;
  final bool generateDartscript;
  final String? dartscriptPath;
  final String? registrationClass;

  /// Central directory path for per-package bridge files.
  ///
  /// When specified, the generator will create one file per source package
  /// in this directory (e.g., `lib/src/d4rt_bridges/package_tom_basics_bridges.b.dart`).
  /// The per-barrel bridge files will then delegate to these per-package files,
  /// eliminating duplicate code when the same package is re-exported by multiple barrels.
  final String? libraryPath;

  /// Whether to generate a test runner script (d4rtrun.b.dart).
  ///
  /// When true, generates an executable Dart script that can run D4rt scripts
  /// or expressions with all generated bridges pre-registered. Supports
  /// running files, evaluating expressions, and validating bridge registrations.
  final bool generateTestRunner;

  /// Output path for the generated test runner script.
  ///
  /// Example: `bin/d4rtrun.b.dart`
  final String? testRunnerPath;

  /// List of external bridge packages to import and register.
  ///
  /// When specified, the generated dartscript.dart will import these packages
  /// and call their register() method before registering the local modules.
  /// This allows inheriting bridges from dependency packages.
  ///
  /// Example in build.yaml:
  /// ```yaml
  /// importedBridges:
  ///   - import: package:tom_d4rt_dcli/dartscript.b.dart
  ///     class: TomD4rtDcliBridge
  /// ```
  final List<ImportedBridgeConfig> importedBridges;

  /// Additional types to include in recursive bound dispatch.
  ///
  /// When a function has a type parameter with a recursive bound like
  /// `T extends Comparable<T>`, the generator creates runtime dispatch
  /// for known types. By default, this includes `num`, `String`, `DateTime`,
  /// `Duration`, and `BigInt`.
  ///
  /// Use this to add custom types that implement recursive bounds (like
  /// `Comparable<T>`). Each entry can be:
  /// - A simple type name for dart:core types: `'CustomNum'`
  /// - A package import with type: `'package:my_pkg/types.dart:MyComparable'`
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   recursiveBoundTypes:
  ///     - Duration
  ///     - package:my_pkg/types.dart:MyComparable
  /// ```
  final List<String> recursiveBoundTypes;

  /// Whether to generate proxy/adapter classes for abstract delegates.
  ///
  /// When true and [proxyClasses] is non-empty, the generator will
  /// create proxy subclasses that delegate abstract methods to callbacks.
  /// The output goes to [proxiesOutputPath].
  final bool generateProxies;

  /// Output path for the generated proxies file.
  ///
  /// The file will contain all proxy classes for this project.
  /// Example: `lib/src/bridges/flutter_proxies.b.dart`
  final String? proxiesOutputPath;

  /// List of abstract classes to generate proxy/adapter subclasses for.
  ///
  /// Each entry specifies a class name (and optionally a custom proxy name).
  /// The generator will analyze the class's abstract methods and create
  /// a proxy that accepts `Function` callbacks for each.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   generateProxies: true
  ///   proxiesOutputPath: lib/src/bridges/flutter_proxies.b.dart
  ///   proxyClasses:
  ///     - CustomPainter
  ///     - className: CustomClipper
  ///       proxyName: D4rtCustomClipper
  /// ```
  final List<ProxyClassConfig> proxyClasses;

  /// Output path for the generated GEN-079 relaxer wrapper file.
  ///
  /// Relaxer generation is automatic during bridge generation. The generator
  /// will:
  /// 1. Collect generic type arguments from bridge analysis (`_getTypeArgument`)
  /// 2. Generate `$Relaxed{Base}<V>` wrapper classes for each generic base type
  /// 3. Generate per-module factory functions with type-arg switch dispatch
  /// 4. Generate a `registerRelaxers()` function for runtime registration
  ///
  /// If not explicitly set, defaults to `relaxers.b.dart` in the same directory
  /// as the first module's output path.
  ///
  /// To override in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   relaxerOutputPath: lib/src/bridges/flutter_relaxers.b.dart
  /// ```
  final String relaxerOutputPath;

  /// Package names whose relaxer modules should be imported and re-used.
  ///
  /// When a downstream package (e.g., `tom_d4rt_flutterm`) depends on a
  /// package that already generates relaxers (e.g., `tom_core_d4rt`), list
  /// those upstream package names here. The relaxer generator will import
  /// their registration functions and avoid re-generating duplicate wrappers.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   priorRelaxerModules:
  ///     - tom_core_d4rt
  /// ```
  final List<String> priorRelaxerModules;

  /// Whether to generate the full combinatorial relaxer and generic
  /// constructor surface.
  ///
  /// When `true` (the **default** — keeps generate-everything behaviour), the
  /// relaxer factory switches (Category B) and the generic constructor
  /// switches (Category C) enumerate *every* concrete bridged class as a
  /// candidate generic type-argument. This is what produces the ~181 k-line
  /// `flutter_relaxers.b.dart`.
  ///
  /// When `false`, the candidate type-argument enumeration is reduced to the
  /// union of (1) the type-args discovered from real generic extraction sites
  /// during bridge generation, (2) [relaxerClasses], and (3)
  /// [additionalRelaxerTypes]. This collapses the bulk of the generated file
  /// while keeping every actually-used type covered. The wrapper classes
  /// (Category A) and proxies (Category D) are unaffected.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   generateAllRelaxers: false
  /// ```
  final bool generateAllRelaxers;

  /// Extra classes to keep as eligible relaxer and generic constructor
  /// type-args when [generateAllRelaxers] is `false`.
  ///
  /// Each entry is a bare class name or a `{className: ...}` map (see
  /// [RelaxerClassConfig.fromYaml]). Ignored when [generateAllRelaxers] is
  /// `true` (everything is already generated).
  final List<RelaxerClassConfig> relaxerClasses;

  /// Extra type names to keep as eligible relaxer and generic constructor
  /// type-args when [generateAllRelaxers] is `false`.
  ///
  /// Each entry may be a bare type name (`'Duration'`) or a package-qualified
  /// `'package:my_pkg/types.dart:MyType'` form (the bare type name after the
  /// final `:` is used for matching), mirroring [recursiveBoundTypes]. This is
  /// the field the corpus type-combination scanner emits an allowlist into.
  /// Ignored when [generateAllRelaxers] is `true`.
  final List<String> additionalRelaxerTypes;

  /// Single-type-parameter widgets to emit `D4.registerGenericTypeWrapper`
  /// re-creators for.
  ///
  /// Unlike relaxer wrappers, these are immutable widgets reconstructed with
  /// the script's `<T>` by reading constructor params back from same-named
  /// instance getters. See [RecreatorClassConfig]. Independent of
  /// [generateAllRelaxers] — the re-creators are always emitted for listed
  /// classes.
  final List<RecreatorClassConfig> recreatorClasses;

  /// Generic re-dispatch interceptors templated from
  /// [GenericInterceptorConfig].
  ///
  /// Each entry templates the **re-dispatch half** of a type-arg-keyed Flutter
  /// lookup (e.g. `RadioGroup.maybeOf<T>(context)`) — the `switch (typeName)`
  /// over a declared type-arg allow-list that the type-erased bridge boundary
  /// would otherwise collapse to `<dynamic>`. The generated registrations are
  /// emitted inline into the relaxer file's `registerRelaxers()` (alongside the
  /// the re-creators), so they are wired up during normal bridge setup.
  ///
  /// Dormant by default: with an empty list nothing is emitted and committed
  /// `*.b.dart` output is byte-identical. See [GenericInterceptorConfig] for the
  /// per-entry shape and `generic_interceptor_generator.dart` for the emitter.
  final List<GenericInterceptorConfig> genericInterceptors;

  /// Templated generic constructor factories, one per
  /// [GenericConstructorConfig].
  ///
  /// Each reifies a script's explicit type argument (`GlobalKey<NavigatorState>()`,
  /// `ValueKey<String>('k')`) into a concrete native generic via a
  /// `switch (typeName)` over a declared type-arg allow-list — work the
  /// type-erased bridge constructor boundary can't do (R3). The generated
  /// registrations are appended inside the relaxer file's
  /// `registerGenericConstructors()`, after the auto-generated `_rc2*`
  /// factories, so they chain on top during normal bridge setup.
  ///
  /// Dormant by default: with an empty list nothing is emitted and committed
  /// `*.b.dart` output is byte-identical. See [GenericConstructorConfig] for the
  /// per-entry shape and `generic_constructor_generator.dart` for the emitter.
  final List<GenericConstructorConfig> genericConstructors;

  /// B.14: wrap every *void* bridged callback in an `async` closure that ends
  /// with `voidCallbackYieldStatement` (`await Future<void>.value();`, a
  /// microtask, never a timer) after invoking the interpreted callback.
  ///
  /// The interpreter is a synchronous visitor: Timer/`KeyEvent`/gesture/
  /// `onChanged` callbacks run straight through to completion, never returning
  /// control to the embedder, so queued input is starved during long
  /// synchronous interpreted runs (e.g. `Timer.periodic` game ticks). When this
  /// is on, the generator emits void callback wrappers as `async` closures,
  /// which hand their `Future` back to the native caller as soon as the
  /// interpreted callback has run. A `Future<void> Function(...)` is
  /// assignable to a `void Function(...)` slot, so native APIs still accept the
  /// wrapper. **Non-void callbacks are left untouched** (async-wrapping would
  /// change their return type to `Future`, which the framework can't consume).
  ///
  /// Default `false` ⇒ generated output is byte-identical to the historical
  /// synchronous wrappers. Turn it on for the `tom_d4rt_flutter*` configs only;
  /// CLI/build scripting keeps its synchronous throughput.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   yieldVoidCallbacks: true
  /// ```
  final bool yieldVoidCallbacks;

  /// GEN-136: whether every generated callback wrapper is handed out through
  /// `D4.stableCallback(callbackRaw, <wrapper>)`, so one script function gets
  /// one native wrapper per native function type and a bridged
  /// `remove*(callback)` (`removeListener`, `PointerRouter.removeRoute`, ...)
  /// finds the function `add*(callback)` registered.
  ///
  /// Default `false` ⇒ generated output is byte-identical to the fresh
  /// closure per call. Turn it on where the bridges run on an interpreter
  /// with `D4.stableCallback` (tom_d4rt 1.298.0, tom_d4rt_ast 0.279.0).
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   stableCallbackWrappers: true
  /// ```
  final bool stableCallbackWrappers;

  /// GitHub #30: whether generated adapters refuse named
  /// arguments their declaration does not have.
  ///
  /// Generated adapters read the named arguments they know and ignore every
  /// other key, so a misspelled or forward-added argument disappears. When
  /// this is on, every generated constructor, method, static method,
  /// extension method and top-level function adapter that takes named
  /// arguments - and every generic-constructor factory in the relaxer
  /// file - starts with `D4.rejectUnknownNamedArgs(named, const {...},
  /// 'Class.member')`, listing every named parameter of the declaration,
  /// bridgeable or not, so no valid Dart call is refused. User bridges and
  /// the templated `genericConstructors` reifiers are hand-written or
  /// hand-configured and are not checked.
  ///
  /// A module's own `strictNamedArgs` overrides this ([strictNamedArgsFor]).
  /// The relaxer file serves every module; its factories check when the
  /// option is on for any module ([strictNamedArgsInAnyModule]).
  ///
  /// Default `false` ⇒ generated output is byte-identical to the output
  /// without the option. The emitted check needs `tom_d4rt` 1.284.0 /
  /// `tom_d4rt_ast` 0.265.0 or later.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   strictNamedArgs: true
  /// ```
  final bool strictNamedArgs;

  /// 02_flutterm4: leave out what was deprecated before this SDK version
  /// (`major.minor.patch`), read from each `@Deprecated` message in Flutter's
  /// form "... deprecated after v3.8.0-12.0.pre.": class members (declared
  /// and inherited), constructors, optional named parameters of constructors
  /// and methods, and top-level declarations (also when
  /// [ModuleConfig.generateDeprecatedElements] would bridge them). A
  /// deprecation that names no version, and a required parameter, are kept.
  ///
  /// It makes bridges generated on one SDK compile on a newer one that has
  /// removed old deprecated API: Flutter 3.50 removed `ignoringSemantics`
  /// (deprecated after v3.8.0-12.0.pre), so the Flutter twins generate on
  /// 3.47 with `3.9.0` and compile on both. Flutter removes deprecated API by
  /// its own schedule, not by age, so the cutoff also leaves out older
  /// deprecated members a newer SDK still has.
  ///
  /// Null (the default) ⇒ generated output is byte-identical to the output
  /// without the option. A value that is no version is refused when the
  /// configuration is read.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   omitDeprecatedBefore: 3.9.0
  /// ```
  final String? omitDeprecatedBefore;

  /// [omitDeprecatedBefore] parsed, or null when it is not set.
  DeprecationVersion? get omitDeprecatedBeforeVersion =>
      omitDeprecatedBefore == null
      ? null
      : DeprecationVersion.parse(omitDeprecatedBefore!);

  /// This config with `strictNamedArgs` off globally and in every module.
  BridgeConfig withoutStrictNamedArgs() => copyWith(
    strictNamedArgs: false,
    modules: [for (final m in modules) m.withStrictNamedArgs(null)],
  );

  /// The `strictNamedArgs` setting that applies to [module]: its own, else
  /// the global [strictNamedArgs].
  bool strictNamedArgsFor(ModuleConfig module) =>
      module.strictNamedArgs ?? strictNamedArgs;

  /// Whether `strictNamedArgs` is on for at least one module (the global
  /// setting when there are none): the setting of the relaxer file.
  bool get strictNamedArgsInAnyModule => modules.isEmpty
      ? strictNamedArgs
      : modules.any(strictNamedArgsFor);

  /// Whether each generated proxy is also the RECEIVER of the
  /// script instance it stands for (`D4.markProxyIsReceiver`). A script class
  /// extending an abstract bridged class has no native super-object; a member
  /// it inherits from that class (`Decoration.padding`,
  /// `FlowDelegate.getSize`) then has nothing to run on and answers null. A
  /// receiver proxy is created on first use, kept as the instance's
  /// `nativeProxy`, and runs the inherited member natively; its overridable
  /// members forward to the script's overrides with a re-entry guard, so a
  /// script override calling `super.m()` reaches the native member.
  ///
  /// Default `true`. Exclude single classes with [receiverProxyExclude].
  /// Receivers are emitted only for a project that resolves tom_d4rt >=
  /// 1.251.0 / tom_d4rt_ast >= 0.231.0 (`D4.markProxyIsReceiver`,
  /// `D4ReceiverProxy`); otherwise the proxy is generated without the
  /// receiver mark, with a warning.
  final bool receiverProxies;

  /// Proxy classes (by class name) that are NOT made receivers
  /// even when [receiverProxies] is on: their factory creates a fresh proxy
  /// per native boundary.
  ///
  /// ```yaml
  /// d4rtgen:
  ///   receiverProxyExclude: [RouterDelegate]
  /// ```
  final List<String> receiverProxyExclude;

  /// Whether the generated proxy for [className] is a receiver.
  bool isReceiverProxy(String className) =>
      receiverProxies && !receiverProxyExclude.contains(className);

  /// Escape hatch mapping an awkward source type to a substitute that is
  /// emitted verbatim in generated code — the config seam that upholds the
  /// "fix the generator, not the generated code" rule.
  ///
  /// Keys are source type names (`SomeType`) or their exact nullable spelling
  /// (`SomeType?`); values are the replacement emitted wherever that type would
  /// appear (parameters, return types, fields, and each type argument inside
  /// generics). A bare key (`SomeType`) covers both nullable and non-nullable
  /// occurrences. Lets a downstream package resolve a hard-to-bridge type
  /// without patching the generator.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   typeMappings:
  ///     SomeAwkwardType: dynamic
  ///     SomeSealedBase: Object?
  /// ```
  final Map<String, String> typeMappings;

  /// Custom `import` directives added to every generated bridge file.
  ///
  /// Each entry is a full import URI. Pairs with [typeMappings] when a
  /// substitute type lives in a package the generator would not otherwise
  /// import.
  ///
  /// Example in buildkit.yaml:
  /// ```yaml
  /// d4rtgen:
  ///   additionalImports:
  ///     - package:my_pkg/shims.dart
  /// ```
  final List<String> additionalImports;

  const BridgeConfig({
    required this.name,
    required this.modules,
    this.helpersImport,
    this.d4rtImport,
    this.generateBarrel = true,
    this.barrelPath,
    this.generateDartscript = true,
    this.dartscriptPath,
    this.registrationClass,
    this.libraryPath,
    this.generateTestRunner = false,
    this.testRunnerPath,
    this.importedBridges = const [],
    this.recursiveBoundTypes = const [],
    this.generateProxies = false,
    this.proxiesOutputPath,
    this.proxyClasses = const [],
    this.relaxerOutputPath = 'lib/src/relaxers.b.dart',
    this.priorRelaxerModules = const [],
    this.generateAllRelaxers = true,
    this.relaxerClasses = const [],
    this.additionalRelaxerTypes = const [],
    this.recreatorClasses = const [],
    this.genericInterceptors = const [],
    this.genericConstructors = const [],
    this.yieldVoidCallbacks = false,
    this.stableCallbackWrappers = false,
    this.strictNamedArgs = false,
    this.omitDeprecatedBefore,
    this.receiverProxies = true,
    this.receiverProxyExclude = const [],
    this.typeMappings = const {},
    this.additionalImports = const [],
  });

  factory BridgeConfig.fromJson(Map<String, dynamic> json) {
    final modules = (json['modules'] as List)
        .map((m) => ModuleConfig.fromJson(m as Map<String, dynamic>))
        .toList();
    return BridgeConfig(
      name: json['name'] as String,
      modules: modules,
      helpersImport: json['helpersImport'] as String?,
      d4rtImport: json['d4rtImport'] as String?,
      generateBarrel: json['generateBarrel'] as bool? ?? true,
      barrelPath: json['barrelPath'] as String?,
      generateDartscript: json['generateDartscript'] as bool? ?? true,
      dartscriptPath: json['dartscriptPath'] as String?,
      registrationClass: json['registrationClass'] as String?,
      libraryPath: json['libraryPath'] as String?,
      generateTestRunner: json['generateTestRunner'] as bool? ?? false,
      testRunnerPath: json['testRunnerPath'] as String?,
      importedBridges:
          (json['importedBridges'] as List?)
              ?.map(
                (m) => ImportedBridgeConfig.fromJson(m as Map<String, dynamic>),
              )
              .toList() ??
          const [],
      recursiveBoundTypes:
          (json['recursiveBoundTypes'] as List?)?.cast<String>() ?? const [],
      generateProxies: json['generateProxies'] as bool? ?? false,
      proxiesOutputPath: json['proxiesOutputPath'] as String?,
      proxyClasses:
          (json['proxyClasses'] as List?)
              ?.map((e) => ProxyClassConfig.fromYaml(e))
              .toList() ??
          const [],
      relaxerOutputPath:
          json['relaxerOutputPath'] as String? ??
          _defaultRelaxerOutputPath(modules),
      priorRelaxerModules:
          (json['priorRelaxerModules'] as List?)?.cast<String>() ?? const [],
      generateAllRelaxers: json['generateAllRelaxers'] as bool? ?? true,
      relaxerClasses:
          (json['relaxerClasses'] as List?)
              ?.map((e) => RelaxerClassConfig.fromYaml(e as Object))
              .toList() ??
          const [],
      additionalRelaxerTypes:
          (json['additionalRelaxerTypes'] as List?)?.cast<String>() ?? const [],
      recreatorClasses:
          (json['recreatorClasses'] as List?)
              ?.map((e) => RecreatorClassConfig.fromYaml(e as Object))
              .toList() ??
          const [],
      genericInterceptors:
          (json['genericInterceptors'] as List?)
              ?.map((e) => GenericInterceptorConfig.fromYaml(e as Object))
              .toList() ??
          const [],
      genericConstructors:
          (json['genericConstructors'] as List?)
              ?.map((e) => GenericConstructorConfig.fromYaml(e as Object))
              .toList() ??
          const [],
      yieldVoidCallbacks: json['yieldVoidCallbacks'] as bool? ?? false,
      stableCallbackWrappers:
          json['stableCallbackWrappers'] as bool? ?? false,
      strictNamedArgs: json['strictNamedArgs'] as bool? ?? false,
      omitDeprecatedBefore: _omitDeprecatedBeforeFromJson(
        json['omitDeprecatedBefore'],
      ),
      receiverProxies: json['receiverProxies'] as bool? ?? true,
      receiverProxyExclude:
          (json['receiverProxyExclude'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      typeMappings:
          (json['typeMappings'] as Map?)?.map(
            (k, v) => MapEntry(k.toString(), v.toString()),
          ) ??
          const {},
      additionalImports:
          (json['additionalImports'] as List?)?.cast<String>() ?? const [],
    );
  }

  /// Load configuration from a JSON file.
  ///
  /// Use [BuildConfigLoader.loadFromTomBuildYaml] instead to load from
  /// buildkit.yaml d4rtgen: section.
  @Deprecated(
    'Use BuildConfigLoader.loadFromTomBuildYaml() instead. '
    'JSON config files (d4rt_bridging.json) are no longer supported.',
  )
  static BridgeConfig fromFile(String filePath) {
    final file = File(filePath);
    if (!file.existsSync()) {
      throw FileSystemException('Configuration file not found', filePath);
    }

    final content = file.readAsStringSync();
    final json = jsonDecode(content) as Map<String, dynamic>;
    return BridgeConfig.fromJson(json);
  }

  /// Find all d4rt_bridging.json files in a directory.
  ///
  /// Use [hasTomBuildConfig] from tom_build_base instead to check for
  /// buildkit.yaml with d4rtgen: section.
  @Deprecated(
    'Use hasTomBuildConfig() from tom_build_base instead. '
    'JSON config files (d4rt_bridging.json) are no longer supported.',
  )
  static List<String> findConfigFiles(
    String directory, {
    bool recursive = false,
  }) {
    final dir = Directory(directory);
    if (!dir.existsSync()) {
      return [];
    }

    final results = <String>[];

    for (final entity in dir.listSync(
      recursive: recursive,
      followLinks: false,
    )) {
      if (entity is File && entity.path.endsWith('d4rt_bridging.json')) {
        results.add(entity.path);
      }
    }

    return results;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'modules': modules.map((m) => m.toJson()).toList(),
      if (helpersImport != null) 'helpersImport': helpersImport,
      if (d4rtImport != null) 'd4rtImport': d4rtImport,
      'generateBarrel': generateBarrel,
      if (barrelPath != null) 'barrelPath': barrelPath,
      'generateDartscript': generateDartscript,
      if (dartscriptPath != null) 'dartscriptPath': dartscriptPath,
      if (registrationClass != null) 'registrationClass': registrationClass,
      if (libraryPath != null) 'libraryPath': libraryPath,
      'generateTestRunner': generateTestRunner,
      if (testRunnerPath != null) 'testRunnerPath': testRunnerPath,
      if (importedBridges.isNotEmpty)
        'importedBridges': importedBridges.map((b) => b.toJson()).toList(),
      if (recursiveBoundTypes.isNotEmpty)
        'recursiveBoundTypes': recursiveBoundTypes,
      if (generateProxies) 'generateProxies': generateProxies,
      if (proxiesOutputPath != null) 'proxiesOutputPath': proxiesOutputPath,
      if (proxyClasses.isNotEmpty)
        'proxyClasses': proxyClasses.map((p) => p.toJson()).toList(),
      'relaxerOutputPath': relaxerOutputPath,
      if (priorRelaxerModules.isNotEmpty)
        'priorRelaxerModules': priorRelaxerModules,
      if (!generateAllRelaxers) 'generateAllRelaxers': generateAllRelaxers,
      if (relaxerClasses.isNotEmpty)
        'relaxerClasses': relaxerClasses.map((r) => r.toJson()).toList(),
      if (additionalRelaxerTypes.isNotEmpty)
        'additionalRelaxerTypes': additionalRelaxerTypes,
      if (recreatorClasses.isNotEmpty)
        'recreatorClasses': recreatorClasses.map((r) => r.toJson()).toList(),
      if (genericInterceptors.isNotEmpty)
        'genericInterceptors': genericInterceptors
            .map((g) => g.toJson())
            .toList(),
      if (genericConstructors.isNotEmpty)
        'genericConstructors': genericConstructors
            .map((g) => g.toJson())
            .toList(),
      if (yieldVoidCallbacks) 'yieldVoidCallbacks': yieldVoidCallbacks,
      if (stableCallbackWrappers)
        'stableCallbackWrappers': stableCallbackWrappers,
      if (strictNamedArgs) 'strictNamedArgs': strictNamedArgs,
      if (omitDeprecatedBefore != null)
        'omitDeprecatedBefore': omitDeprecatedBefore,
      if (!receiverProxies) 'receiverProxies': receiverProxies,
      if (receiverProxyExclude.isNotEmpty)
        'receiverProxyExclude': receiverProxyExclude,
      if (typeMappings.isNotEmpty) 'typeMappings': typeMappings,
      if (additionalImports.isNotEmpty) 'additionalImports': additionalImports,
    };
  }

  /// Creates a copy of this config with the given fields replaced.
  BridgeConfig copyWith({
    String? name,
    List<ModuleConfig>? modules,
    String? helpersImport,
    String? d4rtImport,
    bool? generateBarrel,
    String? barrelPath,
    bool? generateDartscript,
    String? dartscriptPath,
    String? registrationClass,
    String? libraryPath,
    bool? generateTestRunner,
    String? testRunnerPath,
    List<ImportedBridgeConfig>? importedBridges,
    List<String>? recursiveBoundTypes,
    bool? generateProxies,
    String? proxiesOutputPath,
    List<ProxyClassConfig>? proxyClasses,
    String? relaxerOutputPath,
    List<String>? priorRelaxerModules,
    bool? generateAllRelaxers,
    List<RelaxerClassConfig>? relaxerClasses,
    List<String>? additionalRelaxerTypes,
    List<RecreatorClassConfig>? recreatorClasses,
    List<GenericInterceptorConfig>? genericInterceptors,
    List<GenericConstructorConfig>? genericConstructors,
    bool? yieldVoidCallbacks,
    bool? stableCallbackWrappers,
    bool? strictNamedArgs,
    String? omitDeprecatedBefore,
    bool? receiverProxies,
    List<String>? receiverProxyExclude,
    Map<String, String>? typeMappings,
    List<String>? additionalImports,
  }) {
    return BridgeConfig(
      name: name ?? this.name,
      modules: modules ?? this.modules,
      helpersImport: helpersImport ?? this.helpersImport,
      d4rtImport: d4rtImport ?? this.d4rtImport,
      generateBarrel: generateBarrel ?? this.generateBarrel,
      barrelPath: barrelPath ?? this.barrelPath,
      generateDartscript: generateDartscript ?? this.generateDartscript,
      dartscriptPath: dartscriptPath ?? this.dartscriptPath,
      registrationClass: registrationClass ?? this.registrationClass,
      libraryPath: libraryPath ?? this.libraryPath,
      generateTestRunner: generateTestRunner ?? this.generateTestRunner,
      testRunnerPath: testRunnerPath ?? this.testRunnerPath,
      importedBridges: importedBridges ?? this.importedBridges,
      recursiveBoundTypes: recursiveBoundTypes ?? this.recursiveBoundTypes,
      generateProxies: generateProxies ?? this.generateProxies,
      proxiesOutputPath: proxiesOutputPath ?? this.proxiesOutputPath,
      proxyClasses: proxyClasses ?? this.proxyClasses,
      relaxerOutputPath: relaxerOutputPath ?? this.relaxerOutputPath,
      priorRelaxerModules: priorRelaxerModules ?? this.priorRelaxerModules,
      generateAllRelaxers: generateAllRelaxers ?? this.generateAllRelaxers,
      relaxerClasses: relaxerClasses ?? this.relaxerClasses,
      additionalRelaxerTypes:
          additionalRelaxerTypes ?? this.additionalRelaxerTypes,
      recreatorClasses: recreatorClasses ?? this.recreatorClasses,
      genericInterceptors: genericInterceptors ?? this.genericInterceptors,
      genericConstructors: genericConstructors ?? this.genericConstructors,
      yieldVoidCallbacks: yieldVoidCallbacks ?? this.yieldVoidCallbacks,
      stableCallbackWrappers:
          stableCallbackWrappers ?? this.stableCallbackWrappers,
      strictNamedArgs: strictNamedArgs ?? this.strictNamedArgs,
      omitDeprecatedBefore: omitDeprecatedBefore ?? this.omitDeprecatedBefore,
      receiverProxies: receiverProxies ?? this.receiverProxies,
      receiverProxyExclude: receiverProxyExclude ?? this.receiverProxyExclude,
      typeMappings: typeMappings ?? this.typeMappings,
      additionalImports: additionalImports ?? this.additionalImports,
    );
  }

  /// Derives a default relaxer output path from the first module's output
  /// directory, placing `relaxers.b.dart` alongside the module bridge files.
  static String _defaultRelaxerOutputPath(List<ModuleConfig> modules) {
    if (modules.isEmpty) return 'lib/src/relaxers.b.dart';
    final firstOutput = modules.first.outputPath;
    final lastSlash = firstOutput.lastIndexOf('/');
    if (lastSlash < 0) return 'relaxers.b.dart';
    return '${firstOutput.substring(0, lastSlash)}/relaxers.b.dart';
  }
}

/// `omitDeprecatedBefore` as read from YAML: a version string (YAML may read
/// `3.9.0` as a string; a number such as `3.9` is refused like any other
/// malformed value), checked here so a malformed cutoff fails when the
/// configuration is read, not during generation.
String? _omitDeprecatedBeforeFromJson(Object? value) {
  if (value == null) return null;
  final text = value.toString();
  DeprecationVersion.parse(text);
  return text;
}
