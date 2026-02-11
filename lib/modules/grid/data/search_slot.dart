class SearchSlot {
  const SearchSlot({this.value, required this.isSpecialSlot})
      : assert(value == null || (value >= 0 && value <= 99),
            'Search slot values must be 0-99');

  final int? value;
  final bool isSpecialSlot;
}
