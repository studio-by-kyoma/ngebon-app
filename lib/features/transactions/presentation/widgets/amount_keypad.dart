import 'package:material_ui/material_ui.dart';

import '../../domain/amount_input.dart';

class AmountKeypad extends StatelessWidget {
  const AmountKeypad({super.key, required this.onKey});

  final ValueChanged<String> onKey;

  static const _keys = [
    '1', '2', '3',
    '4', '5', '6',
    '7', '8', '9',
    '000', '0', backspaceKey,
  ];

  @override
  Widget build(BuildContext context) {
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 2.2,
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      children: [
        for (final key in _keys) _KeyButton(keyValue: key, onKey: onKey),
      ],
    );
  }
}

class _KeyButton extends StatelessWidget {
  const _KeyButton({required this.keyValue, required this.onKey});

  final String keyValue;
  final ValueChanged<String> onKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isBackspace = keyValue == backspaceKey;

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => onKey(keyValue),
        child: Center(
          child: isBackspace
              ? const Icon(Icons.backspace_outlined, semanticLabel: 'Hapus')
              : Text(keyValue, style: theme.textTheme.headlineSmall),
        ),
      ),
    );
  }
}