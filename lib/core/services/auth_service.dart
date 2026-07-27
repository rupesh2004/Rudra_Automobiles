import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

import '../constants/admin_constants.dart';

class AuthService {
  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  Future<firebase_auth.UserCredential> signInWithEmailPassword(
    String email,
    String password,
  ) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );

    await _validateUserAccess(credential.user!);
    await ensureSuperAdminRole(credential.user!);
    return credential;
  }

  Future<firebase_auth.UserCredential> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
    required String mobile,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    await credential.user?.updateDisplayName(name);

    final role = isSuperAdminEmail(email) ? 'superAdmin' : 'user';

    await _firestore.collection('users').doc(credential.user!.uid).set({
      'uid': credential.user!.uid,
      'name': name,
      'email': email,
      'mobile': mobile,
      'role': role,
      'isActive': true,
      'createdAt': FieldValue.serverTimestamp(),
    });

    return credential;
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _auth.signOut();
  }

  firebase_auth.User? get currentUser => _auth.currentUser;

  Future<bool> isUserActive(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) return true;
    return doc.data()?['isActive'] ?? true;
  }

  Future<void> ensureSuperAdminRole(firebase_auth.User user) async {
    if (!isSuperAdminEmail(user.email)) return;

    await _firestore.collection('users').doc(user.uid).set(
      {
        'role': 'superAdmin',
        'isActive': true,
        'email': user.email,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> validateCurrentUserAccess(firebase_auth.User user) async {
    await _validateUserAccess(user);
    await ensureSuperAdminRole(user);
  }

  Future<void> _validateUserAccess(firebase_auth.User user) async {
    final doc = await _firestore.collection('users').doc(user.uid).get();
    if (!doc.exists) return;

    final isActive = doc.data()?['isActive'] ?? true;
    if (!isActive) {
      await signOut();
      throw firebase_auth.FirebaseAuthException(
        code: 'access-revoked',
        message: 'Your access has been revoked. Contact the administrator.',
      );
    }
  }
}
