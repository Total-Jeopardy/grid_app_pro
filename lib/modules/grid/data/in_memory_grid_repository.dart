import '../domain/grid_repository.dart';
import '../domain/grid_validators.dart';
import 'cell_address.dart';
import 'grid_page_data.dart';
import 'grid_search.dart';
import 'grid_workbook_data.dart';
import 'search_query.dart';
import 'search_result.dart';

class InMemoryGridRepository implements GridRepository {
  InMemoryGridRepository({GridWorkbookData? workbook})
      : workbook = workbook ?? GridWorkbookData();

  final GridWorkbookData workbook;

  @override
  GridPageData getPage(int pageIndex) {
    validatePageIndex(pageIndex);
    return workbook.page(pageIndex);
  }

  @override
  int? getCell({required int pageIndex, required CellAddress address}) {
    validatePageIndex(pageIndex);
    validateRowCol(address.row, address.col);
    return workbook.page(pageIndex).get(address);
  }

  @override
  void setCell({
    required int pageIndex,
    required CellAddress address,
    required int? value,
  }) {
    validatePageIndex(pageIndex);
    validateRowCol(address.row, address.col);
    validateCellValue(value);
    workbook.page(pageIndex).set(address, value);
  }

  @override
  void clearPage(int pageIndex) {
    validatePageIndex(pageIndex);
    workbook.page(pageIndex).clearAll();
  }

  @override
  void clearWorkbook() {
    workbook.clearAllPages();
  }

  @override
  List<SearchResult> searchPage({
    required int pageIndex,
    required SearchQuery query,
  }) {
    validatePageIndex(pageIndex);
    validateSearchQuery(query);
    return GridSearch.run(page: workbook.page(pageIndex), query: query);
  }
}
