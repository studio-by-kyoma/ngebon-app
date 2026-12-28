import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency.dart';
import '../../../../core/utils/date_format.dart';
import '../../domain/transaction_with_category.dart';
import '../transaction_form_page.dart';

class TransactionTile extends StatelessWidget {
  const TransactionTile({super.key, required this.item});

  final TransactionWithCategory item;

  @override
  Widget build(BuildContext context) {
    final transaction = item.transaction;
    final theme = Theme.of(context);
    final isIncome = transaction.type == TransactionType.income;
    final color = isIncome ? theme.colorScheme.primary : theme.colorScheme.error;
    final title =
        item.category?.name ?? (isIncome ? 'Uang masuk' : 'Uang keluar');
    final subtitle = [
      formatTime(transaction.occurredAt),
      if (transaction.note != null) transaction.note!,
      if (transaction.photoPath != null) 'Ada foto nota',
    ].join(' • ');

    return ListTile(
      leading: CircleAvatar(
        backgroundColor: color.withValues(alpha: 0.12),
        foregroundColor: color,
        child: Icon(isIncome ? Icons.arrow_downward : Icons.arrow_upward),
      ),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: Text(
        '${isIncome ? '+' : '-'}${formatRupiah(transaction.amount)}',
        style: theme.textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TransactionFormPage(
            type: transaction.type,
            existing: transaction,
          ),
        ),
      ),
    );
  }
}