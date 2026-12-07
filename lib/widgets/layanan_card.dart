import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/layanan.dart';
import 'package:isihlaundry_3008/pages/layanan_detail_page.dart';
import 'package:isihlaundry_3008/utils/format.dart';
import 'package:isihlaundry_3008/widgets/layanan_hero.dart';
import 'package:isihlaundry_3008/widgets/layanan_image.dart';

/// Membuka detail layanan. Data dikirim lewat constructor LayananDetailPage.
void bukaDetail(BuildContext context, Layanan layanan) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => LayananDetailPage(layanan: layanan),
    ),
  );
}

/// Kartu layanan untuk tampilan grid.
class LayananGridCard extends StatelessWidget {
  const LayananGridCard({super.key, required this.layanan});

  final Layanan layanan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => bukaDetail(context, layanan),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  LayananHero(
                    layananId: layanan.id,
                    child: LayananImage(url: layanan.gambar, cacheWidth: 400),
                  ),
                  if (layanan.populer)
                    const Positioned(top: 6, left: 6, child: _PopulerBadge()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    layanan.nama,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    '${rupiah(layanan.harga)} / ${layanan.satuan}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Baris layanan untuk tampilan list.
class LayananTile extends StatelessWidget {
  const LayananTile({super.key, required this.layanan});

  final Layanan layanan;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      onTap: () => bukaDetail(context, layanan),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 64,
          height: 64,
          child: LayananHero(
            layananId: layanan.id,
            child: LayananImage(url: layanan.gambar, cacheWidth: 200),
          ),
        ),
      ),
      title: Text(layanan.nama),
      subtitle: Text(layanan.kelompok),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            rupiah(layanan.harga),
            style: theme.textTheme.titleSmall
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          Text('per ${layanan.satuan}', style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _PopulerBadge extends StatelessWidget {
  const _PopulerBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFFFB300),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Text(
        'Populer',
        style: TextStyle(
            color: Colors.black, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}
