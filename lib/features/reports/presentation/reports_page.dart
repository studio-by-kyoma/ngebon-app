import 'package:material_ui/material_ui.dart';

class ReportsPage extends StatelessWidget {
  const ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan')),
      body: const Center(
        child: Text('Laporan harian dan bulanan akan tampil di sini.'),
      ),
    );
  }
}