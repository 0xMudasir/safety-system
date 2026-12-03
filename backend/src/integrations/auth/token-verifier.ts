/** What the backend learns from a verified sign-in token (SRS 4.6, CON-5). */
export interface VerifiedToken {
  /** The Firebase UID, which is also users.id once the account is registered. */
  readonly userId: string;
  readonly email: string;
  /** True once the user has confirmed the email address (FR-53). */
  readonly emailVerified: boolean;
  /** True when the account carries the admin custom claim (CON-5, ADR-6). */
  readonly isAdmin: boolean;
}

/**
 * Verifies the sign-in token a client sends as `Authorization: Bearer <token>`
 * (SEC-1, SEC-4). Firebase implements it in production; tests use a fake.
 */
export interface TokenVerifier {
  /**
   * Resolves with the token's details. Rejects with InvalidTokenError when the token is
   * malformed, forged, expired or revoked; any other rejection means verification itself
   * failed and is a server error.
   */
  verify(token: string): Promise<VerifiedToken>;
}

/** The token was refused. The client must sign in again or refresh its token (401). */
export class InvalidTokenError extends Error {
  override readonly name = 'InvalidTokenError';
}
