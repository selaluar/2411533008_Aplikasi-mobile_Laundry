import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:isihlaundry_3008/models/layanan.dart';
import 'package:isihlaundry_3008/services/layanan_service.dart';

/// Empat keadaan data dari API.
enum MuatStatus { loading, data, kosong, error }

/// Daftar layanan dari API beserta pencarian dan filter kelompok.
/// Dipakai oleh LayananPage (daftar) dan LayananDetailPage (pilihan durasi).
class LayananProvider extends ChangeNotifier {
  LayananProvider(this._service, {this.jedaCari = const Duration(milliseconds: 400)});

  final LayananService _service;

  /// Jeda debounce pencarian: query baru dipakai setelah user berhenti mengetik.
  final Duration jedaCari;

  // Nilai awal loading, sehingga panggilan pertama muat() tidak perlu
  // notifyListeners saat widget sedang di-build.
  MuatStatus _status = MuatStatus.loading;
  List<Layanan> _semua = [];
  List<Durasi> _durasi = [];
  String? _error;
  String _query = '';
  String? _kelompok; // null = semua kelompok
  Timer? _debounce;

  String get query => _query;
  String? get kelompok => _kelompok;
  String? get errorMessage => _error;
  List<Durasi> get durasi => List.unmodifiable(_durasi);

  /// Kelompok unik dari data, sesuai urutan kemunculan di API.
  List<String> get daftarKelompok =>
      _semua.map((l) => l.kelompok).toSet().toList();

  /// Layanan setelah dicari dan difilter.
  List<Layanan> get layanan {
    final q = _query.toLowerCase();
    return _semua.where((l) {
      final cocokKelompok = _kelompok == null || l.kelompok == _kelompok;
      final cocokCari = q.isEmpty || l.nama.toLowerCase().contains(q);
      return cocokKelompok && cocokCari;
    }).toList();
  }

  /// Status untuk tampilan: data yang kosong setelah difilter = kosong.
  MuatStatus get status {
    if (_status == MuatStatus.data && layanan.isEmpty) return MuatStatus.kosong;
    return _status;
  }

  /// true bila API memang mengirim daftar kosong (bukan karena filter).
  bool get kosongDariServer => _status == MuatStatus.data && _semua.isEmpty;

  /// Mengambil data dari API. [refresh] = true untuk pull-to-refresh:
  /// data lama tetap tampil selama data baru diambil (tanpa loading penuh).
  /// Bila gagal, error state tampil beserta tombol coba lagi.
  Future<void> muat({bool refresh = false}) async {
    if (!refresh && _status != MuatStatus.loading) {
      _status = MuatStatus.loading;
      notifyListeners();
    }
    try {
      final katalog = await _service.fetchKatalog();
      _semua = katalog.layanan;
      _durasi = katalog.durasi;
      _error = null;
      _status = MuatStatus.data;
    } on LayananServiceException catch (e) {
      _error = e.message;
      _status = MuatStatus.error;
    }
    notifyListeners();
  }

  /// Dipanggil setiap kali teks pencarian berubah (debounce).
  void cari(String teks) {
    _debounce?.cancel();
    _debounce = Timer(jedaCari, () {
      _query = teks.trim();
      notifyListeners();
    });
  }

  void pilihKelompok(String? kelompok) {
    _kelompok = kelompok;
    notifyListeners();
  }

  /// Menghapus pencarian dan filter (tombol di empty state).
  void resetFilter() {
    _debounce?.cancel();
    _query = '';
    _kelompok = null;
    notifyListeners();
  }

  Durasi? durasiById(String id) {
    for (final d in _durasi) {
      if (d.id == id) return d;
    }
    return null;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
