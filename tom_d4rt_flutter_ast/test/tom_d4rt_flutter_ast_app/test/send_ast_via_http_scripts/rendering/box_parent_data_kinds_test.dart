// ignore_for_file: avoid_print, unnecessary_type_check
// D4rt test script: ListBodyParentData, WrapParentData, TableCellParentData
// (rendering).
//
// Each multi-child render object gives its children its own parent data:
// RenderListBody a ListBodyParentData, RenderWrap a WrapParentData, RenderTable
// a TableCellParentData with the cell's column and row. The script lays each
// out detached and reads the offsets and cell coordinates the layout wrote,
// then returns the widgets that build the same render objects.
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

RenderBox fixed(double width, double height) => RenderConstrainedBox(
  additionalConstraints: BoxConstraints.tight(Size(width, height)),
);

dynamic build(BuildContext context) {
  print('=== ListBodyParentData ===');
  final first = fixed(40, 20);
  final second = fixed(40, 30);
  final list = RenderListBody(children: [first, second]);
  list.layout(const BoxConstraints(maxWidth: 100), parentUsesSize: true);
  final listData = second.parentData!;
  print('is ListBodyParentData: ${listData is ListBodyParentData}');
  print('second offset: ${(listData as ListBodyParentData).offset}');
  print(
    'next is second: ${identical((first.parentData! as ListBodyParentData).nextSibling, second)}',
  );

  print('=== WrapParentData ===');
  final a = fixed(60, 20);
  final b = fixed(60, 20);
  final c = fixed(60, 20);
  final wrap = RenderWrap(
    textDirection: TextDirection.ltr,
    spacing: 10,
    runSpacing: 5,
    children: [a, b, c],
  );
  wrap.layout(BoxConstraints.loose(const Size(150, 200)), parentUsesSize: true);
  print('is WrapParentData: ${c.parentData is WrapParentData}');
  print('wrap size: ${wrap.size}');
  print('b offset: ${(b.parentData! as WrapParentData).offset}');
  print('c offset: ${(c.parentData! as WrapParentData).offset}');

  print('=== TableCellParentData ===');
  final cells = [
    [fixed(30, 10), fixed(30, 10)],
    [fixed(30, 10), fixed(30, 25)],
  ];
  final table = RenderTable(
    textDirection: TextDirection.ltr,
    defaultColumnWidth: const FixedColumnWidth(50),
    children: cells,
  );
  table.layout(
    BoxConstraints.loose(const Size(300, 300)),
    parentUsesSize: true,
  );
  final cellData = cells[1][1].parentData! as TableCellParentData;
  print('cell x: ${cellData.x}, y: ${cellData.y}');
  print('cell offset: ${cellData.offset}');
  print('table size: ${table.size}');
  final standalone = TableCellParentData()
    ..verticalAlignment = TableCellVerticalAlignment.bottom;
  print('verticalAlignment: ${standalone.verticalAlignment}');

  return Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      ListBody(children: const [Text('one'), Text('two')]),
      Wrap(spacing: 4, children: const [Text('a'), Text('b')]),
      Table(
        children: const [
          TableRow(
            children: [
              TableCell(
                verticalAlignment: TableCellVerticalAlignment.bottom,
                child: Text('cell'),
              ),
              Text('cell 2'),
            ],
          ),
        ],
      ),
    ],
  );
}
