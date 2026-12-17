import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_transactions.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('menampilkan tombol catat cepat dari transaksi berulang',
      (tester) async {
    await pumpNgebonApp(
      tester,
      transactions: [
        fakeTransaction(id: 1, note: 'Jual rokok'),
        fakeTransaction(id: 2, note: 'Jual rokok'),
      ],
    );
    await tester.pump();

    expect(find.text('Catat cepat'), findsOneWidget);
    expect(find.text('Jual rokok · Rp20.000'), findsOneWidget);
  });

  testWidgets('bagian catat cepat tersembunyi kalau belum ada pola',
      (tester) async {
    await pumpNgebonApp(tester);
    await tester.pump();

    expect(find.text('Catat cepat'), findsNothing);
  });
}