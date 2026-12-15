import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/database/app_database.dart';
import 'package:ngebon/features/transactions/data/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late TransactionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TransactionRepository(db);
  });

  tearDown(() => db.close());

  test('menyimpan transaksi dan urut dari yang terbaru', () async {
    await repo.add(
      type: TransactionType.income,
      amount: 20000,
      note: 'jual rokok',
      occurredAt: DateTime(2026, 12, 15, 8),
    );
    await repo.add(
      type: TransactionType.expense,
      amount: 150000,
      occurredAt: DateTime(2026, 12, 15, 9),
    );

    final all = await repo.watchAll().first;

    expect(all, hasLength(2));
    expect(all.first.amount, 150000);
    expect(all.last.note, 'jual rokok');
  });

  test('menolak jumlah 0 atau negatif', () {
    expect(
      () => repo.add(type: TransactionType.income, amount: 0),
      throwsArgumentError,
    );
  });
}