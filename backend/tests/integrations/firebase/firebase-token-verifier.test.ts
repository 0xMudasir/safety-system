import { deleteApp, initializeApp } from 'firebase-admin/app';
import {
  AuthErrorCode,
  FirebaseAuthError,
  getAuth,
  type Auth,
  type DecodedIdToken,
} from 'firebase-admin/auth';
import { afterAll, describe, expect, it } from 'vitest';
import { InvalidTokenError } from '../../../src/integrations/auth/token-verifier.ts';
import { FirebaseTokenVerifier } from '../../../src/integrations/firebase/firebase-token-verifier.ts';

const PROJECT_ID = 'demo-safety-system';
const TOKEN = 'header.payload.signature';

function decodedToken(claims: Partial<DecodedIdToken> = {}): DecodedIdToken {
  return {
    aud: PROJECT_ID,
    auth_time: 1_700_000_000,
    exp: 1_700_003_600,
    iat: 1_700_000_000,
    iss: `https://securetoken.google.com/${PROJECT_ID}`,
    sub: 'firebase-uid-user',
    uid: 'firebase-uid-user',
    email: 'user@example.com',
    email_verified: true,
    firebase: { identities: {}, sign_in_provider: 'password' },
    ...claims,
  };
}

function verifierReturning(token: DecodedIdToken): FirebaseTokenVerifier {
  const auth: Pick<Auth, 'verifyIdToken'> = { verifyIdToken: () => Promise.resolve(token) };
  return new FirebaseTokenVerifier(auth);
}

function verifierFailingWith(error: Error): FirebaseTokenVerifier {
  const auth: Pick<Auth, 'verifyIdToken'> = { verifyIdToken: () => Promise.reject(error) };
  return new FirebaseTokenVerifier(auth);
}

function firebaseAuthError(code: AuthErrorCode): FirebaseAuthError {
  return new FirebaseAuthError({ code, message: `Firebase said ${code}` });
}

describe('FirebaseTokenVerifier (SEC-4, CON-5, ADR-6)', () => {
  it('SEC-4 reads the UID, email and verification state from a valid token', async () => {
    const verified = await verifierReturning(decodedToken()).verify(TOKEN);

    expect(verified).toEqual({
      userId: 'firebase-uid-user',
      email: 'user@example.com',
      emailVerified: true,
      isAdmin: false,
    });
  });

  it('CON-5 reads the admin role from the admin custom claim', async () => {
    const verified = await verifierReturning(decodedToken({ admin: true })).verify(TOKEN);

    expect(verified.isAdmin).toBe(true);
  });

  it.each([
    ['a string', 'true'],
    ['a number', 1],
    ['false', false],
  ])('CON-5 grants no admin role when the claim is %s instead of true', async (_case, claim) => {
    const verified = await verifierReturning(decodedToken({ admin: claim })).verify(TOKEN);

    expect(verified.isAdmin).toBe(false);
  });

  it('FR-53 reports an unverified email when the claim is missing', async () => {
    const token = decodedToken();
    delete token.email_verified;

    const verified = await verifierReturning(token).verify(TOKEN);

    expect(verified.emailVerified).toBe(false);
  });

  it('ADR-6 refuses a token without an email address, which email sign-in always has', async () => {
    const token = decodedToken();
    delete token.email;

    await expect(verifierReturning(token).verify(TOKEN)).rejects.toBeInstanceOf(InvalidTokenError);
  });

  it.each([
    AuthErrorCode.ID_TOKEN_EXPIRED,
    AuthErrorCode.INVALID_ARGUMENT,
    AuthErrorCode.INVALID_ID_TOKEN,
    AuthErrorCode.ID_TOKEN_REVOKED,
  ])('SED-1 turns Firebase code %s into InvalidTokenError (401)', async (code) => {
    const error = firebaseAuthError(code);

    const rejection = verifierFailingWith(error).verify(TOKEN);

    await expect(rejection).rejects.toBeInstanceOf(InvalidTokenError);
    await expect(rejection).rejects.toHaveProperty('cause', error);
  });

  it.each([AuthErrorCode.INTERNAL_ERROR, AuthErrorCode.INVALID_CREDENTIAL])(
    'SED-15 passes Firebase code %s on as a server failure (500), not a refused token',
    async (code) => {
      const error = firebaseAuthError(code);

      await expect(verifierFailingWith(error).verify(TOKEN)).rejects.toBe(error);
    },
  );

  it('SED-15 passes on an error that is not from Firebase Auth', async () => {
    const error = new Error('socket hang up');

    await expect(verifierFailingWith(error).verify(TOKEN)).rejects.toBe(error);
  });
});

describe('FirebaseTokenVerifier with the real Firebase Admin SDK, offline', () => {
  const firebaseApp = initializeApp({ projectId: PROJECT_ID }, 'token-verifier-test');

  afterAll(async () => {
    await deleteApp(firebaseApp);
  });

  it('SED-1 refuses a token that is not a JWT, with no network call', async () => {
    const verifier = new FirebaseTokenVerifier(getAuth(firebaseApp));

    await expect(verifier.verify('not-a-jwt')).rejects.toBeInstanceOf(InvalidTokenError);
  });
});
