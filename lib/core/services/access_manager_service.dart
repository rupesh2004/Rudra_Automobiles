import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/admin_constants.dart';
import '../models/app_user_model.dart';

class AccessManagerService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseFunctions _functions = FirebaseFunctions.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  void _assertSuperAdmin() {
    if (!isSuperAdminEmail(_auth.currentUser?.email)) {
      throw Exception('Only the super admin can perform this action.');
    }
  }

  Stream<List<AppUser>> watchAllUsers() {
    _assertSuperAdmin();
    return _firestore.collection('users').snapshots().map((snapshot) {
      final users = snapshot.docs
          .map((doc) => AppUser.fromFirestore(doc.data(), doc.id))
          .toList();
      users.sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
      return users;
    });
  }

  Future<void> revokeAccess(String targetUid) async {
    _assertSuperAdmin();
    if (targetUid == _auth.currentUser?.uid) {
      throw Exception('You cannot revoke your own access.');
    }

    try {
      final callable = _functions.httpsCallable('revokeUserAccess');
      await callable.call({'targetUid': targetUid});
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'not-found' || e.code == 'unavailable') {
        await _revokeAccessViaFirestore(targetUid);
        return;
      }
      rethrow;
    }
  }

  Future<void> _revokeAccessViaFirestore(String targetUid) async {
    await _firestore.collection('users').doc(targetUid).update({
      'isActive': false,
      'accessRevokedAt': FieldValue.serverTimestamp(),
      'accessRevokedBy': _auth.currentUser?.uid,
    });
  }

  Future<void> deleteUserPermanently(String targetUid) async {
    _assertSuperAdmin();
    if (targetUid == _auth.currentUser?.uid) {
      throw Exception('You cannot delete your own account.');
    }

    final callable = _functions.httpsCallable('deleteUserPermanently');
    await callable.call({'targetUid': targetUid});
  }

  Future<void> restoreAccess(String targetUid) async {
    _assertSuperAdmin();

    try {
      final callable = _functions.httpsCallable('restoreUserAccess');
      await callable.call({'targetUid': targetUid});
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'not-found' || e.code == 'unavailable') {
        await _firestore.collection('users').doc(targetUid).update({
          'isActive': true,
          'accessRevokedAt': FieldValue.delete(),
          'accessRevokedBy': FieldValue.delete(),
        });
        return;
      }
      rethrow;
    }
  }
}
