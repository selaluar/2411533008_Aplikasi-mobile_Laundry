import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/utils/format.dart';

/// Nama toko yang muncul di pesan WhatsApp.
const namaToko = 'Laundry Isih Express';

/// Nomor HP Indonesia -> format WhatsApp internasional.
/// "0812-3456-7890" -> "6281234567890". Nomor tidak valid -> null.
String? nomorWa(String noHp) {
  var hp = noHp.replaceAll(RegExp(r'[^0-9]'), ''); // buang spasi, -, +
  if (hp.startsWith('0')) hp = '62${hp.substring(1)}';
  if (!RegExp(r'^628\d{7,11}$').hasMatch(hp)) return null;
  return hp;
}

/// Link wa.me yang membuka chat ke [noHp] dengan teks [pesan].
/// Uri.encodeComponent mengubah spasi dan simbol agar aman di URL.
Uri? waUri(String noHp, String pesan) {
  final nomor = nomorWa(noHp);
  if (nomor == null) return null;
  return Uri.parse('https://wa.me/$nomor?text=${Uri.encodeComponent(pesan)}');
}

/// Isi pesan WhatsApp sesuai status cucian.
String pesanKabar(Pesanan p) {
  final nota = 'Nota #${(p.id ?? 0).toString().padLeft(4, '0')}';
  final bayar = p.lunas ? 'sudah lunas' : 'belum lunas';
  return switch (p.status) {
    StatusPesanan.dicuci =>
      'Halo ${p.namaPelanggan}, pesanan ${p.namaLayanan} '
          '(${angka(p.jumlah)} ${p.satuan}) sudah kami terima. $nota, '
          'total ${rupiah(p.total)} ($bayar). '
          'Perkiraan selesai ${tanggal(p.targetSelesai)}. - $namaToko',
    StatusPesanan.selesai =>
      'Halo ${p.namaPelanggan}, cucian ${p.namaLayanan} ($nota) sudah '
          'selesai dan siap diambil. Total ${rupiah(p.total)} ($bayar). '
          '- $namaToko',
    StatusPesanan.diambil =>
      'Terima kasih ${p.namaPelanggan}, cucian ${p.namaLayanan} ($nota) '
          'sudah diambil. Sampai jumpa lagi! - $namaToko',
  };
}
