// Unit test: fungsi format, rumus total, dan model fromJson/toMap.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:isihlaundry_3008/models/layanan.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/utils/format.dart';

import 'fakes.dart';

void main() {
  group('format', () {
    test('rupiah memakai titik ribuan', () {
      expect(rupiah(0), 'Rp0');
      expect(rupiah(7000), 'Rp7.000');
      expect(rupiah(1250000), 'Rp1.250.000');
    });

    test('angka desimal memakai koma', () {
      expect(angka(5), '5');
      expect(angka(3.5), '3,5');
      expect(angka(4.85), '4,85');
    });

    test('parseAngka menerima koma dan titik', () {
      expect(parseAngka('4,85'), 4.85);
      expect(parseAngka('2.5'), 2.5);
      expect(parseAngka('abc'), isNull);
    });
  });

  group('Pesanan', () {
    test('total = (harga + biaya tambah) x jumlah', () {
      // 5 kg cuci setrika Express: (7.000 + 5.000) x 5
      expect(Pesanan.hitungTotal(7000, 5000, 5), 60000);
      // 4,85 kg Reguler: 7.000 x 4,85 = 33.950
      expect(Pesanan.hitungTotal(7000, 0, 4.85), 33950);
    });

    test('Pesanan.baru menyalin harga dan menghitung target selesai', () {
      final katalog = Katalog.fromJson(jsonDecode(katalogJson));
      final masuk = DateTime(2026, 12, 7, 9);
      final pesanan = Pesanan.baru(
        layanan: katalog.layanan.first,
        durasi: katalog.durasi[1], // Express 24 jam
        jumlah: 2,
        namaPelanggan: 'Budi',
        sekarang: masuk,
      );
      expect(pesanan.harga, 7000);
      expect(pesanan.total, 24000);
      expect(pesanan.targetSelesai, DateTime(2026, 12, 8, 9));
      expect(pesanan.status, StatusPesanan.dicuci);
    });

    test('toMap lalu fromMap menghasilkan data yang sama', () {
      final asal = Pesanan(
        id: 7,
        namaPelanggan: 'Sari',
        noHp: '081234567890',
        layananId: 1,
        namaLayanan: 'Cuci Setrika',
        gambar: '',
        satuan: 'kg',
        harga: 7000,
        durasi: 'Reguler',
        biayaTambah: 0,
        jumlah: 3.5,
        status: StatusPesanan.selesai,
        dibuatAt: DateTime(2026, 12, 1, 8),
        targetSelesai: DateTime(2026, 12, 3, 8),
      );
      final hasil = Pesanan.fromMap(asal.toMap());
      expect(hasil.id, 7);
      expect(hasil.jumlah, 3.5);
      expect(hasil.status, StatusPesanan.selesai);
      expect(hasil.targetSelesai, DateTime(2026, 12, 3, 8));
      expect(hasil.lunas, isTrue);
    });

    test('status pembayaran Belum lunas tersimpan sebagai 0', () {
      final pesanan = Pesanan(
        namaPelanggan: 'Sari',
        layananId: 1,
        namaLayanan: 'Cuci Setrika',
        gambar: '',
        satuan: 'kg',
        harga: 7000,
        durasi: 'Reguler',
        biayaTambah: 0,
        jumlah: 2,
        lunas: false,
        dibuatAt: DateTime(2026, 12, 1),
        targetSelesai: DateTime(2026, 12, 3),
      );
      expect(pesanan.toMap()['lunas'], 0);
      expect(Pesanan.fromMap({...pesanan.toMap(), 'id': 1}).lunas, isFalse);
    });

    test('status berikutnya: Dicuci -> Selesai -> Diambil', () {
      expect(StatusPesanan.dicuci.berikutnya, StatusPesanan.selesai);
      expect(StatusPesanan.selesai.berikutnya, StatusPesanan.diambil);
      expect(StatusPesanan.diambil.berikutnya, isNull);
    });
  });

  group('Layanan.fromJson', () {
    test('membaca semua field dari API', () {
      final katalog = Katalog.fromJson(jsonDecode(katalogJson));
      expect(katalog.layanan, hasLength(3));
      expect(katalog.durasi, hasLength(2));

      final cuci = katalog.layanan.first;
      expect(cuci.nama, 'Cuci Setrika');
      expect(cuci.harga, 7000);
      expect(cuci.populer, isTrue);
      expect(cuci.tips, ['Kosongkan saku']);
      expect(cuci.bolehDesimal, isTrue);
      expect(katalog.layanan[1].bolehDesimal, isFalse); // pasang
    });

    test('field yang tidak ada diberi nilai bawaan', () {
      final layanan = Layanan.fromJson({'id': 99, 'harga': 5000.0});
      expect(layanan.nama, '-');
      expect(layanan.harga, 5000);
      expect(layanan.tips, isEmpty);
      expect(layanan.populer, isFalse);
    });
  });
}
