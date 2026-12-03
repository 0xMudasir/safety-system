import { AuthErrorCode, FirebaseAuthError } from 'firebase-admin/auth';
import { describe, expect, it } from 'vitest';
import {
  AccountNotFoundError,
  AuthenticationNotSetUpError,
  FirebaseAdminRole,
  type AdminRoleAuth,
} from '../../../src/integrations/firebase/firebase-admin-role.ts';

const EMAIL = 'admin@example.com';
const UID = 'firebase-uid-admin';

/** A Firebase Auth fake with one account, which records the claims it is given. */
function fakeAuth(existingClaims?: Record<string, unknown>): AdminRoleAuth & { claims?: object } {
  const account =
    existingClaims === undefined ? { uid: UID } : { uid: UID, customClaims: existingClaims };
  const auth: AdminRoleAuth & { claims?: object } = {
    getUserByEmail: (email) =>
      email === EMAIL
        ? Promise.resolve(account)
        : Promise.reject(
            new FirebaseAuthError({ code: AuthErrorCode.USER_NOT_FOUND, message: 'no user' }),
          ),
    setCustomUserClaims: (_uid, claims) => {
      auth.claims = claims ?? {};
      return Promise.resolve();
    },
  };
  return auth;
}

describe('FirebaseAdminRole (CON-5, ADR-6)', () => {
  it('CON-5 sets the admin claim and returns the account UID', async () => {
    const auth = fakeAuth();

    const uid = await new FirebaseAdminRole(auth).grant(EMAIL);

    expect(uid).toBe(UID);
    expect(auth.claims).toEqual({ admin: true });
  });

  it("CON-5 keeps the account's other custom claims", async () => {
    const auth = fakeAuth({ team: 'operations' });

    await new FirebaseAdminRole(auth).grant(EMAIL);

    expect(auth.claims).toEqual({ team: 'operations', admin: true });
  });

  it('CON-5 reports an email address no account uses', async () => {
    const auth = fakeAuth();

    await expect(new FirebaseAdminRole(auth).grant('nobody@example.com')).rejects.toBeInstanceOf(
      AccountNotFoundError,
    );
    expect(auth.claims).toBeUndefined();
  });

  it('SI-1 explains that Firebase Authentication must be set up first', async () => {
    const auth: AdminRoleAuth = {
      getUserByEmail: () =>
        Promise.reject(
          new FirebaseAuthError({
            code: AuthErrorCode.CONFIGURATION_NOT_FOUND,
            message: 'There is no configuration corresponding to the provided identifier.',
          }),
        ),
      setCustomUserClaims: () => Promise.resolve(),
    };

    const rejection = new FirebaseAdminRole(auth).grant(EMAIL);

    await expect(rejection).rejects.toBeInstanceOf(AuthenticationNotSetUpError);
    await expect(rejection).rejects.toThrow(/enable Email\/Password/);
  });

  it('CON-5 passes on any other Firebase failure', async () => {
    const failure = new Error('quota exceeded');
    const auth: AdminRoleAuth = {
      getUserByEmail: () => Promise.reject(failure),
      setCustomUserClaims: () => Promise.resolve(),
    };

    await expect(new FirebaseAdminRole(auth).grant(EMAIL)).rejects.toBe(failure);
  });
});
