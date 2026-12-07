import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Pengaturan aplikasi yang disimpan di HP dengan SharedPreferencesAsync.
class SettingsProvider extends ChangeNotifier {
  SettingsProvider({SharedPreferencesAsync? prefs})
      : _prefs = prefs ?? SharedPreferencesAsync();

  // Daftar key shared_preferences (dicantumkan di laporan)
  static const keyDark = 'is_dark';
  static const keyGrid = 'is_grid';
  static const keyDurasi = 'durasi_bawaan';

  final SharedPreferencesAsync _prefs;

  // Nilai disimpan di field agar build() dapat membacanya tanpa await
  bool _isDark = false;
  bool _isGrid = true;
  String _durasiBawaan = 'reguler';

  bool get isDark => _isDark;
  bool get isGrid => _isGrid;
  String get durasiBawaan => _durasiBawaan;
  ThemeMode get themeMode => _isDark ? ThemeMode.dark : ThemeMode.light;

  /// Dipanggil sekali di main, sebelum runApp.
  Future<void> load() async {
    // null berarti key belum pernah disimpan (pembukaan pertama)
    _isDark = await _prefs.getBool(keyDark) ?? false;
    _isGrid = await _prefs.getBool(keyGrid) ?? true;
    _durasiBawaan = await _prefs.getString(keyDurasi) ?? 'reguler';
    notifyListeners();
  }

  Future<void> setDark(bool value) async {
    _isDark = value;
    notifyListeners(); // tampilan berubah lebih dulu
    await _prefs.setBool(keyDark, value); // lalu disimpan
  }

  Future<void> setGrid(bool value) async {
    _isGrid = value;
    notifyListeners();
    await _prefs.setBool(keyGrid, value);
  }

  Future<void> setDurasiBawaan(String id) async {
    _durasiBawaan = id;
    notifyListeners();
    await _prefs.setString(keyDurasi, id);
  }
}
