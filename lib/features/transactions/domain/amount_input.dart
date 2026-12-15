const backspaceKey = 'backspace';
const maxAmountDigits = 12;

/// Mengolah tombol keypad. [current] berisi angka saja, tanpa titik.
String pressKey(String current, String key) {
  if (key == backspaceKey) {
    return current.isEmpty ? current : current.substring(0, current.length - 1);
  }
  final next = (current + key).replaceFirst(RegExp(r'^0+'), '');
  if (next.length > maxAmountDigits) return current;
  return next;
}

int amountOf(String digits) => digits.isEmpty ? 0 : int.parse(digits);