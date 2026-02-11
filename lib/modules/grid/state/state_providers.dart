import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/cell_address.dart';
import '../data/grid_page_data.dart';
import 'grid_workspace_controller.dart';
import 'grid_workspace_state.dart';
import '../providers.dart';

final gridWorkspaceControllerProvider =
    NotifierProvider<GridWorkspaceController, GridWorkspaceState>(GridWorkspaceController.new);

final currentPageIndexProvider = Provider<int>((ref) {
  return ref.watch(
    gridWorkspaceControllerProvider.select((state) => state.pageIndex),
  );
});

final gridPageDataProvider = Provider<GridPageData>((ref) {
  final pageIndex = ref.watch(
    gridWorkspaceControllerProvider.select((state) => state.pageIndex),
  );
  ref.watch(
    gridWorkspaceControllerProvider.select((state) => state.dataVersion),
  );
  final getPageUseCase = ref.read(getPageUseCaseProvider);
  return getPageUseCase(pageIndex);
});

final selectedCellProvider = Provider<CellAddress?>((ref) {
  return ref.watch(
    gridWorkspaceControllerProvider.select((state) => state.activeCell),
  );
});
