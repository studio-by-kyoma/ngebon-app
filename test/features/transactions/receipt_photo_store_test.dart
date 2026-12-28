import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/features/transactions/data/receipt_photo_store.dart';

void main() {
  final now = DateTime.fromMillisecondsSinceEpoch(1766900000000);

  test('nama file memakai waktu dan ekstensi asli', () {
    expect(receiptFileName(now, '/tmp/IMG_001.JPG'), 'receipt_1766900000000.jpg');
    expect(receiptFileName(now, '/tmp/photo.png'), 'receipt_1766900000000.png');
  });

  test('default .jpg kalau tidak ada ekstensi', () {
    expect(receiptFileName(now, '/tmp/photo'), 'receipt_1766900000000.jpg');
  });
}