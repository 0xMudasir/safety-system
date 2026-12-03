import { AuthErrorCode, type Auth, type UserRecord } from 'firebase-admin/auth';
import { ADMIN_CLAIM } from '../../config/constants.ts';
import { hasFirebaseAuthCode } from './firebase-auth-error.ts';

/** No Firebase account uses the given email address. */
export class AccountNotFoundError extends Error {
  override readonly name = 'AccountNotFoundError';
}

/** Firebase Authentication has not been started in the Firebase project yet. */
export class AuthenticationNotSetUpError extends Error {
  override readonly name = 'AuthenticationNotSetUpError';
}

/** The account fields the role change reads. */
type AccountClaims = Pick<UserRecord, 'uid' | 'customClaims'>;

/** The part of Firebase Auth the role change needs; the real Auth object fits it. */
export interface AdminRoleAuth {
  getUserByEmail(email: string): Promise<AccountClaims>;
  setCustomUserClaims: Auth['setCustomUserClaims'];
}

/** Gives an existing Firebase account the admin role (CON-5, ADR-6). */
export class FirebaseAdminRole {
  private readonly auth: AdminRoleAuth;

  constructor(auth: AdminRoleAuth) {
    this.auth = auth;
  }

  /**
   * Sets the admin claim and keeps the account's other claims. Returns the account's UID.
   * Tokens carry the claim once the person signs in again.
   */
  async grant(email: string): Promise<string> {
    const account = await this.findAccount(email);
    await this.auth.setCustomUserClaims(account.uid, {
      ...account.customClaims,
      [ADMIN_CLAIM]: true,
    });
    return account.uid;
  }

  private async findAccount(email: string): Promise<AccountClaims> {
    try {
      return await this.auth.getUserByEmail(email);
    } catch (error) {
      if (hasFirebaseAuthCode(error, AuthErrorCode.USER_NOT_FOUND)) {
        throw new AccountNotFoundError('No Firebase account uses this email address', {
          cause: error,
        });
      }
      if (hasFirebaseAuthCode(error, AuthErrorCode.CONFIGURATION_NOT_FOUND)) {
        throw new AuthenticationNotSetUpError(
          'Firebase Authentication is not set up: in the Firebase console, open ' +
            'Authentication, choose Get started and enable Email/Password',
          { cause: error },
        );
      }
      throw error;
    }
  }
}
