import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/services/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _authService;

  AuthBloc({required AuthService authService})
    : _authService = authService,
      super(const AuthInitial()) {
    on<AuthCheckRequested>(_onAuthCheckRequested);
    on<RegisterWithEmailRequested>(_onRegisterWithEmail);
    on<LoginWithEmailRequested>(_onLoginWithEmail);
    on<LoginWithGoogleRequested>(_onLoginWithGoogle);
    on<GoogleUserSubRoleSelected>(_onGoogleUserSubRoleSelected);
    on<SignOutRequested>(_onSignOut);
  }

  // ─── Check sesi aktif ────────────────────────────────────────────────────────
  Future<void> _onAuthCheckRequested(
    AuthCheckRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final firebaseUser = _authService.currentUser;
      if (firebaseUser == null) {
        emit(const AuthUnauthenticated());
        return;
      }

      final userModel = await _authService.getUserFromFirestore(
        firebaseUser.uid,
      );
      if (userModel == null) {
        emit(const AuthUnauthenticated());
        return;
      }

      emit(AuthAuthenticated(user: userModel));
    } catch (_) {
      emit(const AuthUnauthenticated());
    }
  }

  // ─── Register email/password ─────────────────────────────────────────────────
  Future<void> _onRegisterWithEmail(
    RegisterWithEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _authService.registerWithEmail(
        name: event.name,
        email: event.email,
        password: event.password,
        subRole: event.subRole,
      );
      emit(const AuthRegisterSuccess());
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  // ─── Login email/password ────────────────────────────────────────────────────
  Future<void> _onLoginWithEmail(
    LoginWithEmailRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authService.loginWithEmail(
        email: event.email,
        password: event.password,
      );

      // DEBUG: Print user data
      print('🔍 AUTH BLOC - Login berhasil');
      print('🔍 AUTH BLOC - Email: ${user.email}');
      print('🔍 AUTH BLOC - Role: ${user.role}');
      print('🔍 AUTH BLOC - SubRole: ${user.subRole}');
      print('🔍 AUTH BLOC - Name: ${user.name}');

      emit(AuthAuthenticated(user: user));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  // ─── Login Google ────────────────────────────────────────────────────────────
  Future<void> _onLoginWithGoogle(
    LoginWithGoogleRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final result = await _authService.loginWithGoogle();

      if (result.userModel != null) {
        // User lama → langsung authenticated
        emit(AuthAuthenticated(user: result.userModel!));
      } else {
        // User baru → perlu pilih subRole
        emit(const AuthGoogleUserNeedsSubRole());
      }
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  // ─── Google user baru memilih subRole ───────────────────────────────────────
  Future<void> _onGoogleUserSubRoleSelected(
    GoogleUserSubRoleSelected event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final user = await _authService.saveGoogleUserWithSubRole(
        subRole: event.subRole,
      );
      emit(AuthAuthenticated(user: user));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  // ─── Sign out ────────────────────────────────────────────────────────────────
  Future<void> _onSignOut(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    await _authService.signOut();
    emit(const AuthUnauthenticated());
  }
}
