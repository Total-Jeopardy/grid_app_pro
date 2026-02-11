import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/state_providers.dart';
import '../grid_ui_styles.dart';

class PageNavBar extends ConsumerWidget {
  const PageNavBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentIndex = ref.watch(currentPageIndexProvider);
    final workspaceController = ref.read(gridWorkspaceControllerProvider.notifier);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: List.generate(10, (index) {
          final bool isActive = index == currentIndex;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? GridUiStyles.searchButtonColor : Colors.white,
                foregroundColor: isActive ? Colors.white : Colors.black87,
                elevation: isActive ? 2 : 0,
                side: isActive
                    ? null
                    : const BorderSide(color: GridUiStyles.clearButtonBorder),
              ),
              onPressed: () => workspaceController.setPage(index),
              child: Text('PAGE ${index + 1}'),
            ),
          );
        }),
      ),
    );
  }
}
