import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/theme.dart';

/// Label status cucian bergaya pil lembut (prototipe UI): latar muda,
/// teks tua. Amber = Dicuci (masih diproses), hijau = Selesai dan Diambil.
/// Teks selalu ditulis, jadi arti tidak hanya dari warna.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusPesanan status;

  /// Warna tua: teks label, ikon, dan langkah status di detail.
  static Color warna(StatusPesanan status) => switch (status) {
        StatusPesanan.dicuci => Warna.dicuci,
        StatusPesanan.selesai => Warna.selesai,
        StatusPesanan.diambil => Warna.diambil,
      };

  /// Warna muda: latar label.
  static Color warnaMuda(StatusPesanan status) => switch (status) {
        StatusPesanan.dicuci => Warna.dicuciMuda,
        StatusPesanan.selesai => Warna.selesaiMuda,
        StatusPesanan.diambil => Warna.diambilMuda,
      };

  static IconData ikon(StatusPesanan status) => switch (status) {
        StatusPesanan.dicuci => Icons.local_laundry_service,
        StatusPesanan.selesai => Icons.check_circle,
        StatusPesanan.diambil => Icons.inventory_2,
      };

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: warnaMuda(status),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: warna(status),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Label status pembayaran: amber "Belum lunas" atau hijau "Lunas".
class PembayaranChip extends StatelessWidget {
  const PembayaranChip({super.key, required this.lunas});

  final bool lunas;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: lunas ? Warna.selesaiMuda : Warna.belumLunasMuda,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        lunas ? 'Lunas' : 'Belum lunas',
        style: TextStyle(
          color: lunas ? Warna.selesai : Warna.belumLunas,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
