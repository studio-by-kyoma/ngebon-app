import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/currency.dart';
import '../data/transaction_repository.dart';
import '../domain/amount_input.dart';
import 'widgets/amount_keypad.dart';
import '../../categories/data/category_repository.dart';
import '../../categories/presentation/categories_page.dart';

class TransactionFormPage extends ConsumerStatefulWidget {
  const TransactionFormPage({super.key, required this.type});

  final TransactionType type;

  @override
  ConsumerState<TransactionFormPage> createState() =>
      _TransactionFormPageState();
}

class _TransactionFormPageState extends ConsumerState<TransactionFormPage> {
  static const _quickAmounts = [5000, 10000, 20000, 50000, 100000];

  final _note = TextEditingController();
  String _digits = '';
  bool _saving = false;

  int? _categoryId;

  int? _resolveCategoryId(List<TransactionCategory> categories) {
    return _categoryId ?? (categories.isEmpty ? null : categories.first.id);
  }

  int get _amount => amountOf(_digits);
  bool get _isIncome => widget.type == TransactionType.income;
  String get _title => _isIncome ? 'Uang masuk' : 'Uang keluar';

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _onKey(String key) => setState(() => _digits = pressKey(_digits, key));

  void _setAmount(int value) => setState(() => _digits = value.toString());

  Future<void> _save() async {
    if (_amount <= 0 || _saving) return;
    setState(() => _saving = true);

    final note = _note.text.trim();
    final categories =
    ref.read(categoriesByTypeProvider(widget.type)).asData?.value ??
        const <TransactionCategory>[];
    await ref.read(transactionRepositoryProvider).add(
          type: widget.type,
          amount: _amount,
          categoryId: _resolveCategoryId(categories),
          note: note.isEmpty ? null : note,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$_title ${formatRupiah(_amount)} disimpan')),
    );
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
      appBar: AppBar(title: Text(_title)),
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
                  TextField(
                    controller: _note,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      labelText: 'Catatan (opsional)',
                      hintText: _isIncome
                          ? 'Contoh: jual rokok'
                          : 'Contoh: beli gas',
                      border: const OutlineInputBorder(),
                    ),
                  ),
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
                          onSelected: (_) => setState(() => _categoryId = category.id),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Kelola'),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => CategoriesPage(initialType: widget.type),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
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
                    child: const Text('Simpan'),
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