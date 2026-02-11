abstract class GridFailure {
  const GridFailure(this.message);

  final String message;
}

class InvalidPageIndex extends GridFailure {
  const InvalidPageIndex(this.pageIndex)
      : super('Invalid page index: $pageIndex');

  final int pageIndex;
}

class InvalidCellAddress extends GridFailure {
  const InvalidCellAddress({required this.row, required this.col})
      : super('Invalid cell address row=$row col=$col');

  final int row;
  final int col;
}

class InvalidCellValue extends GridFailure {
  const InvalidCellValue(this.value)
      : super('Invalid cell value: $value (must be 0-99 or null)');

  final int? value;
}

class InvalidSearchQuery extends GridFailure {
  const InvalidSearchQuery(this.details)
      : super('Invalid search query: $details');

  final String details;
}
