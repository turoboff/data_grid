import 'package:data_grid/data_grid.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class _Store extends DataGridPersistenceAdapter {
  final saved = <DataGridStoredState>[];
  @override
  Future<DataGridStoredState?> load(String storageKey) async => null;
  @override
  Future<void> reset(String storageKey) async => saved.clear();
  @override
  Future<void> save(String storageKey, DataGridStoredState state) async =>
      saved.add(state);
}

void main() {
  testWidgets('focus does not write preferences, sort and layout do', (
    tester,
  ) async {
    final controller = DataGridController<String>();
    final store = _Store();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataGrid<String>(
            controller: controller,
            columns: [
              DataGridColumn(
                id: 'name',
                label: 'Product',
                width: 240,
                sortValue: (row) => row,
                cellBuilder: (_, row) => Text(row),
              ),
            ],
            rowKey: (row) => row,
            rows: const ['Zinc', 'Aspirin'],
            persistenceAdapter: store,
            storageKey: 'stock',
            persistSort: true,
            showFooter: false,
            settingsHeaderColumnId: 'name',
            settingsLabels: DataGridSettingsLabels(
              title: 'Ustunlar',
              visibleCount: (n, total) => '$n / $total',
              hint: 'Tanlang',
              requiredColumn: 'Asosiy',
              reset: 'Tiklash',
              apply: 'Saqlash',
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    controller.focusCell(rowKey: 'Aspirin', columnId: 'name');
    await tester.pump();
    expect(store.saved, isEmpty);
    controller.toggleSort('name', multiSort: false);
    controller.resizeColumn('name', 40, 100, 400);
    await tester.pumpAndSettle();
    expect(store.saved, hasLength(2));
    expect(store.saved.first.columnWidths['name'], 240);
    expect(store.saved.last.columnWidths['name'], 280);
    expect(store.saved.last.sortSpecs.single.columnId, 'name');
    final settings = find.byKey(const Key('table-column-settings'));
    expect(
      tester
          .getRect(find.byKey(const Key('table-header-name')))
          .contains(tester.getCenter(settings)),
      isTrue,
    );
    await tester.tap(settings);
    await tester.pumpAndSettle();
    expect(find.text('Ustunlar'), findsOneWidget);
    await tester.tap(find.text('Saqlash'));
    await tester.pumpAndSettle();
    expect(store.saved, hasLength(3));
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });

  test('column preferences survive a rebuild until the default changes', () {
    final controller = DataGridController<String>();
    void configure(bool hidden) => controller.initializeColumns([
      DataGridColumn(
        id: 'name',
        label: 'Name',
        width: 150,
        hidden: hidden,
        cellBuilder: (_, row) => Text(row),
      ),
    ]);
    configure(true);
    expect(controller.hiddenColumnIds, contains('name'));
    controller.applyColumnSettings(
      hiddenColumnIds: [],
      orderedColumnIds: ['name'],
    );
    configure(true);
    expect(controller.hiddenColumnIds, isEmpty);
    configure(false);
    configure(true);
    expect(controller.hiddenColumnIds, contains('name'));
    controller.dispose();
  });

  testWidgets(
    'stock updates preserve a manual scroll and keyboard navigation',
    (tester) async {
      final controller = DataGridController<int>(
        options: const DataGridOptions(pageSize: 100),
      );
      Future<void> render(int stock) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: SizedBox(
                height: 240,
                child: DataGrid<int>(
                  controller: controller,
                  rows: List.generate(100, (index) => index),
                  rowKey: (row) => row,
                  columns: [
                    DataGridColumn(
                      id: 'name',
                      label: 'Name',
                      width: 220,
                      cellBuilder: (_, row) => Text('Item $row · $stock'),
                    ),
                  ],
                  showFooter: false,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
      }

      await render(4);
      controller.focusCell(rowKey: 0, columnId: 'name');
      await tester.drag(find.text('Item 1 · 4'), const Offset(0, -500));
      await tester.pumpAndSettle();
      expect(find.text('Item 0 · 4').hitTestable(), findsNothing);
      final before = controller.focusedRowKey! as int;
      await render(3);
      expect(find.text('Item 0 · 3').hitTestable(), findsNothing);
      controller.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(controller.focusedRowKey, before + 1);
      expect(find.text('Item ${before + 1} · 3').hitTestable(), findsOneWidget);
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
  );

  testWidgets('double tap activates once and remote search keeps its prefix', (
    tester,
  ) async {
    final controller = DataGridController<String>();
    final opened = <String>[];
    final queries = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DataGrid<String>(
            controller: controller,
            rows: const ['Aspirin', 'Ibuprofen'],
            rowKey: (row) => row,
            columns: [
              DataGridColumn(
                id: 'name',
                label: 'Product',
                width: 250,
                cellBuilder: (_, value) => Text(value),
                sortValue: (value) => value,
              ),
            ],
            navigationConfig: const DataGridNavigationConfig(autoFocus: true),
            onRowDoubleTap: opened.add,
            onTypeToGoMiss: (payload) {
              queries.add(payload.query);
              return false;
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ibuprofen'));
    await tester.pump(const Duration(milliseconds: 70));
    await tester.tap(find.text('Ibuprofen'));
    await tester.pump();
    expect(opened, ['Ibuprofen']);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyZ, character: 'z');
    await tester.sendKeyEvent(LogicalKeyboardKey.keyI, character: 'i');
    expect(queries, ['z', 'zi']);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
}
