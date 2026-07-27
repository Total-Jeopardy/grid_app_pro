import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/grid_failure.dart';
import '../domain/usecases/get_page_usecase.dart';
import '../data/search_query.dart';
import '../data/search_result.dart';
import '../data/search_slot.dart';
import '../providers.dart';
import '../data/grid_constants.dart';
import 'search_state.dart';

class GridSearchController extends Notifier<GridSearchState> {
  GetPageUseCase get _getPageUseCase => ref.read(getPageUseCaseProvider);

  @override
  GridSearchState build() => GridSearchState.initial();

  void setSlotValue(int slotIndex, int? value) {
    if (slotIndex < 0 || slotIndex >= 6) {
      state = state.copyWith(lastErrorMessage: 'Slot index must be 0-5');
      return;
    }

    try {
      final existingSlots = state.query.slots;
      final slots = List<SearchSlot>.from(existingSlots);
      slots[slotIndex] = SearchSlot(value: value, isSpecialSlot: slotIndex == 5);

      final query = SearchQuery(slots: slots);
      state = state.copyWith(
        query: query,
        results: const [],
        selectedIndex: -1,
        lastErrorMessage: null,
      );
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  void clearSlots() {
    final slots = List<SearchSlot>.generate(
      6,
      (index) => SearchSlot(value: null, isSpecialSlot: index == 5),
      growable: false,
    );
    state = state.copyWith(
      query: SearchQuery(slots: slots),
      results: const [],
      selectedIndex: -1,
      lastErrorMessage: null,
    );
  }

  Future<void> runSearch(int pageIndex) async {
    if (!state.query.hasAnyValue) {
      state = state.copyWith(
        results: const [],
        selectedIndex: -1,
        lastErrorMessage: null,
      );
      return;
    }

    try {
      final page = _getPageUseCase(pageIndex);
      final slots = state.query.slots;
      final generalValues = slots
          .take(5)
          .map((slot) => slot.value)
          .whereType<int>()
          .toSet();
      final specialSlotValue = slots[5].value;
      final seenKeys = <int>{};
      final results = <SearchResult>[];

      for (final entry in page.entriesSortedRowMajor()) {
        final value = entry.value;
        final address = entry.key;
        final key = cellKey(address.row, address.col);
        final matchesGeneral =
            !isSpecialColumn(address.col) && generalValues.contains(value);
        final matchesSpecial = specialSlotValue != null &&
            isSpecialColumn(address.col) &&
            value == specialSlotValue;

        if ((matchesGeneral || matchesSpecial) && seenKeys.add(key)) {
          results.add(SearchResult(address: address, value: value));
        }
      }

      state = state.copyWith(
        results: results,
        selectedIndex: results.isNotEmpty ? 0 : -1,
        lastErrorMessage: null,
      );
    } on GridFailure catch (error) {
      state = state.copyWith(lastErrorMessage: error.message);
    }
  }

  void nextResult() {
    if (state.results.isEmpty) {
      return;
    }

    final nextIndex = (state.selectedIndex + 1) % state.results.length;
    state = state.copyWith(selectedIndex: nextIndex);
  }

  void prevResult() {
    if (state.results.isEmpty) {
      return;
    }

    final prevIndex = (state.selectedIndex - 1 + state.results.length) % state.results.length;
    state = state.copyWith(selectedIndex: prevIndex);
  }

  void clearError() {
    state = state.copyWith(lastErrorMessage: null);
  }
}
