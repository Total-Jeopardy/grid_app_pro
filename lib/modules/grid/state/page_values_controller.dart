import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cell_address.dart';
import '../data/grid_constants.dart';
import '../domain/grid_repository.dart';
import '../providers.dart';

class CurrentPageValuesController extends Notifier<Map<int, int>> {
  CurrentPageValuesController() : _currentPageIndex = 0;

  int _currentPageIndex;

  GridRepository get _repo => ref.read(gridRepositoryProvider);

  @override
  Map<int, int> build() {
    return _snapshotForPage(_currentPageIndex);
  }

  void setPage(int pageIndex) {
    if (pageIndex == _currentPageIndex && state.isNotEmpty) {
      return;
    }
    _currentPageIndex = pageIndex;
    state = _snapshotForPage(pageIndex);
  }

  void setCell({
    required int row,
    required int col,
    required int? value,
  }) {
    final key = row * kGridCols + col;
    final updated = Map<int, int>.from(state);
    if (value == null) {
      updated.remove(key);
      if (kDebugMode) {
        debugPrint('Page values map removed key=$key (row=$row col=$col)');
      }
    } else {
      final int nonNullValue = value;
      updated[key] = nonNullValue;
      if (kDebugMode) {
        debugPrint('Page values map updated key=$key value=$nonNullValue');
      }
    }
    state = Map.unmodifiable(updated);

    if (kDebugMode) {
      debugPrint('GridRepository.setCell(page=$_currentPageIndex row=$row col=$col value=$value)');
    }
    _repo.setCell(
      pageIndex: _currentPageIndex,
      address: CellAddress(row: row, col: col),
      value: value,
    );
  }

  Map<int, int> _snapshotForPage(int pageIndex) {
    final page = _repo.getPage(pageIndex);
    final snapshot = <int, int>{};
    for (final entry in page.entriesSortedRowMajor()) {
      final key = entry.key.row * kGridCols + entry.key.col;
      snapshot[key] = entry.value;
    }
    if (kDebugMode) {
      debugPrint('Page $pageIndex snapshot loaded with ${snapshot.length} entries');
    }
    return Map.unmodifiable(snapshot);
  }
}

final currentPageValuesProvider =
    NotifierProvider<CurrentPageValuesController, Map<int, int>>(CurrentPageValuesController.new);
