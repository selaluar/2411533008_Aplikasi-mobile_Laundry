import 'package:flutter/material.dart';

/// Palet warna dari prototipe UI "Laundry Isih Express — Navy Blue".
/// Navy untuk warna utama, biru langit untuk aksen, hijau/amber/abu
/// hanya untuk status. Pasangan teks dan latar dipilih dengan kontras
/// minimal 4,5:1 (aksesibilitas).
class Warna {
  // Biru utama (AppBar, tombol, menu aktif)
  static const navy = Color(0xFF0F2C59);
  static const biruTinta = Color(0xFF1E4E8C);
  static const biruMuda = Color(0xFFEAF2FB);

  // Biru langit dari logo (tombol aksen, blok nomor nota)
  static const langit = Color(0xFF8CD4F0);

  // Teks dan latar
  static const tinta = Color(0xFF0F172A);
  static const redup = Color(0xFF4A5A6B);
  static const latar = Color(0xFFF4F7FB);
  static const garisInput = Color(0xFFB9C5D2);

  // Status: Dicuci (amber, masih diproses), Selesai dan Diambil (hijau)
  static const dicuci = Color(0xFF92400E);
  static const dicuciMuda = Color(0xFFFEF3C7);
  static const selesai = Color(0xFF15803D);
  static const selesaiMuda = Color(0xFFDCFCE7);
  static const diambil = Color(0xFF15803D);
  static const diambilMuda = Color(0xFFDCFCE7);

  // Pembayaran: Belum lunas (amber), Lunas (hijau, lihat PembayaranChip)
  static const belumLunas = Color(0xFF92400E);
  static const belumLunasMuda = Color(0xFFFEF3C7);

  // Galat dan hapus
  static const merah = Color(0xFFB91C1C);
}

/// Tema terang dan gelap. Font Poppins tetap dari aset lokal (pubspec.yaml).
ThemeData buildTheme(Brightness brightness) {
  final gelap = brightness == Brightness.dark;
  final skema = ColorScheme.fromSeed(
    seedColor: Warna.navy,
    brightness: brightness,
    primary: gelap ? Warna.langit : Warna.navy,
    error: gelap ? null : Warna.merah,
  );
  final radius = BorderRadius.circular(14);
  final garis = OutlineInputBorder(
    borderRadius: radius,
    borderSide: BorderSide(
      color: gelap ? skema.outline : Warna.garisInput,
      width: 1.5,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    fontFamily: 'Poppins',
    scaffoldBackgroundColor: gelap ? skema.surface : Warna.latar,
    appBarTheme: AppBarTheme(
      backgroundColor: gelap ? skema.surface : Warna.latar,
      foregroundColor: gelap ? skema.onSurface : Warna.tinta,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        fontFamily: 'Poppins',
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: gelap ? skema.onSurface : Warna.tinta,
      ),
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: gelap ? skema.surfaceContainerHigh : Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: gelap ? skema.surfaceContainerHigh : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: garis,
      enabledBorder: garis,
      focusedBorder: OutlineInputBorder(
        borderRadius: radius,
        borderSide: BorderSide(color: skema.primary, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(64, 52),
        shape: RoundedRectangleBorder(borderRadius: radius),
        textStyle: const TextStyle(
          fontFamily: 'Poppins',
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      selectedColor: gelap ? skema.primaryContainer : Warna.navy,
      checkmarkColor: gelap ? skema.onPrimaryContainer : Colors.white,
      labelStyle: TextStyle(
        fontFamily: 'Poppins',
        color: WidgetStateColor.resolveWith(
          (states) => states.contains(WidgetState.selected) && !gelap
              ? Colors.white
              : skema.onSurface,
        ),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: gelap ? skema.surfaceContainer : Colors.white,
      indicatorColor: gelap ? skema.primaryContainer : Warna.biruMuda,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: radius),
    ),
  );
}
