import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/transaction_repository.dart';
import '../domain/day_summary.dart';

final todaySummaryProvider = Provider<DaySummary>((ref) {
  final items = ref.watch(transactionsProvider).asData?.value ?? const [];
  return summarizeDay(items, DateTime.now());
});