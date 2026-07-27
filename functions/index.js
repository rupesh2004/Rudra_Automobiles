const { onCall, HttpsError } = require('firebase-functions/v2/https');
const { initializeApp } = require('firebase-admin/app');
const { getAuth } = require('firebase-admin/auth');
const { getFirestore, FieldValue } = require('firebase-admin/firestore');

initializeApp();

const SUPER_ADMIN_EMAIL = 'bhosalerupesh67@gmail.com';

function assertSuperAdmin(request) {
  if (!request.auth) {
    throw new HttpsError('unauthenticated', 'You must be signed in.');
  }

  const email = (request.auth.token.email || '').toLowerCase();
  if (email !== SUPER_ADMIN_EMAIL) {
    throw new HttpsError(
      'permission-denied',
      'Only the super admin can perform this action.',
    );
  }
}

async function getTargetUser(targetUid) {
  const auth = getAuth();
  const firestore = getFirestore();

  const userDoc = await firestore.collection('users').doc(targetUid).get();
  if (!userDoc.exists) {
    throw new HttpsError('not-found', 'User not found.');
  }

  const userData = userDoc.data();
  if ((userData.email || '').toLowerCase() === SUPER_ADMIN_EMAIL) {
    throw new HttpsError(
      'failed-precondition',
      'The super admin account cannot be modified.',
    );
  }

  return { auth, firestore, userData };
}

exports.revokeUserAccess = onCall(async (request) => {
  assertSuperAdmin(request);

  const targetUid = request.data?.targetUid;
  if (!targetUid || typeof targetUid !== 'string') {
    throw new HttpsError('invalid-argument', 'targetUid is required.');
  }

  if (targetUid === request.auth.uid) {
    throw new HttpsError(
      'failed-precondition',
      'You cannot revoke your own access.',
    );
  }

  const { auth, firestore } = await getTargetUser(targetUid);

  await firestore.collection('users').doc(targetUid).update({
    isActive: false,
    accessRevokedAt: FieldValue.serverTimestamp(),
    accessRevokedBy: request.auth.uid,
  });

  try {
    await auth.updateUser(targetUid, { disabled: true });
  } catch (error) {
    if (error.code !== 'auth/user-not-found') {
      throw error;
    }
  }

  return { success: true };
});

exports.restoreUserAccess = onCall(async (request) => {
  assertSuperAdmin(request);

  const targetUid = request.data?.targetUid;
  if (!targetUid || typeof targetUid !== 'string') {
    throw new HttpsError('invalid-argument', 'targetUid is required.');
  }

  const { auth, firestore } = await getTargetUser(targetUid);

  await firestore.collection('users').doc(targetUid).update({
    isActive: true,
    accessRevokedAt: FieldValue.delete(),
    accessRevokedBy: FieldValue.delete(),
  });

  try {
    await auth.updateUser(targetUid, { disabled: false });
  } catch (error) {
    if (error.code !== 'auth/user-not-found') {
      throw error;
    }
  }

  return { success: true };
});

exports.deleteUserPermanently = onCall(async (request) => {
  assertSuperAdmin(request);

  const targetUid = request.data?.targetUid;
  if (!targetUid || typeof targetUid !== 'string') {
    throw new HttpsError('invalid-argument', 'targetUid is required.');
  }

  if (targetUid === request.auth.uid) {
    throw new HttpsError(
      'failed-precondition',
      'You cannot delete your own account.',
    );
  }

  const { auth, firestore } = await getTargetUser(targetUid);

  await firestore.collection('users').doc(targetUid).delete();

  try {
    await auth.deleteUser(targetUid);
  } catch (error) {
    if (error.code !== 'auth/user-not-found') {
      throw error;
    }
  }

  return { success: true };
});
