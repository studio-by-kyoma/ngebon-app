import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/features/shell/presentation/app_shell.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('pindah ke tab Kasbon saat diketuk', (tester) async {
    await pumpNgebonApp(tester);
    final container =
        ProviderScope.containerOf(tester.element(find.byType(AppShell)));
    expect(container.read(currentTabProvider), 0);

    await tester.tap(find.text('Kasbon').first);
    await tester.pump();

    expect(container.read(currentTabProvider), 1);
  });

  testWidgets('tombol mikrofon menampilkan info fitur suara', (tester) async {
    await pumpNgebonApp(tester);

    await tester.tap(find.byTooltip('Catat pakai suara'));
    await tester.pumpAndSettle();

    expect(find.text('Fitur ini sedang disiapkan.'), findsOneWidget);
  });
}