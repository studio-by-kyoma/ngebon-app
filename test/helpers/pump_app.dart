import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/app.dart';
import 'package:ngebon/core/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> pumpNgebonApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const NgebonApp(),
    ),
  );
}