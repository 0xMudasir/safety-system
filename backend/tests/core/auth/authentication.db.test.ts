import { Router } from 'express';
import request from 'supertest';
import { describe, expect, it } from 'vitest';
import { SecurityLogsRepository } from '../../../src/modules/security-logs/security-logs.repository.ts';
import { SecurityLogsService } from '../../../src/modules/security-logs/security-logs.service.ts';
import { SystemDefaultsRepository } from '../../../src/modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from '../../../src/modules/system-defaults/system-defaults.service.ts';
import { UsersRepository } from '../../../src/modules/users/users.repository.ts';
import { UsersService } from '../../../src/modules/users/users.service.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { insertUser } from '../../support/database/fixtures.ts';
import { readSecurityLogs } from '../../support/database/security-log-rows.ts';
import { RecordingSignInAccounts } from '../../support/recording-sign-in-accounts.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const PATH = '/api/v1/test/ping';
const SUSPENDED_TOKEN = 'test-token-suspended-user';

function pingRouter(): Router {
  const router = Router();
  router.get('/test/ping', (_request, response) => {
    response.json({ ok: true });
  });
  return router;
}

/** The real users and security-log services on the test database; only Firebase is faked. */
function buildDatabaseTestApp(): TestApp {
  return buildTestApp({
    userRouters: [pingRouter()],
    accountStanding: new UsersService(
      new UsersRepository(database),
      new SystemDefaultsService(new SystemDefaultsRepository(database)),
      new RecordingSignInAccounts(),
    ),
    securityEventRecorder: new SecurityLogsService(new SecurityLogsRepository(database)),
  });
}

describe('Authentication with the real security log (SEC-8, SED-1)', () => {
  it('SED-1 writes exactly one invalid_token row for a request with an invalid token', async () => {
    const { app } = buildDatabaseTestApp();

    const response = await request(app)
      .get(PATH)
      .set('Authorization', `Bearer ${TestToken.FORGED}`);

    expect(response.status).toBe(401);
    const rows = await readSecurityLogs(database);
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({
      event_type: 'invalid_token',
      user_id: null,
      endpoint: `GET ${PATH}`,
    });
  });

  it('API-28 refuses a suspended account (403) and writes exactly one row with its user id', async () => {
    const { app, tokenVerifier } = buildDatabaseTestApp();
    const user = await insertUser(database, { account_status: 'suspended' });
    tokenVerifier.accept(SUSPENDED_TOKEN, { ...TEST_USER, userId: user.id, email: user.email });

    const response = await request(app).get(PATH).set('Authorization', `Bearer ${SUSPENDED_TOKEN}`);

    expect(response.status).toBe(403);
    const rows = await readSecurityLogs(database);
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({ event_type: 'unauthorized_request', user_id: user.id });
  });

  it('SEC-1 lets an active registered user and a not-yet-registered user through, writing nothing', async () => {
    const { app, tokenVerifier } = buildDatabaseTestApp();
    const user = await insertUser(database);
    tokenVerifier.accept('test-token-active-user', {
      ...TEST_USER,
      userId: user.id,
      email: user.email,
    });

    const registered = await request(app)
      .get(PATH)
      .set('Authorization', 'Bearer test-token-active-user');
    const notRegisteredYet = await request(app)
      .get(PATH)
      .set('Authorization', `Bearer ${TestToken.USER}`);

    expect(registered.status).toBe(200);
    expect(notRegisteredYet.status).toBe(200);
    expect(await readSecurityLogs(database)).toEqual([]);
  });
});
