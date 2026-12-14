// Data contoh dan layanan tiruan untuk test. Tidak ada jaringan asli,
// Firebase, maupun SQLite asli di widget test.
import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/services/auth_service.dart';
import 'package:isihlaundry_3008/services/pesanan_database.dart';

/// Contoh respons API dengan 3 layanan dan 2 durasi.
const katalogJson = '''
{
  "toko": {"nama": "Laundry Isih Express"},
  "durasi": [
    {"id": "reguler", "nama": "Reguler", "jam": 48, "biaya_tambah": 0},
    {"id": "express", "nama": "Express", "jam": 24, "biaya_tambah": 5000}
  ],
  "layanan": [
    {"id": 1, "nama": "Cuci Setrika", "kelompok": "Kiloan", "satuan": "kg",
     "harga": 7000, "gambar": "https://contoh.test/1.png", "populer": true,
     "deskripsi": "Dicuci lalu disetrika.", "tips": ["Kosongkan saku"]},
    {"id": 9, "nama": "Cuci Sepatu", "kelompok": "Barang Khusus",
     "satuan": "pasang", "harga": 25000, "gambar": "https://contoh.test/9.png"},
    {"id": 8, "nama": "Karpet", "kelompok": "Perlengkapan Rumah",
     "satuan": "m²", "harga": 15000, "gambar": "https://contoh.test/8.png"}
  ]
}
''';

/// Server tiruan: selalu menjawab katalogJson dengan status 200.
http.Client okClient() => MockClient((request) async => http.Response.bytes(
      // bytes UTF-8 agar huruf "m²" tetap benar
      utf8.encode(katalogJson),
      200,
      headers: {'content-type': 'application/json'},
    ));

/// Server tiruan yang gagal: [status] null berarti tidak ada internet.
http.Client errorClient({int? status}) => MockClient((request) async {
      if (status == null) throw http.ClientException('Failed host lookup');
      return http.Response('Server error', status);
    });

/// Server tiruan yang bisa diubah di tengah test (gagal lalu berhasil).
class SwitchableClient {
  bool online = false;

  http.Client get client => MockClient((request) async {
        if (!online) throw http.ClientException('Failed host lookup');
        return http.Response.bytes(utf8.encode(katalogJson), 200);
      });
}

/// PesananStore di memori: pengganti SQLite pada widget test.
class MemoryPesananStore implements PesananStore {
  MemoryPesananStore([List<Pesanan> awal = const []]) : _rows = [...awal];

  final List<Pesanan> _rows;
  int _nextId = 100;

  List<Pesanan> get rows => List.unmodifiable(_rows);

  @override
  Future<List<Pesanan>> getAll() async =>
      [..._rows]..sort((a, b) => b.dibuatAt.compareTo(a.dibuatAt));

  @override
  Future<int> insert(Pesanan pesanan) async {
    final id = pesanan.id ?? _nextId++;
    _rows.removeWhere((p) => p.id == id);
    _rows.add(pesanan.copyWith(id: id));
    return id;
  }

  @override
  Future<void> updateStatus(int id, StatusPesanan status) async {
    final i = _rows.indexWhere((p) => p.id == id);
    if (i >= 0) _rows[i] = _rows[i].copyWith(status: status);
  }

  @override
  Future<void> updateLunas(int id, bool lunas) async {
    final i = _rows.indexWhere((p) => p.id == id);
    if (i >= 0) _rows[i] = _rows[i].copyWith(lunas: lunas);
  }

  @override
  Future<void> delete(int id) async => _rows.removeWhere((p) => p.id == id);
}

/// AuthService tiruan tanpa Firebase. Password yang benar hanya [password].
class FakeAuthService implements AuthService {
  FakeAuthService({String? signedInAs, this.password = 'rahasia123'})
      : _email = signedInAs;

  final String password;
  final _changes = StreamController<String?>.broadcast();
  String? _email;

  @override
  Stream<String?> authStateChanges() async* {
    yield _email; // status saat ini dikirim lebih dulu, seperti Firebase
    yield* _changes.stream;
  }

  @override
  String? get currentEmail => _email;

  void _set(String? email) {
    _email = email;
    _changes.add(email);
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (password != this.password) {
      throw AuthException('Email atau password salah.');
    }
    _set(email);
  }

  @override
  Future<void> register(String email, String password) async => _set(email);

  @override
  Future<void> signOut() async => _set(null);
}
