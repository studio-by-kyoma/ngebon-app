import 'package:ngebon/core/database/app_database.dart';
import 'package:ngebon/features/transactions/domain/transaction_with_category.dart';

TransactionWithCategory fakeTransaction({
  int id = 1,
  TransactionType type = TransactionType.income,
  int amount = 20000,
  String? note,
  DateTime? occurredAt,
  TransactionCategory? category,
}) {
  final time = occurredAt ?? DateTime.now();
  return TransactionWithCategory(
    transaction: TransactionRecord(
      id: id,
      type: type,
      amount: amount,
      categoryId: category?.id,
      note: note,
      photoPath: null,
      occurredAt: time,
      createdAt: time,
    ),
    category: category,
  );
}