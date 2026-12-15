import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/app_settings.dart';
import '../domain/store_profile.dart';

class StoreProfileNotifier extends Notifier<StoreProfile> {
  static const nameKey = 'store_name';
  static const addressKey = 'store_address';
  static const whatsappKey = 'store_whatsapp';

  @override
  StoreProfile build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    return StoreProfile(
      name: prefs.getString(nameKey) ?? '',
      address: prefs.getString(addressKey) ?? '',
      whatsapp: prefs.getString(whatsappKey) ?? '',
    );
  }

  Future<void> save(StoreProfile profile) async {
    state = profile;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(nameKey, profile.name);
    await prefs.setString(addressKey, profile.address);
    await prefs.setString(whatsappKey, profile.whatsapp);
  }
}

final storeProfileProvider =
    NotifierProvider<StoreProfileNotifier, StoreProfile>(
  StoreProfileNotifier.new,
);