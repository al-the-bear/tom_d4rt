// ghissues89/AST — drain and detached Futures (GitHub #31) in the
// analyzer-free tree.
//
// The mirror of `tom_d4rt/test/ghissues89_track_detached_future_test.dart`,
// which runs source; here the script is a hand-built bundle. An accepted
// entry counts as pending until its callable returns, or, when it returns a
// Future, until that Future settles. A Future the callable starts and
// discards (`work().ignore()`) is not counted: `drained` completes while it
// still runs. Its continuations run in the entry's Zone, so they keep the
// entry's capability standing until a revoke grace elapses. When drain must
// wait for detached work, the callable returns it, or a bridge registers it
// with `D4rtExecutionContext.track(future)`, which counts it as a pending
// task until it settles.

@TestOn('vm')
library;

import 'dart:async';

import 'package:test/test.dart';
import 'package:tom_d4rt_ast/runtime.dart';

const _entry = 'package:p/main.dart';
const _host = 'package:host/host.dart';

// ---------------------------------------------------------------------------
// AST builders
// ---------------------------------------------------------------------------

SSimpleIdentifier _id(String n) =>
    SSimpleIdentifier(offset: 0, length: n.length, name: n);

SSimpleStringLiteral _str(String v) =>
    SSimpleStringLiteral(offset: 0, length: v.length + 2, value: v);

SFormalParameterList _noParams() =>
    SFormalParameterList(offset: 0, length: 0, parameters: const []);

/// `<target>.<name>(<args>)`, or `<name>(<args>)` without a target.
SMethodInvocation _call(
  SExpression? target,
  String name, [
  List<SArgument> args = const [],
]) => SMethodInvocation(
  offset: 0,
  length: 0,
  target: target,
  operator: target == null ? null : '.',
  methodName: _id(name),
  argumentList: SArgumentList(offset: 0, length: 0, arguments: args),
);

SBlock _stmts(List<SStatement> statements) =>
    SBlock(offset: 0, length: 0, statements: statements);

/// `() => <body>`
SFunctionExpression _arrow(SExpression body) => SFunctionExpression(
  offset: 0,
  length: 0,
  parameters: _noParams(),
  body: SExpressionFunctionBody(offset: 0, length: 0, expression: body),
);

/// `() { <statements> }`
SFunctionExpression _block(List<SStatement> statements) => SFunctionExpression(
  offset: 0,
  length: 0,
  parameters: _noParams(),
  body: SBlockFunctionBody(offset: 0, length: 0, block: _stmts(statements)),
);

SAwaitExpression _await(SExpression e) =>
    SAwaitExpression(offset: 0, length: 0, expression: e);

SExpressionStatement _do(SExpression e) =>
    SExpressionStatement(offset: 0, length: 0, expression: e);

SReturnStatement _return(SExpression e) =>
    SReturnStatement(offset: 0, length: 0, expression: e);

SImportDirective _import(String uri) =>
    SImportDirective(offset: 0, length: 0, uri: _str(uri));

/// `<name>() <async> { <statements> }`
SFunctionDeclaration _function(
  String name,
  List<SStatement> statements, {
  bool isAsync = false,
}) => SFunctionDeclaration(
  offset: 0,
  length: 0,
  name: _id(name),
  functionExpression: SFunctionExpression(
    offset: 0,
    length: 0,
    parameters: _noParams(),
    body: SBlockFunctionBody(
      offset: 0,
      length: 0,
      isAsync: isAsync,
      block: _stmts(statements),
    ),
  ),
);

