import 'dart:ui';

import 'package:data_grid/data_grid.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DataGridTheme', () {
    testWidgets('resolves fallback theme from the current light theme', (
      WidgetTester tester,
    ) async {
      final ThemeData materialTheme = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      );
      late DataGridThemeData resolvedTheme;

      await tester.pumpWidget(
        MaterialApp(
          theme: materialTheme,
          home: Builder(
            builder: (BuildContext context) {
              resolvedTheme = DataGridTheme.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedTheme.brightness, Brightness.light);
      expect(resolvedTheme.surface, materialTheme.colorScheme.surface);
      expect(resolvedTheme.accent, materialTheme.colorScheme.primary);
      expect(resolvedTheme.headerHeight(DataGridDensity.compact), 24);
    });

    testWidgets('resolves fallback theme from the current dark theme', (
      WidgetTester tester,
    ) async {
      final ThemeData materialTheme = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      );
      late DataGridThemeData resolvedTheme;

      await tester.pumpWidget(
        MaterialApp(
          theme: materialTheme,
          home: Builder(
            builder: (BuildContext context) {
              resolvedTheme = DataGridTheme.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(resolvedTheme.brightness, Brightness.dark);
      expect(resolvedTheme.surface, materialTheme.colorScheme.surface);
      expect(resolvedTheme.accent, materialTheme.colorScheme.primary);
      expect(resolvedTheme.rowHeight(DataGridDensity.comfortable), 44);
    });

    testWidgets('applies custom theme extension colors and size tokens', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );
      final ThemeData materialTheme = ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0A84FF),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      );
      final DataGridThemeData gridTheme =
          DataGridThemeData.fallback(
            materialTheme,
            brightness: Brightness.light,
          ).copyWith(
            accent: const Color(0xFFFF6A3D),
            standardHeaderHeight: 72,
            standardRowHeight: 66,
            loadingBarHeight: 10,
          );

      await tester.pumpWidget(
        MaterialApp(
          theme: materialTheme.copyWith(
            extensions: <ThemeExtension<dynamic>>[gridTheme],
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _columns,
              rows: _rows,
              rowKey: (_Row row) => row.id,
              controller: controller,
              density: DataGridDensity.standard,
              loading: true,
              selectionConfig: const DataGridSelectionConfig<_Row>(
                enableCheckboxSelection: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        tester.getSize(find.byKey(const Key('table-header-name'))).height,
        closeTo(72, 1),
      );
      expect(
        tester.getSize(find.byKey(const Key('table-cell-1-name'))).height,
        closeTo(66, 1),
      );

      final CupertinoCheckbox headerCheckbox = tester.widget<CupertinoCheckbox>(
        find.byKey(const Key('table-checkbox-header')),
      );
      expect(headerCheckbox.activeColor, const Color(0xFFFF6A3D));
      expect(
        tester.getSize(find.byKey(const Key('table-loading-bar'))).height,
        10,
      );
    });

    testWidgets('keeps checkbox rows aligned during iOS bounce overscroll', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 50),
      );
      final List<_Row> rows = List<_Row>.generate(
        30,
        (int index) =>
            _Row(id: index + 1, name: 'Row ${index + 1}', score: index),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            platform: TargetPlatform.iOS,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _columns,
              rows: rows,
              rowKey: (_Row row) => row.id,
              controller: controller,
              height: 220,
              selectionConfig: const DataGridSelectionConfig<_Row>(
                enableCheckboxSelection: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder scrollable = find
          .descendant(
            of: find.byType(DataGrid<_Row>),
            matching: find.byType(Scrollable),
          )
          .first;

      final TestGesture gesture = await tester.startGesture(
        tester.getCenter(scrollable),
      );
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();

      final double checkboxTop = tester
          .getTopLeft(find.byKey(const Key('table-checkbox-1')))
          .dy;
      final double cellTop = tester
          .getTopLeft(find.byKey(const Key('table-cell-1-name')))
          .dy;

      expect((checkboxTop - cellTop).abs(), lessThan(0.1));

      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('keeps column settings accessible when footer is hidden', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _columns,
              rows: _rows,
              rowKey: (_Row row) => row.id,
              controller: controller,
              showFooter: false,
              selectionConfig: const DataGridSelectionConfig<_Row>(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('table-column-settings')), findsOneWidget);
      expect(find.byKey(const Key('table-page-indicator')), findsNothing);
    });

    testWidgets('keeps floating column settings above the summary row', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: SizedBox(
              height: 260,
              child: DataGrid<_Row>(
                columns: _columns,
                rows: _rows,
                rowKey: (_Row row) => row.id,
                controller: controller,
                showFooter: false,
                summaryValues: const <String, Object?>{'name': 'Total rows'},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final Finder settingsFinder = find.byKey(
        const Key('table-column-settings'),
      );
      final Finder summaryFinder = find.text('Total rows');

      expect(settingsFinder, findsOneWidget);
      expect(summaryFinder, findsOneWidget);

      final double settingsBottom = tester.getBottomLeft(settingsFinder).dy;
      final double summaryTop = tester.getTopLeft(summaryFinder).dy;

      expect(settingsBottom, lessThanOrEqualTo(summaryTop));
    });

    testWidgets('calls onEndReached once when scrolled near the bottom', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 60),
      );
      int endReachedCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: SizedBox(
              height: 260,
              child: DataGrid<_Row>(
                columns: _columns,
                rows: _manyRows(60),
                rowKey: (_Row row) => row.id,
                controller: controller,
                showFooter: false,
                endReachedThreshold: 120,
                onEndReached: () {
                  endReachedCount += 1;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
      await tester.pumpAndSettle();
      await tester.drag(find.byType(Scrollable).last, const Offset(0, -2000));
      await tester.pumpAndSettle();

      expect(endReachedCount, 1);
      expect(find.byKey(const Key('table-page-indicator')), findsNothing);
    });

    testWidgets('shows an empty state in the body when rows are empty', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _columns,
              rows: const <_Row>[],
              rowKey: (_Row row) => row.id,
              controller: controller,
              emptyMessage: 'Maʼlumot topilmadi',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('table-empty-state')), findsOneWidget);
      expect(find.text('Maʼlumot topilmadi'), findsOneWidget);
      expect(find.byKey(const Key('table-empty-retry')), findsNothing);
      expect(find.byKey(const Key('table-cell-1-name')), findsNothing);
    });

    testWidgets('hides the empty state while loading empty rows', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _columns,
              rows: const <_Row>[],
              rowKey: (_Row row) => row.id,
              controller: controller,
              loading: true,
              emptyMessage: 'Maʼlumot topilmadi',
              retryLabel: 'Qayta urinish',
              onRetry: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.byKey(const Key('table-loading-bar')), findsOneWidget);
      expect(find.byKey(const Key('table-empty-state')), findsNothing);
      expect(find.text('Maʼlumot topilmadi'), findsNothing);
      expect(find.byKey(const Key('table-empty-retry')), findsNothing);
    });

    testWidgets('shows retry action in the empty state when callback is set', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );
      int retryCount = 0;

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _columns,
              rows: const <_Row>[],
              rowKey: (_Row row) => row.id,
              controller: controller,
              emptyMessage: 'Maʼlumot topilmadi',
              retryLabel: 'Qayta urinish',
              onRetry: () {
                retryCount += 1;
              },
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('table-empty-retry')), findsOneWidget);
      expect(find.text('Qayta urinish'), findsOneWidget);

      await tester.tap(find.byKey(const Key('table-empty-retry')));
      await tester.pump();

      expect(retryCount, 1);
    });

    testWidgets('keeps empty body centered while header scrolls horizontally', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF0A84FF),
            ),
            useMaterial3: true,
          ),
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 240,
                height: 220,
                child: DataGrid<_Row>(
                  columns: _wideColumns,
                  rows: const <_Row>[],
                  rowKey: (_Row row) => row.id,
                  controller: controller,
                  emptyMessage: 'Maʼlumot topilmadi',
                  retryLabel: 'Qayta urinish',
                  onRetry: () {},
                  showFooter: false,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final double emptyCenterBefore = tester
          .getCenter(find.byKey(const Key('table-empty-state')))
          .dx;

      await tester.drag(
        find.byKey(const Key('table-header-name')),
        const Offset(-180, 0),
      );
      await tester.pumpAndSettle();

      final double emptyCenterAfter = tester
          .getCenter(find.byKey(const Key('table-empty-state')))
          .dx;
      expect(emptyCenterAfter, closeTo(emptyCenterBefore, 0.1));
    });

    testWidgets('row hover and selection override custom cell backgrounds', (
      WidgetTester tester,
    ) async {
      final DataGridController<_Row> controller = DataGridController<_Row>(
        options: const DataGridOptions(pageSize: 10),
      );
      final DataGridThemeData gridTheme =
          DataGridThemeData.fallback(
            ThemeData.light(),
            brightness: Brightness.light,
          ).copyWith(
            row: const Color(0xFFFFFFFF),
            rowAlt: const Color(0xFFF8FAFC),
            hoverRow: const Color(0xFFE0F2FE),
            selectedRow: const Color(0xFFDBEAFE),
          );

      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light().copyWith(
            extensions: <ThemeExtension<dynamic>>[gridTheme],
          ),
          home: Scaffold(
            body: DataGrid<_Row>(
              columns: _styledColumns,
              rows: _rows,
              rowKey: (_Row row) => row.id,
              controller: controller,
              showFooter: false,
              selectionConfig: const DataGridSelectionConfig<_Row>(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        _cellColor(tester, const Key('table-cell-2-name')),
        const Color(0xFFFFE8EC),
      );

      final TestGesture hoverGesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await hoverGesture.addPointer();
      await hoverGesture.moveTo(
        tester.getCenter(find.byKey(const Key('table-cell-2-score'))),
      );
      await tester.pump();

      expect(
        _cellColor(tester, const Key('table-cell-2-name')),
        const Color(0xFFE0F2FE),
      );

      await tester.tap(find.byKey(const Key('table-cell-2-score')));
      await tester.pump();

      expect(
        _cellColor(tester, const Key('table-cell-2-name')),
        const Color(0xFFDBEAFE),
      );
    });
  });
}

