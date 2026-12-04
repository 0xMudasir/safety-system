import { AuthErrorCode, type Auth } from 'firebase-admin/auth';
import type { SignInAccounts } from '../auth/sign-in-accounts.ts';
import { hasFirebaseAuthCode } from './firebase-auth-error.ts';

/** Deletes Firebase Authentication accounts with the Firebase Admin SDK (API-29). */
export class FirebaseSignInAccounts implements SignInAccounts {
  private readonly auth: Pick<Auth, 'deleteUser'>;

  constructor(auth: Pick<Auth, 'deleteUser'>) {
    this.auth = auth;
  }

  async delete(userId: string): Promise<void> {
    try {
      await this.auth.deleteUser(userId);
    } catch (error) {
      if (!hasFirebaseAuthCode(error, AuthErrorCode.USER_NOT_FOUND)) {
        throw error;
      }
    }
  }
}
