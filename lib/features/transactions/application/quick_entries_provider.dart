import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/transaction_repository.dart';
import '../domain/quick_entry.dart';

final quickEntriesProvider = Provider<List<QuickEntry>>((ref) {
  final items = ref.watch(transactionsProvider).asData?.value ?? const [];
  return buildQuickEntries(items, now: DateTime.now());
});