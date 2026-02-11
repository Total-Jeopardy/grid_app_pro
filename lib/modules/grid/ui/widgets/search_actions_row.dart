import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/search_providers.dart';
import '../../state/state_providers.dart';
import '../grid_ui_styles.dart';
import 'delete_confirm_dialog.dart';

class SearchActionsRow extends ConsumerWidget {
  const SearchActionsRow({super.key, required this.onSettingsPressed});

  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchController = ref.read(gridSearchControllerProvider.notifier);
    final currentPageIndex = ref.watch(currentPageIndexProvider);
    final workspaceController = ref.read(gridWorkspaceControllerProvider.notifier);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black87,
                  side: const BorderSide(color: GridUiStyles.clearButtonBorder),
                  shadowColor: Colors.transparent,
                  elevation: 0.5,
                ),
                onPressed: () => unawaited(searchController.runSearch(currentPageIndex)),
                icon: const Icon(Icons.search, size: 18),
                label: const Text('Search'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.black,
                  side: const BorderSide(color: GridUiStyles.clearButtonBorder),
                ),
                onPressed: searchController.clearSlots,
                child: const Text('Clear'),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  foregroundColor: GridUiStyles.deleteButtonColor,
                  side: const BorderSide(color: GridUiStyles.deleteButtonColor),
                ),
                onPressed: () async {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (_) => DeleteConfirmDialog(pageIndex: currentPageIndex),
                  );
                  if (confirmed == true) {
                    await workspaceController.clearCurrentPage();
                  }
                },
                child: const Text('Delete'),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          icon: const Icon(Icons.settings_outlined),
          onPressed: onSettingsPressed,
          tooltip: 'Settings',
        ),
      ],
    );
  }
}
