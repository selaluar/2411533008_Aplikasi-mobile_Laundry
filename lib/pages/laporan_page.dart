import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/theme.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/utils/laporan.dart';
import 'package:isihlaundry_3008/widgets/state_views.dart';
import 'package:isihlaundry_3008/widgets/status_chip.dart';
import 'package:provider/provider.dart';

/// Laporan pendapatan dari pesanan di SQLite. Dihitung ulang setiap kali
/// PesananProvider berubah (context.watch), jadi selalu terbaru.
class LaporanPage extends StatelessWidget {
  const LaporanPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final daftar = context.watch<PesananProvider>().items.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Laporan pendapatan')),
      body: daftar.isEmpty
          ? const EmptyView(
              icon: Icons.bar_chart,
              title: 'Belum ada data',
              message: 'Laporan muncul setelah ada pesanan yang disimpan.',
            )
          : _isi(theme, RingkasanLaporan.dari(daftar, DateTime.now())),
    );
  }

  Widget _isi(ThemeData theme, RingkasanLaporan laporan) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Kartu navy: total uang masuk
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Warna.navy,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Total uang masuk',
                  style: TextStyle(color: Color(0xFFC9D8EE))),
              const SizedBox(height: 4),
              Text(
                rupiah(laporan.pendapatanTotal),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Text('Dari semua pesanan yang sudah lunas',
                  style: TextStyle(color: Color(0xFFC9D8EE), fontSize: 12)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _Kotak(label: 'Hari ini', nilai: rupiah(laporan.pendapatanHariIni)),
            const SizedBox(width: 12),
            _Kotak(label: '7 hari terakhir', nilai: rupiah(laporan.pendapatan7Hari)),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          color: Warna.belumLunasMuda,
          child: ListTile(
            leading: const Icon(Icons.schedule, color: Warna.belumLunas),
            title: Text(
              'Belum dibayar: ${rupiah(laporan.belumDibayar)}',
              style: const TextStyle(
                color: Warna.belumLunas,
                fontWeight: FontWeight.w700,
              ),
            ),
            subtitle: Text(
              '${laporan.jumlahBelumLunas} nota masih "Bayar nanti"',
              style: const TextStyle(color: Warna.belumLunas),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Text('Nota per status', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: [
              for (final s in StatusPesanan.values)
                ListTile(
                  leading: StatusChip(status: s),
                  title: Text('${laporan.perStatus[s] ?? 0} nota'),
                ),
            ],
          ),
        ),
        if (laporan.layananTerlaris.isNotEmpty) ...[
          const SizedBox(height: 20),
          Text('Layanan terlaris', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                for (final (i, entry) in laporan.layananTerlaris.indexed)
                  ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(entry.key),
                    trailing: Text('${entry.value} nota'),
                  ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _Kotak extends StatelessWidget {
  const _Kotak({required this.label, required this.nilai});

  final String label;
  final String nilai;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  nilai,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
