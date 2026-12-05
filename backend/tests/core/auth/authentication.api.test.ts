import { Router } from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { getSignedInUser } from '../../../src/core/auth/signed-in-user.ts';
import {
  TEST_ADMIN,
  TEST_USER,
  TestToken,
  UNVERIFIED_USER,
} from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';

const USER_PATH = '/api/v1/test/whoami';
const ADMIN_PATH = '/api/v1/admin/test/whoami';

/** Answers with the signed-in user the controller sees. */
function whoamiRouter(): Router {
  const router = Router();
  router.get('/test/whoami', (request, response) => {
    response.json(getSignedInUser(request));
  });
  return router;
}

function buildAuthTestApp(): TestApp {
  return buildTestApp({ userRouters: [whoamiRouter()], adminRouters: [whoamiRouter()] });
}

function bearer(token: string): string {
  return `Bearer ${token}`;
}

describe('requireUser (SEC-1, SEC-4, SED-1)', () => {
  it('SED-1 rejects a request without a token (401) and logs one invalid_token event', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app).get(USER_PATH);

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      error: { code: 'UNAUTHENTICATED', message: expect.any(String) as string },
    });
    expect(securityEvents.events).toEqual([
      { type: 'invalid_token', userId: undefined, endpoint: `GET ${USER_PATH}` },
    ]);
  });

  it.each([
    ['an invalid (forged) token', bearer(TestToken.FORGED)],
    ['an expired token', bearer(TestToken.EXPIRED)],
    ['another scheme', `Basic ${TestToken.USER}`],
    ['the scheme alone', 'Bearer'],
    ['extra parts', `Bearer ${TestToken.USER} extra`],
  ])('SED-1 rejects %s (401) and logs one invalid_token event', async (_case, authorization) => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app).get(USER_PATH).set('Authorization', authorization);

    expect(response.status).toBe(401);
    expect((response.body as { error: { code: string } }).error.code).toBe('UNAUTHENTICATED');
    expect(securityEvents.events).toEqual([
      { type: 'invalid_token', userId: undefined, endpoint: `GET ${USER_PATH}` },
    ]);
  });

  it('SEC-1 lets a verified user through and gives the controller the account from the token', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app).get(USER_PATH).set('Authorization', bearer(TestToken.USER));

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id: TEST_USER.userId, email: TEST_USER.email });
    expect(securityEvents.events).toEqual([]);
  });

  it('SEC-1 accepts the Bearer scheme in any letter case', async () => {
    const { app } = buildAuthTestApp();

    const response = await request(app)
      .get(USER_PATH)
      .set('Authorization', `bEaReR ${TestToken.USER}`);

    expect(response.status).toBe(200);
  });

  it('FR-53 rejects an account whose email is not verified (401) and logs one invalid_token event', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app)
      .get(USER_PATH)
      .set('Authorization', bearer(TestToken.UNVERIFIED_USER));

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      error: { code: 'UNAUTHENTICATED', message: 'The email address is not verified yet.' },
    });
    expect(securityEvents.events).toEqual([
      { type: 'invalid_token', userId: UNVERIFIED_USER.userId, endpoint: `GET ${USER_PATH}` },
    ]);
  });

  it('API-28 rejects a suspended account (403) and logs one unauthorized_request event', async () => {
    const { app, accountStanding, securityEvents } = buildAuthTestApp();
    accountStanding.suspend(TEST_USER.userId);

    const response = await request(app).get(USER_PATH).set('Authorization', bearer(TestToken.USER));

    expect(response.status).toBe(403);
    expect(response.body).toEqual({
      error: { code: 'FORBIDDEN', message: 'This account is suspended.' },
    });
    expect(securityEvents.events).toEqual([
      { type: 'unauthorized_request', userId: TEST_USER.userId, endpoint: `GET ${USER_PATH}` },
    ]);
  });

  it('SEC-1 denies by default: an unknown API path needs a token (401), then answers 404', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const withoutToken = await request(app).get('/api/v1/no-such-route');
    const withToken = await request(app)
      .get('/api/v1/no-such-route')
      .set('Authorization', bearer(TestToken.USER));

    expect(withoutToken.status).toBe(401);
    expect(withToken.status).toBe(404);
    expect(securityEvents.events).toHaveLength(1);
  });

  it('API-01 keeps the health check public: no token, no security event', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app).get('/api/v1/health');

    expect(response.status).toBe(200);
    expect(securityEvents.events).toEqual([]);
  });

  it('SEC-8 keeps the token out of the security log and the application log', async () => {
    const { app, logger, securityEvents } = buildAuthTestApp();

    await request(app).get(`${USER_PATH}?q=private`).set('Authorization', bearer(TestToken.FORGED));

    expect(securityEvents.events).toHaveLength(1);
    expect(securityEvents.events[0]?.endpoint).toBe(`GET ${USER_PATH}`);
    const everythingLogged = JSON.stringify([securityEvents.events, logger.entries]);
    expect(everythingLogged).not.toContain(TestToken.FORGED);
    expect(everythingLogged).not.toContain('private');
  });

  it('SED-15 answers 500 when token verification itself fails, without a security event', async () => {
    const { app, logger, securityEvents, tokenVerifier } = buildAuthTestApp();
    tokenVerifier.failWith(new Error('Firebase is unreachable'));

    const response = await request(app).get(USER_PATH).set('Authorization', bearer(TestToken.USER));

    expect(response.status).toBe(500);
    expect(securityEvents.events).toEqual([]);
    expect(logger.entriesAt('error')).toHaveLength(1);
  });
});