/// ```dart
/// work() async {
///   try { await gate(); return useCapability(); } finally { closed(); }
/// }
/// fail() async { await gate(); throw 'boom'; }
/// main() {
///   hold(() { work().ignore(); });
///   hold(() => work());
///   hold(() { track(work()).ignore(); });
///   hold(() { track(fail()); });
/// }
/// ```
final _bundle = AstBundle(
  entryPointUri: _entry,
  modules: {
    _entry: SCompilationUnit(
      offset: 0,
      length: 0,
      directives: [_import(_host), _import('dart:async')],
      declarations: [
        _function('work', isAsync: true, [
          STryStatement(
            offset: 0,
            length: 0,
            body: _stmts([
              _do(_await(_call(null, 'gate'))),
              _return(_call(null, 'useCapability')),
            ]),
            finallyBlock: _stmts([_do(_call(null, 'closed'))]),
          ),
        ]),
        _function('fail', isAsync: true, [
          _do(_await(_call(null, 'gate'))),
          _do(SThrowExpression(offset: 0, length: 0, expression: _str('boom'))),
        ]),
        _function('main', [
          _do(
            _call(null, 'hold', [
              _block([_do(_call(_call(null, 'work'), 'ignore'))]),
            ]),
          ),
          _do(_call(null, 'hold', [_arrow(_call(null, 'work'))])),
          _do(
            _call(null, 'hold', [
              _block([
                _do(
                  _call(
                    _call(null, 'track', [_call(null, 'work')]),
                    'ignore',
                  ),
                ),
              ]),
            ]),
          ),
          _do(
            _call(null, 'hold', [
              _block([
                _do(_call(null, 'track', [_call(null, 'fail')])),
              ]),
            ]),
          ),
        ]),
      ],
    ),
  },
);

// ---------------------------------------------------------------------------
// Host
// ---------------------------------------------------------------------------

/// The host side: the bridges the script calls and what they saw.
class _Host {
  final held = <({InterpreterVisitor visitor, Object? callback})>[];
  final gates = <Completer<Object?>>[];
  final log = <String>[];
  final errors = <Object>[];
  late D4rtExecutionContext context;
  late final D4rtRunner runner;

  _Host() {
    runner = D4rtRunner()
      ..registertopLevelFunction('hold', (v, a, n, t) {
        held.add((visitor: v, callback: a[0]));
        return null;
      }, _host)
      ..registertopLevelFunction('gate', (v, a, n, t) {
        final gate = Completer<Object?>();
        gates.add(gate);
        return gate.future;
      }, _host)
      ..registertopLevelFunction('useCapability', (v, a, n, t) {
        try {
          D4rtExecutionContext.of(v)!.checkCapabilityUse('cap');
        } on D4rtExecutionRevokedException {
          log.add('refused');
          rethrow;
        }
        log.add('used');
        return 'used';
      }, _host)
      ..registertopLevelFunction('closed', (v, a, n, t) {
        log.add('closed');
        return null;
      }, _host)
      ..registertopLevelFunction(
        'track',
        (v, a, n, t) => D4rtExecutionContext.of(
          v,
        )!.track(D4.unwrapInterpreterValue(a[0]) as Future),
        _host,
      );
  }

  /// Runs the bundle with [tracking]; the run's errors go to [errors].
  void run([D4rtTracking tracking = D4rtTracking.entriesOnly]) =>
      runner.executeBundle(
        _bundle,
        hooks: D4rtExecutionHooks(
          onStart: (c) => context = c,
          onError: (c, e, s) => errors.add(e),
          tracking: tracking,
        ),
      );

  /// Calls the [i]th held callback from native code.
  Object? call(int i) =>
      D4.callInterpreterCallback(held[i].visitor, held[i].callback, const []);

  void open(int i) => gates[i].complete();
}

/// Waits for the event loop to run timers and microtasks.
Future<void> _settle([int ms = 0]) =>
    Future<void>.delayed(Duration(milliseconds: ms));

const _grace = Duration(milliseconds: 60);

