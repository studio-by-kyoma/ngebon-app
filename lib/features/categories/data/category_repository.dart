import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

class CategoryRepository {
  CategoryRepository(this._db);

  final AppDatabase _db;

  Stream<List<TransactionCategory>> watchByType(TransactionType type) {
    return (_db.select(_db.categories)
          ..where((c) => c.type.equalsValue(type))
          ..orderBy([(c) => OrderingTerm.asc(c.id)]))
        .watch();
  }

  Future<int> add(String name, TransactionType type) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'tidak boleh kosong');
    }
    return _db.into(_db.categories).insert(
          CategoriesCompanion.insert(name: trimmed, type: type),
        );
  }

  Future<void> rename(int id, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'tidak boleh kosong');
    }
    await (_db.update(_db.categories)..where((c) => c.id.equals(id)))
        .write(CategoriesCompanion(name: Value(trimmed)));
  }

  /// Menghapus kategori. Transaksi yang memakainya tetap ada, tanpa kategori.
  Future<void> delete(int id) {
    return _db.transaction(() async {
      await (_db.update(_db.transactions)
            ..where((t) => t.categoryId.equals(id)))
          .write(const TransactionsCompanion(categoryId: Value(null)));
      await (_db.delete(_db.categories)..where((c) => c.id.equals(id))).go();
    });
  }
}

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(appDatabaseProvider)),
);

final categoriesByTypeProvider =
    StreamProvider.family<List<TransactionCategory>, TransactionType>(
  (ref, type) => ref.watch(categoryRepositoryProvider).watchByType(type),
);