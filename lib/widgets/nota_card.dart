import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/theme.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/widgets/status_chip.dart';

/// Kartu pesanan bergaya nota/tiket (prototipe UI): blok biru langit
/// berisi nomor nota di kiri, rincian pesanan di kanan.
class NotaCard extends StatelessWidget {
  const NotaCard({
    super.key,
    required this.pesanan,
    this.onTap,
    this.onLongPress,
  });

  final Pesanan pesanan;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  /// id 7 -> "0007"
  static String nomor(Pesanan pesanan) =>
      (pesanan.id ?? 0).toString().padLeft(4, '0');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final redup = theme.brightness == Brightness.dark
        ? theme.colorScheme.onSurfaceVariant
        : Warna.redup;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        // IntrinsicHeight: blok nomor nota setinggi rincian di kanannya
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: 'Nota ${nomor(pesanan)}',
                excludeSemantics: true,
                child: Container(
                  width: 84,
                  color: Warna.langit,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Nota',
                        style: TextStyle(color: Warna.navy, fontSize: 12),
                      ),
                      Text(
                        nomor(pesanan),
                        style: const TextStyle(
                          color: Warna.tinta,
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              '${pesanan.namaPelanggan} · ${pesanan.namaLayanan}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            rupiah(pesanan.total),
                            style: theme.textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${angka(pesanan.jumlah)} ${pesanan.satuan} · '
                        '${pesanan.durasi}',
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: redup),
                      ),
                      Text(
                        tanggal(pesanan.dibuatAt),
                        style:
                            theme.textTheme.bodySmall?.copyWith(color: redup),
                      ),
                      const SizedBox(height: 8),
                      // Wrap: label turun ke baris baru bila layar sempit
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusChip(status: pesanan.status),
                          PembayaranChip(lunas: pesanan.lunas),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
