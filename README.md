# Laundry 3008

Aplikasi Flutter untuk mencatat pesanan usaha laundry. Daftar layanan dan harga diambil dari REST API (file JSON di repositori ini), nota pesanan disimpan di HP dengan SQLite, dan login memakai Firebase Authentication. Kasir juga bisa mencatat status pembayaran, mengabari pelanggan lewat WhatsApp, dan melihat laporan pendapatan.

Tugas Proyek Akhir Aplikasi Mobile (DIF61144) dan Praktikum Aplikasi Mobile (DIF61145), Informatika Universitas Andalas.

| | |
|---|---|
| Nama | Arya Pratama Hendri |
| NIM | 2411533008 |
| Nama proyek | `isihlaundry_3008` |
| applicationId | `dev.appmob.arya.isihlaundry_3008` |
| Nama di HP | Laundry 3008 |

## Alur aplikasi

![Peta halaman](docs/peta-halaman.png)

Login → tab **Layanan** (grid dari API) → **Detail layanan** (Hero, pilih Reguler/Express, isi data pelanggan) → **Simpan pesanan** (SQLite) → tab **Pesanan** (geser untuk hapus, tekan lama untuk ubah status) → **Detail pesanan** (Tandai lunas, Kabari via WhatsApp) → tab **Profil** (Laporan pendapatan, Pelanggan, pengaturan, dan logout).

Warna label: hijau untuk Lunas, Selesai, dan Diambil; amber untuk Dicuci dan Belum lunas.

## Menyiapkan proyek di laptop

File platform Android, ikon aplikasi (`mipmap-*`), dan konfigurasi Firebase (`lib/firebase_options.dart`, `android/app/google-services.json`, project `isihlaundry-2411533008`) sudah terpasang di repositori ini.

1. Clone repositori, lalu buka foldernya di terminal.
2. Ambil package:
   ```
   flutter pub get
   ```
