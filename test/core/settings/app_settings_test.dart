import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ngebon/core/settings/app_settings.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late ProviderContainer container;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    container = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
  });

  tearDown(() => container.dispose());

  test('default: tema otomatis dan tulisan normal', () {
    final settings = container.read(appSettingsProvider);
    expect(settings.themeMode, ThemeMode.system);
    expect(settings.textScale, 1.0);
  });

  test('tulisan besar tersimpan di HP', () async {
    await container
        .read(appSettingsProvider.notifier)
        .setTextSize(TextSizeOption.large);

    expect(container.read(appSettingsProvider).textScale, 1.2);
    expect(
      prefs.getInt(AppSettingsNotifier.textSizeKey),
      TextSizeOption.large.index,
    );
  });

  test('mode gelap tersimpan di HP', () async {
    await container
        .read(appSettingsProvider.notifier)
        .setThemeMode(ThemeMode.dark);

    expect(container.read(appSettingsProvider).themeMode, ThemeMode.dark);
    expect(
      prefs.getInt(AppSettingsNotifier.themeKey),
      ThemeMode.dark.index,
    );
  });
}