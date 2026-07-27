import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/app_kv_store.dart';
import '../../core/storage/storage_providers.dart';
import '../../modules/grid/providers.dart';
import '../../modules/grid/ui/grid_ui_styles.dart';
import '../router.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  bool _checking = true;
  bool _isNavigating = false;

  @override
  void initState() {
    super.initState();
    _checkOnboarding();
  }

  Future<void> _checkOnboarding() async {
    final store = ref.read(appKvStoreProvider);
    final hasOnboarded = (await store.getBool(kHasOnboardedKey)) ?? false;
    if (hasOnboarded) {
      await ref.read(gridRepositoryInitProvider.future);
      if (!mounted) return;
      context.go(AppRoutes.main);
      return;
    }
    if (!mounted) return;
    setState(() => _checking = false);
  }

  Future<void> _startGettingStarted() async {
    setState(() => _isNavigating = true);
    final store = ref.read(appKvStoreProvider);
    await store.setBool(kHasOnboardedKey, true);
    await ref.read(gridRepositoryInitProvider.future);
    if (!mounted) return;
    context.go(AppRoutes.main);
  }

  Widget _featureCard({
    required IconData icon,
    required String title,
    required Widget description,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(10, 23, 60, 0.08),
            blurRadius: 30,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color.fromRGBO(11, 26, 58, 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: GridUiStyles.searchButtonColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                description,
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_checking) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final bodyTextStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: Colors.black87,
          height: 1.4,
        );

    return Scaffold(
      backgroundColor: GridUiStyles.backgroundColor,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 36),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Column(
                    children: [
                      Container(
                        width: 78,
                        height: 78,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: const [
                            BoxShadow(
                              color: Color.fromRGBO(0, 0, 0, 0.08),
                              blurRadius: 18,
                              offset: Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Icon(Icons.grid_view, color: GridUiStyles.searchButtonColor, size: 32),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'GRIDMASTER',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              letterSpacing: 2,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ENTERPRISE EDITION',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Colors.black54,
                              letterSpacing: 1.5,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Text(
                  'Quick Start',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 6),
                Text(
                  'GridMaster is a high-density tool designed for speed.',
                  style: bodyTextStyle,
                ),
                const SizedBox(height: 24),
                _featureCard(
                  icon: Icons.edit,
                  title: 'Direct Editing',
                  description: Text(
                    'Single tap a cell to edit immediately. No double-tapping required.',
                    style: bodyTextStyle,
                  ),
                ),
                _featureCard(
                  icon: Icons.search,
                  title: 'Precision Search',
                  description: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Fields 1-5 search regular columns.',
                        style: bodyTextStyle,
                      ),
                      const SizedBox(height: 4),
                      Text.rich(
                        TextSpan(
                          text: 'Field 6 searches special columns (6, 12, 18...).',
                          style: bodyTextStyle?.copyWith(color: Colors.red),
                        ),
                      ),
                    ],
                  ),
                ),
                _featureCard(
                  icon: Icons.public,
                  title: 'Global Scope',
                  description: Text(
                    'Toggle between Current Sheet and All Sheets search scope.',
                    style: bodyTextStyle,
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: GridUiStyles.successTextColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: _isNavigating ? null : _startGettingStarted,
                    child: _isNavigating
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.4),
                          )
                        : const Text('Get Started'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
