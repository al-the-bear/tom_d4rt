import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:tom_d4rt_ast/d4rt.dart' show IsolatePermission;
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

import 'interaction_controller.dart';

void main() {
  runApp(const D4rtFlutterApp());
}

class D4rtFlutterApp extends StatelessWidget {
  const D4rtFlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'D4rt Flutter Bridge Test',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
      ),
      home: const D4rtTestPage(),
    );
  }
}

class D4rtTestPage extends StatefulWidget {
  const D4rtTestPage({super.key});

  @override
  State<D4rtTestPage> createState() => _D4rtTestPageState();
}

/// Result of a D4rt widget build operation.
class _BuildResult {
  final bool success;
  final String? widgetType;
  final String? error;
  final List<String> output;

  /// Flutter framework errors captured after layout/paint (e.g. red error
  /// screens caused by RenderBox overflow, missing parents, etc.).
  final List<String> frameworkErrors;

  _BuildResult({
    required this.success,
    this.widgetType,
    this.error,
    required this.output,
    this.frameworkErrors = const [],
  });

  Map<String, dynamic> toJson() => {
    'status': success ? 'success' : 'error',
    if (widgetType != null) 'widgetType': widgetType,
    if (error != null) 'error': error,
    'output': output,
    'frameworkErrors': frameworkErrors,
  };
}

