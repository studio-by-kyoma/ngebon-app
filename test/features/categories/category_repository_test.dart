import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/database/app_database.dart';
import 'package:ngebon/features/categories/data/category_repository.dart';
import 'package:ngebon/features/transactions/data/transaction_repository.dart';

void main() {
  late AppDatabase db;
  late CategoryRepository categories;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    categories = CategoryRepository(db);
  });

  tearDown(() => db.close());

  test('hanya menampilkan kategori sesuai jenis', () async {
    final income = await categories.watchByType(TransactionType.income).first;
    expect(income.every((c) => c.type == TransactionType.income), isTrue);
    expect(income.map((c) => c.name), contains('Penjualan'));
  });

  test('tambah dan ubah nama kategori', () async {
    final id = await categories.add('  Jual pulsa ', TransactionType.income);
    await categories.rename(id, 'Pulsa & token');

    final income = await categories.watchByType(TransactionType.income).first;
    expect(income.map((c) => c.name), contains('Pulsa & token'));
  });

  test('menolak nama kosong', () {
    expect(
      () => categories.add('   ', TransactionType.expense),
      throwsArgumentError,
    );
  });

  test('hapus kategori tidak menghapus transaksinya', () async {
    final categoryId = await categories.add('Gas', TransactionType.expense);
    final transactions = TransactionRepository(db);
    await transactions.add(
      type: TransactionType.expense,
      amount: 22000,
      categoryId: categoryId,
    );

    await categories.delete(categoryId);

    final all = await transactions.watchAll().first;
    expect(all, hasLength(1));
    expect(all.single.categoryId, isNull);
  });
}