import 'package:material_ui/material_ui.dart';

class KasbonPage extends StatelessWidget {
  const KasbonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kasbon')),
      body: const Center(
        child: Text('Daftar pelanggan dan kasbon akan tampil di sini.'),
      ),
    );
  }
}