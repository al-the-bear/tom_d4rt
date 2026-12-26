// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderBaseline, RenderIgnoreBaseline,
// RenderFractionalTranslation (rendering).
//
// RenderBaseline positions its child so the child's baseline sits at a given
// distance from the top; RenderIgnoreBaseline hides its child's baseline from
// its parent; RenderFractionalTranslation paints and hit-tests its child moved
// by a fraction of its size. Baselines need an attached render tree, so the
// two baseline classes are measured with dry layout (getDryLayout,
// getDryBaseline); the translation is laid out detached and hit-tested. The
// children have no text, so no font metrics are involved. Each is mounted
// through a script RenderObjectWidget.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox box() => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(const Size(40, 20)),
);

class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderObject Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

void layOut(RenderBox render) {
  render.layout(
    BoxConstraints.loose(const Size(200, 200)),
    parentUsesSize: true,
  );
}

dynamic build(BuildContext context) {
  print('=== RenderBaseline ===');
  const loose = BoxConstraints(maxWidth: 200, maxHeight: 200);
  final baseline = RenderBaseline(
    baseline: 30,
    baselineType: TextBaseline.alphabetic,
    child: box(),
  );
  print('baseline: ${baseline.baseline}, type: ${baseline.baselineType}');
  print('baseline dry size: ${baseline.getDryLayout(loose)}');
  print(
    'baseline dry baseline: '
    '${baseline.getDryBaseline(loose, TextBaseline.alphabetic)}',
  );

  print('=== RenderIgnoreBaseline ===');
  final ignore = RenderIgnoreBaseline(child: box());
  print('ignore dry size: ${ignore.getDryLayout(loose)}');
  print(
    'ignore dry baseline: '
    '${ignore.getDryBaseline(loose, TextBaseline.alphabetic)}',
  );

  print('=== RenderFractionalTranslation ===');
  final translation = RenderFractionalTranslation(
    translation: const Offset(0.5, 0.25),
    child: RenderPointerListener(
      behavior: HitTestBehavior.opaque,
      child: box(),
    ),
  );
  layOut(translation);
  print('translation: ${translation.translation}');
  print('translation size: ${translation.size}');
  print(
    'hit at (25, 8): '
    '${translation.hitTest(BoxHitTestResult(), position: const Offset(25, 8))}',
  );
  print(
    'hit at (5, 2): '
    '${translation.hitTest(BoxHitTestResult(), position: const Offset(5, 2))}',
  );

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () =>
            RenderBaseline(baseline: 30, baselineType: TextBaseline.alphabetic),
        child: const SizedBox(width: 40, height: 20),
      ),
      RenderProbe(
        make: () => RenderIgnoreBaseline(),
        child: const Text('no baseline'),
      ),
      RenderProbe(
        make: () =>
            RenderFractionalTranslation(translation: const Offset(0.5, 0.25)),
        child: const Text('translated'),
      ),
    ],
  );
}
