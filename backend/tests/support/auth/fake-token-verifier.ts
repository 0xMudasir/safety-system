import {
  InvalidTokenError,
  type TokenVerifier,
  type VerifiedToken,
} from '../../../src/integrations/auth/token-verifier.ts';

export const TEST_USER: VerifiedToken = {
  userId: 'firebase-uid-test-user',
  email: 'test-user@example.com',
  emailVerified: true,
  isAdmin: false,
};

export const TEST_ADMIN: VerifiedToken = {
  userId: 'firebase-uid-test-admin',
  email: 'test-admin@example.com',
  emailVerified: true,
  isAdmin: true,
};

export const UNVERIFIED_USER: VerifiedToken = {
  userId: 'firebase-uid-unverified-user',
  email: 'unverified-user@example.com',
  emailVerified: false,
  isAdmin: false,
};

/** Tokens the fake verifier knows. Any other string is refused as forged. */
export const TestToken = {
  USER: 'test-token-user',
  ADMIN: 'test-token-admin',
  UNVERIFIED_USER: 'test-token-unverified-user',
  EXPIRED: 'test-token-expired',
  FORGED: 'test-token-forged',
} as const;

/** A TokenVerifier fake: no Firebase, no network (CLAUDE.md §5 Tests). */
export class FakeTokenVerifier implements TokenVerifier {
  private readonly validTokens = new Map<string, VerifiedToken>([
    [TestToken.USER, TEST_USER],
    [TestToken.ADMIN, TEST_ADMIN],
    [TestToken.UNVERIFIED_USER, UNVERIFIED_USER],
  ]);
  private readonly expiredTokens = new Set<string>([TestToken.EXPIRED]);
  private outage: Error | undefined;

  /** Makes `token` valid for `verifiedToken`. */
  accept(token: string, verifiedToken: VerifiedToken): void {
    this.validTokens.set(token, verifiedToken);
  }

  /** From now on, verification itself fails with `error`, as when Firebase is unreachable. */
  failWith(error: Error): void {
    this.outage = error;
  }

  verify(token: string): Promise<VerifiedToken> {
    if (this.outage !== undefined) {
      return Promise.reject(this.outage);
    }
    if (this.expiredTokens.has(token)) {
      return Promise.reject(new InvalidTokenError('The token has expired'));
    }
    const verifiedToken = this.validTokens.get(token);
    if (verifiedToken === undefined) {
      return Promise.reject(new InvalidTokenError('The token is not valid'));
    }
    return Promise.resolve(verifiedToken);
  }
}
