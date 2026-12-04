/** Credentials a phone uses with the TURN relay for one SOS voice session (API-22). */
export interface TurnCredentials {
  readonly urls: readonly string[];
  readonly username: string;
  readonly credential: string;
  readonly expiresAt: Date;
}

/** Issues short-lived TURN credentials to a signed-in user (FR-29, SED-10). */
export interface TurnCredentialIssuer {
  issue(userId: string): TurnCredentials;
}
