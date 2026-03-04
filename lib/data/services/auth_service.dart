import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../domain/enums/user_sub_role.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email']);

  // ─── Stream auth state ───────────────────────────────────────────────────────
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  User? get currentUser => _firebaseAuth.currentUser;

  // ─── Register Email/Password ─────────────────────────────────────────────────
  Future<UserModel> registerWithEmail({
    required String name,
    required String email,
    required String password,
    required UserSubRole subRole,
  }) async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      final user = credential.user!;

      final userModel = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        role: 'user',
        subRole: subRole,
      );

      await _saveUserToFirestore(userModel);

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ─── Register Admin (Hardcoded) ──────────────────────────────────────────────
  Future<UserModel> registerAdmin() async {
    try {
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: 'admin@fluido.com',
        password: 'admin123',
      );

      final user = credential.user!;

      final userModel = UserModel(
        uid: user.uid,
        email: 'admin@fluido.com',
        name: 'Admin Fluido',
        role: 'admin',
        subRole: UserSubRole.admin,
      );

      await _saveUserToFirestore(userModel);

      return userModel;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        throw 'Admin sudah terdaftar. Silakan login dengan admin@fluido.com';
      }
      throw _mapFirebaseError(e);
    }
  }

  // ─── Login Email/Password ────────────────────────────────────────────────────
  Future<UserModel> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      final userModel = await getUserFromFirestore(
        _firebaseAuth.currentUser!.uid,
      );

      if (userModel == null) {
        throw Exception('Data user tidak ditemukan. Silakan hubungi admin.');
      }

      return userModel;
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ─── Login Google ────────────────────────────────────────────────────────────
  /// Returns [UserModel] jika user lama (data sudah ada di Firestore).
  /// Returns null jika user baru (belum ada di Firestore → perlu pilih subRole).
  Future<({UserModel? userModel, User googleUser})> loginWithGoogle() async {
    try {
      final googleAccount = await _googleSignIn.signIn();
      if (googleAccount == null) {
        throw Exception('Login Google dibatalkan.');
      }

      final googleAuth = await googleAccount.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _firebaseAuth.signInWithCredential(
        credential,
      );

      final firebaseUser = userCredential.user!;

      // Cek apakah user sudah ada di Firestore
      final existingUser = await getUserFromFirestore(firebaseUser.uid);

      return (userModel: existingUser, googleUser: firebaseUser);
    } on FirebaseAuthException catch (e) {
      throw _mapFirebaseError(e);
    }
  }

  // ─── Simpan data Google user baru ke Firestore ───────────────────────────────
  Future<UserModel> saveGoogleUserWithSubRole({
    required UserSubRole subRole,
  }) async {
    final firebaseUser = _firebaseAuth.currentUser;
    if (firebaseUser == null) throw Exception('User tidak terautentikasi.');

    final userModel = UserModel(
      uid: firebaseUser.uid,
      email: firebaseUser.email ?? '',
      name: firebaseUser.displayName ?? 'Pengguna',
      role: 'user',
      subRole: subRole,
    );

    await _saveUserToFirestore(userModel);
    return userModel;
  }

  // ─── Ambil data user dari Firestore ─────────────────────────────────────────
  Future<UserModel?> getUserFromFirestore(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserModel.fromMap(doc.data()!);
  }

  // ─── Simpan user ke Firestore ────────────────────────────────────────────────
  Future<void> _saveUserToFirestore(UserModel user) async {
    await _firestore.collection('users').doc(user.uid).set(user.toMap());
  }

  // ─── Sign Out ────────────────────────────────────────────────────────────────
  Future<void> signOut() async {
    await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
  }

  // ─── Map Firebase error ke pesan Indonesia ───────────────────────────────────
  String _mapFirebaseError(FirebaseAuthException e) {
    switch (e.code) {
      case 'email-already-in-use':
        return 'Email sudah digunakan. Silakan login atau gunakan email lain.';
      case 'invalid-email':
        return 'Format email tidak valid.';
      case 'weak-password':
        return 'Password terlalu lemah. Gunakan minimal 6 karakter.';
      case 'user-not-found':
        return 'Email tidak terdaftar.';
      case 'wrong-password':
        return 'Password salah.';
      case 'invalid-credential':
        return 'Email atau password salah.';
      case 'user-disabled':
        return 'Akun ini telah dinonaktifkan.';
      case 'too-many-requests':
        return 'Terlalu banyak percobaan. Coba lagi nanti.';
      case 'network-request-failed':
        return 'Tidak ada koneksi internet.';
      default:
        return e.message ?? 'Terjadi kesalahan. Coba lagi.';
    }
  }
}
