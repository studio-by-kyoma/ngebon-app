import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../store_profile/application/store_profile_notifier.dart';
import '../../transactions/presentation/transaction_form_page.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  void _openForm(BuildContext context, TransactionType type) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TransactionFormPage(type: type),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(storeProfileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(profile.isEmpty ? 'Ngebon' : profile.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    icon: const Icon(Icons.arrow_downward),
                    label: const Text('Uang masuk'),
                    onPressed: () =>
                        _openForm(context, TransactionType.income),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton.tonalIcon(
                    icon: const Icon(Icons.arrow_upward),
                    label: const Text('Uang keluar'),
                    onPressed: () =>
                        _openForm(context, TransactionType.expense),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}