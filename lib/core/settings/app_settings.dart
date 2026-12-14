import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Di-override di main()'),
);

enum TextSizeOption { normal, large }

class AppSettings {
  const AppSettings({required this.themeMode, required this.textSize});

  final ThemeMode themeMode;
  final TextSizeOption textSize;

  double get textScale => textSize == TextSizeOption.large ? 1.2 : 1.0;

  AppSettings copyWith({ThemeMode? themeMode, TextSizeOption? textSize}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      textSize: textSize ?? this.textSize,
    );
  }
}

class AppSettingsNotifier extends Notifier<AppSettings> {
  static const themeKey = 'theme_mode';
  static const textSizeKey = 'text_size';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  AppSettings build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return AppSettings(
      themeMode: ThemeMode.values[prefs.getInt(themeKey) ?? ThemeMode.system.index],
      textSize: TextSizeOption.values[prefs.getInt(textSizeKey) ?? 0],
    );
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await _prefs.setInt(themeKey, mode.index);
  }

  Future<void> setTextSize(TextSizeOption size) async {
    state = state.copyWith(textSize: size);
    await _prefs.setInt(textSizeKey, size.index);
  }
}

final appSettingsProvider =
    NotifierProvider<AppSettingsNotifier, AppSettings>(AppSettingsNotifier.new);