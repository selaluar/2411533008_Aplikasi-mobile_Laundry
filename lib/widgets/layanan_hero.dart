import 'package:flutter/material.dart';

/// Hero untuk gambar layanan. Tag dibuat di satu tempat agar gambar di
/// daftar dan di detail memakai tag yang sama untuk layanan yang sama.
class LayananHero extends StatelessWidget {
  const LayananHero({super.key, required this.layananId, required this.child});

  final int layananId;
  final Widget child;

  static String tagFor(int layananId) => 'layanan-gambar-$layananId';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: tagFor(layananId),
      // Yang "terbang" adalah gambar dari halaman asal yang sudah tampil,
      // bukan gambar detail yang mungkin belum selesai dimuat.
      flightShuttleBuilder: (flightContext, animation, direction,
              fromHeroContext, toHeroContext) =>
          (fromHeroContext.widget as Hero).child,
      child: child,
    );
  }
}
