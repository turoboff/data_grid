import 'package:data_grid/data_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('scrolls the focused row into view after rows are filtered', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(pageSize: 100),
    );
    final List<_Row> allRows = _rows(100);
    List<_Row> visibleRows = allRows;

    await tester.pumpWidget(
      _GridHarness(controller: controller, rows: visibleRows),
    );
    await tester.pumpAndSettle();

    controller.focusCell(rowKey: 80, columnId: 'name');
    controller.ensureFocusedCellVisible();
    await tester.pumpAndSettle();

    visibleRows = allRows.where((_Row row) => row.id >= 40).toList();
    await tester.pumpWidget(
      _GridHarness(controller: controller, rows: visibleRows),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('table-cell-80-name')), findsOneWidget);
  });

  testWidgets('scrolls to the top after the focused row is filtered out', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(pageSize: 100),
    );
    final List<_Row> allRows = _rows(100);
    List<_Row> visibleRows = allRows;

    await tester.pumpWidget(
      _GridHarness(controller: controller, rows: visibleRows),
    );
    await tester.pumpAndSettle();

    controller.focusCell(rowKey: 80, columnId: 'name');
    controller.ensureFocusedCellVisible();
    await tester.pumpAndSettle();

    visibleRows = allRows.where((_Row row) => row.id <= 30).toList();
    await tester.pumpWidget(
      _GridHarness(controller: controller, rows: visibleRows),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('table-cell-1-name')), findsOneWidget);
  });
}

class _GridHarness extends StatelessWidget {
  const _GridHarness({required this.controller, required this.rows});

  final DataGridController<_Row> controller;
  final List<_Row> rows;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 360,
            height: 220,
            child: DataGrid<_Row>(
              columns: _columns,
              rows: rows,
              rowKey: (_Row row) => row.id,
              controller: controller,
              showFooter: false,
            ),
          ),
        ),
      ),
    );
  }
}

const List<DataGridColumn<_Row>> _columns = <DataGridColumn<_Row>>[
  DataGridColumn<_Row>(
    id: 'name',
    label: 'Name',
    width: 180,
    cellBuilder: _buildNameCell,
  ),
];

Widget _buildNameCell(BuildContext context, _Row row) {
  return Text(row.name);
}

List<_Row> _rows(int count) {
  return List<_Row>.generate(
    count,
    (int index) => _Row(id: index + 1, name: 'Row ${index + 1}'),
  );
}

class _Row {
  const _Row({required this.id, required this.name});

  final int id;
  final String name;
}
