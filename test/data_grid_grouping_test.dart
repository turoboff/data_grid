import 'package:data_grid/data_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class _Row {
  const _Row(this.id, this.group, this.name);

  final int id;
  final String group;
  final String name;
}

void main() {
  testWidgets('renders expandable grouped rows', (WidgetTester tester) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(
        pageSize: 20,
        paginationMode: DataGridPaginationMode.local,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataGrid<_Row>(
            columns: <DataGridColumn<_Row>>[
              DataGridColumn<_Row>(
                id: 'name',
                label: 'Name',
                width: 180,
                cellBuilder: (_, _Row row) => Text(row.name),
              ),
            ],
            rows: const <_Row>[
              _Row(1, 'Аналог', 'Aspirin'),
              _Row(2, 'Замена', 'Paracetamol'),
            ],
            rowKey: (_Row row) => row.id,
            controller: controller,
            height: 260,
            showFooter: false,
            groupConfig: DataGridGroupConfig<_Row>(
              groupKey: (_Row row) => row.group,
            ),
          ),
        ),
      ),
    );

    expect(find.text('Аналог'), findsOneWidget);
    expect(find.text('Aspirin'), findsOneWidget);

    await tester.tap(find.text('Аналог'));
    await tester.pumpAndSettle();

    expect(find.text('Аналог'), findsOneWidget);
    expect(find.text('Aspirin'), findsNothing);

    await tester.tap(find.text('Аналог'));
    await tester.pumpAndSettle();

    expect(find.text('Aspirin'), findsOneWidget);
  });

  testWidgets('keeps preventCollapse groups expanded', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(
        pageSize: 20,
        paginationMode: DataGridPaginationMode.local,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataGrid<_Row>(
            columns: <DataGridColumn<_Row>>[
              DataGridColumn<_Row>(
                id: 'name',
                label: 'Name',
                width: 180,
                cellBuilder: (_, _Row row) => Text(row.name),
              ),
            ],
            rows: const <_Row>[_Row(1, 'Замена', 'Ibuprofen')],
            rowKey: (_Row row) => row.id,
            controller: controller,
            height: 220,
            showFooter: false,
            groupConfig: DataGridGroupConfig<_Row>(
              groupKey: (_Row row) => row.group,
              preventCollapse: (Object groupKey, List<_Row> rows) => true,
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Замена'));
    await tester.pumpAndSettle();

    expect(find.text('Ibuprofen'), findsOneWidget);
  });
}
