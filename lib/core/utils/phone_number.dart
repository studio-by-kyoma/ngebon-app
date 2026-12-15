/// Mengubah nomor HP Indonesia ke format internasional tanpa '+',
/// misalnya "0812-3456-7890" menjadi "6281234567890".
/// Mengembalikan null kalau formatnya tidak valid.
String? normalizeIndonesianPhone(String input) {
  final digits = input.replaceAll(RegExp(r'[^0-9]'), '');

  final String national;
  if (digits.startsWith('62')) {
    national = digits.substring(2);
  } else if (digits.startsWith('0')) {
    national = digits.substring(1);
  } else if (digits.startsWith('8')) {
    national = digits;
  } else {
    return null;
  }

  if (!national.startsWith('8')) return null;
  if (national.length < 9 || national.length > 12) return null;
  return '62$national';
}

/// Mengubah "6281234567890" menjadi "081234567890" untuk ditampilkan.
String formatPhoneForDisplay(String normalized) {
  if (normalized.startsWith('62')) return '0${normalized.substring(2)}';
  return normalized;
}