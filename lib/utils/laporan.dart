import 'package:isihlaundry_3008/models/pesanan.dart';

/// Perhitungan laporan pendapatan dari daftar pesanan.
/// Fungsi murni (tanpa widget), jadi mudah diuji dengan unit test.
class RingkasanLaporan {
  const RingkasanLaporan({
    required this.pendapatanTotal,
    required this.pendapatanHariIni,
    required this.pendapatan7Hari,
    required this.belumDibayar,
    required this.jumlahBelumLunas,
    required this.perStatus,
    required this.layananTerlaris,
  });

  /// Uang masuk = total pesanan yang sudah lunas.
  final int pendapatanTotal;
  final int pendapatanHariIni;
  final int pendapatan7Hari;

  /// Tagihan pesanan yang belum lunas (belum dibayar pelanggan).
  final int belumDibayar;
  final int jumlahBelumLunas;

  /// Jumlah nota untuk setiap status cucian.
  final Map<StatusPesanan, int> perStatus;

  /// Paling banyak 3 layanan dengan nota terbanyak: nama -> jumlah nota.
  final List<MapEntry<String, int>> layananTerlaris;

  factory RingkasanLaporan.dari(List<Pesanan> daftar, DateTime sekarang) {
    final hariIni = DateTime(sekarang.year, sekarang.month, sekarang.day);
    final awal7Hari = hariIni.subtract(const Duration(days: 6));

    var total = 0, hari = 0, minggu = 0, belum = 0, jumlahBelum = 0;
    final perStatus = {for (final s in StatusPesanan.values) s: 0};
    final perLayanan = <String, int>{};

    for (final p in daftar) {
      perStatus[p.status] = perStatus[p.status]! + 1;
      perLayanan[p.namaLayanan] = (perLayanan[p.namaLayanan] ?? 0) + 1;

      if (!p.lunas) {
        belum += p.total;
        jumlahBelum++;
        continue; // belum dibayar: tidak dihitung sebagai uang masuk
      }
      total += p.total;
      if (!p.dibuatAt.isBefore(hariIni)) hari += p.total;
      if (!p.dibuatAt.isBefore(awal7Hari)) minggu += p.total;
    }

    final terlaris = perLayanan.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return RingkasanLaporan(
      pendapatanTotal: total,
      pendapatanHariIni: hari,
      pendapatan7Hari: minggu,
      belumDibayar: belum,
      jumlahBelumLunas: jumlahBelum,
      perStatus: perStatus,
      layananTerlaris: terlaris.take(3).toList(),
    );
  }
}

/// Satu pelanggan beserta semua pesanannya.
class RingkasanPelanggan {
  const RingkasanPelanggan({
    required this.nama,
    required this.noHp,
    required this.pesanan,
  });

  final String nama;
  final String noHp;
  final List<Pesanan> pesanan; // terbaru di atas

  int get jumlahNota => pesanan.length;
  int get totalBelanja => pesanan.fold(0, (sum, p) => sum + p.total);
  int get belumLunas =>
      pesanan.where((p) => !p.lunas).fold(0, (sum, p) => sum + p.total);
  DateTime get terakhir => pesanan.first.dibuatAt;
}

/// Mengelompokkan pesanan per pelanggan (nama tidak membedakan huruf besar
/// kecil). Pelanggan yang paling baru datang ada di atas.
List<RingkasanPelanggan> kelompokkanPelanggan(List<Pesanan> daftar) {
  final urut = [...daftar]..sort((a, b) => b.dibuatAt.compareTo(a.dibuatAt));
  final grup = <String, List<Pesanan>>{};
  for (final p in urut) {
    grup.putIfAbsent(p.namaPelanggan.trim().toLowerCase(), () => []).add(p);
  }
  return [
    for (final list in grup.values)
      RingkasanPelanggan(
        nama: list.first.namaPelanggan.trim(),
        // Nomor HP diambil dari pesanan terbaru yang mengisinya
        noHp: list
            .map((p) => p.noHp)
            .firstWhere((hp) => hp.isNotEmpty, orElse: () => ''),
        pesanan: list,
      ),
  ];
}
