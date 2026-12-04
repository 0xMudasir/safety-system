import { createHmac } from 'node:crypto';
import type { Clock } from '../clock/clock.ts';
import type { TurnCredentialIssuer, TurnCredentials } from './turn-credential-issuer.ts';

/** coturn's REST scheme signs the username with HMAC-SHA1 (coturn --use-auth-secret). */
const HMAC_ALGORITHM = 'sha1';
const MILLISECONDS_PER_SECOND = 1000;

export interface CoturnCredentialSettings {
  readonly sharedSecret: string;
  readonly urls: readonly string[];
  readonly lifetimeSeconds: number;
  readonly clock: Clock;
}

/**
 * Short-lived credentials in coturn's TURN REST scheme. The username is
 * "<expiry in Unix seconds>:<user ID>" and the password is the Base64 HMAC-SHA1 of the
 * username with the shared secret. coturn computes the same HMAC and refuses an expired
 * username, so the phone never sees the secret and nobody else can use the relay (SED-10).
 */
export class CoturnCredentialIssuer implements TurnCredentialIssuer {
  private readonly settings: CoturnCredentialSettings;

  constructor(settings: CoturnCredentialSettings) {
    this.settings = settings;
  }

  issue(userId: string): TurnCredentials {
    const { sharedSecret, urls, lifetimeSeconds, clock } = this.settings;
    const expiresAtSeconds =
      Math.floor(clock.now().getTime() / MILLISECONDS_PER_SECOND) + lifetimeSeconds;
    const username = `${String(expiresAtSeconds)}:${userId}`;
    return {
      urls,
      username,
      credential: createHmac(HMAC_ALGORITHM, sharedSecret).update(username).digest('base64'),
      expiresAt: new Date(expiresAtSeconds * MILLISECONDS_PER_SECOND),
    };
  }
}
