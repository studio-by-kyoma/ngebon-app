import 'package:material_ui/material_ui.dart';

import 'features/home/presentation/home_page.dart';

class NgebonApp extends StatelessWidget {
  const NgebonApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ngebon',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1B8A5A),
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}