import 'search_slot.dart';

class SearchQuery {
  SearchQuery({required List<SearchSlot> slots})
      : assert(slots.length == 6, 'SearchQuery requires exactly 6 slots'),
        assert(slots[5].isSpecialSlot, 'Slot 6 must be marked special'),
        assert(slots.sublist(0, 5).every((slot) => !slot.isSpecialSlot),
            'Only slot 6 can be special'),
        _slots = List.unmodifiable(slots);

  static const List<SearchSlot> _emptySlots = [
    SearchSlot(value: null, isSpecialSlot: false),
    SearchSlot(value: null, isSpecialSlot: false),
    SearchSlot(value: null, isSpecialSlot: false),
    SearchSlot(value: null, isSpecialSlot: false),
    SearchSlot(value: null, isSpecialSlot: false),
    SearchSlot(value: null, isSpecialSlot: true),
  ];

  factory SearchQuery.empty() => SearchQuery(slots: _emptySlots);

  final List<SearchSlot> _slots;

  List<SearchSlot> get slots => _slots;

  Iterable<int> activeValues() sync* {
    for (final slot in slots) {
      final value = slot.value;
      if (value != null) {
        yield value;
      }
    }
  }

  bool get hasAnyValue => activeValues().isNotEmpty;

  Set<int> get activeValueSet => Set.from(activeValues());
}
