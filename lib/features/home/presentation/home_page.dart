import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../store_profile/application/store_profile_notifier.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(storeProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(profile.isEmpty ? 'Ngebon' : profile.name),
      ),
      body: const Center(
        child: Text('Catat kasbon cukup pakai suara'),
      ),
    );
  }
}