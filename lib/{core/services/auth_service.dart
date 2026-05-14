import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream of auth state changes
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  User? get currentUser => _auth.currentUser;

  /// Sign in and verify the user has an admin or superadmin role
  Future<AuthResult> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );

      final uid = credential.user?.uid;
      if (uid == null) return AuthResult.error('Authentication failed.');

      // Fetch user role from Firestore
      final userDoc = await _db.collection('users').doc(uid).get();
      if (!userDoc.exists) {
        await _auth.signOut();
        return AuthResult.error('No account found. Contact your administrator.');
      }

      final data = userDoc.data()!;
      final role = data['role'] as String?;

      if (role != 'admin' && role != 'superadmin') {
        await _auth.signOut();
        return AuthResult.error('Access denied. Admin accounts only.');
      }

      return AuthResult.success(
        uid: uid,
        email: credential.user!.email ?? email,
        role: role!,
        displayName: data['displayName'] as String?,
        schoolId: data['schoolId'] as String?,
      );
    } on FirebaseAuthException catch (e) {
      return AuthResult.error(_mapFirebaseError(e.code));
    } catch (e) {
      return AuthResult.error('An unexpected error occurred.');
    }
  }

  Future<void> signOut() => _auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  String _mapFirebaseError(String code) {
    switch (code) {
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Invalid email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'network-request-failed':
        return 'No internet connection.';
      default:
        return 'Sign in failed. Please try again.';
    }
  }
}

class AuthResult {
  final bool success;
  final String? errorMessage;
  final String? uid;
  final String? email;
  final String? role;
  final String? displayName;
  final String? schoolId;

  const AuthResult._({
    required this.success,
    this.errorMessage,
    this.uid,
    this.email,
    this.role,
    this.displayName,
    this.schoolId,
  });

  factory AuthResult.success({
    required String uid,
    required String email,
    required String role,
    String? displayName,
    String? schoolId,
  }) =>
      AuthResult._(
        success: true,
        uid: uid,
        email: email,
        role: role,
        displayName: displayName,
        schoolId: schoolId,
      );

  factory AuthResult.error(String message) =>
      AuthResult._(success: false, errorMessage: message);
}
