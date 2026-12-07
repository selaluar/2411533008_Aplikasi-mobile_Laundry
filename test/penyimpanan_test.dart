// Unit test penyimpanan lokal: PesananDatabase dengan SQLite versi komputer
// (sqflite_common_ffi) dan SettingsProvider dengan SharedPreferences di memori.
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
