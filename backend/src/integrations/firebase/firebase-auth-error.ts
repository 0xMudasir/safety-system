import { FirebaseAuthError, type AuthErrorCode } from 'firebase-admin/auth';

/** True when `error` is a Firebase Auth error with this code. Codes arrive as "auth/<code>". */
export function hasFirebaseAuthCode(error: unknown, code: AuthErrorCode): boolean {
  return error instanceof FirebaseAuthError && error.code === `auth/${code}`;
}
