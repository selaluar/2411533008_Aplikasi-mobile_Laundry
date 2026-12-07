import 'package:flutter/material.dart';
import 'package:isihlaundry_3008/pages/home_page.dart';
import 'package:isihlaundry_3008/pages/login_page.dart';
import 'package:isihlaundry_3008/services/auth_service.dart';
import 'package:provider/provider.dart';

/// Menentukan halaman pertama berdasarkan status login (authStateChanges).
/// Tidak ada Navigator.push: saat status berubah, StreamBuilder melakukan
/// build ulang dan menampilkan halaman yang sesuai. Jadi HomePage hanya
/// dapat dibuka setelah login.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  // Stream dibuat SEKALI di initState, bukan di build()
  late final Stream<String?> _authStream;

  @override
  void initState() {
    super.initState();
    _authStream = context.read<AuthService>().authStateChanges();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _authStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final email = snapshot.data;
        return email == null ? const LoginPage() : const HomePage();
      },
    );
  }
}
