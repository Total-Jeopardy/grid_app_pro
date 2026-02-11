import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../state/search_providers.dart';
import 'grid_ui_styles.dart';
import 'widgets/grid_viewport.dart';
import 'widgets/page_nav_bar.dart';
import 'widgets/search_actions_row.dart';
import 'widgets/search_slots_row.dart';

class GridWorkspaceView extends ConsumerWidget {
  const GridWorkspaceView({super.key, required this.onSettingsPressed});

  final VoidCallback onSettingsPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gridInit = ref.watch(gridRepositoryInitProvider);
    final isInitializing = gridInit.isLoading;
    final content = Container(
      color: GridUiStyles.backgroundColor,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SearchSlotsRow(),
                      const SizedBox(width: 12),
                      SearchActionsRow(onSettingsPressed: onSettingsPressed),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                const SearchSummaryRow(),
              ],
            ),
          ),
          Expanded(
            child: Container(
              color: GridUiStyles.backgroundColor,
              child: const GridViewport(),
            ),
          ),
          const PageNavBar(),
        ],
      ),
    );

    return Stack(
      children: [
        content,
        if (isInitializing)
          IgnorePointer(
            ignoring: true,
            child: Container(
              color: Colors.white.withAlpha(179),
              child: const Center(
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.4),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SearchSummaryRow extends ConsumerWidget {
  const SearchSummaryRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statusText = ref.watch(searchSummaryProvider);
    return Text(
      statusText,
      style: Theme.of(context)
          .textTheme
          .bodySmall
          ?.copyWith(color: GridUiStyles.successTextColor),
    );
  }
}