const List<DataGridColumn<_Row>> _columns = <DataGridColumn<_Row>>[
  DataGridColumn<_Row>(
    id: 'name',
    label: 'Name',
    width: 160,
    cellBuilder: _buildNameCell,
  ),
  DataGridColumn<_Row>(
    id: 'score',
    label: 'Score',
    width: 100,
    alignment: Alignment.centerRight,
    cellBuilder: _buildScoreCell,
  ),
];

const List<DataGridColumn<_Row>> _wideColumns = <DataGridColumn<_Row>>[
  DataGridColumn<_Row>(
    id: 'name',
    label: 'Name',
    width: 220,
    cellBuilder: _buildNameCell,
  ),
  DataGridColumn<_Row>(
    id: 'score',
    label: 'Score',
    width: 180,
    alignment: Alignment.centerRight,
    cellBuilder: _buildScoreCell,
  ),
  DataGridColumn<_Row>(
    id: 'name2',
    label: 'Name 2',
    width: 220,
    cellBuilder: _buildNameCell,
  ),
];

const List<DataGridColumn<_Row>> _styledColumns = <DataGridColumn<_Row>>[
  DataGridColumn<_Row>(
    id: 'name',
    label: 'Name',
    width: 160,
    cellBackgroundColor: _buildNameCellBackground,
    cellBuilder: _buildNameCell,
  ),
  DataGridColumn<_Row>(
    id: 'score',
    label: 'Score',
    width: 100,
    alignment: Alignment.centerRight,
    cellBuilder: _buildScoreCell,
  ),
];

Widget _buildNameCell(BuildContext context, _Row row) => Text(row.name);

Widget _buildScoreCell(BuildContext context, _Row row) => Text('${row.score}');

Color? _buildNameCellBackground(BuildContext context, _Row row) {
  return row.id == 2 ? const Color(0xFFFFE8EC) : null;
}

Color? _cellColor(WidgetTester tester, Key key) {
  final Container container = tester.widget<Container>(find.byKey(key));
  final BoxDecoration? decoration = container.decoration as BoxDecoration?;
  return decoration?.color;
}

const List<_Row> _rows = <_Row>[
  _Row(id: 1, name: 'Alice', score: 12),
  _Row(id: 2, name: 'Bob', score: 7),
];

List<_Row> _manyRows(int count) {
  return List<_Row>.generate(
    count,
    (int index) => _Row(id: index, name: 'Row $index', score: index),
  );
}

class _Row {
  const _Row({required this.id, required this.name, required this.score});

  final int id;
  final String name;
  final int score;
}
