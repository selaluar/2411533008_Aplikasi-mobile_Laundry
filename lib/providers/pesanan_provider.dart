import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/services/pesanan_database.dart';

/// Daftar pesanan milik pengguna. Isinya disimpan di memori agar widget
/// dapat membacanya tanpa await, dan setiap perubahan ditulis ke PesananStore.
/// Dipakai di HomePage (badge), LayananDetailPage (tambah), PesananPage
/// (daftar & hapus), PesananDetailPage (status), dan ProfilPage (jumlah).
class PesananProvider extends ChangeNotifier {
  PesananProvider(this._store);

  final PesananStore _store;
  List<Pesanan> _items = [];

  // Dari luar hanya boleh dibaca, tidak boleh diubah langsung
  UnmodifiableListView<Pesanan> get items => UnmodifiableListView(_items);
  int get count => _items.length;

  /// Pesanan yang belum diambil pelanggan.
  int get jumlahAktif =>
      _items.where((p) => p.status != StatusPesanan.diambil).length;

  Pesanan? byId(int id) {
    for (final p in _items) {
      if (p.id == id) return p;
    }
    return null;
  }

  /// Mengisi memori dari SQLite saat aplikasi dibuka.
  Future<void> load() async {
    _items = await _store.getAll();
    notifyListeners();
  }

  /// CREATE: simpan dulu ke database untuk mendapat id, lalu tampilkan.
  Future<Pesanan> tambah(Pesanan pesanan) async {
    final id = await _store.insert(pesanan);
    final tersimpan = pesanan.copyWith(id: id);
    _items.insert(0, tersimpan); // terbaru di atas
    notifyListeners();
    return tersimpan;
  }

  /// UPDATE: ubah status cucian.
  Future<void> ubahStatus(int id, StatusPesanan status) async {
    final index = _items.indexWhere((p) => p.id == id);
    if (index < 0) return;
    _items[index] = _items[index].copyWith(status: status);
    notifyListeners(); // tampilan berubah lebih dulu
    await _store.updateStatus(id, status); // lalu ditulis ke database
  }

  /// UPDATE: ubah status pembayaran (Lunas / Belum lunas).
  Future<void> ubahPembayaran(int id, bool lunas) async {
    final index = _items.indexWhere((p) => p.id == id);
    if (index < 0) return;
    _items[index] = _items[index].copyWith(lunas: lunas);
    notifyListeners();
    await _store.updateLunas(id, lunas);
  }

  /// DELETE: hapus satu pesanan.
  Future<void> hapus(Pesanan pesanan) async {
    final id = pesanan.id;
    if (id == null) return;
    _items.removeWhere((p) => p.id == id);
    notifyListeners();
    await _store.delete(id);
  }

  /// Mengembalikan pesanan yang baru dihapus (tombol "Urungkan").
  Future<void> kembalikan(Pesanan pesanan) async {
    await _store.insert(pesanan); // id lama ikut disimpan
    _items.add(pesanan);
    // Urutan dikembalikan seperti query: terbaru di atas
    _items.sort((a, b) => b.dibuatAt.compareTo(a.dibuatAt));
    notifyListeners();
  }
}
