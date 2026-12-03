import {
  AuthErrorCode,
  FirebaseAuthError,
  type Auth,
  type DecodedIdToken,
} from 'firebase-admin/auth';
import { ADMIN_CLAIM } from '../../config/constants.ts';
import {
  InvalidTokenError,
  type TokenVerifier,
  type VerifiedToken,
} from '../auth/token-verifier.ts';
import { hasFirebaseAuthCode } from './firebase-auth-error.ts';

/**
 * Codes that mean verification itself failed (the server's Firebase set-up is broken),
 * not that the client's token is bad, so they surface as 500. Firebase reports every
 * other problem, including a failed download of its public keys, as a refused token.
 */
const VERIFICATION_FAILURE_CODES: readonly AuthErrorCode[] = [
  AuthErrorCode.INTERNAL_ERROR,
  AuthErrorCode.INVALID_CREDENTIAL,
];

function isTokenRefusal(error: unknown): boolean {
  return (
    error instanceof FirebaseAuthError &&
    !VERIFICATION_FAILURE_CODES.some((code) => hasFirebaseAuthCode(error, code))
  );
}

/** Verifies Firebase ID tokens with the Firebase Admin SDK (SEC-1, SEC-4, ADR-6). */
export class FirebaseTokenVerifier implements TokenVerifier {
  private readonly auth: Pick<Auth, 'verifyIdToken'>;

  constructor(auth: Pick<Auth, 'verifyIdToken'>) {
    this.auth = auth;
  }

  async verify(token: string): Promise<VerifiedToken> {
    const decodedToken = await this.decode(token);
    if (decodedToken.email === undefined) {
      // Every account signs in with email and password (ADR-6), so a token without an
      // email address comes from a sign-in method this system does not offer.
      throw new InvalidTokenError('The token has no email address');
    }
    return {
      userId: decodedToken.uid,
      email: decodedToken.email,
      emailVerified: decodedToken.email_verified === true,
      isAdmin: decodedToken[ADMIN_CLAIM] === true,
    };
  }

  /**
   * Checks the signature against Google's public keys (downloaded once and cached by the
   * SDK), the expiry, the audience and the issuer, with no call to Firebase per request.
   * Account suspension is checked in the backend's own database instead (requireUser).
   */
  private async decode(token: string): Promise<DecodedIdToken> {
    try {
      return await this.auth.verifyIdToken(token);
    } catch (error) {
      if (isTokenRefusal(error)) {
        throw new InvalidTokenError('Firebase refused the token', { cause: error });
      }
      throw error;
    }
  }
}
