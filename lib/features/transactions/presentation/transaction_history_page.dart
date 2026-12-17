import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/date_format.dart';
import '../data/transaction_repository.dart';
import 'widgets/transaction_tile.dart';

class TransactionHistoryPage extends ConsumerWidget {
  const TransactionHistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat transaksi')),
      body: transactionsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            Center(child: Text('Gagal memuat transaksi: $error')),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Belum ada transaksi'));
          }
          final now = DateTime.now();
          final children = <Widget>[];
          String? lastLabel;
          for (final item in items) {
            final label =
                formatDayLabel(item.transaction.occurredAt, now: now);
            if (label != lastLabel) {
              children.add(
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                  child: Text(label, style: theme.textTheme.titleSmall),
                ),
              );
              lastLabel = label;
            }
            children.add(TransactionTile(item: item));
          }
          return ListView(children: children);
        },
      ),
    );
  }
}