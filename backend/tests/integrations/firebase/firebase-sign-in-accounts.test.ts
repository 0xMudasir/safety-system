import { AuthErrorCode, FirebaseAuthError } from 'firebase-admin/auth';
import { describe, expect, it } from 'vitest';
import {
  FirebaseSignInAccounts,
  type SignInAccountsAuth,
} from '../../../src/integrations/firebase/firebase-sign-in-accounts.ts';

const UID = 'firebase-uid-user';

/** A Firebase Auth fake with one account, which records the deletions it is asked for. */
function fakeAuth(): SignInAccountsAuth & { readonly deleted: string[] } {
  const deleted: string[] = [];
  return {
    deleted,
    getUser: (uid) =>
      uid === UID
        ? Promise.resolve({ uid })
        : Promise.reject(
            new FirebaseAuthError({ code: AuthErrorCode.USER_NOT_FOUND, message: 'no user' }),
          ),
    deleteUser: (uid) => {
      deleted.push(uid);
      return Promise.resolve();
    },
  };
}

/** A Firebase Auth fake where every call fails with this Firebase error code. */
function authFailingWith(code: AuthErrorCode): SignInAccountsAuth {
  const fail = (): Promise<never> =>
    Promise.reject(new FirebaseAuthError({ code, message: 'refused' }));
  return { getUser: fail, deleteUser: fail };
}

describe('FirebaseSignInAccounts (API-03, API-29)', () => {
  it('API-03 reports whether the Firebase account exists', async () => {
    const accounts = new FirebaseSignInAccounts(fakeAuth());

    expect(await accounts.exists(UID)).toBe(true);
    expect(await accounts.exists('firebase-uid-deleted')).toBe(false);
  });

  it('API-03 passes on any other Firebase failure when checking an account', async () => {
    const accounts = new FirebaseSignInAccounts(authFailingWith(AuthErrorCode.INTERNAL_ERROR));

    await expect(accounts.exists(UID)).rejects.toBeInstanceOf(FirebaseAuthError);
  });

  it('API-29 deletes the Firebase account of the user', async () => {
    const auth = fakeAuth();

    await new FirebaseSignInAccounts(auth).delete(UID);

    expect(auth.deleted).toEqual([UID]);
  });

  it('API-29 treats an account that is already gone as deleted, so a deletion can be repeated', async () => {
    const accounts = new FirebaseSignInAccounts(authFailingWith(AuthErrorCode.USER_NOT_FOUND));

    await expect(accounts.delete(UID)).resolves.toBeUndefined();
  });

  it('API-29 passes on any other Firebase failure', async () => {
    const accounts = new FirebaseSignInAccounts(authFailingWith(AuthErrorCode.INTERNAL_ERROR));

    await expect(accounts.delete(UID)).rejects.toBeInstanceOf(FirebaseAuthError);
  });
});
