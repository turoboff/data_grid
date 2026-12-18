import 'package:data_grid/data_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('type-to-go focuses the matching row across local pages', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(pageSize: 2),
    );

    await tester.pumpWidget(
      _GridHarness(
        controller: controller,
        rows: const <_Row>[
          _Row(id: 1, name: 'Alpha'),
          _Row(id: 2, name: 'Beta'),
          _Row(id: 3, name: 'Gamma'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyG, character: 'g');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyG);
    await tester.pumpAndSettle();

    expect(controller.options.page, 2);
    expect(controller.focusedRowKey, 3);
    expect(controller.focusedColumnId, 'name');
    expect(find.byKey(const ValueKey<String>('3-name-1')), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1201));

    expect(find.byKey(const ValueKey<String>('3-name-1')), findsNothing);
  });

  testWidgets('type-to-go searches every visible column', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(pageSize: 10),
    );

    await tester.pumpWidget(
      _GridHarness(
        controller: controller,
        rows: const <_Row>[
          _Row(id: 1, name: 'Alpha', region: 'North'),
          _Row(id: 2, name: 'Beta', region: 'South'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyS, character: 's');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyS);
    await tester.pumpAndSettle();

    expect(controller.focusedRowKey, 2);
    expect(controller.focusedColumnId, 'region');
    expect(find.byKey(const ValueKey<String>('2-region-1')), findsOneWidget);
  });

  testWidgets('type-to-go respects the current filtered row set', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(pageSize: 10),
    );

    await tester.pumpWidget(
      _GridHarness(
        controller: controller,
        rows: const <_Row>[
          _Row(id: 1, name: 'Alpha'),
          _Row(id: 3, name: 'Gamma'),
        ],
      ),
    );
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB, character: 'b');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyB);
    await tester.pumpAndSettle();

    expect(controller.focusedRowKey, isNot(2));
    expect(find.text('Beta'), findsNothing);
  });

  testWidgets('type-to-go retries after an external source loads more rows', (
    WidgetTester tester,
  ) async {
    final DataGridController<_Row> controller = DataGridController<_Row>(
      options: const DataGridOptions(pageSize: 10),
    );

    await tester.pumpWidget(_LoadMoreGridHarness(controller: controller));
    await tester.pumpAndSettle();

    await tester.sendKeyDownEvent(LogicalKeyboardKey.keyG, character: 'g');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.keyG);
    await tester.pumpAndSettle();

    expect(controller.focusedRowKey, 3);
    expect(find.byKey(const ValueKey<String>('3-name-1')), findsOneWidget);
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
            width: 320,
            height: 220,
            child: DataGrid<_Row>(
              columns: _columns,
              rows: rows,
              rowKey: (_Row row) => row.id,
              controller: controller,
              navigationConfig: const DataGridNavigationConfig(autoFocus: true),
              pageSizeOptions: const <int>[2, 10],
              showFooter: true,
            ),
          ),
        ),
      ),
    );
  }
}

class _LoadMoreGridHarness extends StatefulWidget {
  const _LoadMoreGridHarness({required this.controller});

  final DataGridController<_Row> controller;

  @override
  State<_LoadMoreGridHarness> createState() => _LoadMoreGridHarnessState();
}

class _LoadMoreGridHarnessState extends State<_LoadMoreGridHarness> {
  List<_Row> _rows = const <_Row>[
    _Row(id: 1, name: 'Alpha'),
    _Row(id: 2, name: 'Beta'),
  ];

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: 320,
          height: 220,
          child: DataGrid<_Row>(
            columns: _columns,
            rows: _rows,
            rowKey: (_Row row) => row.id,
            controller: widget.controller,
            navigationConfig: const DataGridNavigationConfig(autoFocus: true),
            showFooter: false,
            onTypeToGoMiss: (DataGridTypeToGoMiss<_Row> payload) async {
              setState(() {
                _rows = const <_Row>[
                  _Row(id: 1, name: 'Alpha'),
                  _Row(id: 2, name: 'Beta'),
                  _Row(id: 3, name: 'Gamma'),
                ];
              });
              await Future<void>.delayed(Duration.zero);
              return true;
            },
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
    sortValue: _rowName,
    cellBuilder: _buildNameCell,
  ),
  DataGridColumn<_Row>(
    id: 'region',
    label: 'Region',
    width: 120,
    sortValue: _rowRegion,
    cellBuilder: _buildRegionCell,
  ),
];

String _rowName(_Row row) => row.name;

String _rowRegion(_Row row) => row.region;

Widget _buildNameCell(BuildContext context, _Row row) {
  return Text(row.name);
}

Widget _buildRegionCell(BuildContext context, _Row row) {
  return Text(row.region);
}

class _Row {
  const _Row({required this.id, required this.name, this.region = ''});

  final int id;
  final String name;
  final String region;
}
