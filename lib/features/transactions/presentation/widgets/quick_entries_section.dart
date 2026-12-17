import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency.dart';
import '../../application/quick_entries_provider.dart';
import '../../data/transaction_repository.dart';
import '../../domain/quick_entry.dart';

class QuickEntriesSection extends ConsumerWidget {
  const QuickEntriesSection({super.key});

  Future<void> _record(
    BuildContext context,
    WidgetRef ref,
    QuickEntry entry,
  ) async {
    final repo = ref.read(transactionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final id = await repo.add(
      type: entry.type,
      amount: entry.amount,
      categoryId: entry.categoryId,
      note: entry.note,
    );
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${entry.label} ${formatRupiah(entry.amount)} dicatat'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Batal',
            onPressed: () => repo.delete(id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(quickEntriesProvider);
    if (entries.isEmpty) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Catat cepat', style: theme.textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(
            'Ketuk sekali untuk langsung mencatat',
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final entry in entries)
                ActionChip(
                  avatar: Icon(
                    entry.type == TransactionType.income
                        ? Icons.arrow_downward
                        : Icons.arrow_upward,
                    size: 18,
                    color: entry.type == TransactionType.income
                        ? theme.colorScheme.primary
                        : theme.colorScheme.error,
                  ),
                  label: Text('${entry.label} · ${formatRupiah(entry.amount)}'),
                  onPressed: () => _record(context, ref, entry),
                ),
            ],
          ),
        ],
      ),
    );
  }
}