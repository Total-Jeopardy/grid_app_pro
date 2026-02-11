import '../data/search_query.dart';
import '../data/search_result.dart';

class GridSearchState {
  const GridSearchState({
    required this.query,
    this.results = const [],
    this.selectedIndex = -1,
    this.lastErrorMessage,
  });

  final SearchQuery query;
  final List<SearchResult> results;
  final int selectedIndex;
  final String? lastErrorMessage;

  bool get hasResults => results.isNotEmpty;
  SearchResult? get selectedResult {
    if (selectedIndex < 0 || selectedIndex >= results.length) {
      return null;
    }
    return results[selectedIndex];
  }

  static const _noChange = Object();

  GridSearchState copyWith({
    SearchQuery? query,
    List<SearchResult>? results,
    int? selectedIndex,
    Object? lastErrorMessage = _noChange,
  }) {
    final message = identical(lastErrorMessage, _noChange)
        ? this.lastErrorMessage
        : lastErrorMessage as String?;

    return GridSearchState(
      query: query ?? this.query,
      results: results ?? this.results,
      selectedIndex: selectedIndex ?? this.selectedIndex,
      lastErrorMessage: message,
    );
  }

  factory GridSearchState.initial() {
    return GridSearchState(query: SearchQuery.empty());
  }
}
