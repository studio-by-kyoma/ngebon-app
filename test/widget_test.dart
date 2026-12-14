import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ngebon/app.dart';

void main() {
  testWidgets('menampilkan halaman beranda', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NgebonApp()));
    expect(find.text('Ngebon'), findsOneWidget);
  });
}