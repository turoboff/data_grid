import 'package:flutter/material.dart';

/// Controls the ordering direction for a sorted column.
enum DataGridSortDirection { asc, desc }

/// Defines whether pagination is performed locally or by an external source.
enum DataGridPaginationMode { local, server }

/// Forces the grid to render with a specific brightness mode.
enum DataGridThemeMode { system, light, dark }

/// Adjusts the spacing used by headers and rows.
enum DataGridDensity { compact, standard, comfortable }

/// Describes where a column should be pinned in the grid.
enum DataGridColumnPin { none, left, right }

/// Selects the editor flavor used for inline editing.
enum DataGridEditType { text, number, date }

/// Controls when an inline edit should be committed.
enum DataGridSaveTrigger { enter, blur, both }

/// Selects whether the grid is read-only or allows inline editing.
enum DataGridMode { readonly, editable }

/// Resolves the comparable value used by the sorting engine.
typedef DataGridSortValue<T> = Comparable<dynamic>? Function(T row);

/// Builds the widget shown for a single display cell.
typedef DataGridCellBuilder<T> = Widget Function(BuildContext context, T row);

/// Computes a display cell background color for a column and row.
typedef DataGridCellBackgroundColor<T> =
    Color? Function(BuildContext context, T row);

/// Resolves the text shown in the inline editor for a row.
typedef DataGridCellTextValue<T> = String Function(T row);

/// Builds the text style used by an inline editor.
typedef DataGridCellTextStyle<T> =
    TextStyle? Function(BuildContext context, T row);

/// Computes a row background color based on interaction state.
typedef DataGridRowColorBuilder<T> =
    Color? Function(T row, int rowIndex, bool isSelected, bool isHovered);

/// Resolves the grouping key used to collect rows under expandable headers.
typedef DataGridGroupKey<T> = Object Function(T row);

/// Builds the user-facing label for a group header.
typedef DataGridGroupLabel<T> = String Function(Object groupKey, List<T> rows);

/// Resolves the comparable value used when ordering group headers.
typedef DataGridGroupSortValue<T> =
    Comparable<dynamic>? Function(Object groupKey, List<T> rows);

/// Resolves whether a group should be expanded the first time it is rendered.
typedef DataGridGroupExpanded<T> = bool Function(Object groupKey, List<T> rows);

/// Resolves whether a group is allowed to be collapsed.
typedef DataGridGroupPreventCollapse<T> =
    bool Function(Object groupKey, List<T> rows);

/// Configures expandable row grouping for a grid.
class DataGridGroupConfig<T> {
  /// Creates a grouping configuration.
  const DataGridGroupConfig({
    required this.groupKey,
    this.groupLabel,
    this.groupSortValue,
    this.initiallyExpanded,
    this.preventCollapse,
    this.rememberExpandedState = true,
  });

  /// Returns the logical group key for a row.
  final DataGridGroupKey<T> groupKey;

  /// Optional custom label for each group header.
  final DataGridGroupLabel<T>? groupLabel;

  /// Optional group sort value. Groups preserve row order when omitted.
  final DataGridGroupSortValue<T>? groupSortValue;

  /// Optional initial expanded-state resolver.
  final DataGridGroupExpanded<T>? initiallyExpanded;

  /// Optional resolver that keeps a group open when true.
  final DataGridGroupPreventCollapse<T>? preventCollapse;

  /// Keeps user expanded/collapsed choices while the widget stays mounted.
  final bool rememberExpandedState;
}
