import 'package:equatable/equatable.dart';
import '../../../domain/enums/user_sub_role.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

// Dipanggil saat app start untuk cek sesi aktif
class AuthCheckRequested extends AuthEvent {
  const AuthCheckRequested();
}

// Register dengan email/password
class RegisterWithEmailRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;
  final UserSubRole subRole;

  const RegisterWithEmailRequested({
    required this.name,
    required this.email,
    required this.password,
    required this.subRole,
  });

  @override
  List<Object?> get props => [name, email, password, subRole];
}

// Login dengan email/password
class LoginWithEmailRequested extends AuthEvent {
  final String email;
  final String password;

  const LoginWithEmailRequested({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

// Login dengan Google
class LoginWithGoogleRequested extends AuthEvent {
  const LoginWithGoogleRequested();
}

// Simpan subRole untuk user Google baru
class GoogleUserSubRoleSelected extends AuthEvent {
  final UserSubRole subRole;

  const GoogleUserSubRoleSelected({required this.subRole});

  @override
  List<Object?> get props => [subRole];
}

// Logout
class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
