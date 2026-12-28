// RUNNER BUCKET: guard — the guards profile (buildkit.yaml)
// gen138 - a script extends an abstract bridged widget base.
//
// `class ProgressLabel extends AnimatedWidget { ... super(listenable: p) }`
// failed with "Bridged superclass 'AnimatedWidget' does not have a constructor
// named ''" (GEN-138 in doc/interpreter_issues.md): the base is abstract, so
// the bridges carry no constructor, and no proxy let the framework run the
// script's build. Measured 2026-12-28 for the abstract widget bases: a script
// subclass of InheritedWidget, InheritedModel and ParentDataWidget worked
// (each has a registered proxy); AnimatedWidget, InheritedNotifier and
// ImplicitlyAnimatedWidget (with its AnimatedWidgetBaseState) failed. The
// three now have proxies in lib/src/d4rt_runtime_registrations.dart, built
// from the script's `super(...)` arguments, kept as the instance's receiver
// so the members it inherits (`listenable`, `notifier`, `duration`) answer
// before the widget reaches the framework.
//
// Each case pumps the script's widget and changes what drives it: the
// AnimatedWidget rebuilds on its listenable, the InheritedNotifier's
// dependents on its notifier, the ImplicitlyAnimatedWidget animates to a new
// target. The bases that already worked are held too. The same test runs in
// tom_d4rt_flutter against tom_d4rt.

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tom_ast_generator/tom_ast_generator.dart' show AstBundler;
import 'package:tom_d4rt_flutter_ast/tom_d4rt_flutter_ast.dart';

const _animatedWidget = r'''
import 'package:flutter/widgets.dart';

class ProgressLabel extends AnimatedWidget {
  const ProgressLabel({super.key, required Animation<double> progress})
    : super(listenable: progress);

  Animation<double> get progress => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) =>
      Text('progress ${(progress.value * 100).round()}%');
}

Object? main() {
  final controller = ProxyAnimation(const AlwaysStoppedAnimation<double>(0.25));
  final label = ProgressLabel(progress: controller);
  return [
    '${label is AnimatedWidget} ${identical(label.listenable, controller)} '
        '${label.progress.value}',
    KeyedSubtree(child: label),
    controller,
  ];
}
''';

const _inheritedNotifier = r'''
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class CounterScope extends InheritedNotifier<ValueNotifier<int>> {
  const CounterScope({
    super.key,
    required ValueNotifier<int> counter,
    required super.child,
  }) : super(notifier: counter);

  static int of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<CounterScope>()!
      .notifier!
      .value;
}

class Reader extends StatelessWidget {
  const Reader();

  @override
  Widget build(BuildContext context) => Text('count ${CounterScope.of(context)}');
}

Object? main() {
  final counter = ValueNotifier<int>(3);
  final scope = CounterScope(counter: counter, child: const Reader());
  return [
    '${scope is InheritedWidget} ${scope.notifier!.value}',
    KeyedSubtree(child: scope),
    counter,
  ];
}
''';

const _implicitlyAnimated = r'''
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class FadeTo extends ImplicitlyAnimatedWidget {
  const FadeTo({super.key, required this.target})
    : super(duration: const Duration(milliseconds: 100));

  final double target;

  @override
  AnimatedWidgetBaseState<FadeTo> createState() => _FadeToState();
}

class _FadeToState extends AnimatedWidgetBaseState<FadeTo> {
  Tween<double>? _opacity;

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _opacity =
        visitor(
              _opacity,
              widget.target,
              (dynamic value) => Tween<double>(begin: value as double),
            )
            as Tween<double>?;
  }

  @override
  Widget build(BuildContext context) =>
      Text('opacity ${_opacity!.evaluate(animation).toStringAsFixed(2)}');
}

Object? main() {
  final target = ValueNotifier<double>(0.5);
  final fade = FadeTo(target: 0.5);
  return [
    '${fade is ImplicitlyAnimatedWidget} ${fade.duration.inMilliseconds}',
    ValueListenableBuilder<double>(
      valueListenable: target,
      builder: (context, value, child) => FadeTo(target: value),
    ),
    target,
  ];
}
''';

