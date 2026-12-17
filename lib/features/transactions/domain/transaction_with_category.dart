import '../../../core/database/app_database.dart';

class TransactionWithCategory {
  const TransactionWithCategory({required this.transaction, this.category});

  final TransactionRecord transaction;
  final TransactionCategory? category;
}