import '../data/cell_address.dart';

class GridWorkspaceState {
  const GridWorkspaceState({
    required this.pageIndex,
    this.activeCell,
    this.draftValue,
    this.isEditing = false,
    this.lastErrorMessage,
    this.dataVersion = 0,
  });

  final int pageIndex;
  final CellAddress? activeCell;
  final int? draftValue;
  final bool isEditing;
  final String? lastErrorMessage;
  final int dataVersion;

  int get pageNumber => pageIndex + 1;

  static const _noChange = Object();

  GridWorkspaceState copyWith({
    int? pageIndex,
    CellAddress? activeCell,
    int? draftValue,
    bool? isEditing,
    Object? lastErrorMessage = _noChange,
    int? dataVersion,
  }) {
    final message =
        identical(lastErrorMessage, _noChange) ? this.lastErrorMessage : lastErrorMessage as String?;

    return GridWorkspaceState(
      pageIndex: pageIndex ?? this.pageIndex,
      activeCell: activeCell ?? this.activeCell,
      draftValue: draftValue ?? this.draftValue,
      isEditing: isEditing ?? this.isEditing,
      lastErrorMessage: message,
      dataVersion: dataVersion ?? this.dataVersion,
    );
  }

  static const GridWorkspaceState initial = GridWorkspaceState(pageIndex: 0);
}
