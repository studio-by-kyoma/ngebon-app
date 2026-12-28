import '../../../core/database/app_database.dart';
import 'transaction_with_category.dart';

class DaySummary {
  const DaySummary({
    this.income = 0,
    this.expense = 0,
    this.count = 0,
  });

  final int income;
  final int expense;
  final int count;

  int get balance => income - expense;
}

/// Menjumlahkan transaksi pada tanggal yang sama dengan [day].
DaySummary summarizeDay(List<TransactionWithCategory> items, DateTime day) {
  var income = 0;
  var expense = 0;
  var count = 0;

  for (final item in items) {
    final t = item.transaction;
    final at = t.occurredAt;
    if (at.year != day.year || at.month != day.month || at.day != day.day) {
      continue;
    }
    count++;
    if (t.type == TransactionType.income) {
      income += t.amount;
    } else {
      expense += t.amount;
    }
  }

  return DaySummary(income: income, expense: expense, count: count);
}