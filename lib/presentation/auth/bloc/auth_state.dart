import 'package:equatable/equatable.dart';
import '../../../data/models/user_model.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

// Saat app baru dibuka / loading
class AuthInitial extends AuthState {
  const AuthInitial();
}

// Sedang proses (login, register, dll)
class AuthLoading extends AuthState {
  const AuthLoading();
}

// Authenticated — user sudah login & data Firestore ada
class AuthAuthenticated extends AuthState {
  final UserModel user;

  const AuthAuthenticated({required this.user});

  @override
  List<Object?> get props => [user];
}

// User Google baru — sudah login Firebase tapi belum pilih subRole
class AuthGoogleUserNeedsSubRole extends AuthState {
  const AuthGoogleUserNeedsSubRole();
}

// Belum login
class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

// Error
class AuthError extends AuthState {
  final String message;

  const AuthError({required this.message});

  @override
  List<Object?> get props => [message];
}

// Sukses register (arahkan ke login)
class AuthRegisterSuccess extends AuthState {
  const AuthRegisterSuccess();
}
