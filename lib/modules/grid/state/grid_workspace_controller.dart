import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/grid_failure.dart';
import '../domain/grid_validators.dart';
import '../domain/usecases/clear_page_usecase.dart';
import '../domain/usecases/get_cell_usecase.dart';
import '../domain/usecases/set_cell_usecase.dart';
import '../providers.dart';
import '../data/cell_address.dart';
import 'page_values_controller.dart';
import 'grid_workspace_state.dart';

class GridWorkspaceController extends Notifier<GridWorkspaceState> {
  GetCellUseCase get _getCellUseCase => ref.read(getCellUseCaseProvider);
  SetCellUseCase get _setCellUseCase => ref.read(setCellUseCaseProvider);
  ClearPageUseCase get _clearPageUseCase => ref.read(clearPageUseCaseProvider);

  @override
  GridWorkspaceState build() {
    return GridWorkspaceState.initial;
  }

  void setPage(int pageIndex) {
    try {
      validatePageIndex(pageIndex);
      state = state.copyWith(
        pageIndex: pageIndex,
        activeCell: null,
        draftValue: null,
        isEditing: false,
        lastErrorMessage: null,
      );
      ref.read(currentPageValuesProvider.notifier).setPage(pageIndex);
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  void startEditing(CellAddress cell) {
    try {
      final value = _getCellUseCase(pageIndex: state.pageIndex, address: cell);
      state = state.copyWith(
        activeCell: cell,
        isEditing: true,
        draftValue: value,
        lastErrorMessage: null,
      );
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  void updateDraft(int? value) {
    try {
      validateCellValue(value);
      state = state.copyWith(draftValue: value, lastErrorMessage: null);
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  Future<void> commitEdit() async {
    final cell = state.activeCell;
    if (cell == null) {
      return;
    }

    try {
      _setCellUseCase(
        pageIndex: state.pageIndex,
        address: cell,
        value: state.draftValue,
      );
      state = state.copyWith(
        isEditing: false,
        activeCell: cell,
        lastErrorMessage: null,
        dataVersion: state.dataVersion + 1,
      );
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  void cancelEdit() {
    final cell = state.activeCell;
    if (cell == null) {
      state = state.copyWith(isEditing: false);
      return;
    }

    try {
      final value = _getCellUseCase(pageIndex: state.pageIndex, address: cell);
      state = state.copyWith(
        draftValue: value,
        isEditing: false,
        lastErrorMessage: null,
      );
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  Future<void> clearCurrentPage() async {
    try {
      _clearPageUseCase(state.pageIndex);
      state = state.copyWith(
        activeCell: null,
        draftValue: null,
        isEditing: false,
        lastErrorMessage: null,
        dataVersion: state.dataVersion + 1,
      );
      ref.read(currentPageValuesProvider.notifier).setPage(state.pageIndex);
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  void clearError() {
    state = state.copyWith(lastErrorMessage: null);
  }
}
