import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/pages/pesanan_detail_page.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/utils/format.dart';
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
                                color: Theme.of(context).colorScheme.error,
                                alignment: Alignment.centerRight,
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 24),
                                child: Icon(Icons.delete,
                                    color: Theme.of(context).colorScheme.onError),
                              ),
                              onDismissed: (_) => _hapus(pesanan),
                              child: _PesananTile(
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

class _PesananTile extends StatelessWidget {
  const _PesananTile({
    required this.pesanan,
    required this.onTap,
    required this.onLongPress,
  });

  final Pesanan pesanan;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: onTap,
      onLongPress: onLongPress,
      leading: CircleAvatar(
        backgroundColor: StatusChip.warna(pesanan.status),
        foregroundColor: Colors.white,
        child: Icon(StatusChip.ikon(pesanan.status)),
      ),
      title: Text(
        '${pesanan.namaPelanggan} · ${pesanan.namaLayanan}',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '${angka(pesanan.jumlah)} ${pesanan.satuan} · ${pesanan.durasi}\n'
        '${tanggal(pesanan.dibuatAt)}',
      ),
      isThreeLine: true,
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(rupiah(pesanan.total),
              style: theme.textTheme.titleSmall
                  ?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          StatusChip(status: pesanan.status),
        ],
      ),
    );
  }
}