describe('requireAdmin (CON-5, SED-3)', () => {
  it('SED-3 rejects a non-admin on an admin route (403) and logs one unauthorized_request event', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app)
      .get(ADMIN_PATH)
      .set('Authorization', bearer(TestToken.USER));

    expect(response.status).toBe(403);
    expect(response.body).toEqual({
      error: { code: 'FORBIDDEN', message: 'This endpoint needs the admin role.' },
    });
    expect(securityEvents.events).toEqual([
      { type: 'unauthorized_request', userId: TEST_USER.userId, endpoint: `GET ${ADMIN_PATH}` },
    ]);
  });

  it.each([
    ['without a token', undefined],
    ['with an invalid token', bearer(TestToken.FORGED)],
    ['with an expired token', bearer(TestToken.EXPIRED)],
  ])(
    'SED-1 rejects an admin route %s (401) and logs one invalid_token event',
    async (_case, authorization) => {
      const { app, securityEvents } = buildAuthTestApp();

      const pending = request(app).get(ADMIN_PATH);
      const response = await (authorization === undefined
        ? pending
        : pending.set('Authorization', authorization));

      expect(response.status).toBe(401);
      expect(securityEvents.events).toEqual([
        { type: 'invalid_token', userId: undefined, endpoint: `GET ${ADMIN_PATH}` },
      ]);
    },
  );

  it('FR-53 rejects an admin whose email is not verified (401) and logs one invalid_token event', async () => {
    const { app, tokenVerifier, securityEvents } = buildAuthTestApp();
    const unverifiedAdmin = { ...TEST_ADMIN, emailVerified: false };
    tokenVerifier.accept('test-token-unverified-admin', unverifiedAdmin);

    const response = await request(app)
      .get(ADMIN_PATH)
      .set('Authorization', bearer('test-token-unverified-admin'));

    expect(response.status).toBe(401);
    expect(response.body).toEqual({
      error: { code: 'UNAUTHENTICATED', message: 'The email address is not verified yet.' },
    });
    expect(securityEvents.events).toEqual([
      { type: 'invalid_token', userId: TEST_ADMIN.userId, endpoint: `GET ${ADMIN_PATH}` },
    ]);
  });

  it('CON-5 lets an account with the admin claim through', async () => {
    const { app, securityEvents } = buildAuthTestApp();

    const response = await request(app)
      .get(ADMIN_PATH)
      .set('Authorization', bearer(TestToken.ADMIN));

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id: TEST_ADMIN.userId, email: TEST_ADMIN.email });
    expect(securityEvents.events).toEqual([]);
  });

  it('SED-3 checks the admin claim even on an unknown admin path: 403 for a user, 404 for an admin', async () => {
    const { app } = buildAuthTestApp();

    const asUser = await request(app)
      .get('/api/v1/admin/no-such-route')
      .set('Authorization', bearer(TestToken.USER));
    const asAdmin = await request(app)
      .get('/api/v1/admin/no-such-route')
      .set('Authorization', bearer(TestToken.ADMIN));

    expect(asUser.status).toBe(403);
    expect(asAdmin.status).toBe(404);
  });
});
