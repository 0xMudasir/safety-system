import { AuthErrorCode } from 'firebase-admin/auth';
import type { SignInAccounts } from '../auth/sign-in-accounts.ts';
import { hasFirebaseAuthCode } from './firebase-auth-error.ts';

/** The two Firebase Auth calls used here; the Admin SDK's `Auth` has both. */
export interface SignInAccountsAuth {
  getUser(uid: string): Promise<unknown>;
  deleteUser(uid: string): Promise<void>;
}

/** Firebase Authentication accounts, through the Firebase Admin SDK (API-03, API-29). */
export class FirebaseSignInAccounts implements SignInAccounts {
  private readonly auth: SignInAccountsAuth;

  constructor(auth: SignInAccountsAuth) {
    this.auth = auth;
  }

  async exists(userId: string): Promise<boolean> {
    try {
      await this.auth.getUser(userId);
      return true;
    } catch (error) {
      if (hasFirebaseAuthCode(error, AuthErrorCode.USER_NOT_FOUND)) {
        return false;
      }
      throw error;
    }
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