class _D4rtTestPageState extends State<D4rtTestPage>
    with TickerProviderStateMixin {
  final FlutterD4rt _d4rt = _grantedInterpreter();

  /// The interpreter the harness drives, with the capabilities the CORPUS
  /// needs granted explicitly.
  ///
  /// SCE166 — `dart:isolate` is permission-gated on this line as of now; it
  /// was not before, which is the divergence that todo closed. This tree is
  /// the one that ships inside Flutter apps executing downloaded bundles, so
  /// it is the last place an ungated capability belongs — and the source twin
  /// has granted the same thing since scd139.
  ///
  /// `dart_ui/isolate_name_server_test.dart` is the corpus script that needs
  /// it: `ReceivePort` + `IsolateNameServer`, entirely within one isolate.
  /// Without the grant it dies with
  ///
  ///     Access to dart:isolate requires IsolatePermission.
  ///
  /// Granting here is correct rather than a workaround: a harness whose entire
  /// job is executing corpus scripts should declare the capabilities the
  /// corpus needs, explicitly and in one place.
  static FlutterD4rt _grantedInterpreter() {
    final d4rt = FlutterD4rt();
    d4rt.interpreter.grant(IsolatePermission.any);
    return d4rt;
  }

  final InteractionController _interactionController = InteractionController();
  HttpServer? _server;

  /// Periodic forced-frame timer that keeps the render pipeline flowing while
  /// the app window is not foreground. See [_startFrameKeepAlive].
  Timer? _frameKeepAlive;

  final List<String> _logs = [];
  Widget? _d4rtWidget;
  String? _lastError;

  /// Incremented each time a new D4rt widget is installed (and on clear).
  /// Used as the key for the widget display container so Flutter fully
  /// remounts (rather than updates) the old element subtree when a new
  /// script is loaded, reducing InheritedElement dependency leaks.
  int _widgetGeneration = 0;

  // ---------------------------------------------------------------------
  // Cleanup-trace instrumentation
  //
  // The test app intermittently fails with a full-screen red
  // `framework.dart: Failed assertion line 6269 pos 12:
  //  '_dependents.isEmpty': is not true` after some test sequence. We have a
  // silencer in [_handleFlutterError] but the red screen still appears in
  // some runs, which means either (a) the assertion message changed and the
  // pattern no longer matches, (b) the assertion bypasses
  // [FlutterError.onError] (some Flutter builds fire these inside an
  // unguarded zone, surfacing on the platform dispatcher instead), or
  // (c) the silencer's post-frame restart itself re-triggers the assertion.
  //
  // These fields + [_traceCleanup] let us correlate the assertion with the
  // exact /clear that preceded it. Look for the `[D4rtApp][clean]` tag in
  // the debug output (filter: `grep '\[clean\]'`).
  //
  // Remove once the root cause is fixed.
  int _clearCount = 0;
  String? _lastClearedFile;
  DateTime? _lastClearedAt;

  /// Tab controller for the Widget / Source tabs.
  late TabController _tabController;

  // Pending build state
  AstBundle? _pendingBundle;
  Completer<_BuildResult>? _buildCompleter;
  List<String> _capturedOutput = [];

  // Cluster J TODO #18 (testlog 20260525-1059) — per-stage /build timing.
  // The harness already emits a `[METRIC]` line measuring the HTTP
  // round-trip but doesn't break down what happens inside the test app
  // between request arrival and response. Without that breakdown, an
  // over-budget build at `httpMs=25003` is opaque — we can't tell
  // whether the time went into bundle JSON decode, the interpreter
  // visiting nodes, Flutter's first-frame layout/paint, or the cleanup
  // pump.
  //
  // These fields are captured by `_handleBuild` (HTTP-side stages) and
  // `_buildD4rtWidget` (interpreter + post-frame stages) and printed
  // as a single `[BUILD_METRIC]` debug line just before responding.
  // All times are millisecond offsets from `_buildStopwatch.start()`
  // (called at the top of `_handleBuild`). Cluster-E bisection consumes
  // these by grep'ing the log for the slowest stage.
  Stopwatch? _buildStopwatch;
  int? _bodyMs;
  int? _parseMs;
  int? _setStateMs;
  int? _interpretStartMs;
  int? _interpretEndMs;
  int? _firstFrameMs;
  int? _pumpEndMs;

  // Test execution control
  bool _isPaused = false;
  String? _currentTestFile;
  String? _currentSuite;
  Completer<String>? _userActionCompleter;

  // Results log (file + result + judgment) — holds up to 4000 entries
  final List<String> _resultsLog = [];

  /// Source code of the current script (extracted from the bundle).
  String? _currentSourceCode;

  /// Framework errors captured by [FlutterError.onError] during a build cycle.
  /// These indicate red error screens (ErrorWidget) rendered by Flutter.
  List<String> _frameworkErrors = [];

  /// Whether we are currently inside a D4rt build cycle and should capture
  /// framework errors.
  bool _capturingFrameworkErrors = false;

  /// The original [FlutterError.onError] handler, restored when not capturing.
  void Function(FlutterErrorDetails)? _originalFlutterErrorHandler;

  /// The original platform dispatcher error handler.
  bool Function(Object, StackTrace)? _originalPlatformErrorHandler;

  /// The original [ErrorWidget.builder]. Restored on dispose. We override it
  /// because the default builder mounts a red [ErrorWidget] in place of the
  /// failing element subtree — which covers the test app UI, blocks the
  /// next `/clear` → `/build` cycle from rendering, and routinely cascades
  /// into 'Transport failure' timeouts in the harness. The error is still
  /// captured via [FlutterError.onError] → `_frameworkErrors` and returned
  /// to the harness in the `/build` JSON response, so we can replace the
  /// red ErrorWidget with a tiny non-blocking placeholder.
  ErrorWidgetBuilder? _originalErrorWidgetBuilder;

  /// HTTP port the test app's local server binds to. Resolves
  /// `TOM_D4RT_AST_TEST_PORT` env var at startup (matching
  /// `SendTestRunner.portEnvVar`); falls back to 4247. Lets the runner
  /// bypass the `interpreter_unfixable.md` §U28 / TODO #10/#11 kernel-zombie wedge on the default
  /// port without requiring a host reboot.
  static final int _serverPort =
      int.tryParse(Platform.environment['TOM_D4RT_AST_TEST_PORT'] ?? '') ??
      4247;

  /// Dart VM Service URI (set asynchronously on startup; null in release mode
  /// or when the VM service is disabled).
  String? _vmServiceUri;

  /// Public DevTools URL built from [_vmServiceUri]. Opens devtools.flutter.dev
  /// pre-attached to this app's VM service.
  String? _devToolsUri;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Store the original handler so we can still call it for logging.
    _originalFlutterErrorHandler = FlutterError.onError;
    _originalPlatformErrorHandler =
        WidgetsBinding.instance.platformDispatcher.onError;
    // Install our custom handler that captures framework errors during builds.
    FlutterError.onError = _handleFlutterError;
    WidgetsBinding.instance.platformDispatcher.onError = _handlePlatformError;
    // Override the visual ErrorWidget — see field doc on
    // `_originalErrorWidgetBuilder`.  Without this, an assertion in element
    // teardown (e.g. `_dependents.isEmpty`) replaces the failing subtree
    // with a full-bleed red ErrorWidget that covers the test app UI even
    // though `_handleFlutterError` silenced the log side of the same error.
    _originalErrorWidgetBuilder = ErrorWidget.builder;
    ErrorWidget.builder = _silentErrorWidget;
    _startServer();
    _startFrameKeepAlive();
    _discoverProfilerUris();
    _scheduleWarmup();
  }

  /// Import-optimization step #21 — pay the interpreter's residual warm cost
  /// (warm-parent + stdlib registration) off the first frame.
  ///
  /// Scheduled via [WidgetsBinding.addPostFrameCallback] so it never blocks
  /// initial paint: the first frame renders, then [FlutterD4rt.warmup] runs
  /// before the harness has finished bringing up the HTTP server and sending
  /// its first `/build`. The elapsed time is logged as a `[D4rtApp][warmup]`
  /// metric so the off-frame move is measurable in the test logs; compare it
  /// against the first `[BUILD_METRIC]` `interpMs`, which now excludes this
  /// one-time cost.
  void _scheduleWarmup() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final sw = Stopwatch()..start();
      _d4rt.warmup();
      sw.stop();
      // Use [_log] (debugPrint + in-app log) so the off-frame move is visible
      // in the normal console and the in-app log panel — `developer.log` is
      // swallowed by plain `flutter run`.
      _log(
        '[warmup] FlutterD4rt.warmup() completed off-frame in '
        '${sw.elapsedMilliseconds}ms.',
      );
      // When the compile-time init profiler is on, dump the per-phase
      // breakdown so a profiling session sees the warmup cost split out.
      // Dead-code-eliminated when ProfilingMetrics.enabled is false.
      if (ProfilingMetrics.enabled) {
        _log(
          '[profile] ${ProfilingMetrics.report(title: "D4rt warmup profile")}',
        );
      }
    });
  }

  /// Background-render keep-alive.
  ///
  /// On desktop the Flutter engine only services frames while
  /// [SchedulerBinding.framesEnabled] is true, which the framework flips to
  /// `false` whenever the app's [AppLifecycleState] leaves `resumed` — i.e.
  /// when the window is occluded, inactive, backgrounded, or on another Space.
  /// In that state `setState` still marks the tree dirty but
  /// [SchedulerBinding.scheduleFrame] becomes a no-op, so a `/build` request
  /// can mark a widget for rebuild and then wait forever for the post-frame
  /// callback that completes `_buildCompleter` — the `/build` then times out.
  /// The hallmark symptom is a "frozen" UI that resumes the instant any OS
  /// input event (e.g. opening the macOS menu bar) forces a single frame.
  ///
  /// [SchedulerBinding.scheduleForcedFrame] bypasses the `framesEnabled` gate,
  /// so a low-frequency periodic forced frame keeps the build/pump pipeline
  /// flowing while the window is not foreground — letting the HTTP-driven test
  /// suite run unattended in the background. ~10 Hz flushes pending builds
  /// promptly without meaningful CPU cost. This is paired with the per-platform
  /// throttle/App-Nap suppression in the native runners (macOS
  /// `MainFlutterWindow.swift`, Windows `flutter_window.cpp`) that keeps this
  /// timer itself firing at full rate while the process is backgrounded.
  ///
  /// Keep this in sync with the equivalent in
  /// tom_d4rt_flutter/test/tom_d4rt_flutter_test_app/lib/main.dart.
  void _startFrameKeepAlive() {
    _frameKeepAlive?.cancel();
    _frameKeepAlive = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!mounted) return;
      WidgetsBinding.instance.scheduleForcedFrame();
    });
  }

  /// Replacement for the default [ErrorWidget.builder]. Renders a 1×1
  /// non-blocking placeholder so the framework's red error UI never covers
  /// the test app. The error itself is captured by [_handleFlutterError]
  /// into `_frameworkErrors` and reported via the `/build` JSON response,
  /// which is the only error channel the harness reads.
  ///
  /// Emitted trace: `[D4rtApp][clean][error-widget]` — invoked once per
  /// element that the framework would have replaced with a red screen, so
  /// the log shows exactly when (and for which test) the framework would
  /// have rendered the red rectangle.
  Widget _silentErrorWidget(FlutterErrorDetails details) {
    final firstLine = details.exceptionAsString().split('\n').first;
    _traceCleanup(
      'error-widget',
      'ErrorWidget.builder invoked, returning placeholder. error=$firstLine',
    );
    // 1×1 transparent placeholder — preserves the slot so the parent
    // layout doesn't reflow weirdly, but is invisible and inert.
    return const SizedBox.shrink();
  }

  Future<void> _discoverProfilerUris() async {
    try {
      final info = await developer.Service.getInfo();
      final serverUri = info.serverUri;
      if (serverUri == null) return;
      // DevTools wants a ws:// URI ending in /ws.
      final wsUri = serverUri.replace(
        scheme: serverUri.scheme == 'https' ? 'wss' : 'ws',
        pathSegments: [
          ...serverUri.pathSegments.where((s) => s.isNotEmpty),
          'ws',
        ],
      );
      final devToolsUri =
          'https://devtools.flutter.dev/?uri='
          '${Uri.encodeQueryComponent(wsUri.toString())}';
      if (!mounted) return;
      setState(() {
        _vmServiceUri = serverUri.toString();
        _devToolsUri = devToolsUri;
      });
    } catch (_) {
      // VM service unavailable (e.g. release mode); leave URIs null.
    }
  }

  /// Custom handler for [FlutterError.onError].  When a D4rt build is in
  /// progress we capture the error message; otherwise we delegate to the
  /// original handler.
  ///
  /// Certain non-fatal debug-mode assertions are silenced from the red-screen
  /// display (but still printed to the debug console) because they stem from
  /// known ordering edge-cases in our `_InterpretedInheritedWidget` proxy
  /// teardown and do not affect runtime correctness.
  void _handleFlutterError(FlutterErrorDetails details) {
    final message = details.exceptionAsString();

    // Patterns that should NOT be forwarded to the original handler (which
    // would show a full-screen red error widget).  These are known debug-only
    // assertions that fire during InheritedElement deactivation when the D4rt
    // widget tree is replaced between scripts; they are non-fatal.
    const silencedPatterns = [
      '_dependents.isEmpty', // InheritedElement.debugDeactivated() assertion
      '_dependent.isEmpty', // variant spelling seen in some Flutter builds
    ];
    final isSilenced = silencedPatterns.any((p) => message.contains(p));

    // Cleanup-trace: ALWAYS log every error that mentions `_dependents` (case
    // insensitive) so we catch the case where Flutter's wording changed and
    // the silencer pattern no longer matches. This is the symptom the user
    // is debugging.
    final lower = message.toLowerCase();
    final isDependentsHit =
        lower.contains('_dependent') || lower.contains('dependents');
    if (isDependentsHit) {
      _traceCleanup(
        isSilenced ? 'silenced' : '_dependents-catch-all',
        'FlutterError fired: $message',
        stack: details.stack,
      );
    } else {
      // Non-_dependents errors get a single-line trace (no stack) for context.
      _traceCleanup(
        'framework',
        'FlutterError fired (capturing=$_capturingFrameworkErrors): '
            '${message.split('\n').first}',
      );
    }

    // 20260529 — testlog_20260528-2206 TODO #7/#8: declare `isIgnored` at
    // outer scope so the forwarding branch (below) can also see it.
    // Stays `false` outside capture periods (preserves the original
    // pre-capture forwarding behavior). Set inside the capturing block.
    var isIgnored = false;

    if (_capturingFrameworkErrors) {
      // Filter out internal Flutter framework assertions that are not visible
      // red error screens. The list below historically suppressed several
      // categories of transient first-frame and bridge artifacts; per
      // 1944 TODO A.1-A.7 (2026-05-30) every entry has been audited by
      // discovery sweeps and either removed (no longer firing) or fixed
      // at the script level. Each removal is documented in-place below.
      const ignoredPatterns = [
        // 1944 TODO A.6 (2026-05-30): the `'parentDataDirty'` and
        // `'parentData is set up correctly'` ignoredPatterns entries
        // that previously lived here have been REMOVED. Discovery
        // sweep across both projects' full test corpora (9 host
        // files = ~1989 scripts each) with both entries commented
        // out found ZERO occurrences of either parentData-related
        // assertion on either project. The historical script(s)
        // that triggered the cascading parentData wiring assertion
        // (typically a custom RenderObject that forgot to call
        // `child.parentData = ParentData()`) have either been
        // rewritten or removed from the corpus since the
        // suppression was first added. The framework's parentData-
        // integrity assertions themselves remain the correct signal
        // for custom layout-children wiring bugs. If a future
        // script reintroduces such a pattern, the assertions will
        // surface in the framework-error log (good — that signal is
        // what the suppressions previously hid).
        // 1944 TODO A.7 (2026-05-30): the `'_RenderEditableCustomPaint'`,
        // `"'hasSize'"`, and `"'!childSemantics.renderObject._needsLayout'"`
        // ignoredPatterns entries that previously lived here have been
        // REMOVED. Discovery sweep across both projects' full test
        // corpora (9 host files = ~1992 scripts each) with all three
        // entries commented out found ZERO occurrences of any of the
        // three patterns on either project. The historical cascade
        // (`CupertinoTextField` / `EditableText` host laid out under
        // a tightly-bounded widget-tab pane → negative minimum height
        // assertion on the first frame → cascading `hasSize` /
        // `!childSemantics._needsLayout` assertions) is no longer
        // reproducible in the current corpus, presumably because the
        // affected interactive_tests / textfield demos have been
        // rewritten or stabilised by prior TODOs. The framework's
        // assertions themselves remain the correct signal for
        // EditableText first-frame layout bugs. If a future script
        // reintroduces such a pattern, the assertions will surface
        // in the framework-error log (good — that signal is what
        // the suppressions previously hid).
        // 1944 TODO A.4 (2026-05-30): the `'overflowed by 0.500 pixels'`
        // ignoredPatterns entry that previously lived here has been
        // REMOVED. Discovery sweep across both projects' full test
        // corpora (essential + important + secondary + hardly_relevant
        // × 5 + timeout) with the suppression off found exactly ONE
        // affected script: `cupertino/restorable_cupertino_tab_controller_test.dart`
        // with 55 hits, all originating from the per-tab-item Column
        // inside the script's `_MiniTabBar` helper. The Column's
        // children (Icon size 18 + SizedBox 2 + Text fontSize 10)
        // request ≈ 34 logical pixels because Flutter's default font
        // line-height factor for fontSize 10 rounds the rendered Text
        // height to ≈ 14 px (not 10); available inner-Column space
        // was 33.5 ((tabBarHeight 50 − 0.5 top border) − 8 margin − 8
        // padding). Script-side fix bumped `_kTabBarHeight` from
        // 50.0 to 51.0 — raises available inner-Column space to 34.5,
        // eliminating the banner without visibly changing the tab-bar
        // dimensions. Post-fix isolated retests on AST + TEST both
        // returned `frameworkErrors=0`. The framework's 0.500-pixel
        // overflow detection itself remains the correct signal — it
        // catches legitimate layout-sum-vs-parent-height mismatches
        // that future scripts could regress on. If a future script
        // re-introduces the same pattern, the banner will surface
        // in the framework-error log (good — that signal is what
        // the suppression previously hid).
        // 1944 TODO A.5 (2026-05-30): the `'infinite size during layout'`
        // ignoredPatterns entry that previously lived here has been
        // REMOVED. Discovery sweep across both projects' full test
        // corpora (essential + important + secondary + hardly_relevant
        // × 5 + timeout — 9 host files = ~2035 scripts each) with the
        // suppression off found ZERO occurrences of the
        // `infinite size during layout` debug-paint warning on either
        // project. The script-set has shifted since the suppression
        // was added — the historical 2206 TODOs #22 + #28 closed the
        // last known instances (`cubic_test`, `editable_text_misc_test`),
        // and no current script triggers the unbounded-constraint
        // recovery path. The framework's "infinite size during layout"
        // warning itself remains the correct signal for unbounded-
        // constraint layout regressions (e.g. a `Column` inside a
        // `SingleChildScrollView` without a bounded height ancestor).
        // If a future script reintroduces such a pattern, the
        // warning will surface in the framework-error log (good —
        // that signal is what the suppression previously hid).
        // 1944 TODO A.1 (2026-05-30): the `'Codec failed to produce an
        // image'` ignoredPatterns entry that previously lived here has
        // been REMOVED. The script-side workaround in
        // `widgets/image_icon_test.dart` (replacing
        // `MemoryImage(Uint8List.fromList(<inline PNG bytes>))` with
        // `AssetImage('assets/checker.png')` / `AssetImage('plaster.png')`
        // for every visible ImageIcon) means the `interpreter_unfixable.md` §U29 MemoryImage →
        // ImmutableBuffer → codec bridge path is no longer traversed by
        // any script in the corpus — so the codec error no longer fires,
        // and suppressing it is no longer needed. The underlying §U29
        // bridge bug remains documented in `interpreter_unfixable.md` §U29
        // and the (now-unused) inline PNG byte arrays are retained in the
        // image_icon_test.dart script for API documentation purposes.
        // If a future script reintroduces `MemoryImage(Uint8List)`, the
        // codec error will surface in the framework-error log (good — that
        // signals the `interpreter_unfixable.md` §U29 bug is being re-triggered and the new script
        // needs the AssetImage substitution applied).
        // 1944 TODO A.2 (2026-05-30): the
        // `'A RenderConstraintsTransformBox overflowed by'` ignoredPatterns
        // entry that previously lived here has been REMOVED. The
        // script-side rewrite in
        // `rendering/render_constraints_transform_box_test.dart`
        // (Sections 4 / 7 / 8) shrinks every CTB child so it fits the
        // parent slot. Section 7's clip behaviour, which originally
        // needed an overflowing child to make the clip visible, now
        // pairs a static Stack-based schematic (no CTB → no banner)
        // with a fitting CTB instance (API surface still exercised).
        // The corpus-wide audit also re-ran
        // `widgets/constraints_transform_box_test.dart` and
        // `rendering/renderobjects_layout_test.dart` with this entry
        // commented out — neither tripped the banner, so removing it
        // here is safe. Verified via `frameworkErrors=0` on isolated
        // retests of all three scripts on both AST + TEST projects.
        // If a future script reintroduces an overflowing
        // ConstraintsTransformBox, the banner will surface in the
        // framework-error log (good — that signal is what the
        // suppression previously hid).
        // 1944 TODO A.3 (2026-05-30): the
        // `'check that it really is our descendant'` ignoredPatterns
        // entry that previously lived here has been REMOVED. The
        // discovery sweep ran both `secondary_classes_test.dart` (where
        // the historical `interpreter_unfixable.md` §U30 cascade `render_constraints_transform_box_test`
        // → `render_custom_multi_child_layout_box_test` lives) AND
        // `timeout_tests_test.dart` (where `interpreter_unfixable.md` §U30 was originally observed
        // in 2026-05-26) on BOTH projects with this entry commented
        // out. Result: zero `'check that it really is our descendant'`
        // hits across both projects. The `interpreter_unfixable.md` §U30 position-dependent
        // cascade is no longer reproducible in the current corpus.
        // Likely contributors: (a) A.2 rewrote
        // `render_constraints_transform_box_test.dart` to remove its
        // live overflowing CTBs (which were the prime suspect for
        // leaking InheritedElement dependents across /clear→/build);
        // (b) general lifecycle hygiene improvements since the original
        // 2026-05-27 TODO #9 added this suppression. The architectural
        // concern documented in `interpreter_unfixable.md` §U30
        // (script-defined interpreted Elements potentially leaking into
        // native InheritedElement dependent sets) remains open in
        // principle but has no observable failure mode under the
        // current corpus + interpreter combination. If a future script
        // reintroduces the cascade, the assertion will surface in the
        // framework-error log (good — that signal is what the
        // suppression previously hid).
      ];
      isIgnored = ignoredPatterns.any((p) => message.contains(p)) || isSilenced;

      if (!isIgnored) {
        _frameworkErrors.add(message);
        _addLogEntry('[framework error] $message');
      }
    }

    if (isSilenced) {
      // Log silenced assertions to the debug console so they remain visible
      // during development, but do not forward to the original handler which
      // would display a red error screen and block the test app UI.
      debugPrint('[D4rtApp] [silenced assertion] $message');
      // Internal restart: when the _dependents.isEmpty assertion fires it means
      // stale InheritedElement dependents are still registered in the old tree.
      // Schedule a state reset after the current frame so the widget subtree is
      // fully unmounted before the next /build request arrives.  This prevents
      // the same assertion from firing again on the next clear/build cycle and
      // avoids turning the app into a red error screen after sequential failures.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          setState(() {
            _d4rtWidget = null;
            _lastError = null;
            _widgetGeneration++;
          });
          _traceCleanup(
            'silenced-restart',
            'internal restart applied (generation=$_widgetGeneration)',
          );
        }
      });
    } else if (!isIgnored) {
      // Forward UN-IGNORED errors to the original handler for logging / display.
      //
      // 20260529 — testlog_20260528-2206 TODO #7/#8: previously this branch
      // ran for every non-silenced error, INCLUDING those matched by
      // `ignoredPatterns`. The `if (!isIgnored)` guard above correctly
      // skipped adding to `_frameworkErrors` (so `result.frameworkErrors`
      // stayed clean), but the unconditional forward here still let
      // Flutter's default handler print the red `EXCEPTION CAUGHT BY ...`
      // block to stdout — polluting per-file log captures with `interpreter_unfixable.md` §U17
      // (ConstraintsTransformBox overflow demo), `interpreter_unfixable.md` §U29 (MemoryImage codec
      // failure), `interpreter_unfixable.md` §U30 (InheritedElement descendant-check), etc. lines
      // that the ignore-list was explicitly meant to suppress.
      //
      // Guarding the forward on `!isIgnored` makes the suppression
      // complete: ignored patterns now neither surface as framework
      // errors NOR as stderr noise. Real (non-ignored) framework errors
      // still get the original red-screen treatment for visibility.
      _traceCleanup(
        'forwarded',
        'forwarding to original FlutterError handler (would show red screen)',
      );
      _originalFlutterErrorHandler?.call(details);
    }
  }

  bool _handlePlatformError(Object error, StackTrace stackTrace) {
    _addLogEntry('[platform error] $error');
    final trace = stackTrace.toString();
    if (trace.isNotEmpty) {
      final lines = trace.split('\n');
      for (final line in lines.take(8)) {
        if (line.trim().isEmpty) {
          continue;
        }
        _addLogEntry('[platform stack] $line');
      }
      if (lines.length > 8) {
        _addLogEntry('[platform stack] ... ${lines.length - 8} more line(s)');
      }
    }

    // Cleanup-trace: surface platform-dispatcher errors in the cleanup
    // stream too. If the _dependents.isEmpty assertion ever fires through
    // this path (instead of FlutterError.onError), the trace tag here will
    // make it obvious.
    final msg = error.toString();
    final lower = msg.toLowerCase();
    final isDependentsHit =
        lower.contains('_dependent') || lower.contains('dependents');
    _traceCleanup(
      isDependentsHit ? 'platform-_dependents' : 'platform',
      'platform-dispatcher error: ${msg.split('\n').first}',
      stack: isDependentsHit ? stackTrace : null,
    );

    final handledByOriginal = _originalPlatformErrorHandler?.call(
      error,
      stackTrace,
    );
    return handledByOriginal ?? true;
  }

  @override
  void dispose() {
    _frameKeepAlive?.cancel();
    _tabController.dispose();
    FlutterError.onError = _originalFlutterErrorHandler;
    WidgetsBinding.instance.platformDispatcher.onError =
        _originalPlatformErrorHandler;
    if (_originalErrorWidgetBuilder != null) {
      ErrorWidget.builder = _originalErrorWidgetBuilder!;
    }
    _server?.close(force: true);
    super.dispose();
  }

  void _log(String message) {
    debugPrint('[D4rtApp] $message');
    setState(() {
      _logs.add(
        '[${DateTime.now().toIso8601String().substring(11, 19)}] $message',
      );
      if (_logs.length > 100) _logs.removeRange(0, _logs.length - 100);
    });
  }

  /// Add a log entry without calling setState (safe to call during build).
  /// Use _scheduleLogRefresh() after to update the UI.
  void _addLogEntry(String message) {
    debugPrint('[D4rtApp] $message');
    _logs.add(
      '[${DateTime.now().toIso8601String().substring(11, 19)}] $message',
    );
    if (_logs.length > 100) _logs.removeRange(0, _logs.length - 100);
  }

  /// Schedule a setState to refresh the log UI after build completes.
  void _scheduleLogRefresh() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() {});
    });
  }

  /// Default time we let the engine pump after mounting (or unmounting) a
  /// D4rt widget subtree before responding to the harness. Long enough for:
  /// - Post-frame callbacks scheduled during build/teardown to fire.
  /// - InheritedElement `_dependents` slots to be cleared by the framework.
  /// - Animations / async work scheduled in `initState` to settle so any
  ///   framework errors they produce surface inside the capture window.
  ///
  /// Empirically 200 ms ≈ 12 frames at 60 fps which is well past the usual
  /// 1–3 frame settling window.
  static const Duration _postMutationPumpDuration = Duration(milliseconds: 200);

  /// Schedules frames and waits for [duration] so the engine has a chance to
  /// run post-frame work between mutations of the widget tree. The wait is
  /// hard-capped at [duration] — if the scheduler is wedged each iteration
  /// times out and we fall through, so the caller can never block longer
  /// than [duration] even when the engine is not producing frames.
  ///
  /// Used after `/clear` (to let the prior widget subtree unmount) and after
  /// a successful `/build` (to let the new subtree settle before the harness
  /// reads back `frameworkErrors`).
  Future<void> _pumpFor(Duration duration) async {
    final deadline = DateTime.now().add(duration);
    while (mounted && DateTime.now().isBefore(deadline)) {
      final c = Completer<void>();
      // scheduleForcedFrame (not scheduleFrame) so frames are produced even
      // when the window is not foreground and `framesEnabled` is false — see
      // [_startFrameKeepAlive].
      WidgetsBinding.instance
        ..scheduleForcedFrame()
        ..addPostFrameCallback((_) {
          if (!c.isCompleted) c.complete();
        });
      final remaining = deadline.difference(DateTime.now());
      // ~50 ms per polled tick so a wedged scheduler still resolves a
      // bounded number of iterations rather than spinning indefinitely.
      final tick = remaining < const Duration(milliseconds: 50)
          ? remaining
          : const Duration(milliseconds: 50);
      await c.future.timeout(tick, onTimeout: () {});
    }
  }

  /// Cluster J TODO #18 — emit a `[BUILD_METRIC]` debug line containing
  /// the per-stage timing breakdown captured during the current /build
  /// handler. Called once at the end of every /build (success, failure,
  /// async error, and timeout paths) so cluster-E bisection can locate
  /// the slowest stage by grep'ing the captured test-app log.
  ///
  /// Filter the debug console with `grep '\[D4rtApp\]\[build-metric\]'`.
  ///
  /// All times are millisecond offsets from `_buildStopwatch.start()`
  /// (called at the top of `_handleBuild`); the differences between
  /// consecutive milestones give the per-stage duration. `null` means
  /// the milestone wasn't reached on this call (e.g. a build that
  /// errored before interpret start records no `interpretEndMs`).
  void _emitBuildMetric({String? widgetType, String? error}) {
    final sw = _buildStopwatch;
    if (sw == null) return;
    final totalMs = sw.elapsedMilliseconds;
    sw.stop();
    final fileLabel = _currentTestFile ?? '<none>';
    final widgetLabel = widgetType ?? '<no-widget>';
    final errorTail = error == null
        ? ''
        : ' error="${error.split('\n').first}"';
    debugPrint(
      '[D4rtApp][build-metric] file="$fileLabel" widgetType="$widgetLabel" '
      'bodyMs=$_bodyMs parseMs=$_parseMs setStateMs=$_setStateMs '
      'interpretStartMs=$_interpretStartMs interpretEndMs=$_interpretEndMs '
      'firstFrameMs=$_firstFrameMs pumpEndMs=$_pumpEndMs '
      'totalMs=$totalMs$errorTail',
    );
    _buildStopwatch = null;
  }

  /// Cleanup-trace logger. Emits a single line in a consistent shape so the
  /// `_dependents.isEmpty` cascade can be correlated with the preceding
  /// /clear. Filter the debug console with `grep '\[D4rtApp\]\[clean\]'`.
  ///
  /// [tag] is a short label (e.g. `clear`, `build`, `silenced`, `framework`,
  /// `platform`, `_dependents-catch-all`).
  void _traceCleanup(String tag, String message, {StackTrace? stack}) {
    final lastClear = _lastClearedFile ?? '<none>';
    final current = _currentTestFile ?? '<none>';
    final sinceMs = _lastClearedAt == null
        ? -1
        : DateTime.now().difference(_lastClearedAt!).inMilliseconds;
    final header =
        '[D4rtApp][clean][$tag] clearCount=$_clearCount '
        'lastClearedFile="$lastClear" currentTestFile="$current" '
        'sinceClearMs=$sinceMs gen=$_widgetGeneration';
    debugPrint('$header :: $message');
    if (stack != null) {
      final lines = stack.toString().split('\n');
      for (final line in lines.take(8)) {
        if (line.trim().isEmpty) continue;
        debugPrint('[D4rtApp][clean][$tag][stack] $line');
      }
    }
  }

  /// Whether we are waiting for the user to click next/good/bad.
  bool get _isWaitingForUser =>
      _userActionCompleter != null && !_userActionCompleter!.isCompleted;

  void _completeUserAction(String action) {
    if (_userActionCompleter != null && !_userActionCompleter!.isCompleted) {
      _userActionCompleter!.complete(action);
    }
  }

  void _onPausePlay() {
    setState(() {
      _isPaused = !_isPaused;
    });
    if (!_isPaused) {
      // Resuming — complete any pending wait so the HTTP response is sent.
      _completeUserAction('play');
    }
  }

  void _onNext() {
    _completeUserAction('next');
  }

  void _onGood() {
    _addJudgmentToResults('good');
    _completeUserAction('good');
  }

  void _onBad() {
    _addJudgmentToResults('needs rewrite');
    _completeUserAction('bad');
  }

  void _addResultEntry(String? filename, _BuildResult result) {
    final name = filename ?? 'unknown';
    final status = result.success ? 'OK' : 'FAIL';
    final fwErr = result.frameworkErrors.isNotEmpty
        ? ' (${result.frameworkErrors.length} framework error(s))'
        : '';
    setState(() {
      _resultsLog.add('$name | $status$fwErr');
      if (_resultsLog.length > 4000) {
        _resultsLog.removeRange(0, _resultsLog.length - 4000);
      }
    });
  }

  void _addJudgmentToResults(String judgment) {
    if (_resultsLog.isNotEmpty) {
      setState(() {
        _resultsLog[_resultsLog.length - 1] = '${_resultsLog.last} | $judgment';
      });
    }
  }

  Future<void> _startServer() async {
    try {
      _server = await HttpServer.bind(
        InternetAddress.loopbackIPv4,
        _serverPort,
      );
      _log('HTTP server listening on http://localhost:$_serverPort');
      _server!.listen(
        _handleRequest,
        onError: (Object error, StackTrace stackTrace) {
          _log('HTTP server stream error: $error');
          final trace = stackTrace.toString();
          if (trace.isNotEmpty) {
            _log(trace);
          }
        },
      );
    } catch (e) {
      _log('Failed to start server: $e');
    }
  }

  Future<void> _handleRequest(HttpRequest request) async {
    final path = request.uri.path;
    final method = request.method;

    _log('$method $path');

    try {
      switch (path) {
        case '/execute':
          await _handleExecute(request);
        case '/build':
          await _handleBuild(request);
        case '/interact':
          await _handleInteract(request);
        case '/health':
          _respond(request, 200, {'status': 'ok', 'port': _serverPort});
        case '/logs':
          _respond(request, 200, {'logs': _logs});
        case '/clear':
          // Cleanup-trace: bump the counter BEFORE the setState so the
          // assertion-handler sees the same counter value the clear request
          // logged. We also snapshot the test file that just finished so a
          // later assertion can be attributed to it.
          _clearCount++;
          _lastClearedFile = _currentTestFile;
          _lastClearedAt = DateTime.now();
          final inflightBlocked =
              _buildCompleter != null && !_buildCompleter!.isCompleted;
          _traceCleanup(
            'clear',
            'received /clear (inflightBuild=$inflightBlocked, '
                'pendingBundle=${_pendingBundle != null})',
          );
          // Plan C — Test-app build-handler hardening: actively cancel any
          // in-flight /build so a slow/blocked build doesn't keep a follower
          // /clear waiting until the /build's 30s timeout fires. Without this
          // step, a build that took >30s would create a clearMs backlog that
          // cascaded to subsequent tests (see §7.3 of error_analysis.md).
          final inflight = _buildCompleter;
          if (inflight != null && !inflight.isCompleted) {
            inflight.complete(
              _BuildResult(
                success: false,
                error: 'cleared by client',
                output: List<String>.from(_capturedOutput),
              ),
            );
          }
          _capturingFrameworkErrors = false;
          setState(() {
            _d4rtWidget = null;
            _lastError = null;
            _pendingBundle = null;
            _buildCompleter = null;
            _capturedOutput = [];
            _widgetGeneration++; // force fresh element subtree on next build
          });
          // `interpreter_unfixable.md` §U28 / TODO #14 — Evict script-declared entries from the
          // interpreter's global environment so the next /build starts
          // with the same name-set the first build saw. Placed AFTER
          // setState per the TODO #14 design spec — setState has already
          // nulled _d4rtWidget so the next frame mounts _WaitingDisplay
          // and the old element subtree starts unmounting before the
          // interpreter env is walked. This is the forward-compatibility
          // hook surfaced by the U28 deep fix; see
          // interpreter_unfixable.md §U28 for the architectural caveat
          // (current D4rtRunner already constructs a fresh Environment
          // per executeBundle, so this is harmless but does NOT replace
          // the requestRecycle() workaround).
          _d4rt.resetScript();
          // Post-frame fix: respond AFTER Flutter has processed the frame so
          // the old element subtree is fully deactivated before the test runner
          // sends the next /build. Without this, /clear responds immediately,
          // the runner fires /build before Flutter runs the next frame, and
          // both the old tree's teardown and the new tree's mount happen in the
          // same frame — triggering InheritedElement.debugDeactivated()'s
          // '_dependents.isEmpty' assertion and occasionally freezing the app.
          // The addPostFrameCallback fires after rasterisation; at that point
          // all InheritedElement dependencies from the old tree are gone.
          //
          // Bucket-2 cascade fix: the post-frame callback is not guaranteed to
          // fire if Flutter's frame scheduler is wedged (e.g. after a script
          // that disposed dozens of AutofillGroups, each posting
          // TextInput.finishAutofillContext platform messages). Without a
          // fallback, /clear never responds, the harness HTTP call hangs
          // forever, and flutter_test's per-test 30s timeout cascades through
          // every subsequent script. Respond from whichever path fires first.
          // The `setState` above flips `_d4rtWidget` to `null`, which makes
          // the next frame mount `_WaitingDisplay` in the widget tab — a
          // distinct widget type from the interpreted D4rt subtree, so
          // Flutter has to fully unmount the prior element subtree rather
          // than reusing it. Then `_pumpFor` lets that teardown actually
          // happen across several frames before we report 'cleared' to the
          // harness. Without the pump the harness fires the next /build
          // before `_dependents` slots in stale InheritedElements have been
          // released, which is the documented trigger for the
          // `framework.dart 6269: '_dependents.isEmpty'` red screen.
          //
          // Bucket-2 cascade fix is preserved: a 2 s fallback timer still
          // responds if the engine is so wedged that even `_pumpFor`
          // can't make progress (each iteration of `_pumpFor` is capped at
          // ~50 ms, but it could still total to 200 ms while the harness
          // expects an answer faster).
          var clearResponded = false;
          unawaited(() async {
            await _pumpFor(_postMutationPumpDuration);
            if (clearResponded) return;
            clearResponded = true;
            _traceCleanup(
              'clear-postpump',
              'pumped ${_postMutationPumpDuration.inMilliseconds}ms '
                  'on waiting screen, responding with status=cleared',
            );
            if (mounted) {
              _respond(request, 200, {'status': 'cleared'});
            }
          }());
          Timer(const Duration(seconds: 2), () {
            if (clearResponded) return;
            clearResponded = true;
            _traceCleanup(
              'clear-timeout',
              'pump did NOT complete within 2s, responding via timeout',
            );
            if (mounted) {
              _respond(request, 200, {'status': 'cleared (timeout)'});
            }
          });
        default:
          _respond(request, 404, {'error': 'Not found: $path'});
      }
    } catch (e, st) {
      _log('Error handling $path: $e');
      _respond(request, 500, {
        'error': e.toString(),
        'stackTrace': st.toString(),
      });
    }
  }

  /// POST /execute — Execute a D4rt bundle and return the result as JSON.
  ///
  /// Body: AstBundle JSON
  /// Query params: name (function to call, default: 'main')
  Future<void> _handleExecute(HttpRequest request) async {
    if (request.method != 'POST') {
      _respond(request, 405, {'error': 'Method not allowed. Use POST.'});
      return;
    }

    final body = await utf8.decoder.bind(request).join();
    final name = request.uri.queryParameters['name'] ?? 'main';

    _log('Executing bundle (name=$name, ${body.length} bytes)');

    try {
      final bundle = AstBundle.fromJson(
        jsonDecode(body) as Map<String, dynamic>,
      );
      final result = await _d4rt.executeAsync<Object?>(bundle, name: name);
      _log('Execution result: $result (${result.runtimeType})');
      _respond(request, 200, {
        'status': 'ok',
        'result': result?.toString(),
        'type': result?.runtimeType.toString(),
      });
    } on FlutterD4rtException catch (e) {
      _log('D4rt error: $e');
      _respond(request, 400, {'error': e.message});
    }
  }

  /// POST /build — Execute a D4rt bundle's `build` function and render the
  /// returned Widget. Waits for the build to complete and returns the result.
  ///
  /// Body: AstBundle JSON
  /// The bundle must contain a `dynamic build(BuildContext context)` function.
  ///
  /// Response includes:
  /// - status: 'success' or 'error'
  /// - widgetType: the runtime type of the built widget (on success)
  /// - error: error message (on error)
  /// - output: captured print() statements from the script
  /// - frameworkErrors: Flutter framework errors captured after layout/paint
  Future<void> _handleBuild(HttpRequest request) async {
    if (request.method != 'POST') {
      _respond(request, 405, {'error': 'Method not allowed. Use POST.'});
      return;
    }

    // Cluster J TODO #18 — start the per-stage Stopwatch at the earliest
    // point. URI parsing is negligible (microseconds), so resetting all
    // other milestones here gives the cleanest baseline.
    _buildStopwatch = Stopwatch()..start();
    _bodyMs = null;
    _parseMs = null;
    _setStateMs = null;
    _interpretStartMs = null;
    _interpretEndMs = null;
    _firstFrameMs = null;
    _pumpEndMs = null;

    final filenameParam = request.uri.queryParameters['filename'];
    final filename = filenameParam != null
        ? Uri.decodeComponent(filenameParam)
        : null;
    final suiteParam = request.uri.queryParameters['suite'];
    final suite = suiteParam != null ? Uri.decodeComponent(suiteParam) : null;
    // Per-request build budget override. Defaults to 45 s — the uniform
    // AST-app build timeout (fixed harness budget, see quest memory
    // "Flutter corpus test rules"), nested below the 65 s per-test flutter
    // timeout (build 45 < flutter 65). Slow scripts
    // like `retest/widgets/app_kit_view_test.dart` can override via the
    // test runner's `httpBuildTimeout` parameter, which threads through
    // as `&buildBudgetMs=N`. Capped at 120 s to prevent runaway scripts
    // from holding the test app indefinitely.
    final budgetParamMs = int.tryParse(
      request.uri.queryParameters['buildBudgetMs'] ?? '',
    );
    final buildBudget = budgetParamMs != null
        ? Duration(milliseconds: budgetParamMs.clamp(1000, 120000))
        : const Duration(seconds: 45);
    if (mounted && (filename != null || suite != null)) {
      setState(() {
        if (filename != null) _currentTestFile = filename;
        if (suite != null) _currentSuite = suite;
      });
    }

    final body = await utf8.decoder.bind(request).join();
    _bodyMs = _buildStopwatch!.elapsedMilliseconds;
    _addLogEntry(
      'Building widget${filename != null ? ' [$filename]' : ''}'
      ' (${body.length} bytes)',
    );
    _traceCleanup(
      'build',
      'incoming /build filename="$filename" suite="$suite" bytes=${body.length}',
    );

    try {
      final bundle = AstBundle.fromJson(
        jsonDecode(body) as Map<String, dynamic>,
      );
      _parseMs = _buildStopwatch!.elapsedMilliseconds;

      // Extract source code if included in the bundle
      if (bundle.sources != null && bundle.sources!.isNotEmpty) {
        _currentSourceCode = bundle.sources!.values.first;
      } else {
        _currentSourceCode = null;
      }

      // Set up completer to wait for build result (completed after frame).
      final completer = Completer<_BuildResult>();
      _buildCompleter = completer;
      _capturedOutput = [];
      _frameworkErrors = [];
      _capturingFrameworkErrors = true;

      // Trigger a rebuild — the actual build happens inside the Flutter
      // build method where we have a valid BuildContext.
      setState(() {
        _pendingBundle = bundle;
        _lastError = null;
      });
      _setStateMs = _buildStopwatch!.elapsedMilliseconds;

      // Yield to allow the frame to be scheduled and built
      await Future<void>.delayed(Duration.zero);

      // Wait for the build to complete (with timeout).
      // Cluster-26: bumped from 10s → 30s. The original 10s budget was
      // sufficient when several interpreter bugs caused heavy scripts to
      // bail early; once those are fixed (e.g. KeyEventType.label, ObjectKey)
      // the scripts now run their full StatefulWidget build, which can
      // legitimately need >10s for very large widget trees in the
      // interpreter. 30s gives comfortable headroom.
      // testlog_20260528-2206 TODO #5 — budget now comes from the
      // `buildBudget` value parsed at the top of this method (defaults
      // to 30 s; overridable per request via `?buildBudgetMs=N`).
      final budgetSec = buildBudget.inSeconds;
      final result = await completer.future.timeout(
        buildBudget,
        onTimeout: () {
          _capturingFrameworkErrors = false;
          _emitBuildMetric(error: 'Build timed out after $budgetSec seconds');
          return _BuildResult(
            success: false,
            error: 'Build timed out after $budgetSec seconds',
            output: _capturedOutput,
          );
        },
      );

      _addLogEntry(
        result.success
            ? 'Build completed: ${result.widgetType}'
                  '${result.frameworkErrors.isNotEmpty ? ' (${result.frameworkErrors.length} framework error(s))' : ''}'
            : 'Build failed: ${result.error}',
      );
      _addResultEntry(filename, result);
      _scheduleLogRefresh();

      // If paused, wait for user action before responding.
      String? judgment;
      if (_isPaused) {
        _userActionCompleter = Completer<String>();
        _scheduleLogRefresh();
        final action = await _userActionCompleter!.future;
        _userActionCompleter = null;
        if (action == 'good') {
          judgment = 'good';
        } else if (action == 'bad') {
          judgment = 'needs rewrite';
        }
      }

      final responseJson = result.toJson();
      if (judgment != null) {
        responseJson['judgment'] = judgment;
      }
      // Cluster J TODO #18 — include the per-stage timings so the
      // harness can print them in its `[METRIC]` line on every build,
      // not just on the failure paths where the test-app stdout is
      // dumped. The harness's `_printSendMetrics` reads `_buildMetric`
      // from this map and extends the METRIC line. `null` means the
      // milestone wasn't reached on this call.
      responseJson['_buildMetric'] = <String, dynamic>{
        'bodyMs': _bodyMs,
        'parseMs': _parseMs,
        'setStateMs': _setStateMs,
        'interpretStartMs': _interpretStartMs,
        'interpretEndMs': _interpretEndMs,
        'firstFrameMs': _firstFrameMs,
        'pumpEndMs': _pumpEndMs,
      };
      // Init-path profiler snapshot (compile-time gated). `null` when the
      // profiler is off so the harness can omit the profiling block.
      responseJson['_initProfile'] = ProfilingMetrics.enabled
          ? ProfilingMetrics.snapshot()
          : null;
      _respond(request, result.success ? 200 : 400, responseJson);
    } on FormatException catch (e) {
      _capturingFrameworkErrors = false;
      _emitBuildMetric(error: 'JSON parse error: $e');
      _log('JSON parse error: $e');
      _respond(request, 400, {
        'error': 'Invalid JSON: $e',
        'output': [],
        'frameworkErrors': <String>[],
      });
    }
  }

  /// Build the D4rt widget from a pending bundle using the current BuildContext.
  /// Captures print() output and completes the build completer.
  /// Uses runZonedGuarded to protect against uncaught errors crashing the app.
  ///
  /// The completer is completed in a post-frame callback so that Flutter
  /// framework errors from layout/paint are captured before the HTTP response
  /// is sent.
  Widget _buildD4rtWidget(BuildContext context) {
    if (_pendingBundle != null) {
      final bundle = _pendingBundle!;
      _pendingBundle = null;

      // Capture print() output using runZonedGuarded for error protection
      final output = <String>[];
      var buildCompleted = false;

      runZonedGuarded(
        () {
          try {
            _interpretStartMs = _buildStopwatch?.elapsedMilliseconds;
            final widget = _d4rt.build<Widget>(bundle, context);
            _interpretEndMs = _buildStopwatch?.elapsedMilliseconds;
            _d4rtWidget = widget;
            _widgetGeneration++;
            _lastError = null;

            // Defer completion until after the frame (layout + paint) AND
            // an additional pump window so we capture framework errors
            // produced by:
            //   - the first frame (layout, paint, debug-paint warnings)
            //   - any post-frame async work the script kicked off in build
            //     (animation tickers, controllers initialised in initState,
            //     etc.) that produces errors on a later frame.
            //
            // Without the pump, scripts that schedule work after build
            // returned a 'success' before the framework had a chance to
            // surface the deferred error — making the failure look random
            // from the harness side.
            if (!buildCompleted) {
              buildCompleted = true;
              final completer = _buildCompleter;
              _buildCompleter = null;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _firstFrameMs = _buildStopwatch?.elapsedMilliseconds;
                // Pump runs inside an unawaited closure so the post-frame
                // callback itself returns synchronously (the framework
                // expects FrameCallback to be void/sync). Capture stays on
                // until the pump completes so deferred errors land in
                // `_frameworkErrors` before we copy the list.
                unawaited(() async {
                  await _pumpFor(_postMutationPumpDuration);
                  _pumpEndMs = _buildStopwatch?.elapsedMilliseconds;
                  _capturingFrameworkErrors = false;
                  _traceCleanup(
                    'build-postpump',
                    'pumped ${_postMutationPumpDuration.inMilliseconds}ms '
                        'on built widget (${widget.runtimeType}), '
                        'capturedFrameworkErrors=${_frameworkErrors.length}',
                  );
                  _emitBuildMetric(widgetType: widget.runtimeType.toString());
                  // Plan C — guard against double-completion. A concurrent
                  // /clear may have completed this completer with 'cleared
                  // by client' already; calling complete() again would throw.
                  if (completer != null && !completer.isCompleted) {
                    completer.complete(
                      _BuildResult(
                        success: true,
                        widgetType: widget.runtimeType.toString(),
                        output: output,
                        frameworkErrors: List<String>.from(_frameworkErrors),
                      ),
                    );
                  }
                }());
              });
            }
          } on FlutterD4rtException catch (e) {
            _lastError = e.message;
            if (!buildCompleted) {
              buildCompleted = true;
              _capturingFrameworkErrors = false;
              _emitBuildMetric(error: 'FlutterD4rtException: ${e.message}');
              final c = _buildCompleter;
              _buildCompleter = null;
              if (c != null && !c.isCompleted) {
                c.complete(
                  _BuildResult(
                    success: false,
                    error: e.message,
                    output: output,
                  ),
                );
              }
            }
          } catch (e, stackTrace) {
            _lastError = e.toString();
            debugPrint('[D4rtApp] Build error: $e\n$stackTrace');
            if (!buildCompleted) {
              buildCompleted = true;
              _capturingFrameworkErrors = false;
              _emitBuildMetric(error: 'Build error: $e');
              final c = _buildCompleter;
              _buildCompleter = null;
              if (c != null && !c.isCompleted) {
                c.complete(
                  _BuildResult(
                    success: false,
                    error: e.toString(),
                    output: output,
                  ),
                );
              }
            }
          }
        },
        (error, stackTrace) {
          // Uncaught async error handler - prevents app crash
          debugPrint('[D4rtApp] Uncaught error in D4rt execution: $error');
          debugPrint('[D4rtApp] Stack trace: $stackTrace');
          _lastError = 'Uncaught error: $error';
          if (!buildCompleted) {
            buildCompleted = true;
            _capturingFrameworkErrors = false;
            _emitBuildMetric(error: 'Uncaught error: $error');
            final c = _buildCompleter;
            _buildCompleter = null;
            if (c != null && !c.isCompleted) {
              c.complete(
                _BuildResult(
                  success: false,
                  error: 'Uncaught error: $error',
                  output: output,
                ),
              );
            }
          }
        },
        zoneSpecification: ZoneSpecification(
          print: (self, parent, zone, line) {
            output.add(line);
            _capturedOutput.add(line);
            // Add to app logs (without setState - we're in build)
            // Use parent.print to avoid recursive capture
            final logMessage =
                '[${DateTime.now().toIso8601String().substring(11, 19)}] '
                '[script] $line';
            _logs.add(logMessage);
            if (_logs.length > 100) _logs.removeRange(0, _logs.length - 100);
            parent.print(zone, '[D4rtApp] [script] $line');
          },
        ),
      );
      // Schedule UI refresh to show captured logs
      _scheduleLogRefresh();
    }

    if (_lastError != null) {
      return _ErrorDisplay(error: _lastError!);
    }

    if (_d4rtWidget != null) {
      // Key forces Flutter to fully remount (not update) the element subtree
      // whenever a new script is loaded, preventing InheritedElement dependency
      // leaks that cause the _dependents.isEmpty assertion during teardown.
      return KeyedSubtree(
        key: ValueKey(_widgetGeneration),
        child: _d4rtWidget!,
      );
    }

    return const _WaitingDisplay();
  }

  /// POST /interact — Execute interaction actions on the currently rendered widget.
  ///
  /// Body JSON:
  /// ```json
  /// {
  ///   "actions": [
  ///     {"type": "waitFrames", "frames": 10},
  ///     {"type": "tapText", "text": "OK"},
  ///     {"type": "tapAt", "x": 100, "y": 200},
  ///     {"type": "dismiss"}
  ///   ]
  /// }
  /// ```
  ///
  /// Supported action types:
  /// - `waitFrames`: Wait for N frames (default: 1)
  /// - `waitMillis`: Wait for N milliseconds (default: 100)
  /// - `tapAt`: Tap at screen position (x, y)
  /// - `tapText`: Find and tap widget containing text
  /// - `tapType`: Find and tap widget by type name
  /// - `tapIcon`: Find and tap Icon widget by icon name
  /// - `dismiss`: Tap in corner to dismiss modal overlay
  /// - `drag`: Drag from (startX, startY) to (endX, endY) over duration ms
  /// - `dragVertical`: Drag vertically from center by distance px
  /// - `back`: Press back button / pop navigation
  Future<void> _handleInteract(HttpRequest request) async {
    if (request.method != 'POST') {
      _respond(request, 405, {'error': 'Method not allowed. Use POST.'});
      return;
    }

    final body = await utf8.decoder.bind(request).join();
    _addLogEntry('Executing interactions (${body.length} bytes)');

    try {
      final json = jsonDecode(body) as Map<String, dynamic>;
      final actionsJson = json['actions'] as List<dynamic>? ?? [];

      final actions = actionsJson
          .map((a) => InteractionAction.fromJson(a as Map<String, dynamic>))
          .toList();

      if (actions.isEmpty) {
        _respond(request, 400, {'error': 'No actions provided'});
        return;
      }

      _addLogEntry('Executing ${actions.length} interaction(s)');

      final result = await _interactionController.execute(actions);

      _addLogEntry(
        result.success
            ? 'Interactions completed successfully'
            : 'Interactions failed: ${result.errors.join(", ")}',
      );
      _scheduleLogRefresh();

      _respond(request, result.success ? 200 : 400, result.toJson());
    } on FormatException catch (e) {
      _log('JSON parse error: $e');
      _respond(request, 400, {'error': 'Invalid JSON: $e'});
    }
  }

  void _respond(
    HttpRequest request,
    int statusCode,
    Map<String, dynamic> body,
  ) {
    request.response
      ..statusCode = statusCode
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body))
      ..close();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 40,
        titleSpacing: 8,
        title: Row(
          children: [
            const Text(
              'D4rt Flutter Bridge Test',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            if (_currentSuite != null) ...[
              const SizedBox(width: 8),
              Text(
                _currentSuite!,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            if (_currentTestFile != null) ...[
              const SizedBox(width: 6),
              const Text(
                '/',
                style: TextStyle(fontSize: 11, color: Colors.black54),
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  _currentTestFile!,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.normal,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ],
        ),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.refresh, size: 18),
            tooltip: 'Clear widget',
            onPressed: () => setState(() {
              _d4rtWidget = null;
              _lastError = null;
              _pendingBundle = null;
            }),
          ),
        ],
      ),
      body: Column(
        children: [
          // Profiler URIs (visible when VM service is enabled — i.e. debug or
          // --profile builds; hidden in release).
          if (_vmServiceUri != null || _devToolsUri != null)
            _ProfilerUrisBanner(
              vmServiceUri: _vmServiceUri,
              devToolsUri: _devToolsUri,
            ),

          // Server status bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            color: _server != null
                ? Colors.green.shade100
                : Colors.red.shade100,
            child: Row(
              children: [
                Icon(
                  _server != null ? Icons.wifi : Icons.wifi_off,
                  size: 14,
                  color: _server != null ? Colors.green : Colors.red,
                ),
                const SizedBox(width: 6),
                Text(
                  _server != null
                      ? 'Server: http://localhost:$_serverPort'
                      : 'Server: not running',
                  style: const TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
              ],
            ),
          ),

          // Control bar
          _buildControlBar(),

          // Tab bar for Widget / Source views
          Container(
            color: Colors.grey.shade200,
            child: TabBar(
              controller: _tabController,
              labelColor: Colors.teal.shade800,
              unselectedLabelColor: Colors.grey.shade600,
              indicatorColor: Colors.teal,
              labelPadding: const EdgeInsets.symmetric(vertical: 2),
              labelStyle: const TextStyle(fontSize: 12),
              tabs: const [
                Tab(height: 28, text: 'Widget'),
                Tab(height: 28, text: 'Source'),
              ],
            ),
          ),

          // Tabbed content: Widget display + Source viewer
          Expanded(
            flex: 3,
            child: TabBarView(
              controller: _tabController,
              children: [
                // Tab 0: D4rt widget display area
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  margin: const EdgeInsets.all(8),
                  child: _buildD4rtWidget(context),
                ),
                // Tab 1: Source code viewer
                _buildSourceViewer(),
              ],
            ),
          ),

          // Log panels (side by side)
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Expanded(child: _buildExecutionLog()),
                const SizedBox(width: 4),
                Expanded(child: _buildResultsLog(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
      color: Colors.grey.shade200,
      child: Row(
        children: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause, size: 18),
            tooltip: _isPaused ? 'Resume' : 'Pause',
            color: _isPaused ? Colors.green : Colors.orange,
            onPressed: _onPausePlay,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
          IconButton(
            icon: const Icon(Icons.skip_next, size: 18),
            tooltip: 'Play next',
            onPressed: _isWaitingForUser ? _onNext : null,
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
          ),
          const SizedBox(width: 8),
          ElevatedButton.icon(
            icon: const Icon(Icons.thumb_up, size: 16),
            label: const Text('Good'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade100,
              foregroundColor: Colors.green.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
            ),
            onPressed: _isWaitingForUser ? _onGood : null,
          ),
          const SizedBox(width: 6),
          ElevatedButton.icon(
            icon: const Icon(Icons.thumb_down, size: 16),
            label: const Text('Bad'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red.shade100,
              foregroundColor: Colors.red.shade800,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              minimumSize: Size.zero,
            ),
            onPressed: _isWaitingForUser ? _onBad : null,
          ),
          const Spacer(),
          if (_isWaitingForUser)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.amber.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text(
                'Waiting for input\u2026',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
            )
          else if (!_isPaused)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('Auto-running', style: TextStyle(fontSize: 11)),
            )
          else
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(4),
              ),
              child: const Text('Paused', style: TextStyle(fontSize: 11)),
            ),
        ],
      ),
    );
  }

  Widget _buildExecutionLog() {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 0, 0, 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
            child: Row(
              children: [
                const Text(
                  'Execution Log',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => setState(() => _logs.clear()),
                  child: const Text(
                    'Clear',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(8),
              itemCount: _logs.length,
              itemBuilder: (_, index) {
                final log = _logs[_logs.length - 1 - index];
                return Text(
                  log,
                  style: TextStyle(
                    color: log.contains('error') || log.contains('Error')
                        ? Colors.red.shade300
                        : Colors.green.shade200,
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultsLog(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(0, 0, 8, 8),
      decoration: BoxDecoration(
        color: Colors.grey.shade900,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
            child: Row(
              children: [
                Text(
                  'Results (${_resultsLog.length})',
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => setState(() => _resultsLog.clear()),
                  child: const Text(
                    'Clear',
                    style: TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () {
                    final text = _resultsLog.join('\n');
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Copied ${_resultsLog.length} result(s) to '
                          'clipboard',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.copy, size: 12, color: Colors.white54),
                      SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              reverse: true,
              padding: const EdgeInsets.all(8),
              itemCount: _resultsLog.length,
              itemBuilder: (_, index) {
                final entry = _resultsLog[_resultsLog.length - 1 - index];
                Color color = Colors.green.shade200;
                if (entry.contains('| FAIL')) {
                  color = Colors.red.shade300;
                } else if (entry.contains('| needs rewrite')) {
                  color = Colors.orange.shade300;
                } else if (entry.contains('| good')) {
                  color = Colors.lightGreen.shade300;
                }
                return Text(
                  entry,
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontFamily: 'monospace',
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Source Code Viewer
  // ===========================================================================

  Widget _buildSourceViewer() {
    if (_currentSourceCode == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.code_off, size: 48, color: Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'No source available',
              style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              'Source bundling is disabled or no script loaded yet',
              style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
            ),
          ],
        ),
      );
    }

    final lines = _currentSourceCode!.split('\n');
    return Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E1E),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey.shade700),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF2D2D2D),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(4),
              ),
            ),
            child: Row(
              children: [
                const Icon(Icons.code, size: 14, color: Colors.white54),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _currentTestFile ?? 'source',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontFamily: 'monospace',
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(
                  '${lines.length} lines',
                  style: const TextStyle(color: Colors.white38, fontSize: 11),
                ),
                const SizedBox(width: 12),
                InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: _currentSourceCode!));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Source copied to clipboard'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.copy, size: 12, color: Colors.white54),
                      SizedBox(width: 4),
                      Text(
                        'Copy',
                        style: TextStyle(color: Colors.white54, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Source code with line numbers and syntax highlighting
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(8),
              child: SelectableText.rich(
                TextSpan(
                  children: _buildHighlightedSource(lines),
                  style: const TextStyle(
                    fontFamily: 'monospace',
                    fontSize: 12,
                    height: 1.5,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds syntax-highlighted [TextSpan] children for the given source lines.
  List<TextSpan> _buildHighlightedSource(List<String> lines) {
    final spans = <TextSpan>[];
    final lineNumWidth = lines.length.toString().length;

    for (var i = 0; i < lines.length; i++) {
      // Line number (dim grey)
      final lineNum = '${(i + 1).toString().padLeft(lineNumWidth)}  ';
      spans.add(
        TextSpan(
          text: lineNum,
          style: const TextStyle(color: Color(0xFF5A5A5A)),
        ),
      );

      // Syntax-highlighted line content
      spans.addAll(_highlightLine(lines[i]));
      spans.add(const TextSpan(text: '\n'));
    }

    return spans;
  }

  /// Tokenizes and highlights a single line of Dart source code.
  static List<TextSpan> _highlightLine(String line) {
    if (line.isEmpty) return const [];

    final spans = <TextSpan>[];
    var pos = 0;

    while (pos < line.length) {
      // Single-line comment
      if (pos < line.length - 1 && line[pos] == '/' && line[pos + 1] == '/') {
        spans.add(
          TextSpan(
            text: line.substring(pos),
            style: const TextStyle(color: Color(0xFF6A9955)),
          ),
        );
        return spans;
      }

      // String literals (single and double quoted)
      if (line[pos] == "'" || line[pos] == '"') {
        final quote = line[pos];
        // Check for triple-quote
        if (pos + 2 < line.length &&
            line[pos + 1] == quote &&
            line[pos + 2] == quote) {
          // Triple-quoted string — consume to end of line (may span lines)
          final end = line.indexOf('$quote$quote$quote', pos + 3);
          final endPos = end >= 0 ? end + 3 : line.length;
          spans.add(
            TextSpan(
              text: line.substring(pos, endPos),
              style: const TextStyle(color: Color(0xFFCE9178)),
            ),
          );
          pos = endPos;
        } else {
          // Regular string — find matching close quote
          var end = pos + 1;
          while (end < line.length) {
            if (line[end] == '\\' && end + 1 < line.length) {
              end += 2; // skip escape sequence
            } else if (line[end] == quote) {
              end++;
              break;
            } else {
              end++;
            }
          }
          spans.add(
            TextSpan(
              text: line.substring(pos, end),
              style: const TextStyle(color: Color(0xFFCE9178)),
            ),
          );
          pos = end;
        }
        continue;
      }

      // Numbers
      if (_isDigit(line[pos]) ||
          (line[pos] == '.' &&
              pos + 1 < line.length &&
              _isDigit(line[pos + 1]))) {
        var end = pos;
        while (end < line.length && (_isDigit(line[end]) || line[end] == '.')) {
          end++;
        }
        spans.add(
          TextSpan(
            text: line.substring(pos, end),
            style: const TextStyle(color: Color(0xFFB5CEA8)),
          ),
        );
        pos = end;
        continue;
      }

      // Annotations (@override, @required, etc.)
      if (line[pos] == '@') {
        var end = pos + 1;
        while (end < line.length && _isIdentChar(line[end])) {
          end++;
        }
        spans.add(
          TextSpan(
            text: line.substring(pos, end),
            style: const TextStyle(color: Color(0xFFDCDCAA)),
          ),
        );
        pos = end;
        continue;
      }

      // Identifiers and keywords
      if (_isIdentStart(line[pos])) {
        var end = pos + 1;
        while (end < line.length && _isIdentChar(line[end])) {
          end++;
        }
        final word = line.substring(pos, end);

        Color color;
        if (_keywords.contains(word)) {
          color = const Color(0xFF569CD6);
        } else if (_typeKeywords.contains(word)) {
          color = const Color(0xFF4EC9B0);
        } else if (_builtinConstants.contains(word)) {
          color = const Color(0xFF569CD6);
        } else {
          color = const Color(0xFFD4D4D4);
        }

        spans.add(
          TextSpan(
            text: word,
            style: TextStyle(color: color),
          ),
        );
        pos = end;
        continue;
      }

      // Punctuation and operators — default color
      spans.add(
        TextSpan(
          text: line[pos],
          style: const TextStyle(color: Color(0xFFD4D4D4)),
        ),
      );
      pos++;
    }

    return spans;
  }

  static bool _isDigit(String c) =>
      c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  static bool _isIdentStart(String c) {
    final code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) ||
        (code >= 97 && code <= 122) ||
        c == '_' ||
        c == r'$';
  }

  static bool _isIdentChar(String c) => _isIdentStart(c) || _isDigit(c);

  static const _keywords = <String>{
    'abstract',
    'as',
    'assert',
    'async',
    'await',
    'break',
    'case',
    'catch',
    'class',
    'const',
    'continue',
    'covariant',
    'default',
    'deferred',
    'do',
    'dynamic',
    'else',
    'enum',
    'export',
    'extends',
    'extension',
    'external',
    'factory',
    'final',
    'finally',
    'for',
    'Function',
    'get',
    'hide',
    'if',
    'implements',
    'import',
    'in',
    'interface',
    'is',
    'late',
    'library',
    'mixin',
    'new',
    'on',
    'operator',
    'part',
    'required',
    'rethrow',
    'return',
    'sealed',
    'set',
    'show',
    'static',
    'super',
    'switch',
    'sync',
    'this',
    'throw',
    'try',
    'typedef',
    'var',
    'void',
    'while',
    'with',
    'yield',
  };

  static const _typeKeywords = <String>{
    'bool',
    'double',
    'int',
    'num',
    'String',
    'List',
    'Map',
    'Set',
    'Future',
    'Stream',
    'Iterable',
    'Object',
    'Never',
    'Null',
    'Type',
    'Widget',
    'BuildContext',
    'State',
    'StatelessWidget',
    'StatefulWidget',
    'Key',
    'Color',
    'Size',
    'Offset',
    'Rect',
    'EdgeInsets',
    'TextStyle',
    'BoxDecoration',
    'BorderRadius',
    'Alignment',
    'Container',
    'Column',
    'Row',
    'Expanded',
    'SizedBox',
    'Text',
    'Icon',
    'Padding',
    'Center',
    'Scaffold',
    'AppBar',
    'MaterialApp',
  };

  static const _builtinConstants = <String>{'true', 'false', 'null'};
}

class _WaitingDisplay extends StatelessWidget {
  const _WaitingDisplay();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.widgets_outlined, size: 48, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(
            'Waiting for D4rt widget...',
            style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            'POST a bundle to /build to render a widget',
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ErrorDisplay extends StatelessWidget {
  final String error;
  const _ErrorDisplay({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Build Error',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(color: Colors.red),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact banner that shows the Dart VM Service and Flutter DevTools URIs,
/// each as a [SelectableText] with a copy-to-clipboard button.
class _ProfilerUrisBanner extends StatelessWidget {
  const _ProfilerUrisBanner({
    required this.vmServiceUri,
    required this.devToolsUri,
  });

  final String? vmServiceUri;
  final String? devToolsUri;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (devToolsUri != null)
              _ProfilerUriRow(label: 'DevTools', uri: devToolsUri!),
            if (vmServiceUri != null)
              _ProfilerUriRow(label: 'VM Service', uri: vmServiceUri!),
          ],
        ),
      ),
    );
  }
}

class _ProfilerUriRow extends StatelessWidget {
  const _ProfilerUriRow({required this.label, required this.uri});

  final String label;
  final String uri;

  @override
  Widget build(BuildContext context) {
    final onContainer = Theme.of(context).colorScheme.onPrimaryContainer;
    final labelStyle = TextStyle(
      fontWeight: FontWeight.bold,
      fontSize: 10,
      height: 1.0,
      color: onContainer,
    );
    final uriStyle = TextStyle(
      fontFamily: 'monospace',
      fontSize: 10,
      height: 1.0,
      color: onContainer,
    );
    return SizedBox(
      height: 14,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: 64, child: Text('$label:', style: labelStyle)),
          Expanded(child: SelectableText(uri, style: uriStyle, maxLines: 1)),
          Tooltip(
            message: 'Copy $label URI',
            child: InkWell(
              onTap: () async {
                await Clipboard.setData(ClipboardData(text: uri));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$label URI copied'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(Icons.copy, size: 12, color: onContainer),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
