import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';

import 'firebase_options.dart';

/// Script untuk memperbaiki role admin di Firestore
/// Gunakan sekali saja untuk update data admin yang sudah ada

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const FixAdminRoleApp());
}

class FixAdminRoleApp extends StatelessWidget {
  const FixAdminRoleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fix Admin Role',
      home: const FixAdminRoleScreen(),
    );
  }
}

class FixAdminRoleScreen extends StatefulWidget {
  const FixAdminRoleScreen({super.key});

  @override
  State<FixAdminRoleScreen> createState() => _FixAdminRoleScreenState();
}

class _FixAdminRoleScreenState extends State<FixAdminRoleScreen> {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;
  String _message = 'Klik tombol untuk memperbaiki role admin di Firestore';
  bool _isLoading = false;

  Future<void> _fixAdminRole() async {
    setState(() {
      _isLoading = true;
      _message = 'Sedang memperbaiki...';
    });

    try {
      // Query user berdasarkan email
      final querySnapshot = await _firestore
          .collection('users')
          .where('email', isEqualTo: 'admin@fluido.com')
          .get();

      if (querySnapshot.docs.isEmpty) {
        setState(() {
          _message =
              '❌ Admin tidak ditemukan di Firestore.\n\n'
              'Pastikan sudah membuat admin terlebih dahulu.';
          _isLoading = false;
        });
        return;
      }

      final adminDoc = querySnapshot.docs.first;
      final uid = adminDoc.id;

      // Lihat data sebelumnya
      final oldData = adminDoc.data();
      final oldRole = oldData['role'];

      // Update role dan subRole menjadi 'admin'
      await _firestore.collection('users').doc(uid).update({
        'role': 'admin',
        'subRole': 'admin',
      });

      // Verifikasi update berhasil
      final updatedDoc = await _firestore.collection('users').doc(uid).get();
      final newRole = updatedDoc.data()?['role'];
      final newSubRole = updatedDoc.data()?['subRole'];

      setState(() {
        _message =
            '✅ Berhasil!\n\n'
            'UID: $uid\n'
            'Email: admin@fluido.com\n'
            'Role sebelumnya: $oldRole\n'
            'Role sekarang: $newRole\n'
            'SubRole sekarang: $newSubRole\n\n'
            'Kembalikan main.dart dan login ulang sebagai admin.';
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
        title: const Text('Fix Admin Role'),
        backgroundColor: Colors.deepPurple,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.build, size: 64, color: Colors.deepPurple),
              const SizedBox(height: 24),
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
                  onPressed: _fixAdminRole,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 16,
                    ),
                  ),
                  child: const Text(
                    'Perbaiki Role Admin',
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
