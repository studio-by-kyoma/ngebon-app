import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_transactions.dart';
import '../../helpers/pump_app.dart';
import 'package:ngebon/core/database/app_database.dart';

void main() {
  testWidgets('kartu ringkasan menampilkan saldo hari ini', (tester) async {
    await pumpNgebonApp(
      tester,
      transactions: [
        fakeTransaction(id: 1, amount: 20000),
        fakeTransaction(id: 2, type: TransactionType.expense, amount: 5000),
      ],
    );
    await tester.pump();

    expect(find.text('Hari ini · 2 transaksi'), findsOneWidget);
    expect(find.text('Rp15.000'), findsOneWidget);
    expect(find.text('Rp20.000'), findsOneWidget);
    expect(find.text('Rp5.000'), findsOneWidget);
  });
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