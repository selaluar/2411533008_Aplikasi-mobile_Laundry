import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Kontrak penyimpanan pesanan. PesananProvider hanya mengenal kontrak ini,
/// sehingga test dapat memakai penyimpanan di memori.
abstract interface class PesananStore {
  Future<List<Pesanan>> getAll();

  /// Menyimpan pesanan dan mengembalikan id-nya.
  Future<int> insert(Pesanan pesanan);
  Future<void> updateStatus(int id, StatusPesanan status);
  Future<void> updateLunas(int id, bool lunas);
  Future<void> delete(int id);
}

/// Implementasi PesananStore dengan SQLite (package sqflite).
class PesananDatabase implements PesananStore {
  /// factory dan path dapat diganti dari luar, misalnya saat pengujian.
  PesananDatabase({DatabaseFactory? factory, this.path})
      : _factory = factory ?? databaseFactorySqflitePlugin;

  static const table = 'pesanan';

  /// Naikkan angka ini setiap kali struktur tabel berubah.
  /// Versi 2: tambah kolom lunas (status pembayaran).
  static const version = 2;

  final DatabaseFactory _factory;
  final String? path; // null = file isihlaundry.db di folder database aplikasi
  Database? _db;

  // Dibuka sekali saat pertama dibutuhkan, lalu dipakai ulang
  Future<Database> get _database async => _db ??= await _open();

  Future<Database> _open() async {
    final dbPath =
        path ?? p.join(await _factory.getDatabasesPath(), 'isihlaundry.db');
    return _factory.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: version,
        onCreate: _onCreate,
        onUpgrade: _onUpgrade,
      ),
    );
  }

  // Dipanggil sekali ketika file database belum ada (instalasi baru)
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $table (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pelanggan TEXT NOT NULL,
        no_hp TEXT NOT NULL DEFAULT '',
        layanan_id INTEGER NOT NULL,
        nama_layanan TEXT NOT NULL,
        gambar TEXT NOT NULL DEFAULT '',
        satuan TEXT NOT NULL,
        harga INTEGER NOT NULL,
        durasi TEXT NOT NULL,
        biaya_tambah INTEGER NOT NULL,
        jumlah REAL NOT NULL,
        catatan TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL,
        lunas INTEGER NOT NULL DEFAULT 1,
        dibuat_at INTEGER NOT NULL,
        target_at INTEGER NOT NULL
      )
    ''');
  }

  // Dipanggil saat aplikasi lama (versi database lebih kecil) diperbarui.
  // Data pesanan yang sudah ada tetap aman, hanya kolom baru yang ditambah.
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute(
          'ALTER TABLE $table ADD COLUMN lunas INTEGER NOT NULL DEFAULT 1');
    }
  }

  // READ: semua pesanan, yang terbaru di atas
  @override
  Future<List<Pesanan>> getAll() async {
    final db = await _database;
    final rows = await db.query(table, orderBy: 'dibuat_at DESC, id DESC');
    return rows.map(Pesanan.fromMap).toList();
  }

  // CREATE: id yang sudah ada diganti (dipakai saat "Urungkan" hapus)
  @override
  Future<int> insert(Pesanan pesanan) async {
    final db = await _database;
    return db.insert(
      table,
      pesanan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // UPDATE: hanya kolom status
  @override
  Future<void> updateStatus(int id, StatusPesanan status) async {
    final db = await _database;
    await db.update(
      table,
      {'status': status.name},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // UPDATE: hanya kolom lunas (status pembayaran)
  @override
  Future<void> updateLunas(int id, bool lunas) async {
    final db = await _database;
    await db.update(
      table,
      {'lunas': lunas ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE: satu baris berdasarkan id
  @override
  Future<void> delete(int id) async {
    final db = await _database;
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }
}
