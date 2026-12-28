import 'package:drift/drift.dart' show Value;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'widgets/receipt_photo_field.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/currency.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/presentation/categories_page.dart';
import '../data/transaction_repository.dart';
import '../domain/amount_input.dart';
import 'widgets/amount_keypad.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({super.key, required this.type, this.existing});

  final TransactionType type;

  /// Diisi saat mengubah transaksi yang sudah ada.
  final TransactionRecord? existing;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  static const _quickAmounts = [5000, 10000, 20000, 50000, 100000];

  final _note = TextEditingController();
  String _digits = '';
  int? _categoryId;
  String? _photoPath;
  bool _saving = false;

  int get _amount => amountOf(_digits);
  bool get _isIncome => widget.type == TransactionType.income;
  bool get _isEditing => widget.existing != null;
  String get _typeLabel => _isIncome ? 'Uang masuk' : 'Uang keluar';

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      _digits = existing.amount.toString();
      _note.text = existing.note ?? '';
      _categoryId = existing.categoryId;
      _photoPath = existing.photoPath;
    }
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  int? _resolveCategoryId(List<TransactionCategory> categories) {
    return _categoryId ?? (categories.isEmpty ? null : categories.first.id);
  }

  void _onKey(String key) => setState(() => _digits = pressKey(_digits, key));

  void _setAmount(int value) => setState(() => _digits = value.toString());

  Future<void> _save() async {
    if (_amount <= 0 || _saving) return;
    setState(() => _saving = true);

    final repo = ref.read(transactionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final categories =
        ref.read(categoriesByTypeProvider(widget.type)).asData?.value ??
            const <TransactionCategory>[];
    final categoryId = _resolveCategoryId(categories);
    final noteText = _note.text.trim();
    final note = noteText.isEmpty ? null : noteText;

    final existing = widget.existing;
    if (existing != null) {
      await repo.update(
        existing.copyWith(
          amount: _amount,
          note: Value(note),
          categoryId: Value(categoryId),
          photoPath: Value(_photoPath),
        ),
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('Perubahan disimpan')),
      );
    } else {
      final id = await repo.add(
        type: widget.type,
        amount: _amount,
        categoryId: categoryId,
        photoPath: _photoPath,
        note: note,
      );
      messenger.showSnackBar(
        SnackBar(
          content: Text('$_typeLabel ${formatRupiah(_amount)} disimpan'),
          duration: const Duration(seconds: 5),
          action: SnackBarAction(
            label: 'Batal',
            onPressed: () => repo.delete(id),
          ),
        ),
      );
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus transaksi ini?'),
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
    if (!(confirmed ?? false) || !mounted) return;

    final repo = ref.read(transactionRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    await repo.delete(existing.id);
    messenger.showSnackBar(
      SnackBar(
        content: const Text('Transaksi dihapus'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Batal',
          onPressed: () => repo.restore(existing),
        ),
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amountColor =
        _isIncome ? theme.colorScheme.primary : theme.colorScheme.error;
    final categories =
        ref.watch(categoriesByTypeProvider(widget.type)).asData?.value ??
            const <TransactionCategory>[];
    final selectedCategoryId = _resolveCategoryId(categories);

    return Scaffold(
      // Keypad tidak ikut terdorong saat keyboard catatan muncul.
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        title: Text(_isEditing ? 'Ubah transaksi' : _typeLabel),
        actions: [
          if (_isEditing)
            IconButton(
              tooltip: 'Hapus',
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Jumlah', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Text(
                    formatRupiah(_amount),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: amountColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final value in _quickAmounts)
                        ActionChip(
                          label: Text('${value ~/ 1000} rb'),
                          onPressed: () => _setAmount(value),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text('Kategori', style: theme.textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final category in categories)
                        ChoiceChip(
                          label: Text(category.name),
                          selected: category.id == selectedCategoryId,
                          onSelected: (_) =>
                              setState(() => _categoryId = category.id),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Kelola'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) =>
                                CategoriesPage(initialType: widget.type),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _note,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Catatan (opsional)',
                      hintText:
                          _isIncome ? 'Contoh: jual rokok' : 'Contoh: beli gas',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ReceiptPhotoField(
                    photoPath: _photoPath,
                    onChanged: (path) => setState(() => _photoPath = path),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AmountKeypad(onKey: _onKey),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _amount > 0 && !_saving ? _save : null,
                    child: Text(_isEditing ? 'Simpan perubahan' : 'Simpan'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}