import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/presentation/settings/settings_providers.dart';
import '../../modules/grid/ui/grid_workspace_view.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(appSettingsControllerProvider.notifier);
    final themeMode = ref.watch(appThemeModeProvider);

    void showSettings() {
      showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        builder: (_) => _SettingsSheet(
          themeMode: themeMode,
          onThemeModeChanged: controller.setThemeMode,
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: GridWorkspaceView(onSettingsPressed: showSettings),
      ),
    );
  }
}

class _SettingsSheet extends StatelessWidget {
  const _SettingsSheet({
    required this.themeMode,
    required this.onThemeModeChanged,
  });

  final ThemeMode themeMode;
  final void Function(ThemeMode mode) onThemeModeChanged;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          const ListTile(
            title: Text('Settings'),
            subtitle: Text('Theme mode changes are now persisted.'),
          ),
          RadioGroup<ThemeMode>(
            groupValue: themeMode,
            onChanged: (mode) {
              if (mode != null) {
                onThemeModeChanged(mode);
              }
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                RadioListTile<ThemeMode>(
                  value: ThemeMode.system,
                  title: Text('System'),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.light,
                  title: Text('Light'),
                ),
                RadioListTile<ThemeMode>(
                  value: ThemeMode.dark,
                  title: Text('Dark'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
