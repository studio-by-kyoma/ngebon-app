import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../data/category_repository.dart';
import 'category_name_dialog.dart';

class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key, this.initialType = TransactionType.income});

  final TransactionType initialType;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      initialIndex: initialType == TransactionType.income ? 0 : 1,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kategori'),
          bottom: const TabBar(
            tabs: [Tab(text: 'Pemasukan'), Tab(text: 'Pengeluaran')],
          ),
        ),
        body: const TabBarView(
          children: [
            _CategoryList(type: TransactionType.income),
            _CategoryList(type: TransactionType.expense),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) => FloatingActionButton.extended(
            icon: const Icon(Icons.add),
            label: const Text('Tambah'),
            onPressed: () async {
              final type = DefaultTabController.of(context).index == 0
                  ? TransactionType.income
                  : TransactionType.expense;
              final name =
                  await showCategoryNameDialog(context, title: 'Kategori baru');
              if (name != null) {
                await ref.read(categoryRepositoryProvider).add(name, type);
              }
            },
          ),
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.type});

  final TransactionType type;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesByTypeProvider(type));

    return categoriesAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('Gagal memuat kategori: $error')),
      data: (categories) {
        if (categories.isEmpty) {
          return const Center(child: Text('Belum ada kategori'));
        }
        return ListView(
          padding: const EdgeInsets.only(bottom: 88),
          children: [
            for (final category in categories)
              ListTile(
                title: Text(category.name),
                onTap: () => _rename(context, ref, category),
                trailing: IconButton(
                  tooltip: 'Hapus',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _confirmDelete(context, ref, category),
                ),
              ),
          ],
        );
      },
    );
  }

  Future<void> _rename(
    BuildContext context,
    WidgetRef ref,
    TransactionCategory category,
  ) async {
    final name = await showCategoryNameDialog(
      context,
      title: 'Ubah kategori',
      initialName: category.name,
    );
    if (name != null) {
      await ref.read(categoryRepositoryProvider).rename(category.id, name);
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    TransactionCategory category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus "${category.name}"?'),
        content: const Text(
          'Transaksi dengan kategori ini tetap tersimpan, tapi tanpa kategori.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(categoryRepositoryProvider).delete(category.id);
    }
  }
}