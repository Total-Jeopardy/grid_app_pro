import 'grid_constants.dart';

class CellAddress implements Comparable<CellAddress> {
  const CellAddress({required this.row, required this.col})
      : assert(row >= 0 && row < kGridRows, 'row out of bounds'),
        assert(col >= 0 && col < kGridCols, 'col out of bounds');

  final int row;
  final int col;

  @override
  int compareTo(CellAddress other) {
    final rowCompare = row.compareTo(other.row);
    if (rowCompare != 0) {
      return rowCompare;
    }
    return col.compareTo(other.col);
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is CellAddress && row == other.row && col == other.col;
  }

  @override
  int get hashCode => Object.hash(row, col);
}
