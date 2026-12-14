import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/pages/laporan_page.dart';
import 'package:isihlaundry_3008/pages/pelanggan_page.dart';
import 'package:isihlaundry_3008/providers/layanan_provider.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/providers/settings_provider.dart';
import 'package:isihlaundry_3008/services/auth_service.dart';
import 'package:provider/provider.dart';

// Identitas pembuat aplikasi
const String kNim = '2411533008';
const String kNama = 'Arya Pratama Hendri';

/// Tab Profil: akun, ringkasan pesanan, dan pengaturan yang disimpan
/// dengan shared_preferences.
class ProfilPage extends StatelessWidget {
  const ProfilPage({super.key});

  Future<void> _keluar(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Pesanan yang tersimpan di HP ini tidak dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (ya != true || !context.mounted) return;
    final auth = context.read<AuthService>();
    // Tutup semua halaman di atas AuthGate, lalu logout.
    // AuthGate otomatis menampilkan LoginPage.
    Navigator.of(context).popUntil((route) => route.isFirst);
    await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final settings = context.watch<SettingsProvider>();
    final pesanan = context.watch<PesananProvider>();
    final daftarDurasi = context.watch<LayananProvider>().durasi;
    final email = context.read<AuthService>().currentEmail ?? '-';

    // Pilihan durasi dari API; bila belum dimuat, pakai dua pilihan bawaan
    final pilihanDurasi = daftarDurasi.isEmpty
        ? const {'reguler': 'Reguler', 'express': 'Express'}
        : {for (final d in daftarDurasi) d.id: d.nama};

    return Scaffold(
      appBar: AppBar(title: const Text('Profil & Pengaturan')),
      body: ListView(
        children: [
          const SizedBox(height: 16),
          CircleAvatar(
            radius: 40,
            backgroundColor: theme.colorScheme.primaryContainer,
            child: Image.asset('assets/images/logo.png',
                height: 64, semanticLabel: 'Logo Isih Laundry'),
          ),
          const SizedBox(height: 8),
          Text(email,
              textAlign: TextAlign.center, style: theme.textTheme.titleMedium),
          Text('Akun yang sedang masuk',
              textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                _Ringkasan(label: 'Total pesanan', nilai: pesanan.count),
                const SizedBox(width: 12),
                _Ringkasan(label: 'Belum diambil', nilai: pesanan.jumlahAktif),
              ],
            ),
          ),
          const _Judul('Usaha'),
          ListTile(
            leading: const Icon(Icons.bar_chart),
            title: const Text('Laporan pendapatan'),
            subtitle: const Text('Uang masuk, belum dibayar, layanan terlaris'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const LaporanPage()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.people_outline),
            title: const Text('Pelanggan'),
            subtitle: const Text('Riwayat nota setiap pelanggan'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const PelangganPage()),
            ),
          ),
          const Divider(),
          const _Judul('Pengaturan'),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Mode gelap'),
            value: settings.isDark,
            onChanged: (value) =>
                context.read<SettingsProvider>().setDark(value),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.grid_view),
            title: const Text('Tampilan grid'),
            subtitle: const Text('Layanan ditampilkan dalam beberapa kolom'),
            value: settings.isGrid,
            onChanged: (value) =>
                context.read<SettingsProvider>().setGrid(value),
          ),
          const ListTile(
            leading: Icon(Icons.timer_outlined),
            title: Text('Lama pengerjaan bawaan'),
            subtitle: Text('Dipilih otomatis saat membuat pesanan'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: SegmentedButton<String>(
              segments: [
                for (final entry in pilihanDurasi.entries)
                  ButtonSegment(value: entry.key, label: Text(entry.value)),
              ],
              selected: {settings.durasiBawaan},
              onSelectionChanged: (pilihan) => context
                  .read<SettingsProvider>()
                  .setDurasiBawaan(pilihan.first),
            ),
          ),
          const ListTile(
            leading: Icon(Icons.info_outline),
            title: Text('Pengaturan tersimpan di HP'),
            subtitle: Text('Pilihan tetap ada walaupun aplikasi ditutup.'),
          ),
          const Divider(),
          const _Judul('Tentang'),
          const ListTile(
            leading: Icon(Icons.storefront_outlined),
            title: Text('Laundry Isih Express'),
            subtitle: Text('Padang, Sumatera Barat · Buka 08.00–21.00'),
          ),
          const ListTile(
            leading: Icon(Icons.school_outlined),
            title: Text('$kNama · $kNim'),
            subtitle: Text('Proyek Akhir Aplikasi Mobile · Informatika Unand'),
          ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text('Keluar',
                style: TextStyle(color: theme.colorScheme.error)),
            onTap: () => _keluar(context),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Judul extends StatelessWidget {
  const _Judul(this.teks);

  final String teks;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Text(
        teks,
        style: Theme.of(context)
            .textTheme
            .labelLarge
            ?.copyWith(color: Theme.of(context).colorScheme.primary),
      ),
    );
  }
}

class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.label, required this.nilai});

  final String label;
  final int nilai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text('$nilai',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.w700)),
              Text(label, style: theme.textTheme.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}
