import 'package:isihlaundry_3008/models/layanan.dart';

/// Status cucian: Dicuci -> Selesai -> Diambil.
enum StatusPesanan {
  dicuci('Dicuci'),
  selesai('Selesai'),
  diambil('Diambil');

  const StatusPesanan(this.label);
  final String label;

  /// Status berikutnya, atau null bila sudah Diambil.
  StatusPesanan? get berikutnya => switch (this) {
        StatusPesanan.dicuci => StatusPesanan.selesai,
        StatusPesanan.selesai => StatusPesanan.diambil,
        StatusPesanan.diambil => null,
      };
}

/// Satu nota pesanan milik pengguna, disimpan di SQLite (bukan dari API).
/// Harga disalin saat pesanan dibuat, jadi bila harga di API berubah,
/// total pesanan lama tidak ikut berubah.
class Pesanan {
  const Pesanan({
    this.id,
    required this.namaPelanggan,
    this.noHp = '',
    required this.layananId,
    required this.namaLayanan,
    required this.gambar,
    required this.satuan,
    required this.harga,
    required this.durasi,
    required this.biayaTambah,
    required this.jumlah,
    this.catatan = '',
    this.status = StatusPesanan.dicuci,
    required this.dibuatAt,
    required this.targetSelesai,
  });

  /// Membuat pesanan baru dari layanan dan durasi yang dipilih.
  factory Pesanan.baru({
    required Layanan layanan,
    required Durasi durasi,
    required double jumlah,
    required String namaPelanggan,
    String noHp = '',
    String catatan = '',
    DateTime? sekarang,
  }) {
    final waktu = sekarang ?? DateTime.now();
    return Pesanan(
      namaPelanggan: namaPelanggan,
      noHp: noHp,
      layananId: layanan.id,
      namaLayanan: layanan.nama,
      gambar: layanan.gambar,
      satuan: layanan.satuan,
      harga: layanan.harga,
      durasi: durasi.nama,
      biayaTambah: durasi.biayaTambah,
      jumlah: jumlah,
      catatan: catatan,
      dibuatAt: waktu,
      targetSelesai: waktu.add(Duration(hours: durasi.jam)),
    );
  }

  final int? id; // null sebelum disimpan; diisi SQLite (AUTOINCREMENT)
  final String namaPelanggan;
  final String noHp;
  final int layananId;
  final String namaLayanan;
  final String gambar;
  final String satuan;
  final int harga;
  final String durasi; // Reguler / Express
  final int biayaTambah;
  final double jumlah;
  final String catatan;
  final StatusPesanan status;
  final DateTime dibuatAt;
  final DateTime targetSelesai;

  int get total => hitungTotal(harga, biayaTambah, jumlah);

  /// Rumus total: (harga per satuan + biaya tambah durasi) x jumlah.
  /// Dibulatkan ke rupiah terdekat karena jumlah boleh desimal (4,85 kg).
  static int hitungTotal(int harga, int biayaTambah, double jumlah) {
    return ((harga + biayaTambah) * jumlah).round();
  }

  Pesanan copyWith({int? id, StatusPesanan? status}) {
    return Pesanan(
      id: id ?? this.id,
      namaPelanggan: namaPelanggan,
      noHp: noHp,
      layananId: layananId,
      namaLayanan: namaLayanan,
      gambar: gambar,
      satuan: satuan,
      harga: harga,
      durasi: durasi,
      biayaTambah: biayaTambah,
      jumlah: jumlah,
      catatan: catatan,
      status: status ?? this.status,
      dibuatAt: dibuatAt,
      targetSelesai: targetSelesai,
    );
  }

  /// Objek -> satu baris tabel. Key Map = nama kolom.
  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id, // tanpa id: SQLite membuat id baru
      'nama_pelanggan': namaPelanggan,
      'no_hp': noHp,
      'layanan_id': layananId,
      'nama_layanan': namaLayanan,
      'gambar': gambar,
      'satuan': satuan,
      'harga': harga,
      'durasi': durasi,
      'biaya_tambah': biayaTambah,
      'jumlah': jumlah,
      'catatan': catatan,
      'status': status.name, // enum disimpan sebagai teks
      // SQLite tidak punya tipe tanggal: simpan milidetik
      'dibuat_at': dibuatAt.millisecondsSinceEpoch,
      'target_at': targetSelesai.millisecondsSinceEpoch,
    };
  }

  /// Satu baris tabel -> objek. Kebalikan toMap.
  factory Pesanan.fromMap(Map<String, Object?> map) {
    return Pesanan(
      id: map['id'] as int,
      namaPelanggan: map['nama_pelanggan'] as String,
      noHp: map['no_hp'] as String? ?? '',
      layananId: map['layanan_id'] as int,
      namaLayanan: map['nama_layanan'] as String,
      gambar: map['gambar'] as String? ?? '',
      satuan: map['satuan'] as String,
      harga: map['harga'] as int,
      durasi: map['durasi'] as String,
      biayaTambah: map['biaya_tambah'] as int,
      jumlah: (map['jumlah'] as num).toDouble(),
      catatan: map['catatan'] as String? ?? '',
      status: StatusPesanan.values.asNameMap()[map['status']] ??
          StatusPesanan.dicuci,
      dibuatAt: DateTime.fromMillisecondsSinceEpoch(map['dibuat_at'] as int),
      targetSelesai:
          DateTime.fromMillisecondsSinceEpoch(map['target_at'] as int),
    );
  }
}
