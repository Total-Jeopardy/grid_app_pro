import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/search_providers.dart';
import '../grid_ui_styles.dart';
import 'number_keypad_sheet.dart';

class SearchSlotsRow extends ConsumerWidget {
  const SearchSlotsRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final slots = ref.watch(searchSlotsProvider);
    final searchController = ref.read(gridSearchControllerProvider.notifier);
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List<Widget>.generate(
          slots.length * 2 - 1,
          (index) {
            if (index.isOdd) {
              return const SizedBox(width: 4);
            }

            final slotIndex = index ~/ 2;
            final slot = slots[slotIndex];
            final display = slot.value?.toString() ?? '-';
            final isSpecial = slot.isSpecialSlot;

            return InkWell(
              onTap: () async {
                await showNumberKeypadSheet(
                  context: context,
                  initialValue: slot.value,
                  onValueChanged: (value) => searchController.setSlotValue(slotIndex, value),
                );
              },
              child: Container(
                width: GridUiStyles.slotSize,
                height: GridUiStyles.slotSize,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(
                    color: isSpecial
                        ? GridUiStyles.slotSpecialBorderColor
                        : GridUiStyles.slotBorderColor,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  display,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
