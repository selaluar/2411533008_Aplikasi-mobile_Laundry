import 'package:flutter/material.dart';

/// Gambar layanan dari internet, lengkap dengan loading state dan error state.
class LayananImage extends StatelessWidget {
  const LayananImage({
    super.key,
    required this.url,
    this.cacheWidth,
    this.semanticLabel,
  });

  final String url;

  /// Lebar (pixel) saat gambar di-decode. Gambar kecil cukup di-decode kecil
  /// agar memory yang dipakai lebih sedikit.
  final int? cacheWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      cacheWidth: cacheWidth,
      semanticLabel: semanticLabel,
      // Loading state: tampil selama gambar masih diunduh
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child; // unduhan selesai
        final total = progress.expectedTotalBytes;
        return ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              // null = berputar terus bila ukuran file tidak diketahui
              value: total == null
                  ? null
                  : progress.cumulativeBytesLoaded / total,
            ),
          ),
        );
      },
      // Error state: URL salah atau tidak ada koneksi -> aset lokal
      errorBuilder: (context, error, stackTrace) {
        return Image.asset('assets/images/placeholder.png', fit: BoxFit.cover);
      },
    );
  }
}
