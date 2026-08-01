import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/constants/admin_constants.dart';
import '../../../core/repositories/access_manager_repository.dart';
import '../../../core/repositories/auth_repository.dart';
import '../../../core/services/access_manager_service.dart';
import '../../../core/services/auth_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final service = ref.read(authServiceProvider);
  return AuthRepository(service);
});

final accessManagerServiceProvider =
    Provider<AccessManagerService>((ref) => AccessManagerService());

final accessManagerRepositoryProvider = Provider<AccessManagerRepository>((ref) {
  final service = ref.read(accessManagerServiceProvider);
  return AccessManagerRepository(service);
});

class AuthState {
  final User? user;
  final bool isLoading;
  final String? error;

  const AuthState({this.user, this.isLoading = false, this.error});

  AuthState copyWith({User? user, bool? isLoading, String? error}) {
    return AuthState(
      user: user ?? this.user,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _repository;

  AuthNotifier(this._repository) : super(const AuthState()) {
    _repository.authStateChanges.listen((user) async {
      if (user != null) {
        try {
          await _repository.validateCurrentUserAccess(user);
        } on FirebaseAuthException catch (e) {
          state = state.copyWith(
            user: null,
            isLoading: false,
            error: e.message ?? 'Access denied.',
          );
          return;
        } catch (_) {
          await _repository.signOut();
          state = state.copyWith(
            user: null,
            isLoading: false,
            error: 'Your access has been revoked. Contact the administrator.',
          );
          return;
        }
      }
      state = state.copyWith(user: user, isLoading: false, error: null);
    });
  }

  Future<void> signIn(String email, String password) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.signInWithEmailPassword(email, password);
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.message ?? e.code,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> signUp({
    required String email,
    required String password,
    required String name,
    required String mobile,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.signUpWithEmailPassword(
        email: email,
        password: password,
        name: name,
        mobile: mobile,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> resetPassword(String email) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _repository.sendPasswordResetEmail(email);
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }

  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    try {
      await FirebaseAuth.instance.signOut();
      state = AuthState(user: null, isLoading: false);
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
    }
  }
}

final authStateProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repo = ref.read(authRepositoryProvider);
  return AuthNotifier(repo);
});

final isSuperAdminProvider = Provider<bool>((ref) {
  final user = ref.watch(authStateProvider).user;
  return isSuperAdminEmail(user?.email);
});

final currentUserProvider = FutureProvider<Map<String, dynamic>?>((ref) async {
  final user = ref.watch(authStateProvider).user;
  if (user == null) return null;
  final firestore = FirebaseFirestore.instance;
  final doc = await firestore.collection('users').doc(user.uid).get();
  if (doc.exists) {
    return doc.data();
  }
  return null;
});
