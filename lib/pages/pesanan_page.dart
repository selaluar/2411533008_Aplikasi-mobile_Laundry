import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/pages/pesanan_detail_page.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/theme.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/widgets/nota_card.dart';
import 'package:isihlaundry_3008/widgets/state_views.dart';
import 'package:isihlaundry_3008/widgets/status_chip.dart';
import 'package:provider/provider.dart';

/// Tab Pesanan: daftar pesanan milik pengguna dari SQLite.
/// Gesture: geser ke kiri = hapus, tekan lama = ubah status.
class PesananPage extends StatefulWidget {
  const PesananPage({super.key});

  @override
  State<PesananPage> createState() => _PesananPageState();
}

class _PesananPageState extends State<PesananPage> {
  StatusPesanan? _filter; // null = semua status

  void _bukaDetail(Pesanan pesanan) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PesananDetailPage(pesanan: pesanan),
      ),
    );
  }

  void _hapus(Pesanan pesanan) {
    final provider = context.read<PesananProvider>();
    provider.hapus(pesanan);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Pesanan ${pesanan.namaPelanggan} dihapus'),
          action: SnackBarAction(
            label: 'Urungkan',
            onPressed: () => provider.kembalikan(pesanan),
          ),
        ),
      );
  }

  /// Tekan lama: pilih status baru lewat bottom sheet.
  Future<void> _pilihStatus(Pesanan pesanan) async {
    final provider = context.read<PesananProvider>();
    final status = await showModalBottomSheet<StatusPesanan>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text('Ubah status pesanan ${pesanan.namaPelanggan}',
                  style: Theme.of(sheetContext).textTheme.titleMedium),
            ),
            for (final s in StatusPesanan.values)
              ListTile(
                leading: Icon(StatusChip.ikon(s), color: StatusChip.warna(s)),
                title: Text(s.label),
                trailing: s == pesanan.status ? const Icon(Icons.check) : null,
                onTap: () => Navigator.pop(sheetContext, s),
              ),
          ],
        ),
      ),
    );
    if (status != null && pesanan.id != null) {
      await provider.ubahStatus(pesanan.id!, status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PesananProvider>();
    final semua = provider.items;
    final daftar = _filter == null
        ? semua.toList()
        : semua.where((p) => p.status == _filter).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Pesanan')),
      body: semua.isEmpty
          ? const EmptyView(
              icon: Icons.receipt_long_outlined,
              title: 'Belum ada pesanan',
              message:
                  'Pilih layanan di tab Layanan, lalu tekan "Simpan pesanan".',
            )
          : Column(
              children: [
                _Ringkasan(pesanan: semua),
                SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    children: [
                      for (final s in <StatusPesanan?>[null, ...StatusPesanan.values])
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Center(
                            child: ChoiceChip(
                              label: Text(s == null
                                  ? 'Semua (${semua.length})'
                                  : '${s.label} (${semua.where((p) => p.status == s).length})'),
                              selected: _filter == s,
                              onSelected: (_) => setState(() => _filter = s),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Geser ke kiri untuk menghapus, tekan lama untuk ubah status',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Expanded(
                  child: daftar.isEmpty
                      ? EmptyView(
                          icon: Icons.filter_alt_off,
                          title: 'Tidak ada pesanan berstatus ${_filter!.label}',
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(top: 4, bottom: 16),
                          itemCount: daftar.length,
                          itemBuilder: (context, index) {
                            final pesanan = daftar[index];
                            return Dismissible(
                              key: ValueKey(pesanan.id),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                margin: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: Theme.of(context).colorScheme.error,
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: Icon(Icons.delete,
                                    color: Theme.of(context).colorScheme.onError),
                              ),
                              onDismissed: (_) => _hapus(pesanan),
                              child: NotaCard(
                                pesanan: pesanan,
                                onTap: () => _bukaDetail(pesanan),
                                onLongPress: () => _pilihStatus(pesanan),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}

/// Kartu navy "Ringkasan hari ini" (prototipe UI): nota masuk hari ini,
/// cucian siap diambil, dan uang masuk hari ini. Dihitung dari data
/// PesananProvider, jadi ikut berubah saat pesanan ditambah atau dihapus.
class _Ringkasan extends StatelessWidget {
  const _Ringkasan({required this.pesanan});

  final List<Pesanan> pesanan;

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    final hariIni = pesanan
        .where((p) =>
            p.dibuatAt.year == sekarang.year &&
            p.dibuatAt.month == sekarang.month &&
            p.dibuatAt.day == sekarang.day)
        .toList();
    final siapDiambil =
        pesanan.where((p) => p.status == StatusPesanan.selesai).length;
    final uangMasuk = hariIni.fold<int>(0, (total, p) => total + p.total);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
      decoration: BoxDecoration(
        color: Warna.navy,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan hari ini',
            style: TextStyle(color: Color(0xFFC9D8EE), fontSize: 13),
          ),
          const SizedBox(height: 8),
          IntrinsicHeight(
            child: Row(
              children: [
                _Angka(nilai: '${hariIni.length}', label: 'nota masuk'),
                const VerticalDivider(color: Color(0xFF3A5A8C), width: 24),
                _Angka(nilai: '$siapDiambil', label: 'siap diambil'),
                const VerticalDivider(color: Color(0xFF3A5A8C), width: 24),
                _Angka(nilai: rupiah(uangMasuk), label: 'uang masuk'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Angka extends StatelessWidget {
  const _Angka({required this.nilai, required this.label});

  final String nilai;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // FittedBox: nominal rupiah yang panjang mengecil, tidak terpotong
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              nilai,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            label,
            style: const TextStyle(color: Color(0xFFC9D8EE), fontSize: 12),
          ),
        ],
      ),
    );
  }
}
