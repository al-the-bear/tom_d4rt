// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: RenderMetaData, RenderAnnotatedRegion (rendering).
//
// RenderMetaData carries an arbitrary value that a hit test can read back from
// the entry it hit; RenderAnnotatedRegion marks a region of the screen with a
// value (such as a SystemUiOverlayStyle) that the framework looks up by
// position. The script lays both out detached, hit-tests the metadata and
// reads its value from the hit entry, and mounts both through a script
// RenderObjectWidget.
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

RenderBox box() => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(const Size(40, 20)),
);

class RenderProbe extends SingleChildRenderObjectWidget {
  const RenderProbe({super.key, required this.make, super.child});

  final RenderProxyBox Function() make;

  @override
  RenderObject createRenderObject(BuildContext context) => make();
}

const _style = SystemUiOverlayStyle(statusBarColor: Color(0xFF336699));

dynamic build(BuildContext context) {
  print('=== RenderMetaData ===');
  final meta = RenderMetaData(
    metaData: 'row-7',
    behavior: HitTestBehavior.opaque,
    child: box(),
  );
  print('metaData: ${meta.metaData}');
  meta.layout(BoxConstraints.loose(const Size(200, 200)), parentUsesSize: true);
  final result = BoxHitTestResult();
  final hit = meta.hitTest(result, position: const Offset(10, 10));
  print('meta hit: $hit');
  final metaTargets = result.path
      .map((entry) => entry.target)
      .whereType<RenderMetaData>()
      .map((target) => target.metaData)
      .toList();
  print('metadata on the hit path: $metaTargets');
  print(
    'missed outside: '
    '${meta.hitTest(BoxHitTestResult(), position: const Offset(100, 100))}',
  );

  print('=== RenderAnnotatedRegion ===');
  final region = RenderAnnotatedRegion<SystemUiOverlayStyle>(
    value: _style,
    sized: true,
    child: box(),
  );
  print('region value is the style: ${identical(region.value, _style)}');
  print('region sized: ${region.sized}');
  print('region value statusBarColor: ${region.value.statusBarColor}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      RenderProbe(
        make: () => RenderMetaData(metaData: 'row-7'),
        child: const Text('metadata'),
      ),
      RenderProbe(
        make: () => RenderAnnotatedRegion<SystemUiOverlayStyle>(
          value: _style,
          sized: true,
        ),
        child: const Text('annotated region'),
      ),
    ],
  );
}
