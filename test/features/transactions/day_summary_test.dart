import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/database/app_database.dart';
import 'package:ngebon/features/transactions/domain/day_summary.dart';

import '../../helpers/fake_transactions.dart';

void main() {
  final today = DateTime(2026, 12, 28, 12);

  test('menjumlahkan uang masuk dan keluar hari ini saja', () {
    final summary = summarizeDay([
      fakeTransaction(id: 1, amount: 20000, occurredAt: DateTime(2026, 12, 28, 7)),
      fakeTransaction(id: 2, amount: 35000, occurredAt: DateTime(2026, 12, 28, 20)),
      fakeTransaction(
        id: 3,
        type: TransactionType.expense,
        amount: 15000,
        occurredAt: DateTime(2026, 12, 28, 9),
      ),
      fakeTransaction(id: 4, amount: 99000, occurredAt: DateTime(2026, 12, 27, 23, 59)),
    ], today);

    expect(summary.income, 55000);
    expect(summary.expense, 15000);
    expect(summary.balance, 40000);
    expect(summary.count, 3);
  });

  test('saldo bisa minus kalau pengeluaran lebih besar', () {
    final summary = summarizeDay([
      fakeTransaction(
        type: TransactionType.expense,
        amount: 150000,
        occurredAt: today,
      ),
    ], today);

    expect(summary.balance, -150000);
  });

  test('tanpa transaksi semuanya 0', () {
    final summary = summarizeDay(const [], today);
    expect(summary.balance, 0);
    expect(summary.count, 0);
  });
}