import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/database/app_database.dart';
import 'package:ngebon/features/transactions/data/transaction_repository.dart';
import 'package:drift/drift.dart' show Value;

void main() {
  late AppDatabase db;
  late TransactionRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = TransactionRepository(db);
  });

  tearDown(() => db.close());
    test('menyimpan path foto nota', () async {
    await repo.add(
      type: TransactionType.expense,
      amount: 150000,
      photoPath: '/data/receipts/receipt_1.jpg',
    );

    final saved = (await repo.watchAll().first).single;
    expect(saved.photoPath, '/data/receipts/receipt_1.jpg');

    await repo.update(saved.copyWith(photoPath: const Value(null)));
    expect((await repo.watchAll().first).single.photoPath, isNull);
  });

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

  test('mengubah transaksi', () async {
    final id = await repo.add(type: TransactionType.income, amount: 20000);
    final saved = (await repo.watchAll().first).single;
    expect(saved.id, id);

    await repo.update(saved.copyWith(amount: 25000));

    expect((await repo.watchAll().first).single.amount, 25000);
  });

  test('hapus lalu batal mengembalikan transaksi', () async {
    await repo.add(type: TransactionType.expense, amount: 150000);
    final saved = (await repo.watchAll().first).single;

    await repo.delete(saved.id);
    expect(await repo.watchAll().first, isEmpty);

    await repo.restore(saved);
    expect((await repo.watchAll().first).single.amount, 150000);
  });

  test('riwayat menyertakan nama kategori', () async {
    final categories =
        await db.select(db.categories).get();
    final penjualan = categories.firstWhere((c) => c.name == 'Penjualan');
    await repo.add(
      type: TransactionType.income,
      amount: 20000,
      categoryId: penjualan.id,
    );

    final items = await repo.watchAllWithCategory().first;

    expect(items.single.category?.name, 'Penjualan');
  });
}