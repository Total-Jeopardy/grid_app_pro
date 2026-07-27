import 'package:flutter/material.dart';

import '../grid_ui_styles.dart';

class GridCell extends StatelessWidget {
  const GridCell({
    super.key,
    required this.row,
    required this.column,
    required this.value,
    required this.isSpecialColumn,
    required this.isHighlighted,
    required this.isSelected,
    required this.isSpecialHighlight,
    required this.onTap,
  });

  final int row;
  final int column;
  final int? value;
  final bool isSpecialColumn;
  final bool isHighlighted;
  final bool isSelected;
  final bool isSpecialHighlight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final backgroundColor = isSelected
        ? (isSpecialColumn ? GridUiStyles.specialHighlightColor : GridUiStyles.selectedHighlightColor)
        : isHighlighted
            ? (isSpecialHighlight ? GridUiStyles.specialHighlightColor : GridUiStyles.highlightColor)
            : isSpecialColumn
                ? GridUiStyles.specialColumnColor
                : Colors.white;

    final borderSide = BorderSide(
      color: isSelected ? GridUiStyles.searchButtonColor : GridUiStyles.cellBorderColor,
      width: isSelected ? 2 : 0.6,
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: backgroundColor,
          border: Border.fromBorderSide(borderSide),
        ),
        alignment: Alignment.center,
        child: Text(
          value?.toString() ?? '',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}
