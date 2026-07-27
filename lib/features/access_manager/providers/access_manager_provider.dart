import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/models/app_user_model.dart';
import '../../../core/repositories/access_manager_repository.dart';
import '../../auth/providers/auth_provider.dart';

final allUsersStreamProvider = StreamProvider<List<AppUser>>((ref) {
  final repo = ref.watch(accessManagerRepositoryProvider);
  return repo.watchAllUsers();
});

class AccessManagerActionState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const AccessManagerActionState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  AccessManagerActionState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return AccessManagerActionState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

class AccessManagerNotifier extends StateNotifier<AccessManagerActionState> {
  final AccessManagerRepository _repository;

  AccessManagerNotifier(this._repository)
      : super(const AccessManagerActionState());

  Future<bool> revokeAccess(String uid) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _repository.revokeAccess(uid);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Access revoked successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> deleteUser(String uid) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _repository.deleteUserPermanently(uid);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'User deleted permanently.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  Future<bool> restoreAccess(String uid) async {
    state = state.copyWith(isLoading: true, error: null, successMessage: null);
    try {
      await _repository.restoreAccess(uid);
      state = state.copyWith(
        isLoading: false,
        successMessage: 'Access restored successfully.',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return false;
    }
  }

  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}

final accessManagerActionProvider =
    StateNotifierProvider<AccessManagerNotifier, AccessManagerActionState>((ref) {
  final repo = ref.read(accessManagerRepositoryProvider);
  return AccessManagerNotifier(repo);
});
