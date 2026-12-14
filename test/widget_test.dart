import 'package:flutter_test/flutter_test.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('menampilkan halaman beranda', (tester) async {
    await pumpNgebonApp(tester);
    expect(find.text('Ngebon'), findsOneWidget);
  });
}