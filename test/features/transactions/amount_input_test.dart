import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/features/transactions/domain/amount_input.dart';

void main() {
  test('menambah angka dan tombol 000', () {
    var digits = '';
    digits = pressKey(digits, '2');
    digits = pressKey(digits, '5');
    digits = pressKey(digits, '000');
    expect(amountOf(digits), 25000);
  });

  test('nol di depan diabaikan', () {
    expect(pressKey('', '0'), '');
    expect(pressKey('', '000'), '');
  });

  test('backspace menghapus angka terakhir', () {
    expect(pressKey('2500', backspaceKey), '250');
    expect(pressKey('', backspaceKey), '');
  });

  test('tidak melebihi batas digit', () {
    final full = '9' * maxAmountDigits;
    expect(pressKey(full, '1'), full);
  });

  test('amountOf untuk input kosong adalah 0', () {
    expect(amountOf(''), 0);
  });
}