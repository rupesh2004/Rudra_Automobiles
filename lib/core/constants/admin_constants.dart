/// Only this email can revoke access or permanently delete users.
const superAdminEmail = 'bhosalerupesh67@gmail.com';

bool isSuperAdminEmail(String? email) {
  if (email == null || email.isEmpty) return false;
  return email.trim().toLowerCase() == superAdminEmail.toLowerCase();
}
