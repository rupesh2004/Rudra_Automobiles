import 'package:firebase_auth/firebase_auth.dart';

import '../services/auth_service.dart';

class AuthRepository {
  final AuthService _authService;

  AuthRepository(this._authService);

  Stream<User?> get authStateChanges => _authService.authStateChanges;

  Future<UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    return _authService.signInWithEmailPassword(email, password);
  }

  Future<UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required String mobile,
  }) async {
    return _authService.signUpWithEmailPassword(
      email: email,
      password: password,
      name: name,
      mobile: mobile,
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    await _authService.signOut();
  }

  User? get currentUser => _authService.currentUser;

  Future<bool> isUserActive(String uid) => _authService.isUserActive(uid);

  Future<void> ensureSuperAdminRole(User user) =>
      _authService.ensureSuperAdminRole(user);

  Future<void> validateCurrentUserAccess(User user) =>
      _authService.validateCurrentUserAccess(user);
}
