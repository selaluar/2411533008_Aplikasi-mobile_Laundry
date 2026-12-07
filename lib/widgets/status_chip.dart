import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';

/// Label status cucian. Warna tetap: biru = Dicuci, hijau = Selesai,
/// abu-abu = Diambil. Teks selalu ditulis, jadi arti tidak hanya dari warna.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.status});

  final StatusPesanan status;

  static Color warna(StatusPesanan status) => switch (status) {
        StatusPesanan.dicuci => const Color(0xFF1565C0),
        StatusPesanan.selesai => const Color(0xFF2E7D32),
        StatusPesanan.diambil => const Color(0xFF616161),
      };

  static IconData ikon(StatusPesanan status) => switch (status) {
        StatusPesanan.dicuci => Icons.local_laundry_service,
        StatusPesanan.selesai => Icons.check_circle,
        StatusPesanan.diambil => Icons.inventory_2,
      };

  @override
  Widget build(BuildContext context) {
    final color = warna(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(ikon(status), size: 14, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: const TextStyle(color: Colors.white, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
