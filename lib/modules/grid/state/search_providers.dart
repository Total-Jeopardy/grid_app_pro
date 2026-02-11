import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/grid_constants.dart';
import '../data/search_result.dart';
import '../data/search_slot.dart';
import 'search_controller.dart';
import 'search_state.dart';

final gridSearchControllerProvider =
    NotifierProvider<GridSearchController, GridSearchState>(GridSearchController.new);

final searchSlotsProvider = Provider<List<SearchSlot>>((ref) {
  return ref.watch(
    gridSearchControllerProvider.select((state) => state.query.slots),
  );
});

final searchResultsProvider = Provider<List<SearchResult>>((ref) {
  return ref.watch(
    gridSearchControllerProvider.select((state) => state.results),
  );
});

final selectedSearchResultProvider = Provider<SearchResult?>((ref) {
  return ref.watch(
    gridSearchControllerProvider.select((state) => state.selectedResult),
  );
});

final searchHighlightKeysProvider = Provider<Set<int>>((ref) {
  final results = ref.watch(searchResultsProvider);
  return results.map((result) => cellKey(result.address.row, result.address.col)).toSet();
});

final searchSummaryProvider = Provider<String>((ref) {
  final query = ref.watch(
    gridSearchControllerProvider.select((state) => state.query),
  );
  final results = ref.watch(searchResultsProvider);
  final lastError = ref.watch(
    gridSearchControllerProvider.select((state) => state.lastErrorMessage),
  );

  if (lastError != null) {
    return lastError;
  }

  if (!query.hasAnyValue) {
    return 'Enter up to six values and tap Search to find matches.';
  }

  final resultCount = results.length;
  if (resultCount == 0) {
    return 'No matches found on this page.';
  }
  if (resultCount == 1) {
    return '1 match found.';
  }
  return '$resultCount matches found.';
});
