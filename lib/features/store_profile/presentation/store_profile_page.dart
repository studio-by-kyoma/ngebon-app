import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/phone_number.dart';
import '../application/store_profile_notifier.dart';
import '../domain/store_profile.dart';

class StoreProfilePage extends ConsumerStatefulWidget {
  const StoreProfilePage({super.key});

  @override
  ConsumerState<StoreProfilePage> createState() => _StoreProfilePageState();
}

class _StoreProfilePageState extends ConsumerState<StoreProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _address;
  late final TextEditingController _whatsapp;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(storeProfileProvider);
    _name = TextEditingController(text: profile.name);
    _address = TextEditingController(text: profile.address);
    _whatsapp = TextEditingController(
      text: formatPhoneForDisplay(profile.whatsapp),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _address.dispose();
    _whatsapp.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final whatsappInput = _whatsapp.text.trim();
    await ref.read(storeProfileProvider.notifier).save(
          StoreProfile(
            name: _name.text.trim(),
            address: _address.text.trim(),
            whatsapp: whatsappInput.isEmpty
                ? ''
                : normalizeIndonesianPhone(whatsappInput)!,
          ),
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profil toko disimpan')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil toko')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              maxLength: 50,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama toko',
                hintText: 'Contoh: Warung Bu Siti',
                border: OutlineInputBorder(),
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Nama toko wajib diisi'
                  : null,
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _address,
              maxLines: 2,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Alamat (opsional)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor WhatsApp (opsional)',
                hintText: '08xxxxxxxxxx',
                helperText: 'Muncul di tagihan kasbon untuk pelanggan',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final text = value?.trim() ?? '';
                if (text.isEmpty) return null;
                return normalizeIndonesianPhone(text) == null
                    ? 'Nomor WA tidak valid. Contoh: 081234567890'
                    : null;
              },
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: const Text('Simpan')),
          ],
        ),
      ),
    );
  }
}