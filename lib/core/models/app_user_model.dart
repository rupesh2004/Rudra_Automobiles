import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String name;
  final String email;
  final String mobile;
  final String role;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? accessRevokedAt;

  const AppUser({
    required this.uid,
    required this.name,
    required this.email,
    required this.mobile,
    this.role = 'user',
    this.isActive = true,
    this.createdAt,
    this.accessRevokedAt,
  });

  bool get isSuperAdmin => role == 'superAdmin';

  factory AppUser.fromFirestore(Map<String, dynamic> data, String uid) {
    return AppUser(
      uid: uid,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      mobile: data['mobile'] ?? '',
      role: data['role'] ?? 'user',
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      accessRevokedAt: (data['accessRevokedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
      'mobile': mobile,
      'role': role,
      'isActive': isActive,
    };
  }
}
