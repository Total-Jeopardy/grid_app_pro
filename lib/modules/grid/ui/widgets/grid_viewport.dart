import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../../data/cell_address.dart';
import '../../data/grid_constants.dart';
import '../../data/search_result.dart';
import '../../state/grid_workspace_controller.dart';
import '../../state/page_values_controller.dart';
import '../../state/search_providers.dart';
import '../../state/state_providers.dart';
import '../grid_ui_styles.dart';
import 'grid_cell.dart';
import 'number_keypad_sheet.dart';

class GridViewport extends ConsumerStatefulWidget {
  const GridViewport({super.key});

  @override
  ConsumerState<GridViewport> createState() => _GridViewportState();
}

class _GridViewportState extends ConsumerState<GridViewport> {
  late final ScrollController _verticalController = ScrollController();
  late final ScrollController _horizontalController = ScrollController();
  late final ScrollController _rowHeaderController = ScrollController();
  late final ScrollController _columnHeaderController = ScrollController();
  late final DateTime _viewportCreatedAt = DateTime.now();
  bool _isEditorOpen = false;
  bool _firstFrameLogged = false;

  @override
  void initState() {
    super.initState();
    _verticalController.addListener(() {
      if (_rowHeaderController.hasClients) {
        _rowHeaderController.jumpTo(_verticalController.offset);
      }
    });
    _horizontalController.addListener(() {
      if (_columnHeaderController.hasClients) {
        _columnHeaderController.jumpTo(_horizontalController.offset);
      }
    });
  }

  @override
  void dispose() {
    _verticalController.dispose();
    _horizontalController.dispose();
    _rowHeaderController.dispose();
    _columnHeaderController.dispose();
    super.dispose();
  }

  Future<void> _scrollTo(CellAddress address) async {
    final targetVertical = address.row * GridUiStyles.cellHeight;
    final targetHorizontal = address.col * GridUiStyles.cellWidth;

    _verticalController.animateTo(
      targetVertical,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
    _horizontalController.animateTo(
      targetHorizontal,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _closeEditorIfOpen(BuildContext context) {
    if (!_isEditorOpen) return;
    if (Navigator.of(context, rootNavigator: true).canPop()) {
      Navigator.of(context, rootNavigator: true).pop();
    }
    _isEditorOpen = false;
  }

  void _openEditor(
    BuildContext context,
    GridWorkspaceController controller,
    int row,
    int column,
  ) {
    final currentContext = context;
    _closeEditorIfOpen(currentContext);
    _isEditorOpen = true;
    final valuesController = ref.read(currentPageValuesProvider.notifier);
    final valuesMap = ref.read(currentPageValuesProvider);
    final key = row * kGridCols + column;
    final initialValue = valuesMap[key];
    showNumberKeypadSheet(
      context: currentContext,
      sheetKey: UniqueKey(),
      initialValue: initialValue,
      onValueChanged: (value) {
        controller.updateDraft(value);
        valuesController.setCell(row: row, col: column, value: value);
      },
    ).whenComplete(() {
      _isEditorOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<SearchResult?>(
      selectedSearchResultProvider,
      (previous, next) {
        if (next != null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            _scrollTo(next.address);
          });
        }
      },
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _logFirstFrame();
    });

    final pageValues = ref.watch(currentPageValuesProvider);
    const rowCount = 100;
    const columnCount = 200;
    final highlightKeys = ref.watch(searchHighlightKeysProvider);
    final selectedResult = ref.watch(selectedSearchResultProvider);
    final workspaceController = ref.read(gridWorkspaceControllerProvider.notifier);
    ref.listen<int>(currentPageIndexProvider, (previous, next) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _verticalController.jumpTo(0);
        _horizontalController.jumpTo(0);
        _rowHeaderController.jumpTo(0);
        _columnHeaderController.jumpTo(0);
      });
    });

    return Column(
      children: [
        SizedBox(
          height: GridUiStyles.cellHeight,
          child: Row(
            children: [
              Container(
                width: GridUiStyles.rowHeaderWidth,
                color: GridUiStyles.headerBackground,
                alignment: Alignment.center,
                child: const Text('#'),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: _columnHeaderController,
                  physics: const NeverScrollableScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List<Widget>.generate(columnCount, (colIndex) {
                      final isSpecial = isSpecialColumn(colIndex);
                      return Container(
                        width: GridUiStyles.cellWidth,
                        height: GridUiStyles.cellHeight,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSpecial
                              ? GridUiStyles.headerSpecialColor
                              : GridUiStyles.headerBackground,
                          border: const Border.fromBorderSide(
                            BorderSide(color: GridUiStyles.cellBorderColor),
                          ),
                        ),
                        child: Text('${colIndex + 1}'),
                      );
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: Row(
            children: [
              SizedBox(
                width: GridUiStyles.rowHeaderWidth,
                child: SingleChildScrollView(
                  controller: _rowHeaderController,
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(
                    children: List<Widget>.generate(rowCount, (rowIndex) {
                      return Container(
                        width: GridUiStyles.rowHeaderWidth,
                        height: GridUiStyles.cellHeight,
                        alignment: Alignment.center,
                        decoration: const BoxDecoration(
                          color: GridUiStyles.headerBackground,
                          border: Border.fromBorderSide(
                            BorderSide(color: GridUiStyles.cellBorderColor),
                          ),
                        ),
                        child: Text('${rowIndex + 1}'),
                      );
                    }),
                  ),
                ),
              ),
              Expanded(
                child: RepaintBoundary(
                  child: TableView.builder(
                    rowCount: rowCount,
                    columnCount: columnCount,
                    rowBuilder: (_) => const TableSpan(
                      extent: FixedTableSpanExtent(GridUiStyles.cellHeight),
                    ),
                    columnBuilder: (_) => const TableSpan(
                      extent: FixedTableSpanExtent(GridUiStyles.cellWidth),
                    ),
                    cellBuilder: (context, vicinity) {
                      final row = vicinity.row;
                      final column = vicinity.column;
                    final key = cellKey(row, column);
                    final value = pageValues[key];
                    final isSpecial = isSpecialColumn(column);
                    final isHighlighted = highlightKeys.contains(key);
                    final isSelected = selectedResult != null &&
                        selectedResult.address.row == row &&
                        selectedResult.address.col == column;

                    final isSpecialHighlight = isHighlighted && isSpecial;
                    return TableViewCell(
                      child: GridCell(
                        row: row,
                        column: column,
                        value: value,
                        isSpecialColumn: isSpecial,
                        isHighlighted: isHighlighted,
                        isSelected: isSelected,
                        isSpecialHighlight: isSpecialHighlight,
                        onTap: () {
                          _handleCellTap(context, workspaceController, row, column);
                        },
                      ),
                    );
                  },
                    verticalDetails: ScrollableDetails.vertical(
                      controller: _verticalController,
                    ),
                    horizontalDetails: ScrollableDetails.horizontal(
                      controller: _horizontalController,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  void _logFirstFrame() {
    if (_firstFrameLogged) return;
    _firstFrameLogged = true;
    if (kDebugMode) {
      final elapsed = DateTime.now().difference(_viewportCreatedAt);
      debugPrint('Grid viewport first frame in ${elapsed.inMilliseconds}ms');
    }
  }

  void _handleCellTap(
    BuildContext context,
    GridWorkspaceController controller,
    int row,
    int column,
  ) {
    final address = CellAddress(row: row, col: column);
    controller.startEditing(address);
    _openEditor(context, controller, row, column);
  }
}
