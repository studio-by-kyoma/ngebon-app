import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/core/utils/date_format.dart';

void main() {
  final now = DateTime(2026, 12, 17, 10, 30);

  test('hari ini dan kemarin', () {
    expect(formatDayLabel(DateTime(2026, 12, 17, 7), now: now), 'Hari ini');
    expect(formatDayLabel(DateTime(2026, 12, 16, 23), now: now), 'Kemarin');
  });

  test('tanggal lain memakai nama hari dan bulan', () {
    expect(
      formatDayLabel(DateTime(2026, 12, 14), now: now),
      'Senin, 14 Des 2026',
    );
  });

  test('formatTime memakai dua digit', () {
    expect(formatTime(DateTime(2026, 1, 1, 8, 5)), '08:05');
    expect(formatTime(DateTime(2026, 1, 1, 21, 30)), '21:30');
  });
}