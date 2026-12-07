// Widget test Isih Laundry. Semua layanan luar diganti tiruan: http
// (MockClient), SharedPreferences di memori, pesanan di memori, dan
// FakeAuthService pengganti Firebase.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:isihlaundry_3008/main.dart';
import 'package:isihlaundry_3008/models/pesanan.dart';
import 'package:isihlaundry_3008/providers/layanan_provider.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/providers/settings_provider.dart';
import 'package:isihlaundry_3008/services/auth_service.dart';
import 'package:isihlaundry_3008/services/layanan_service.dart';
import 'package:isihlaundry_3008/widgets/layanan_card.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'fakes.dart';

/// Ukuran layar HP 360 x 800 dp.
void usePhoneSize(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
}

/// Susunan provider sama seperti di main.dart, tetapi dengan tiruan.
Widget buildApp(
  http.Client client, {
  AuthService? auth,
  MemoryPesananStore? store,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (context) => SettingsProvider()..load()),
      ChangeNotifierProvider(
        create: (context) =>
            PesananProvider(store ?? MemoryPesananStore())..load(),
      ),
      // Bawaan: user sudah login, sehingga AuthGate langsung ke HomePage
      Provider<AuthService>(
        create: (context) =>
            auth ?? FakeAuthService(signedInAs: 'arya@unand.ac.id'),
      ),
      Provider(create: (context) => LayananService(client: client)),
      ChangeNotifierProvider(
        create: (context) =>
            LayananProvider(context.read<LayananService>())..muat(),
      ),
    ],
    child: const IsihLaundryApp(),
  );
}

/// Pesanan contoh dari layanan pertama hasil API tiruan.
Pesanan pesananDari(LayananProvider provider, String nama) => Pesanan.baru(
      layanan: provider.layanan.first,
      durasi: provider.durasi.first,
      jumlah: 2,
      namaPelanggan: nama,
    );

void main() {
  setUp(() {
    // SharedPreferences di memori, kosong pada awal setiap test
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('Belum login: LoginPage tampil, login berhasil membuka daftar',
      (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(buildApp(okClient(), auth: FakeAuthService()));
    await tester.pumpAndSettle();
    expect(find.text('Masuk untuk mencatat pesanan laundry'), findsOneWidget);
    expect(find.byType(LayananGridCard), findsNothing);

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'arya@unand.ac.id');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'rahasia123');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.byType(LayananGridCard), findsNWidgets(3));
  });

  testWidgets('Password salah menampilkan pesan error', (tester) async {
    usePhoneSize(tester);
    await tester.pumpWidget(buildApp(okClient(), auth: FakeAuthService()));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, 'Email'), 'arya@unand.ac.id');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'), 'salah');
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pumpAndSettle();

    expect(find.text('Email atau password salah.'), findsOneWidget);
  });

  testWidgets('Tanpa internet: error state, lalu Coba lagi memuat data',
      (tester) async {
    usePhoneSize(tester);
    final server = SwitchableClient(); // awalnya offline
    await tester.pumpWidget(buildApp(server.client));
    await tester.pumpAndSettle();

    expect(find.text('Tidak ada koneksi internet.'), findsOneWidget);
    expect(find.byType(LayananGridCard), findsNothing);

    server.online = true;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();

    expect(find.byType(LayananGridCard), findsNWidgets(3));
  });

  testWidgets('Membuat pesanan dari detail, lalu tampil di tab Pesanan',
      (tester) async {
    usePhoneSize(tester);
    final store = MemoryPesananStore();
    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();

    // Buka detail Cuci Setrika
    await tester.tap(find.text('Cuci Setrika'));
    await tester.pumpAndSettle();

    final nama = find.widgetWithText(TextFormField, 'Nama pelanggan');
    await tester.ensureVisible(nama);
    await tester.enterText(nama, 'Budi');
    final jumlah = find.widgetWithText(TextFormField, 'Jumlah (kg)');
    await tester.ensureVisible(jumlah);
    await tester.enterText(jumlah, '5');
    await tester.pumpAndSettle();
    expect(find.text('Rp35.000'), findsOneWidget); // 7.000 x 5 kg

    await tester.tap(find.text('Simpan pesanan'));
    await tester.pumpAndSettle();
    expect(store.rows.single.namaPelanggan, 'Budi'); // tersimpan

    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Budi · Cuci Setrika'), findsOneWidget);
  });

  testWidgets('Geser pesanan ke kiri menghapusnya', (tester) async {
    usePhoneSize(tester);
    final store = MemoryPesananStore();
    await tester.pumpWidget(buildApp(okClient(), store: store));
    await tester.pumpAndSettle();

    // Siapkan satu pesanan lewat provider
    final context = tester.element(find.byType(LayananGridCard).first);
    final layananProvider = context.read<LayananProvider>();
    await context.read<PesananProvider>().tambah(
          pesananDari(layananProvider, 'Sari'),
        );
    await tester.tap(find.text('Pesanan'));
    await tester.pumpAndSettle();
    expect(find.text('Sari · Cuci Setrika'), findsOneWidget);

    await tester.drag(
        find.text('Sari · Cuci Setrika'), const Offset(-500, 0));
    await tester.pumpAndSettle();

    expect(find.text('Sari · Cuci Setrika'), findsNothing);
    expect(store.rows, isEmpty);
    expect(find.text('Urungkan'), findsOneWidget);
  });
}
