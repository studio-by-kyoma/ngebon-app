import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../store_profile/application/store_profile_notifier.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/presentation/transaction_form_page.dart';
import '../../transactions/presentation/transaction_history_page.dart';
import '../../transactions/presentation/widgets/transaction_tile.dart';
import '../../transactions/presentation/widgets/quick_entries_section.dart';
import '../../transactions/presentation/widgets/today_summary_card.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  static const _recentLimit = 10;

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(storeProfileProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(profile.isEmpty ? 'Ngebon' : profile.name),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 16, bottom: 96),
        children: [
          const TodaySummaryCard(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.arrow_downward),
                    label: const Text('Uang masuk'),
                    onPressed: () => _push(
                      context,
                      const TransactionFormPage(type: TransactionType.income),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.arrow_upward),
                    label: const Text('Uang keluar'),
                    onPressed: () => _push(
                      context,
                      const TransactionFormPage(type: TransactionType.expense),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const QuickEntriesSection(),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Transaksi terakhir',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                TextButton(
                  onPressed: () =>
                      _push(context, const TransactionHistoryPage()),
                  child: const Text('Lihat semua'),
                ),
              ],
            ),
          ),
          transactionsAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(24),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Gagal memuat transaksi: $error'),
            ),
            data: (items) {
              if (items.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Belum ada transaksi. Ketuk "Uang masuk" atau '
                    '"Uang keluar" untuk mulai mencatat.',
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return Column(
                children: [
                  for (final item in items.take(_recentLimit))
                    TransactionTile(item: item),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}