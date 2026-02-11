import 'grid_page_data.dart';
import 'search_query.dart';
import 'search_result.dart';

class GridSearch {
  static List<SearchResult> run({
    required GridPageData page,
    required SearchQuery query,
  }) {
    final activeValues = query.activeValueSet;
    if (activeValues.isEmpty) {
      return const [];
    }

    final results = <SearchResult>[];
    for (final entry in page.entriesSortedRowMajor()) {
      if (activeValues.contains(entry.value)) {
        results.add(
          SearchResult(address: entry.key, value: entry.value),
        );
      }
    }

    return results;
  }
}
