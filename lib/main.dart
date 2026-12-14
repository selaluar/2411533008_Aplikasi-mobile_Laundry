import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/firebase_options.dart';
import 'package:isihlaundry_3008/pages/auth_gate.dart';
import 'package:isihlaundry_3008/providers/layanan_provider.dart';
import 'package:isihlaundry_3008/providers/pesanan_provider.dart';
import 'package:isihlaundry_3008/providers/settings_provider.dart';
import 'package:isihlaundry_3008/services/auth_service.dart';
import 'package:isihlaundry_3008/services/layanan_service.dart';
import 'package:isihlaundry_3008/services/pesanan_database.dart';
import 'package:isihlaundry_3008/theme.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  // Wajib sebelum memakai plugin di dalam main
  WidgetsFlutterBinding.ensureInitialized();
  // Menghubungkan aplikasi dengan project Firebase (firebase_options.dart)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Data lokal dibaca sebelum runApp agar tampilan pertama sudah benar
  final settings = SettingsProvider();
  final pesanan = PesananProvider(PesananDatabase());
  await Future.wait([settings.load(), pesanan.load()]);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: settings),
        ChangeNotifierProvider.value(value: pesanan),
        Provider<AuthService>(create: (context) => FirebaseAuthService()),
        // Provider biasa: service tidak berubah, jadi tidak perlu notifyListeners
        Provider(
          create: (context) => LayananService(),
          dispose: (context, service) => service.close(),
        ),
        // Dibuat saat pertama dibaca, lalu langsung memuat data dari API
        ChangeNotifierProvider(
          create: (context) =>
              LayananProvider(context.read<LayananService>())..muat(),
        ),
      ],
      child: const IsihLaundryApp(),
    ),
  );
}

class IsihLaundryApp extends StatelessWidget {
  const IsihLaundryApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeMode = context.watch<SettingsProvider>().themeMode;

    return MaterialApp(
      title: 'Isih Laundry 3008',
      debugShowCheckedModeBanner: false,
      // Tema navy dari prototipe UI (lib/theme.dart), font Poppins lokal
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: themeMode,
      home: const AuthGate(), // login dulu, baru HomePage
    );
  }
}
