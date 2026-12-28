import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/receipt_photo_store.dart';

class ReceiptPhotoField extends ConsumerWidget {
  const ReceiptPhotoField({
    super.key,
    required this.photoPath,
    required this.onChanged,
  });

  final String? photoPath;
  final ValueChanged<String?> onChanged;

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: const Text('Ambil foto'),
              onTap: () => Navigator.of(context).pop(ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Pilih dari galeri'),
              onTap: () => Navigator.of(context).pop(ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;

    final path = await ref.read(receiptPhotoStoreProvider).pick(source);
    if (path != null) onChanged(path);
  }

  void _view(BuildContext context, String path) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(title: const Text('Foto nota')),
          body: Center(
            child: InteractiveViewer(child: Image.file(File(path))),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final path = photoPath;
    if (path == null) {
      return OutlinedButton.icon(
        icon: const Icon(Icons.receipt_long_outlined),
        label: const Text('Lampirkan foto nota'),
        onPressed: () => _pick(context, ref),
      );
    }

    final colors = Theme.of(context).colorScheme;
    return Row(
      children: [
        GestureDetector(
          onTap: () => _view(context, path),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.file(
              File(path),
              width: 72,
              height: 72,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                width: 72,
                height: 72,
                color: colors.surfaceContainerHighest,
                child: const Icon(Icons.broken_image_outlined),
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        const Expanded(child: Text('Foto nota terlampir')),
        TextButton(
          onPressed: () => _pick(context, ref),
          child: const Text('Ganti'),
        ),
        IconButton(
          tooltip: 'Hapus foto',
          icon: const Icon(Icons.close),
          onPressed: () => onChanged(null),
        ),
      ],
    );
  }
}