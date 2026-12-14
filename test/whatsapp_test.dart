// Unit test fungsi WhatsApp: format nomor, link wa.me, dan isi pesan.
import 'package:flutter_test/flutter_test.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/utils/whatsapp.dart';

Pesanan contoh({StatusPesanan status = StatusPesanan.dicuci, bool lunas = true}) =>
    Pesanan(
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
      jumlah: 3,
      status: status,
      lunas: lunas,
      dibuatAt: DateTime(2026, 12, 1, 8),
      targetSelesai: DateTime(2026, 12, 3, 8),
    );

void main() {
  group('nomorWa', () {
    test('awalan 0, +62, dan 62 menjadi 62', () {
      expect(nomorWa('081234567890'), '6281234567890');
      expect(nomorWa('+62 812-3456-7890'), '6281234567890');
      expect(nomorWa('6281234567890'), '6281234567890');
    });

    test('nomor kosong atau bukan HP menghasilkan null', () {
      expect(nomorWa(''), isNull);
      expect(nomorWa('0751123456'), isNull); // telepon rumah
      expect(nomorWa('12345'), isNull);
    });
  });

  test('waUri membuat link wa.me dengan teks ter-encode', () {
    final uri = waUri('081234567890', 'Halo Sari, siap diambil')!;
    expect(uri.host, 'wa.me');
    expect(uri.path, '/6281234567890');
    expect(uri.queryParameters['text'], 'Halo Sari, siap diambil');
    expect(waUri('', 'Halo'), isNull);
  });

  test('pesanKabar menyesuaikan status cucian dan pembayaran', () {
    expect(pesanKabar(contoh()), contains('sudah kami terima'));
    expect(pesanKabar(contoh()), contains('Nota #0007'));
    expect(
      pesanKabar(contoh(status: StatusPesanan.selesai, lunas: false)),
      allOf(contains('siap diambil'), contains('belum lunas')),
    );
    expect(pesanKabar(contoh(status: StatusPesanan.diambil)),
        contains('Terima kasih'));
  });
}
