// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderingFlutterBinding, DebugOverflowIndicatorMixin
// (rendering).
//
// RenderingFlutterBinding is the binding a render-only app creates; in an app
// with widgets the WidgetsFlutterBinding is already in place, so
// RenderingFlutterBinding.ensureInitialized hands back that existing
// RendererBinding instead of creating a second one. RenderFlex and
// RenderConstraintsTransformBox mix in DebugOverflowIndicatorMixin, which
// paints the yellow-and-black overflow stripes in debug mode. The script reads
// both, and returns a Row, whose RenderFlex carries the mixin.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== RenderingFlutterBinding ===');
  final RendererBinding binding = RenderingFlutterBinding.ensureInitialized();
  print(
    'ensureInitialized gives the running binding: '
    '${identical(binding, RendererBinding.instance)}',
  );
  print(
    'running binding is a RenderingFlutterBinding: '
    '${binding is RenderingFlutterBinding}',
  );

  print('=== DebugOverflowIndicatorMixin ===');
  print(
    'RenderFlex has the mixin: '
    '${RenderFlex() is DebugOverflowIndicatorMixin}',
  );
  print(
    'RenderConstraintsTransformBox has the mixin: '
    '${RenderConstraintsTransformBox(alignment: Alignment.center, textDirection: TextDirection.ltr, constraintsTransform: ConstraintsTransformBox.unconstrained) is DebugOverflowIndicatorMixin}',
  );
  print(
    'RenderPadding has the mixin: '
    '${RenderPadding(padding: EdgeInsets.zero) is DebugOverflowIndicatorMixin}',
  );

  return const Row(mainAxisSize: MainAxisSize.min, children: [Text('row')]);
}
