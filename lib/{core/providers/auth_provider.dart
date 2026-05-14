import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

// ─── Service provider ────────────────────────────────────────────────────────

final authServiceProvider = Provider<AuthService>((_) => AuthService());

// ─── Auth State ──────────────────────────────────────────────────────────────

class AuthState {
  final bool isLoggedIn;
  final String? uid;
  final String? email;
  final String? displayName;
  final String? role;
  final String? schoolId; // null = superadmin (all schools)

  const AuthState({
    required this.isLoggedIn,
    this.uid,
    this.email,
    this.displayName,
    this.role,
    this.schoolId,
  });

  const AuthState.loggedOut()
      : isLoggedIn = false,
        uid = null,
        email = null,
        displayName = null,
        role = null,
        schoolId = null;

  bool get isSuperAdmin => role == 'superadmin';

  String get initials {
    if (displayName != null && displayName!.isNotEmpty) {
      final parts = displayName!.trim().split(' ');
      if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      return displayName![0].toUpperCase();
    }
    if (email != null && email!.isNotEmpty) return email![0].toUpperCase();
    return 'A';
  }
}

final authProvider = StateProvider<AuthState>(
  (_) => const AuthState.loggedOut(),
);

// ─── Login State (for the login screen UI) ───────────────────────────────────

enum LoginStatus { idle, loading, error }

class LoginState {
  final LoginStatus status;
  final String? errorMessage;

  const LoginState({
    this.status = LoginStatus.idle,
    this.errorMessage,
  });

  bool get isLoading => status == LoginStatus.loading;
  bool get hasError => status == LoginStatus.error;
}

class LoginNotifier extends StateNotifier<LoginState> {
  final Ref _ref;

  LoginNotifier(this._ref) : super(const LoginState());

  Future<bool> signIn(String email, String password) async {
    state = const LoginState(status: LoginStatus.loading);

    final service = _ref.read(authServiceProvider);
    final result = await service.signIn(email, password);

    if (result.success) {
      _ref.read(authProvider.notifier).state = AuthState(
        isLoggedIn: true,
        uid: result.uid,
        email: result.email,
        role: result.role,
        displayName: result.displayName,
        schoolId: result.schoolId,
      );
      state = const LoginState();
      return true;
    } else {
      state = LoginState(
        status: LoginStatus.error,
        errorMessage: result.errorMessage,
      );
      return false;
    }
  }

  Future<bool> sendPasswordReset(String email) async {
    try {
      final service = _ref.read(authServiceProvider);
      await service.sendPasswordReset(email);
      state = const LoginState();
      return true;
    } catch (_) {
      state = const LoginState(
        status: LoginStatus.error,
        errorMessage: 'Could not send reset email. Check the address and try again.',
      );
      return false;
    }
  }

  void clearError() {
    if (state.hasError) state = const LoginState();
  }
}

final loginProvider =
    StateNotifierProvider.autoDispose<LoginNotifier, LoginState>(
  (ref) => LoginNotifier(ref),
);
