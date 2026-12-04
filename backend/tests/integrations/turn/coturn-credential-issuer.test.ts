import { describe, expect, it } from 'vitest';
import { CoturnCredentialIssuer } from '../../../src/integrations/turn/coturn-credential-issuer.ts';
import { FixedClock } from '../../support/fixed-clock.ts';

const SECRET = 'test-turn-secret-0123456789abcdef';
const URLS = ['turn:203.0.113.5:3478?transport=udp', 'turns:turn.example.com:5349'];
const USER_ID = 'firebase-uid-test-user';
const ONE_HOUR_SECONDS = 3600;

function issuerAt(time: string): CoturnCredentialIssuer {
  return new CoturnCredentialIssuer({
    sharedSecret: SECRET,
    urls: URLS,
    lifetimeSeconds: ONE_HOUR_SECONDS,
    clock: new FixedClock(new Date(time)),
  });
}

describe('CoturnCredentialIssuer (API-22, SED-10)', () => {
  it('API-22 A5.11 issues credentials that expire one hour from now, for the TURN addresses', () => {
    const credentials = issuerAt('2026-12-03T10:00:00.000Z').issue(USER_ID);

    expect(credentials.urls).toEqual(URLS);
    expect(credentials.expiresAt).toEqual(new Date('2026-12-03T11:00:00.000Z'));
    expect(credentials.username).toBe(`1796295600:${USER_ID}`);
  });

  it('SED-10 signs the username as coturn checks it: Base64 HMAC-SHA1 with the shared secret', () => {
    const credentials = issuerAt('2026-12-03T10:00:00.000Z').issue(USER_ID);

    expect(credentials.credential).toBe('182I7Q0y1jK3i9qrBFoxeXXVO6I=');
    expect(JSON.stringify(credentials)).not.toContain(SECRET);
  });

  it('API-22 counts the expiry in whole seconds, as coturn reads it', () => {
    const credentials = issuerAt('2026-12-03T10:00:00.999Z').issue(USER_ID);

    expect(credentials.username).toBe(`1796295600:${USER_ID}`);
    expect(credentials.expiresAt.getMilliseconds()).toBe(0);
  });
});
