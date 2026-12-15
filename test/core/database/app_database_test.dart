import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/database/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  test('kategori bawaan dibuat untuk pemasukan dan pengeluaran', () async {
    final all = await db.select(db.categories).get();

    expect(all.where((c) => c.type == TransactionType.income), isNotEmpty);
    expect(all.where((c) => c.type == TransactionType.expense), isNotEmpty);
  });

  test('sisa kasbon = total utang dikurangi pembayaran', () async {
    final sitiId = await db.into(db.customers).insert(
          CustomersCompanion.insert(name: 'Bu Siti'),
        );
    final day = DateTime(2026, 12, 15);

    Future<void> add(KasbonType type, int amount) {
      return db.into(db.kasbonEntries).insert(
            KasbonEntriesCompanion.insert(
              customerId: sitiId,
              type: type,
              amount: amount,
              occurredAt: day,
            ),
          );
    }

    await add(KasbonType.debt, 20000);
    await add(KasbonType.debt, 15000);
    await add(KasbonType.payment, 10000);

    expect(await db.customerBalance(sitiId), 25000);
  });

  test('pelanggan tanpa kasbon punya sisa 0', () async {
    final id = await db.into(db.customers).insert(
          CustomersCompanion.insert(name: 'Pak Budi'),
        );

    expect(await db.customerBalance(id), 0);
  });
}