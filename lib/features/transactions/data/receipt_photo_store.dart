import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// "receipt_1766900000000.jpg"
String receiptFileName(DateTime now, String sourcePath) {
  final extension = p.extension(sourcePath).toLowerCase();
  return 'receipt_${now.millisecondsSinceEpoch}'
      '${extension.isEmpty ? '.jpg' : extension}';
}

class ReceiptPhotoStore {
  ReceiptPhotoStore({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  /// Mengambil foto lalu menyalinnya ke folder aplikasi.
  /// Mengembalikan path file baru, atau null kalau dibatalkan.
  Future<String?> pick(ImageSource source) async {
    final picked = await _picker.pickImage(
      source: source,
      maxWidth: 1600,
      imageQuality: 70,
    );
    if (picked == null) return null;

    final baseDir = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(baseDir.path, 'receipts'));
    await dir.create(recursive: true);

    final target = p.join(dir.path, receiptFileName(DateTime.now(), picked.path));
    await picked.saveTo(target);
    return target;
  }
}

final receiptPhotoStoreProvider = Provider<ReceiptPhotoStore>(
  (ref) => ReceiptPhotoStore(),
);