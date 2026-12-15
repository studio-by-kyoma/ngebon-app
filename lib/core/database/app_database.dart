import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:path_provider/path_provider.dart';

import 'enums.dart';
import 'tables.dart';

export 'enums.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Customers, Categories, Transactions, KasbonEntries, Products],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await _insertDefaultCategories();
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );

  Future<void> _insertDefaultCategories() async {
    await batch((b) {
      b.insertAll(categories, [
        CategoriesCompanion.insert(
          name: 'Penjualan',
          type: TransactionType.income,
        ),
        CategoriesCompanion.insert(
          name: 'Lainnya',
          type: TransactionType.income,
        ),
        CategoriesCompanion.insert(
          name: 'Belanja stok',
          type: TransactionType.expense,
        ),
        CategoriesCompanion.insert(
          name: 'Listrik & air',
          type: TransactionType.expense,
        ),
        CategoriesCompanion.insert(
          name: 'Gaji',
          type: TransactionType.expense,
        ),
        CategoriesCompanion.insert(
          name: 'Lainnya',
          type: TransactionType.expense,
        ),
      ]);
    });
  }

  /// Sisa kasbon pelanggan: total utang dikurangi total pembayaran.
  Future<int> customerBalance(int customerId) async {
    final entries = await (select(kasbonEntries)
          ..where((e) => e.customerId.equals(customerId)))
        .get();
    return entries.fold<int>(
      0,
      (sum, e) => e.type == KasbonType.debt ? sum + e.amount : sum - e.amount,
    );
  }

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'ngebon',
      native: const DriftNativeOptions(
        databaseDirectory: getApplicationSupportDirectory,
      ),
    );
  }
}