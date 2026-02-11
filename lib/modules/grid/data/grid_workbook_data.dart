import 'grid_constants.dart';
import 'grid_page_data.dart';

class GridWorkbookData {
  GridWorkbookData()
      : pages = List.generate(
          kGridPages,
          (_) => GridPageData(),
          growable: false,
        );

  final List<GridPageData> pages;

  GridPageData page(int pageIndex) {
    assert(pageIndex >= 0 && pageIndex < pages.length, 'pageIndex out of range');
    return pages[pageIndex];
  }

  void clearPage(int pageIndex) {
    page(pageIndex).clearAll();
  }

  void clearAllPages() {
    for (final page in pages) {
      page.clearAll();
    }
  }
}
