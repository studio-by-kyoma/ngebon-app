import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/transaction_with_category.dart';

class TransactionRepository {
  TransactionRepository(this._db);

  final AppDatabase _db;

  Future<int> add({
    required TransactionType type,
    required int amount,
    String? note,
    int? categoryId,
    String? photoPath,
    DateTime? occurredAt,
  }) {
    _checkAmount(amount);
    return _db.into(_db.transactions).insert(
          TransactionsCompanion.insert(
            type: type,
            amount: amount,
            note: Value(note),
            categoryId: Value(categoryId),
            photoPath: Value(photoPath),
            occurredAt: occurredAt ?? DateTime.now(),
          ),
        );
  }

  Future<void> update(TransactionRecord record) async {
    _checkAmount(record.amount);
    await _db.update(_db.transactions).replace(record);
  }

  Future<void> delete(int id) async {
    await (_db.delete(_db.transactions)..where((t) => t.id.equals(id))).go();
  }

  /// Mengembalikan transaksi yang baru dihapus (untuk tombol Batal).
  Future<void> restore(TransactionRecord record) async {
    await _db.into(_db.transactions).insert(record);
  }

  Stream<List<TransactionRecord>> watchAll() {
    return (_db.select(_db.transactions)
          ..orderBy([(t) => OrderingTerm.desc(t.occurredAt)]))
        .watch();
  }

  Stream<List<TransactionWithCategory>> watchAllWithCategory() {
    final query = _db.select(_db.transactions).join([
      leftOuterJoin(
        _db.categories,
        _db.categories.id.equalsExp(_db.transactions.categoryId),
      ),
    ])
      ..orderBy([OrderingTerm.desc(_db.transactions.occurredAt)]);

    return query.watch().map(
          (rows) => [
            for (final row in rows)
              TransactionWithCategory(
                transaction: row.readTable(_db.transactions),
                category: row.readTableOrNull(_db.categories),
              ),
          ],
        );
  }

  void _checkAmount(int amount) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'harus lebih dari 0');
    }
  }
}

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(ref.watch(appDatabaseProvider)),
);

final transactionsProvider = StreamProvider<List<TransactionWithCategory>>(
  (ref) => ref.watch(transactionRepositoryProvider).watchAllWithCategory(),
);