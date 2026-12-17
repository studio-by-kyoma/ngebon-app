import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/app.dart';
import 'package:ngebon/core/settings/app_settings.dart';
import 'package:ngebon/features/transactions/data/transaction_repository.dart';
import 'package:ngebon/features/transactions/domain/transaction_with_category.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpNgebonApp(
  WidgetTester tester, {
  List<TransactionWithCategory> transactions = const [],
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        transactionsProvider.overrideWith((ref) => Stream.value(transactions)),
      ],
      child: const NgebonApp(),
    ),
  );
}