import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/home_page.dart';
import '../../kasbon/presentation/kasbon_page.dart';
import '../../more/presentation/more_page.dart';
import '../../reports/presentation/reports_page.dart';

class CurrentTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) => state = index;
}

final currentTabProvider =
    NotifierProvider<CurrentTabNotifier, int>(CurrentTabNotifier.new);

class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _pages = [
    HomePage(),
    KasbonPage(),
    ReportsPage(),
    MorePage(),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(currentTabProvider);

    return Scaffold(
      body: IndexedStack(index: currentTab, children: _pages),
      floatingActionButton: FloatingActionButton.large(
        tooltip: 'Catat pakai suara',
        shape: const CircleBorder(),
        onPressed: () => _showVoiceComingSoon(context),
        child: const Icon(Icons.mic, size: 36),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: const BottomAppBar(
        shape: CircularNotchedRectangle(),
        notchMargin: 8,
        child: Row(
          children: [
            _NavItem(
              index: 0,
              label: 'Beranda',
              icon: Icons.home_outlined,
              selectedIcon: Icons.home,
            ),
            _NavItem(
              index: 1,
              label: 'Kasbon',
              icon: Icons.people_outline,
              selectedIcon: Icons.people,
            ),
            SizedBox(width: 96),
            _NavItem(
              index: 2,
              label: 'Laporan',
              icon: Icons.bar_chart_outlined,
              selectedIcon: Icons.bar_chart,
            ),
            _NavItem(
              index: 3,
              label: 'Lainnya',
              icon: Icons.more_horiz,
              selectedIcon: Icons.more_horiz,
            ),
          ],
        ),
      ),
    );
  }

  void _showVoiceComingSoon(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mic, size: 48),
            const SizedBox(height: 12),
            Text(
              'Catat pakai suara',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Fitur ini sedang disiapkan.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends ConsumerWidget {
  const _NavItem({
    required this.index,
    required this.label,
    required this.icon,
    required this.selectedIcon,
  });

  final int index;
  final String label;
  final IconData icon;
  final IconData selectedIcon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isSelected = ref.watch(currentTabProvider) == index;
    final colorScheme = Theme.of(context).colorScheme;
    final color =
        isSelected ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => ref.read(currentTabProvider.notifier).select(index),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(isSelected ? selectedIcon : icon, color: color),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: color,
                    fontWeight: isSelected ? FontWeight.w600 : null,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}