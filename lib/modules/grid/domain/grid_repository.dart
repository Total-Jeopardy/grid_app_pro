import '../data/cell_address.dart';
import '../data/grid_page_data.dart';
import '../data/search_query.dart';
import '../data/search_result.dart';

abstract class GridRepository {
  GridPageData getPage(int pageIndex);

  int? getCell({required int pageIndex, required CellAddress address});

  void setCell({
    required int pageIndex,
    required CellAddress address,
    required int? value,
  });

  void clearPage(int pageIndex);

  void clearWorkbook();

  List<SearchResult> searchPage({
    required int pageIndex,
    required SearchQuery query,
  });
}