3. Pastikan di [Firebase Console](https://console.firebase.google.com) untuk project `isihlaundry-2411533008`, **Authentication → Sign-in method → Email/Password** sudah diaktifkan.
4. Periksa dan uji:
   ```
   flutter analyze
   flutter test
   ```
5. Jalankan: `flutter run`.

## REST API

Data layanan dibaca dari file JSON di repositori ini melalui raw.githubusercontent.com. **Repositori harus public**, karena raw URL dari repositori privat menjawab 404 dan aplikasi akan selalu menampilkan error state.

| | |
|---|---|
| Endpoint | `https://raw.githubusercontent.com/selaluar/2411533008_Aplikasi-mobile_Laundry/main/api/layanan.json` |
| Metode | GET, tanpa API key |
| Format | JSON |
| Kode | `lib/services/layanan_service.dart` |

Contoh respons (dipotong):

```json
{
  "toko": { "nama": "Laundry Isih Express", "alamat": "Padang, Sumatera Barat", "jam_buka": "08.00–21.00" },
  "durasi": [
    { "id": "reguler", "nama": "Reguler", "jam": 48, "biaya_tambah": 0 },
    { "id": "express", "nama": "Express", "jam": 24, "biaya_tambah": 5000 }
  ],
  "layanan": [
    {
      "id": 1, "nama": "Cuci Setrika", "kelompok": "Kiloan", "satuan": "kg", "harga": 7000,
      "gambar": "https://raw.githubusercontent.com/.../api/img/cuci-setrika.png",
      "populer": true, "deskripsi": "...", "tips": ["..."]
    }
  ]
}
```

Error yang ditangani:

| Keadaan | Pesan di aplikasi |
|---|---|
| Tidak ada internet (`ClientException`) | Tidak ada koneksi internet. |
| Lebih dari 10 detik (`TimeoutException`) | Server terlalu lama menjawab. Periksa koneksi internet. |
| Status selain 2xx | Server menjawab dengan status 404. |
| JSON rusak atau field salah tipe | Format data dari server tidak dikenali. |

Semua error tampil di error state dengan tombol **Coba lagi**. Gambar yang gagal dimuat diganti `assets/images/placeholder.png` (errorBuilder).

Layanan Firebase yang dipakai: **Firebase Authentication** (email/password): registrasi, login, logout, dan `authStateChanges` di `lib/pages/auth_gate.dart`.

## Penyimpanan lokal

**SQLite** (`lib/services/pesanan_database.dart`), file `isihlaundry.db`, versi 2, tabel `pesanan`:

| Kolom | Tipe | Isi |
|---|---|---|
| id | INTEGER PK AUTOINCREMENT | Nomor nota |
| nama_pelanggan | TEXT | |
| no_hp | TEXT | Boleh kosong |
| layanan_id, nama_layanan, gambar, satuan | INTEGER/TEXT | Salinan data layanan dari API |
| harga, biaya_tambah | INTEGER | Salinan harga saat pesanan dibuat |
| durasi | TEXT | Reguler / Express |
| jumlah | REAL | Boleh desimal untuk kg dan m² |
| catatan | TEXT | |
| status | TEXT | dicuci / selesai / diambil |
| lunas | INTEGER | 1 = Lunas, 0 = Bayar nanti (ditambah di versi 2) |
| dibuat_at, target_at | INTEGER | Milidetik sejak epoch |

Operasi: tambah (`insert`), tampil (`getAll`), ubah status (`updateStatus`), ubah pembayaran (`updateLunas`), hapus (`delete`).

Migrasi: `onUpgrade` menambah kolom `lunas` saat aplikasi versi lama (database versi 1) diperbarui, sehingga pesanan lama tidak hilang dan dianggap lunas.

**shared_preferences** (`lib/providers/settings_provider.dart`):

| Key | Tipe | Isi |
|---|---|---|
| `is_dark` | bool | Mode gelap |
| `is_grid` | bool | Tampilan grid atau list |
| `durasi_bawaan` | String | Durasi yang dipilih otomatis di detail (`reguler`/`express`) |

## Pemenuhan fitur wajib

| Kode | Fitur | File utama |
|---|---|---|
| W1 | Login, daftar akun, daftar layanan, detail layanan, daftar & detail pesanan, profil, laporan, pelanggan. Data dikirim lewat constructor (`LayananDetailPage(layanan:)`, `PesananDetailPage(pesanan:)`, `PelangganDetailPage(nama:)`) | `lib/pages/` |
| W2 | `GridView.builder`/`ListView.builder`, `Image.network` dengan loadingBuilder & errorBuilder, logo aset lokal, font Poppins | `layanan_page.dart`, `widgets/layanan_image.dart`, `pubspec.yaml` |
| W3 | `PesananProvider` dipakai di HomePage (badge), LayananDetailPage, PesananPage, PesananDetailPage, ProfilPage, LaporanPage, PelangganPage; `context.watch` untuk tampilan, `context.read` untuk aksi | `lib/providers/` |
| W4 | `Layanan.fromJson`, service terpisah, cek statusCode, timeout 10 detik, empat keadaan (loading, data, kosong, error + coba lagi) | `services/layanan_service.dart`, `providers/layanan_provider.dart`, `pages/layanan_page.dart` |
| W5 | shared_preferences (3 key) dan sqflite (tambah, tampil, ubah, hapus), database versi 2 dengan `onUpgrade` | `services/pesanan_database.dart`, `providers/settings_provider.dart` |
| W6 | Hero gambar daftar → detail; animasi implicit (`AnimatedSwitcher` total, `AnimatedContainer` pilihan durasi & langkah status, `TweenAnimationBuilder` logo); gesture pull-to-refresh, swipe-to-delete, long press | `widgets/layanan_hero.dart`, `pages/layanan_detail_page.dart`, `pages/pesanan_page.dart` |
| W7 | Registrasi, login, logout Firebase; pesan error berbahasa Indonesia; HomePage hanya lewat `authStateChanges` | `services/auth_service.dart`, `pages/auth_gate.dart` |
| W8 | 35 test lulus: unit test (format, model, service, provider, SQLite + migrasi, SharedPreferences, WhatsApp, laporan) dan widget test dengan MockClient, FakeAuthService, MemoryPesananStore; `flutter analyze` tanpa issue | `test/` |
| W9 | Signing dari `key.properties`, izin INTERNET, nama & ikon sendiri | `android/app/build.gradle.kts`, `AndroidManifest.xml` |
| W10 | Nama proyek `isihlaundry_3008`, applicationId `dev.appmob.arya.isihlaundry_3008`, label `Laundry 3008` | `pubspec.yaml`, `android/` |

Fitur bonus: pencarian dengan debounce (`LayananProvider.cari`) dan grid responsif dengan `LayoutBuilder`.

## Fitur tambahan usaha laundry

| Fitur | Keterangan | File utama |
|---|---|---|
| Status pembayaran | Pilih Lunas / Bayar nanti saat membuat pesanan, label "Belum lunas" di kartu nota, tombol Tandai lunas di detail | `models/pesanan.dart`, `services/pesanan_database.dart` |
| Kabari via WhatsApp | Membuka WhatsApp pelanggan lewat link `https://wa.me/62...?text=...` dengan pesan sesuai status cucian (package `url_launcher`) | `utils/whatsapp.dart`, `pages/pesanan_detail_page.dart` |
| Laporan pendapatan | Uang masuk (hari ini, 7 hari, total), tagihan belum dibayar, nota per status, layanan terlaris | `utils/laporan.dart`, `pages/laporan_page.dart` |
| Pelanggan | Daftar pelanggan dari pesanan beserta jumlah nota, total belanja, dan riwayat nota | `utils/laporan.dart`, `pages/pelanggan_page.dart` |

Laporan dan Pelanggan dibuka dari tab Profil, bagian "Usaha". Semua data tetap dari SQLite lokal melalui `PesananProvider`.

## APK rilis

1. Buat keystore sendiri, simpan **di luar** folder proyek (jangan di-commit):
   ```
   keytool -genkey -v -keystore %USERPROFILE%\isihlaundry-3008.jks -keyalg RSA -keysize 2048 -validity 10000 -alias isihlaundry
   ```
2. Buat `android/key.properties` (sudah ada di `.gitignore`):
   ```
   storePassword=PASSWORD_KEYSTORE
   keyPassword=PASSWORD_KEY
   keyAlias=isihlaundry
   storeFile=C:\\Users\\NAMA\\isihlaundry-3008.jks
   ```
3. Build dan pasang:
   ```
   flutter build apk --release
   adb install build/app/outputs/flutter-apk/app-release.apk
   ```
4. Ganti nama file menjadi `AppMob-UAS-2411533008-AryaPratamaHendri.apk` untuk pengumpulan.

## Arsitektur

![Arsitektur](docs/arsitektur.png)

Widget membaca data dari provider (`context.watch`) dan memanggil aksi provider (`context.read`). Provider memanggil service, lalu `notifyListeners()` memperbarui tampilan.

## Struktur folder

```
api/            layanan.json dan gambar layanan (sumber REST API)
lib/
  main.dart     MultiProvider
  theme.dart    palet warna navy dan tema terang/gelap (dari prototipe UI)
  models/       Layanan, Durasi, Katalog, Pesanan
  services/     HTTP, Firebase Auth, SQLite
  providers/    LayananProvider, PesananProvider, SettingsProvider
  pages/        satu file per halaman
  widgets/      widget yang dipakai ulang
  utils/        format rupiah, angka, tanggal
test/           unit test dan widget test
docs/           diagram peta halaman dan arsitektur (sumber .dot + gambar)
```
