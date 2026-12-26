// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderAnimatedSize, RenderListWheelViewport (rendering).
//
// RenderAnimatedSize animates to its child's size and needs a TickerProvider;
// RenderListWheelViewport lays its children out on a wheel and needs a child
// manager that only a ListWheelScrollView provides. The script reads the
// wheel's defaults in build; the rest is checked where the objects exist: a
// script State with SingleTickerProviderStateMixin builds a RenderAnimatedSize,
// and a list wheel item finds its RenderListWheelViewport
// among its ancestors. Output printed
// there is not captured, so a wrong answer throws, which the run reports.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

class AnimatedSizeProbe extends StatefulWidget {
  const AnimatedSizeProbe({super.key});

  @override
  State<AnimatedSizeProbe> createState() => AnimatedSizeProbeState();
}

class AnimatedSizeProbeState extends State<AnimatedSizeProbe>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final render = RenderAnimatedSize(
      vsync: this,
      duration: const Duration(milliseconds: 200),
      alignment: Alignment.topLeft,
    );
    if (render.duration != const Duration(milliseconds: 200)) {
      throw StateError('animated size duration: ${render.duration}');
    }
    if (render.alignment != Alignment.topLeft) {
      throw StateError('animated size alignment: ${render.alignment}');
    }
    if (!identical(render.vsync, this)) {
      throw StateError('animated size vsync is not this state');
    }
    render.dispose();
    return const SizedBox(width: 40, height: 20);
  }
}

// findAncestorRenderObjectOfType<T>() loses T at the bridge boundary
// (interpreter_unfixable.md E3), so the ancestors are walked by hand.
RenderListWheelViewport? wheelAbove(BuildContext context) {
  RenderListWheelViewport? found;
  context.visitAncestorElements((element) {
    final render = element.renderObject;
    if (render is RenderListWheelViewport) {
      found = render;
      return false;
    }
    return true;
  });
  return found;
}

dynamic build(BuildContext context) {
  print('=== RenderListWheelViewport ===');
  print(
    'defaultDiameterRatio: ${RenderListWheelViewport.defaultDiameterRatio}',
  );
  print('defaultPerspective: ${RenderListWheelViewport.defaultPerspective}');
  print('=== RenderAnimatedSize ===');
  print('checked in AnimatedSizeProbeState.build');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      const AnimatedSizeProbe(),
      SizedBox(
        height: 120,
        child: ListWheelScrollView(
          itemExtent: 40,
          diameterRatio: 3.0,
          children: [
            for (var i = 0; i < 5; i++)
              Builder(
                builder: (inner) {
                  final viewport = wheelAbove(inner);
                  if (viewport == null) {
                    throw StateError(
                      'no RenderListWheelViewport above item $i',
                    );
                  }
                  if (viewport.itemExtent != 40 ||
                      viewport.diameterRatio != 3.0) {
                    throw StateError(
                      'wheel: ${viewport.itemExtent} '
                      '${viewport.diameterRatio}',
                    );
                  }
                  return Text('item $i');
                },
              ),
          ],
        ),
      ),
    ],
  );
}
