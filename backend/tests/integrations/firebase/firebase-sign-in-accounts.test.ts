import { AuthErrorCode, FirebaseAuthError } from 'firebase-admin/auth';
import { describe, expect, it } from 'vitest';
import { FirebaseSignInAccounts } from '../../../src/integrations/firebase/firebase-sign-in-accounts.ts';

const UID = 'firebase-uid-user';

function authFailingWith(code: AuthErrorCode): { deleteUser(uid: string): Promise<void> } {
  return {
    deleteUser: () => Promise.reject(new FirebaseAuthError({ code, message: 'refused' })),
  };
}

describe('FirebaseSignInAccounts (API-29)', () => {
  it('API-29 deletes the Firebase account of the user', async () => {
    const deleted: string[] = [];
    const auth = {
      deleteUser: (uid: string) => {
        deleted.push(uid);
        return Promise.resolve();
      },
    };

    await new FirebaseSignInAccounts(auth).delete(UID);

    expect(deleted).toEqual([UID]);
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
