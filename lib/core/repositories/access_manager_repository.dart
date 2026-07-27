import '../models/app_user_model.dart';
import '../services/access_manager_service.dart';

class AccessManagerRepository {
  final AccessManagerService _service;

  AccessManagerRepository(this._service);

  Stream<List<AppUser>> watchAllUsers() => _service.watchAllUsers();

  Future<void> revokeAccess(String targetUid) => _service.revokeAccess(targetUid);

  Future<void> deleteUserPermanently(String targetUid) =>
      _service.deleteUserPermanently(targetUid);

  Future<void> restoreAccess(String targetUid) => _service.restoreAccess(targetUid);
}
