import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'data/services/auth_service.dart';
import 'firebase_options.dart';

/// Script untuk membuat akun admin
/// Email: admin@fluido.com
/// Password: admin123
///
/// Cara pakai:
/// 1. Ubah main.dart: import 'create_admin.dart'; dan ganti runApp(const FluidoApp()); dengan runApp(const CreateAdminApp());
/// 2. Run aplikasi
/// 3. Klik tombol "Buat Admin"
/// 4. Setelah berhasil, kembalikan main.dart seperti semula

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const CreateAdminApp());
}

class CreateAdminApp extends StatelessWidget {
  const CreateAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Create Admin', home: const CreateAdminScreen());
  }
}

class CreateAdminScreen extends StatefulWidget {
  const CreateAdminScreen({super.key});

  @override
  State<CreateAdminScreen> createState() => _CreateAdminScreenState();
}

class _CreateAdminScreenState extends State<CreateAdminScreen> {
  final _authService = AuthService();
  String _message = 'Klik tombol untuk membuat akun admin';
  bool _isLoading = false;

  Future<void> _createAdmin() async {
    setState(() {
      _isLoading = true;
      _message = 'Sedang membuat admin...';
    });

    try {
      await _authService.registerAdmin();
      setState(() {
        _message =
            '✅ Admin berhasil dibuat!\n\n'
            'Email: admin@fluido.com\n'
            'Password: admin123\n'
            'Role: admin\n\n'
            'Sekarang kembalikan main.dart seperti semula dan login sebagai admin.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _message = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Admin'),
        backgroundColor: Colors.blue,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 40),
              if (_isLoading)
                const CircularProgressIndicator()
              else
                ElevatedButton(
                  onPressed: _createAdmin,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                  ),
                  child: const Text(
                    'Buat Admin',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
