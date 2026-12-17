import '../../../core/database/app_database.dart';
import 'transaction_with_category.dart';

class QuickEntry {
  const QuickEntry({
    required this.type,
    required this.amount,
    required this.label,
    required this.count,
    this.categoryId,
    this.note,
  });

  final TransactionType type;
  final int amount;
  final String label;
  final int count;
  final int? categoryId;
  final String? note;
}

/// Mencari transaksi yang sering berulang untuk dijadikan tombol catat cepat.
List<QuickEntry> buildQuickEntries(
  List<TransactionWithCategory> items, {
  required DateTime now,
  int minCount = 2,
  int limit = 6,
  Duration window = const Duration(days: 30),
}) {
  final cutoff = now.subtract(window);
  final groups = <String, _Group>{};

  for (final item in items) {
    final t = item.transaction;
    if (t.occurredAt.isBefore(cutoff)) continue;
    final note = t.note?.trim().toLowerCase();
    final key = '${t.type.index}|${t.amount}|${t.categoryId}|$note';
    final group = groups.putIfAbsent(key, () => _Group(item));
    group.count++;
    if (t.occurredAt.isAfter(group.lastUsed)) group.lastUsed = t.occurredAt;
  }

  final frequent = groups.values.where((g) => g.count >= minCount).toList()
    ..sort((a, b) {
      final byCount = b.count.compareTo(a.count);
      return byCount != 0 ? byCount : b.lastUsed.compareTo(a.lastUsed);
    });

  return [for (final group in frequent.take(limit)) group.toEntry()];
}

class _Group {
  _Group(this.sample) : lastUsed = sample.transaction.occurredAt;

  final TransactionWithCategory sample;
  int count = 0;
  DateTime lastUsed;

  QuickEntry toEntry() {
    final t = sample.transaction;
    final note = t.note?.trim();
    final hasNote = note != null && note.isNotEmpty;
    final isIncome = t.type == TransactionType.income;
    final label = hasNote
        ? note
        : sample.category?.name ?? (isIncome ? 'Uang masuk' : 'Uang keluar');

    return QuickEntry(
      type: t.type,
      amount: t.amount,
      label: label,
      count: count,
      categoryId: t.categoryId,
      note: hasNote ? note : null,
    );
  }
}