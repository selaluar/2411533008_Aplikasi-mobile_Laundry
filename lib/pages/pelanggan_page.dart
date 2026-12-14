import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/pages/pesanan_detail_page.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/theme.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/utils/laporan.dart';
import 'package:isihlaundry_3008/utils/whatsapp.dart';
import 'package:isihlaundry_3008/widgets/nota_card.dart';
import 'package:isihlaundry_3008/widgets/state_views.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Inisial nama untuk avatar: "Rina Marlina" -> "RM".
String inisial(String nama) {
  final kata = nama.trim().split(RegExp(r'\s+')).where((k) => k.isNotEmpty);
  return kata.take(2).map((k) => k[0].toUpperCase()).join();
}

/// Daftar pelanggan yang dikumpulkan dari pesanan di SQLite.
class PelangganPage extends StatelessWidget {
  const PelangganPage({super.key});

  @override
  Widget build(BuildContext context) {
    final pelanggan =
        kelompokkanPelanggan(context.watch<PesananProvider>().items.toList());

    return Scaffold(
      appBar: AppBar(title: Text('Pelanggan (${pelanggan.length})')),
      body: pelanggan.isEmpty
          ? const EmptyView(
              icon: Icons.people_outline,
              title: 'Belum ada pelanggan',
              message: 'Pelanggan tercatat otomatis dari pesanan yang disimpan.',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: pelanggan.length,
              itemBuilder: (context, index) {
                final p = pelanggan[index];
                return Card(
                  margin:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Warna.navy,
                      foregroundColor: Colors.white,
                      child: Text(inisial(p.nama)),
                    ),
                    title: Text(p.nama,
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      '${p.jumlahNota} nota · terakhir ${tanggal(p.terakhir)}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(rupiah(p.totalBelanja),
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        if (p.belumLunas > 0)
                          Text('Belum lunas ${rupiah(p.belumLunas)}',
                              style: const TextStyle(
                                  color: Warna.belumLunas, fontSize: 12)),
                      ],
                    ),
                    // Nama pelanggan dikirim lewat constructor
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            PelangganDetailPage(nama: p.nama),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// Riwayat nota satu pelanggan. Data dibaca ulang dari PesananProvider,
/// jadi ikut berubah bila status atau pembayaran diubah.
class PelangganDetailPage extends StatelessWidget {
  const PelangganDetailPage({super.key, required this.nama});

  final String nama;

  Future<void> _chat(BuildContext context, RingkasanPelanggan p) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = waUri(p.noHp, 'Halo ${p.nama}, ini dari $namaToko.');
    var terbuka = false;
    if (uri != null) {
      try {
        terbuka = await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        terbuka = false;
      }
    }
    if (!terbuka) {
      messenger.showSnackBar(
        const SnackBar(content: Text('WhatsApp tidak bisa dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final semua =
        kelompokkanPelanggan(context.watch<PesananProvider>().items.toList());
    final kunci = nama.trim().toLowerCase();
    final cocok = semua.where((p) => p.nama.toLowerCase() == kunci);
    // Semua nota pelanggan ini bisa sudah dihapus
    final p = cocok.isEmpty ? null : cocok.first;

    return Scaffold(
      appBar: AppBar(
        title: Text(nama),
        actions: [
          if (p != null && p.noHp.isNotEmpty)
            IconButton(
              tooltip: 'Chat WhatsApp',
              icon: const Icon(Icons.chat_outlined),
              onPressed: () => _chat(context, p),
            ),
        ],
      ),
      body: p == null
          ? const EmptyView(
              icon: Icons.receipt_long_outlined,
              title: 'Tidak ada nota',
            )
          : ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: p.pesanan.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Text(
                      '${p.jumlahNota} nota · total ${rupiah(p.totalBelanja)}'
                      '${p.noHp.isEmpty ? '' : ' · ${p.noHp}'}',
                    ),
                  );
                }
                final pesanan = p.pesanan[index - 1];
                return NotaCard(
                  pesanan: pesanan,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          PesananDetailPage(pesanan: pesanan),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
