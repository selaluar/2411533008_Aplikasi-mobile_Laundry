// Unit test penyimpanan lokal: PesananDatabase dengan SQLite versi komputer
// (sqflite_common_ffi) dan SettingsProvider dengan SharedPreferences di memori.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/providers/settings_provider.dart';
import 'package:isihlaundry_3008/services/pesanan_database.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

Pesanan contoh(String nama, DateTime masuk) => Pesanan(
      namaPelanggan: nama,
      layananId: 1,
      namaLayanan: 'Cuci Setrika',
      gambar: '',
      satuan: 'kg',
      harga: 7000,
      durasi: 'Reguler',
      biayaTambah: 0,
      jumlah: 2.5,
      dibuatAt: masuk,
      targetSelesai: masuk.add(const Duration(hours: 48)),
    );

void main() {
  group('PesananDatabase (sqflite)', () {
    sqfliteFfiInit(); // SQLite versi komputer

    late PesananDatabase db;

    // Database di memori: setiap test mulai dari kosong
    setUp(() => db = PesananDatabase(
        factory: databaseFactoryFfi, path: inMemoryDatabasePath));
    tearDown(() => db.close());

    test('insert memberi id, getAll urut terbaru di atas', () async {
      final id1 = await db.insert(contoh('Budi', DateTime(2026, 12, 1)));
      final id2 = await db.insert(contoh('Sari', DateTime(2026, 12, 2)));
      expect(id2, greaterThan(id1));

      final semua = await db.getAll();
      expect(semua.map((p) => p.namaPelanggan), ['Sari', 'Budi']);
      expect(semua.last.jumlah, 2.5);
    });

    test('updateStatus lalu delete', () async {
      final id = await db.insert(contoh('Budi', DateTime(2026, 12, 1)));
      await db.updateStatus(id, StatusPesanan.selesai);
      expect((await db.getAll()).single.status, StatusPesanan.selesai);

      await db.delete(id);
      expect(await db.getAll(), isEmpty);
    });

    test('updateLunas mengubah status pembayaran', () async {
      final id = await db.insert(contoh('Budi', DateTime(2026, 12, 1)));
      expect((await db.getAll()).single.lunas, isTrue);

      await db.updateLunas(id, false);
      expect((await db.getAll()).single.lunas, isFalse);
    });

    test('upgrade versi 1 ke 2: data lama tetap ada dan dianggap lunas',
        () async {
      final folder = Directory.systemTemp.createTempSync('isihlaundry');
      final path = '${folder.path}/lama.db';

      // Buat database versi 1 (tanpa kolom lunas) berisi satu pesanan
      final lama = await databaseFactoryFfi.openDatabase(path,
          options: OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) async {
              await db.execute('''
                CREATE TABLE pesanan (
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
                  dibuat_at INTEGER NOT NULL,
                  target_at INTEGER NOT NULL
                )
              ''');
            },
          ));
      final baris = contoh('Lama', DateTime(2026, 11, 1)).toMap()
        ..remove('lunas');
      await lama.insert('pesanan', baris);
      await lama.close();

      // Dibuka oleh PesananDatabase versi 2 -> onUpgrade menambah kolom
      final baru = PesananDatabase(factory: databaseFactoryFfi, path: path);
      final semua = await baru.getAll();
      expect(semua.single.namaPelanggan, 'Lama');
      expect(semua.single.lunas, isTrue);
      await baru.close();
      folder.deleteSync(recursive: true);
    });
  });

  group('SettingsProvider (shared_preferences)', () {
    setUp(() {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
    });

    test('pembukaan pertama: tema terang, grid, durasi reguler', () async {
      final settings = SettingsProvider();
      await settings.load();
      expect(settings.themeMode, ThemeMode.light);
      expect(settings.isGrid, isTrue);
      expect(settings.durasiBawaan, 'reguler');
    });

    test('nilai tetap ada setelah aplikasi dibuka ulang', () async {
      final settings = SettingsProvider();
      await settings.setDark(true);
      await settings.setDurasiBawaan('express');

      // Objek baru = aplikasi dibuka ulang: nilai dibaca lagi dari penyimpanan
      final dibukaLagi = SettingsProvider();
      await dibukaLagi.load();
      expect(dibukaLagi.isDark, isTrue);
      expect(dibukaLagi.durasiBawaan, 'express');
    });
  });
}
