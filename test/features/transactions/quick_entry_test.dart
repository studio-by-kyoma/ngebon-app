import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/database/app_database.dart';
import 'package:ngebon/features/transactions/domain/quick_entry.dart';

import '../../helpers/fake_transactions.dart';

void main() {
  final now = DateTime(2026, 12, 17, 12);

  test('transaksi yang muncul 2 kali atau lebih jadi tombol', () {
    final entries = buildQuickEntries([
      fakeTransaction(id: 1, note: 'Jual rokok', occurredAt: now),
      fakeTransaction(id: 2, note: 'jual rokok ', occurredAt: now),
      fakeTransaction(id: 3, note: 'Jual kopi', amount: 5000, occurredAt: now),
    ], now: now);

    expect(entries, hasLength(1));
    expect(entries.single.label, 'Jual rokok');
    expect(entries.single.count, 2);
    expect(entries.single.amount, 20000);
  });

  test('jumlah berbeda dihitung sebagai tombol berbeda', () {
    final entries = buildQuickEntries([
      fakeTransaction(id: 1, note: 'Gas', amount: 22000, occurredAt: now),
      fakeTransaction(id: 2, note: 'Gas', amount: 22000, occurredAt: now),
      fakeTransaction(id: 3, note: 'Gas', amount: 25000, occurredAt: now),
    ], now: now);

    expect(entries.single.amount, 22000);
  });

  test('yang paling sering ada di urutan pertama', () {
    final entries = buildQuickEntries([
      for (var i = 0; i < 2; i++)
        fakeTransaction(id: i, note: 'Kopi', amount: 5000, occurredAt: now),
      for (var i = 10; i < 13; i++)
        fakeTransaction(
          id: i,
          note: 'Beli es',
          type: TransactionType.expense,
          amount: 30000,
          occurredAt: now,
        ),
    ], now: now);

    expect(entries.map((e) => e.label), ['Beli es', 'Kopi']);
    expect(entries.first.type, TransactionType.expense);
  });

  test('transaksi lebih dari 30 hari lalu diabaikan', () {
    final old = now.subtract(const Duration(days: 31));
    final entries = buildQuickEntries([
      fakeTransaction(id: 1, note: 'Lama', occurredAt: old),
      fakeTransaction(id: 2, note: 'Lama', occurredAt: old),
    ], now: now);

    expect(entries, isEmpty);
  });
}