void main() {
  group('ghissues89/AST: drain and detached Futures', () {
    test('GH89A-01: a detached Future is not counted - drain completes '
        'while it waits, and during grace its capability use passes '
        '[2026-12-06]', () async {
      final host = _Host()..run();
      host.call(0);
      await _settle();
      expect(host.gates, hasLength(1));
      expect(host.context.pendingEntries, 0);
      expect(host.context.isDrained, isTrue);
      await host.context
          .revokeAndDrain('closing', _grace)
          .timeout(const Duration(milliseconds: 20));
      // The continuation runs in the entry's Zone: accepted before revocation.
      host.open(0);
      await _settle();
      expect(host.log, ['used', 'closed']);
    });

    test('GH89A-02: after the grace has elapsed the detached continuation\'s '
        'capability use is refused, and its finally still runs '
        '[2026-12-06]', () async {
      final host = _Host()..run();
      host.call(0);
      await _settle();
      host.context.revoke('closing', _grace);
      await _settle(_grace.inMilliseconds + 20);
      host.open(0);
      await _settle();
      expect(host.log, ['refused', 'closed']);
      // `.ignore()` took the error: nothing reached the run's onError.
      expect(host.errors, isEmpty);
    });

    test('GH89A-03: a returned Future is counted - drain waits until its '
        'finally ran [2026-12-06]', () async {
      final host = _Host()..run();
      final result = host.call(1) as Future;
      await _settle();
      expect(host.context.pendingEntries, 1);
      var drained = false;
      final drain = host.context
          .revokeAndDrain('closing', _grace)
          .then((_) => drained = true);
      await _settle(10);
      expect(drained, isFalse);
      host.open(0);
      expect(await result, 'used');
      await drain;
      expect(host.log, ['used', 'closed']);
    });

    test('GH89A-04: track(future) counts detached work as a pending task '
        'whatever the policy - drain waits for it, and neither '
        'cancelNotStarted nor the grace cancels it [2026-12-06]', () async {
      final host = _Host()..run(D4rtTracking.everythingCancelOnRevoke);
      host.call(2);
      await _settle();
      expect(host.context.pendingEntries, 0);
      expect(host.context.pendingTasks, 1);
      expect(host.context.isDrained, isFalse);
      var drained = false;
      final drain = host.context
          .revokeAndDrain('closing', _grace)
          .then((_) => drained = true);
      await _settle(_grace.inMilliseconds + 20);
      expect(drained, isFalse);
      expect(host.context.pendingTasks, 1);
      host.open(0);
      await drain;
      expect(host.log, ['refused', 'closed']);
      // Microtasks are tracked here too: the error passing on to what
      // track answered is scheduled after the drain, and runs in a moment.
      await _settle();
      expect(host.context.pendingTasks, 0);
      expect(host.errors, isEmpty);

      // The default policy counts no tasks; a tracked Future counts anyway.
      final plain = _Host()..run();
      plain.call(2);
      await _settle();
      expect(plain.context.pendingTasks, 1);
      plain.open(0);
      await plain.context.drained.timeout(const Duration(seconds: 1));
      expect(plain.log, ['used', 'closed']);
      expect(plain.context.isDrained, isTrue);
    });

    test('GH89A-05: track answers a Future that completes as the tracked one '
        'does - its type, its value, its error; an error nobody listens to '
        'is an uncaught error of the run [2026-12-06]', () async {
      final host = _Host()..run();
      final completer = Completer<int>();
      final tracked = host.context.track(completer.future);
      expect(tracked, isA<Future<int>>());
      expect(host.context.pendingTasks, 1);
      completer.complete(7);
      expect(await tracked, 7);
      expect(host.context.pendingTasks, 0);

      await expectLater(
        host.context.track(Future<int>.error('bad')),
        throwsA('bad'),
      );
      expect(host.context.pendingTasks, 0);

      // The script drops what track answered: the error reaches onError.
      host.call(3);
      await _settle();
      expect(host.context.pendingTasks, 1);
      host.open(0);
      await host.context.drained.timeout(const Duration(seconds: 1));
      await _settle();
      expect(host.errors, ['boom']);
    });

    test('GH89A-06: after the final drain track counts nothing and answers '
        'the Future itself [2026-12-06]', () async {
      final host = _Host()..run();
      await host.context.revokeAndDrain();
      final future = Future<int>.value(1);
      expect(host.context.track(future), same(future));
      expect(host.context.pendingTasks, 0);
      expect(host.context.isDrained, isTrue);
    });
  });
}
