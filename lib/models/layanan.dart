/// Satu layanan laundry dari API (api/layanan.json), misalnya Cuci Setrika.
class Layanan {
  const Layanan({
    required this.id,
    required this.nama,
    required this.kelompok,
    required this.satuan,
    required this.harga,
    required this.gambar,
    this.populer = false,
    this.deskripsi = '',
    this.tips = const [],
  });

  final int id;
  final String nama;
  final String kelompok; // Kiloan, Perlengkapan Rumah, Barang Khusus
  final String satuan; // kg, pcs, set, pasang, m²
  final int harga; // harga Reguler per satuan, dalam rupiah
  final String gambar; // URL gambar
  final bool populer;
  final String deskripsi;
  final List<String> tips;

  /// Satuan kg dan m² boleh berisi desimal (misalnya 3,5 kg).
  bool get bolehDesimal => satuan == 'kg' || satuan == 'm²';

  /// JSON dari API -> objek. Nilai yang tidak ada diberi nilai bawaan
  /// supaya satu field kosong tidak membuat aplikasi error.
  factory Layanan.fromJson(Map<String, dynamic> json) {
    return Layanan(
      id: json['id'] as int,
      nama: json['nama'] as String? ?? '-',
      kelompok: json['kelompok'] as String? ?? 'Lainnya',
      satuan: json['satuan'] as String? ?? 'pcs',
      // num -> int: API boleh mengirim 7000 atau 7000.0
      harga: (json['harga'] as num? ?? 0).toInt(),
      gambar: json['gambar'] as String? ?? '',
      populer: json['populer'] as bool? ?? false,
      deskripsi: json['deskripsi'] as String? ?? '',
      tips: (json['tips'] as List<dynamic>? ?? [])
          .map((item) => item as String)
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'kelompok': kelompok,
        'satuan': satuan,
        'harga': harga,
        'gambar': gambar,
        'populer': populer,
        'deskripsi': deskripsi,
        'tips': tips,
      };
}

/// Lama pengerjaan: Reguler (2 hari) atau Express (1 hari).
class Durasi {
  const Durasi({
    required this.id,
    required this.nama,
    required this.jam,
    required this.biayaTambah,
  });

  final String id; // reguler / express
  final String nama;
  final int jam;
  final int biayaTambah; // biaya tambahan per satuan

  factory Durasi.fromJson(Map<String, dynamic> json) {
    return Durasi(
      id: json['id'] as String,
      nama: json['nama'] as String? ?? '-',
      jam: (json['jam'] as num? ?? 48).toInt(),
      biayaTambah: (json['biaya_tambah'] as num? ?? 0).toInt(),
    );
  }
}

/// Isi lengkap respons API: daftar layanan dan pilihan durasi.
class Katalog {
  const Katalog({required this.layanan, required this.durasi});

  final List<Layanan> layanan;
  final List<Durasi> durasi;

  factory Katalog.fromJson(Map<String, dynamic> json) {
    return Katalog(
      layanan: (json['layanan'] as List<dynamic>? ?? [])
          .map((item) => Layanan.fromJson(item as Map<String, dynamic>))
          .toList(),
      durasi: (json['durasi'] as List<dynamic>? ?? [])
          .map((item) => Durasi.fromJson(item as Map<String, dynamic>))
          .toList(),
    );
  }
}