const _inheritedModel = r'''
import 'package:flutter/widgets.dart';

class Model extends InheritedModel<String> {
  const Model({super.key, required this.a, required super.child});

  final int a;

  @override
  bool updateShouldNotify(Model old) => a != old.a;

  @override
  bool updateShouldNotifyDependent(Model old, Set<String> deps) => a != old.a;
}

class Reader extends StatelessWidget {
  const Reader();

  @override
  Widget build(BuildContext context) =>
      Text('a ${InheritedModel.inheritFrom<Model>(context, aspect: 'a')!.a}');
}

Object? main() {
  final model = Model(a: 7, child: const Reader());
  return ['${model is InheritedWidget} ${model.a}', KeyedSubtree(child: model)];
}
''';

const _parentDataWidget = r'''
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class Flex2 extends ParentDataWidget<FlexParentData> {
  const Flex2({super.key, required super.child});

  @override
  void applyParentData(RenderObject renderObject) {
    (renderObject.parentData as FlexParentData).flex = 2;
  }

  @override
  Type get debugTypicalAncestorWidgetClass => Flex;
}

Object? main() {
  final tag = Flex2(child: const SizedBox(width: 1, height: 1));
  return ['${tag is ParentDataWidget}', Row(children: [tag])];
}
''';

/// Runs [script]'s `main`: `[summary, widget, ...handles]`.
Future<List<Object?>> _run(WidgetTester tester, String script) async {
  final result = await tester.runAsync(() async {
    final d4rt = FlutterD4rt();
    final bundle = await AstBundler(
      bridgedLibraries: d4rt.interpreter.bridgedLibraryUris,
    ).createFromSource(script);
    return d4rt.executeAsync<Object?>(bundle);
  });
  return (result as List).cast<Object?>();
}

Future<void> _pump(WidgetTester tester, Object? widget) => tester.pumpWidget(
  Directionality(textDirection: TextDirection.ltr, child: widget! as Widget),
);

void main() {
  group('gen138: a script extends an abstract bridged widget base', () {
    testWidgets('G138-01: AnimatedWidget - super(listenable:), the inherited '
        'listenable, and a rebuild on each notification [2026-12-28]', (
      tester,
    ) async {
      final [summary, widget, controller] = await _run(tester, _animatedWidget);
      expect(summary, 'true true 0.25');
      await _pump(tester, widget);
      expect(find.text('progress 25%'), findsOneWidget);
      (controller! as ProxyAnimation).parent =
          const AlwaysStoppedAnimation<double>(0.75);
      await tester.pump();
      expect(find.text('progress 75%'), findsOneWidget);
    });

    testWidgets('G138-02: InheritedNotifier - its dependents rebuild when the '
        'notifier changes [2026-12-28]', (tester) async {
      final [summary, widget, counter] = await _run(tester, _inheritedNotifier);
      expect(summary, 'true 3');
      await _pump(tester, widget);
      expect(find.text('count 3'), findsOneWidget);
      (counter! as ValueNotifier<int>).value = 5;
      await tester.pump();
      expect(find.text('count 5'), findsOneWidget);
    });

    testWidgets('G138-03: ImplicitlyAnimatedWidget - the script state\'s '
        'tweens animate to a new target [2026-12-28]', (tester) async {
      final [summary, widget, target] = await _run(tester, _implicitlyAnimated);
      expect(summary, 'true 100');
      await _pump(tester, widget);
      expect(find.text('opacity 0.50'), findsOneWidget);
      (target! as ValueNotifier<double>).value = 1.0;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
      expect(find.text('opacity 0.75'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('opacity 1.00'), findsOneWidget);
    });

    testWidgets('G138-04: InheritedModel, a base that already worked '
        '[2026-12-28]', (tester) async {
      final [summary, widget] = await _run(tester, _inheritedModel);
      expect(summary, 'true 7');
      await _pump(tester, widget);
      expect(find.text('a 7'), findsOneWidget);
    });

    testWidgets('G138-05: ParentDataWidget, a base that already worked: its '
        'parent data reaches the render object [2026-12-28]', (tester) async {
      final [summary, widget] = await _run(tester, _parentDataWidget);
      expect(summary, 'true');
      await _pump(tester, widget);
      final box = tester.renderObject(find.byType(SizedBox));
      expect((box.parentData! as FlexParentData).flex, 2);
    });
  });
}
