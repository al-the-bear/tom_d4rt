// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: SliverMultiBoxAdaptorParentData, KeepAliveParentDataMixin,
// ListWheelParentData, TextParentData (rendering).
//
// The parent data a list, a list wheel and a paragraph give their children.
// Their owners (RenderSliverList, RenderListWheelViewport, RenderParagraph)
// write them during layout, which a script cannot drive detached, so the
// script builds the parent data itself, sets what a parent would set and reads
// back what the classes compute (keptAlive, toString, the mixin relation), then
// returns a ListView with a KeepAlive child, a list wheel and a paragraph with
// a WidgetSpan, which use them.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

dynamic build(BuildContext context) {
  print('=== SliverMultiBoxAdaptorParentData ===');
  final sliverData = SliverMultiBoxAdaptorParentData()
    ..index = 3
    ..layoutOffset = 120
    ..keepAlive = true;
  print('index: ${sliverData.index}');
  print('layoutOffset: ${sliverData.layoutOffset}');
  print('keptAlive: ${sliverData.keptAlive}');
  print('describes index: ${sliverData.toString().contains('index=3')}');

  print('=== KeepAliveParentDataMixin ===');
  print(
    'is KeepAliveParentDataMixin: '
    '${sliverData is KeepAliveParentDataMixin}',
  );
  final KeepAliveParentDataMixin mixin = sliverData;
  print('keepAlive through the mixin: ${mixin.keepAlive}');
  print(
    'plain BoxParentData is mixin: '
    '${BoxParentData() is KeepAliveParentDataMixin}',
  );

  print('=== ListWheelParentData ===');
  final wheelData = ListWheelParentData()
    ..index = 2
    ..offset = const Offset(0, 80);
  print('wheel index: ${wheelData.index}');
  print('wheel offset: ${wheelData.offset}');
  print('wheel is BoxParentData: ${wheelData is BoxParentData}');

  print('=== TextParentData ===');
  const placeholder = WidgetSpan(child: SizedBox(width: 10, height: 10));
  final textData = TextParentData()..span = placeholder;
  print('text offset before layout: ${textData.offset}');
  print('text span kept: ${identical(textData.span, placeholder)}');
  print('text describes: ${textData.toString().endsWith('not laid out')}');

  return SizedBox(
    height: 200,
    child: Column(
      children: [
        Expanded(
          // KeepAlive must be the sliver's direct child: no wrappers added.
          child: ListView(
            addAutomaticKeepAlives: false,
            addRepaintBoundaries: false,
            addSemanticIndexes: false,
            children: const [
              KeepAlive(keepAlive: true, child: Text('kept')),
              Text('plain'),
            ],
          ),
        ),
        SizedBox(
          height: 60,
          child: ListWheelScrollView(
            itemExtent: 20,
            children: const [Text('w0'), Text('w1'), Text('w2')],
          ),
        ),
        const Text.rich(
          TextSpan(
            text: 'icon ',
            children: [WidgetSpan(child: SizedBox(width: 10, height: 10))],
          ),
        ),
      ],
    ),
  );
}
