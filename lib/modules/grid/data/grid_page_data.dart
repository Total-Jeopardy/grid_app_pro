import 'cell_address.dart';
import 'grid_constants.dart';

class GridPageData {
  GridPageData()
      : values = {},
        _valuesByKey = {};

  final Map<CellAddress, int> values;
  final Map<int, int> _valuesByKey;

  int? get(CellAddress address) =>
      _valuesByKey[_computeKey(address.row, address.col)];

  int? getByRowCol(int row, int col) => _valuesByKey[_computeKey(row, col)];

  void set(CellAddress address, int? value) {
    final key = _computeKey(address.row, address.col);
    if (value == null) {
      values.remove(address);
      _valuesByKey.remove(key);
      return;
    }
    values[address] = value;
    _valuesByKey[key] = value;
  }

  void clearAll() {
    values.clear();
    _valuesByKey.clear();
  }

  int get filledCount => values.length;

  Iterable<MapEntry<CellAddress, int>> entriesSortedRowMajor() {
    final entries = values.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return entries;
  }

  int _computeKey(int row, int col) => row * kGridCols + col;

  Map<int, int> get valuesByKey => Map.unmodifiable(_valuesByKey);
}
