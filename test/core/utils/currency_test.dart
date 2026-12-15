import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/utils/currency.dart';

void main() {
  test('formatRupiah memakai titik ribuan', () {
    expect(formatRupiah(0), 'Rp0');
    expect(formatRupiah(500), 'Rp500');
    expect(formatRupiah(5000), 'Rp5.000');
    expect(formatRupiah(20000), 'Rp20.000');
    expect(formatRupiah(1250000), 'Rp1.250.000');
    expect(formatRupiah(-5000), '-Rp5.000');
  });
}