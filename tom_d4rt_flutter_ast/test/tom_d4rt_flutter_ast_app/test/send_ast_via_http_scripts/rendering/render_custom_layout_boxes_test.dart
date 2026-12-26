// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderCustomSingleChildLayoutBox,
// RenderCustomMultiChildLayoutBox (rendering).
//
// The render objects behind CustomSingleChildLayout and CustomMultiChildLayout
// hand sizing and positioning to a delegate. The script writes one delegate
// of each kind, lays both boxes out detached and reads the sizes and child
// offsets the delegates chose, then mounts them through script
// RenderObjectWidgets.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox fixed(double width, double height) => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(Size(width, height)),
);

class CenterIn100x60 extends SingleChildLayoutDelegate {
  @override
  Size getSize(BoxConstraints constraints) => const Size(100, 60);

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      constraints.loosen();

  @override
  Offset getPositionForChild(Size size, Size childSize) => Offset(
    (size.width - childSize.width) / 2,
    (size.height - childSize.height) / 2,
  );

  @override
  bool shouldRelayout(CenterIn100x60 oldDelegate) => false;
}

class TitleAboveBody extends MultiChildLayoutDelegate {
  @override
  void performLayout(Size size) {
    final title = layoutChild('title', BoxConstraints.loose(size));
    positionChild('title', Offset.zero);
    layoutChild('body', BoxConstraints.loose(size));
    positionChild('body', Offset(0, title.height + 4));
  }

  @override
  bool shouldRelayout(TitleAboveBody oldDelegate) => false;
}

class SingleProbe extends SingleChildRenderObjectWidget {
  const SingleProbe({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderCustomSingleChildLayoutBox(delegate: CenterIn100x60());
}

class MultiProbe extends MultiChildRenderObjectWidget {
  const MultiProbe({super.key, super.children});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderCustomMultiChildLayoutBox(delegate: TitleAboveBody());
}

Offset offsetOf(RenderBox child) => (child.parentData! as BoxParentData).offset;

dynamic build(BuildContext context) {
  print('=== RenderCustomSingleChildLayoutBox ===');
  final only = fixed(40, 20);
  final single = RenderCustomSingleChildLayoutBox(
    delegate: CenterIn100x60(),
    child: only,
  );
  single.layout(
    BoxConstraints.loose(const Size(300, 300)),
    parentUsesSize: true,
  );
  print('single size: ${single.size}');
  print('single child offset: ${offsetOf(only)}');
  print(
    'delegate is SingleChildLayoutDelegate: '
    '${single.delegate is SingleChildLayoutDelegate}',
  );

  print('=== RenderCustomMultiChildLayoutBox ===');
  final title = fixed(120, 24);
  final body = fixed(200, 80);
  final multi = RenderCustomMultiChildLayoutBox(
    delegate: TitleAboveBody(),
    children: [title, body],
  );
  (title.parentData! as MultiChildLayoutParentData).id = 'title';
  (body.parentData! as MultiChildLayoutParentData).id = 'body';
  multi.layout(
    BoxConstraints.tight(const Size(300, 200)),
    parentUsesSize: true,
  );
  print('multi size: ${multi.size}');
  print('title offset: ${offsetOf(title)}');
  print('body offset: ${offsetOf(body)}');
  print('child count: ${multi.childCount}');

  return SizedBox(
    width: 300,
    height: 200,
    child: Column(
      children: [
        const SingleProbe(child: SizedBox(width: 40, height: 20)),
        Expanded(
          child: MultiProbe(
            children: [
              LayoutId(id: 'title', child: const Text('Title')),
              LayoutId(id: 'body', child: const Text('Body')),
            ],
          ),
        ),
      ],
    ),
  );
}
