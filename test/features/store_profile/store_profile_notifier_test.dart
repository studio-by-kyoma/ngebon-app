import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/settings/app_settings.dart';
import 'package:ngebon/features/store_profile/application/store_profile_notifier.dart';
import 'package:ngebon/features/store_profile/domain/store_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('profil toko tersimpan dan terbaca lagi', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final first = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    expect(first.read(storeProfileProvider).isEmpty, isTrue);

    await first.read(storeProfileProvider.notifier).save(
          const StoreProfile(
            name: 'Warung Bu Siti',
            address: 'Jl. Melati 5',
            whatsapp: '6281234567890',
          ),
        );
    first.dispose();

    // Seperti membuka aplikasi lagi: container baru, prefs yang sama.
    final second = ProviderContainer(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
    );
    addTearDown(second.dispose);

    final profile = second.read(storeProfileProvider);
    expect(profile.name, 'Warung Bu Siti');
    expect(profile.address, 'Jl. Melati 5');
    expect(profile.whatsapp, '6281234567890');
  });
}