import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/pages/layanan_page.dart';
import 'package:isihlaundry_3008/pages/pesanan_page.dart';
import 'package:isihlaundry_3008/pages/profil_page.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:provider/provider.dart';

/// Halaman utama setelah login: tiga tab di menu bawah.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    // Badge: jumlah pesanan yang belum diambil (state bersama Provider)
    final aktif = context.watch<PesananProvider>().jumlahAktif;

    return Scaffold(
      // IndexedStack: setiap tab tetap hidup, posisi scroll tidak hilang
      body: IndexedStack(
        index: _tab,
        children: const [LayananPage(), PesananPage(), ProfilPage()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (index) => setState(() => _tab = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.local_laundry_service_outlined),
            selectedIcon: Icon(Icons.local_laundry_service),
            label: 'Layanan',
          ),
          NavigationDestination(
            icon: Badge(
              isLabelVisible: aktif > 0,
              label: Text('$aktif'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            selectedIcon: Badge(
              isLabelVisible: aktif > 0,
              label: Text('$aktif'),
              child: const Icon(Icons.receipt_long),
            ),
            label: 'Pesanan',
            tooltip: 'Pesanan ($aktif belum diambil)',
          ),
          const NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
