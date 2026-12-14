// Unit test laporan pendapatan dan pengelompokan pelanggan.
import 'package:flutter_test/flutter_test.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/utils/laporan.dart';

/// Pesanan 1 kg seharga [harga] (total = harga).
Pesanan buat(
  String nama,
  int harga,
  DateTime masuk, {
  bool lunas = true,
  String layanan = 'Cuci Setrika',
  String noHp = '',
  StatusPesanan status = StatusPesanan.dicuci,
}) =>
    Pesanan(
      namaPelanggan: nama,
      noHp: noHp,
      layananId: 1,
      namaLayanan: layanan,
      gambar: '',
      satuan: 'kg',
      harga: harga,
      durasi: 'Reguler',
      biayaTambah: 0,
      jumlah: 1,
      status: status,
      lunas: lunas,
      dibuatAt: masuk,
      targetSelesai: masuk.add(const Duration(hours: 48)),
    );

void main() {
  final sekarang = DateTime(2026, 12, 14, 15);

  test('pendapatan hanya dari pesanan lunas, dipisah per periode', () {
    final laporan = RingkasanLaporan.dari([
      buat('A', 10000, DateTime(2026, 12, 14, 9)), // hari ini
      buat('B', 20000, DateTime(2026, 12, 10)), // 4 hari lalu
      buat('C', 30000, DateTime(2026, 11, 1)), // bulan lalu
      buat('D', 5000, DateTime(2026, 12, 14, 10), lunas: false),
    ], sekarang);

    expect(laporan.pendapatanHariIni, 10000);
    expect(laporan.pendapatan7Hari, 30000);
    expect(laporan.pendapatanTotal, 60000);
    expect(laporan.belumDibayar, 5000);
    expect(laporan.jumlahBelumLunas, 1);
  });

  test('jumlah per status dan layanan terlaris', () {
    final laporan = RingkasanLaporan.dari([
      buat('A', 1, sekarang, layanan: 'Karpet'),
      buat('B', 1, sekarang, layanan: 'Cuci Sepatu'),
      buat('C', 1, sekarang,
          layanan: 'Cuci Sepatu', status: StatusPesanan.selesai),
    ], sekarang);

    expect(laporan.perStatus[StatusPesanan.dicuci], 2);
    expect(laporan.perStatus[StatusPesanan.selesai], 1);
    expect(laporan.perStatus[StatusPesanan.diambil], 0);
    expect(laporan.layananTerlaris.first.key, 'Cuci Sepatu');
    expect(laporan.layananTerlaris.first.value, 2);
  });

  test('pelanggan dikelompokkan tanpa membedakan huruf besar kecil', () {
    final pelanggan = kelompokkanPelanggan([
      buat('Sari', 10000, DateTime(2026, 12, 1), noHp: '081234567890'),
      buat('budi', 7000, DateTime(2026, 12, 2)),
      buat('sari ', 5000, DateTime(2026, 12, 3), lunas: false),
    ]);

    expect(pelanggan, hasLength(2));
    final sari = pelanggan.first; // paling baru datang
    expect(sari.jumlahNota, 2);
    expect(sari.totalBelanja, 15000);
    expect(sari.belumLunas, 5000);
    expect(sari.noHp, '081234567890'); // dari pesanan yang mengisi nomor
    expect(pelanggan.last.nama, 'budi');
  });
}
