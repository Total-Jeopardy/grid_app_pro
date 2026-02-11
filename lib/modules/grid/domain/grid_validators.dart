import 'grid_failure.dart';
import '../data/grid_constants.dart';
import '../data/search_query.dart';

void validatePageIndex(int pageIndex) {
  if (pageIndex < 0 || pageIndex >= kGridPages) {
    throw InvalidPageIndex(pageIndex);
  }
}

void validateRowCol(int row, int col) {
  if (row < 0 || row >= kGridRows || col < 0 || col >= kGridCols) {
    throw InvalidCellAddress(row: row, col: col);
  }
}

void validateCellValue(int? value) {
  if (value != null && (value < 0 || value > 99)) {
    throw InvalidCellValue(value);
  }
}

void validateSearchQuery(SearchQuery query) {
  final slots = query.slots;
  if (slots.length != 6) {
    throw const InvalidSearchQuery('SearchQuery must have exactly 6 slots');
  }

  for (var i = 0; i < slots.length; i++) {
    final slot = slots[i];
    final value = slot.value;

    if (value != null && (value < 0 || value > 99)) {
      throw InvalidSearchQuery('Slot ${i + 1} value must be 0-99');
    }

    if (i == 5 && !slot.isSpecialSlot) {
      throw const InvalidSearchQuery('Slot 6 must be marked special');
    } else if (i < 5 && slot.isSpecialSlot) {
      throw InvalidSearchQuery('Only slot 6 can be marked special (slot ${i + 1})');
    }
  }
}
