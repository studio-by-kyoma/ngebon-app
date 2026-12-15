import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/utils/phone_number.dart';

void main() {
  group('normalizeIndonesianPhone', () {
    test('menerima berbagai format yang umum', () {
      expect(normalizeIndonesianPhone('081234567890'), '6281234567890');
      expect(normalizeIndonesianPhone('0812-3456-7890'), '6281234567890');
      expect(normalizeIndonesianPhone('+62 812 3456 7890'), '6281234567890');
      expect(normalizeIndonesianPhone('6281234567890'), '6281234567890');
      expect(normalizeIndonesianPhone('81234567890'), '6281234567890');
    });

    test('menolak nomor yang tidak valid', () {
      expect(normalizeIndonesianPhone(''), isNull);
      expect(normalizeIndonesianPhone('0212345678'), isNull);
      expect(normalizeIndonesianPhone('0812'), isNull);
      expect(normalizeIndonesianPhone('08123456789012345'), isNull);
      expect(normalizeIndonesianPhone('abc'), isNull);
    });
  });

  test('formatPhoneForDisplay mengembalikan format 08', () {
    expect(formatPhoneForDisplay('6281234567890'), '081234567890');
    expect(formatPhoneForDisplay(''), '');
  });
}