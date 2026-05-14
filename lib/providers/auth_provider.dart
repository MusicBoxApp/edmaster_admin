import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) {
  return AuthService();
});

final authProvider = StreamProvider<User?>((ref) {
  return FirebaseAuth.instance.authStateChanges();
});

final loginProvider =
    FutureProvider.family<void, (String, String)>((ref, params) async {
  final authService = ref.watch(authServiceProvider);
  final (email, password) = params;
  await authService.loginWithEmail(email, password);
});

final logoutProvider = FutureProvider<void>((ref) async {
  final authService = ref.watch(authServiceProvider);
  await authService.logout();
});

final registerProvider =
    FutureProvider.family<void, (String, String, String, String)>(
        (ref, params) async {
  final authService = ref.watch(authServiceProvider);
  final (email, password, firstName, lastName) = params;
  await authService.registerWithEmail(email, password, firstName, lastName);
});
