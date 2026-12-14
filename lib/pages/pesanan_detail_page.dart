import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/utils/whatsapp.dart';
import 'package:isihlaundry_3008/widgets/layanan_image.dart';
import 'package:isihlaundry_3008/widgets/status_chip.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

/// Rincian satu pesanan. Pesanan dikirim lewat constructor; versi terbaru
/// (misalnya setelah status diubah) dibaca dari PesananProvider.
class PesananDetailPage extends StatelessWidget {
  const PesananDetailPage({super.key, required this.pesanan});

  final Pesanan pesanan;

  Future<void> _hapus(BuildContext context, Pesanan data) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus pesanan?'),
        content: Text(
            'Pesanan ${data.namaPelanggan} (${data.namaLayanan}) akan dihapus dari HP ini.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (ya != true || !context.mounted) return;
    final provider = context.read<PesananProvider>();
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    await provider.hapus(data);
    messenger.showSnackBar(
      SnackBar(content: Text('Pesanan ${data.namaPelanggan} dihapus')),
    );
  }

  /// Membuka WhatsApp pelanggan dengan pesan sesuai status cucian.
  Future<void> _kabari(BuildContext context, Pesanan data) async {
    final messenger = ScaffoldMessenger.of(context);
    final uri = waUri(data.noHp, pesanKabar(data));
    if (uri == null) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Nomor HP pelanggan tidak valid.')),
      );
      return;
    }
    var terbuka = false;
    try {
      // externalApplication: dibuka di aplikasi WhatsApp, bukan di dalam app
      terbuka = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      terbuka = false;
    }
    if (!terbuka) {
      messenger.showSnackBar(
        const SnackBar(content: Text('WhatsApp tidak bisa dibuka di HP ini.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final data =
        context.watch<PesananProvider>().byId(pesanan.id ?? -1) ?? pesanan;
    final berikutnya = data.status.berikutnya;
    final lewatTarget = data.status == StatusPesanan.dicuci &&
        DateTime.now().isAfter(data.targetSelesai);

    return Scaffold(
      appBar: AppBar(
        title: Text('Nota #${(data.id ?? 0).toString().padLeft(4, '0')}'),
        actions: [
          IconButton(
            tooltip: 'Hapus pesanan',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _hapus(context, data),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 3 / 1.4,
              child: LayananImage(
                url: data.gambar,
                semanticLabel: 'Gambar ${data.namaLayanan}',
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(data.namaPelanggan,
                    style: theme.textTheme.headlineSmall),
              ),
              StatusChip(status: data.status),
            ],
          ),
          if (data.noHp.isNotEmpty)
            Text(data.noHp, style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          _StatusLangkah(status: data.status),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Baris('Layanan', data.namaLayanan),
                  _Baris('Lama pengerjaan', data.durasi),
                  _Baris('Jumlah', '${angka(data.jumlah)} ${data.satuan}'),
                  _Baris('Harga', '${rupiah(data.harga)} / ${data.satuan}'),
                  if (data.biayaTambah > 0)
                    _Baris('Biaya ${data.durasi}',
                        '+${rupiah(data.biayaTambah)} / ${data.satuan}'),
                  const Divider(),
                  _Baris('Total', rupiah(data.total), tebal: true),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Pembayaran'),
                      PembayaranChip(lunas: data.lunas),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Tombol pembayaran: Belum lunas -> Lunas (dan sebaliknya)
              OutlinedButton.icon(
                onPressed: () => context
                    .read<PesananProvider>()
                    .ubahPembayaran(data.id!, !data.lunas),
                icon: Icon(data.lunas ? Icons.undo : Icons.payments_outlined),
                label: Text(data.lunas ? 'Tandai belum lunas' : 'Tandai lunas'),
              ),
              if (data.noHp.isNotEmpty)
                OutlinedButton.icon(
                  onPressed: () => _kabari(context, data),
                  icon: const Icon(Icons.chat_outlined),
                  label: const Text('Kabari via WhatsApp'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _Baris('Masuk', tanggal(data.dibuatAt)),
                  _Baris('Target selesai', tanggal(data.targetSelesai),
                      warna: lewatTarget ? theme.colorScheme.error : null),
                  if (lewatTarget)
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text('Lewat target',
                          style: TextStyle(color: theme.colorScheme.error)),
                    ),
                  if (data.catatan.isNotEmpty) ...[
                    const Divider(),
                    _Baris('Catatan', data.catatan),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: berikutnya == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48)),
                  onPressed: () => context
                      .read<PesananProvider>()
                      .ubahStatus(data.id!, berikutnya),
                  icon: Icon(StatusChip.ikon(berikutnya)),
                  label: Text('Tandai ${berikutnya.label}'),
                ),
              ),
            ),
    );
  }
}

/// Tiga langkah status: Dicuci -> Selesai -> Diambil.
class _StatusLangkah extends StatelessWidget {
  const _StatusLangkah({required this.status});

  final StatusPesanan status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (final s in StatusPesanan.values) ...[
          Expanded(
            child: Column(
              children: [
                // Animasi implicit: lingkaran berubah warna saat status maju
                AnimatedContainer(
                  duration: const Duration(milliseconds: 400),
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: s.index <= status.index
                        ? StatusChip.warna(s)
                        : scheme.surfaceContainerHighest,
                  ),
                  child: Icon(
                    StatusChip.ikon(s),
                    size: 20,
                    color: s.index <= status.index
                        ? Colors.white
                        : scheme.outline,
                  ),
                ),
                const SizedBox(height: 4),
                Text(s.label, style: const TextStyle(fontSize: 12)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Baris extends StatelessWidget {
  const _Baris(this.label, this.nilai, {this.tebal = false, this.warna});

  final String label;
  final String nilai;
  final bool tebal;
  final Color? warna;

  @override
  Widget build(BuildContext context) {
    final gaya = TextStyle(
      fontWeight: tebal ? FontWeight.w700 : FontWeight.normal,
      fontSize: tebal ? 16 : 14,
      color: warna,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: gaya)),
          const SizedBox(width: 12),
          Flexible(child: Text(nilai, textAlign: TextAlign.right, style: gaya)),
        ],
      ),
    );
  }
}
