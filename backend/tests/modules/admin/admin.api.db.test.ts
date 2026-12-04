import request from 'supertest';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';
import { z } from 'zod';
import { createAdminRouters, createUserRouters } from '../../../src/container.ts';
import { sql } from '../../../src/db/sql.ts';
import { TEST_ADMIN, TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import {
  buildTestApp,
  TEST_ADMIN_DASHBOARD_ORIGIN,
  type TestApp,
} from '../../support/build-test-app.ts';
import { buildTestServices, type TestServices } from '../../support/build-test-services.ts';
import {
  insertActiveTrustedContact,
  insertAdminActivityLog,
  insertConsent,
  insertEmergencyAlert,
  insertEvidence,
  insertIncident,
  insertJourney,
  insertProfileBackup,
  insertSecurityLog,
  insertUser,
  insertVoiceSession,
  TEXT_DETAIL,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();

const ADMIN_PATH = '/api/v1/admin';
const ADMIN = `Bearer ${TestToken.ADMIN}`;
const USER = `Bearer ${TestToken.USER}`;
const PHONE_NUMBER = '+923001234567';

let services: TestServices;
let app: TestApp['app'];
let tokenVerifier: TestApp['tokenVerifier'];
let securityEvents: TestApp['securityEvents'];

beforeEach(() => {
  services = buildTestServices(database);
  const testApp = buildTestApp({
    userRouters: createUserRouters(services),
    adminRouters: createAdminRouters(services),
    accountStanding: services.usersService,
    failedSyncRecorder: services.failedSyncRequestsService,
  });
  app = testApp.app;
  tokenVerifier = testApp.tokenVerifier;
  securityEvents = testApp.securityEvents;
});

function adminGet(path: string, authorization = ADMIN): request.Test {
  return request(app).get(`${ADMIN_PATH}${path}`).set('Authorization', authorization);
}

function patchUser(userId: string, body: object): request.Test {
  return request(app).patch(`${ADMIN_PATH}/users/${userId}`).set('Authorization', ADMIN).send(body);
}

function deleteUser(userId: string): request.Test {
  return request(app).delete(`${ADMIN_PATH}/users/${userId}`).set('Authorization', ADMIN);
}

function putDefaults(body: object): request.Test {
  return request(app).put(`${ADMIN_PATH}/defaults`).set('Authorization', ADMIN).send(body);
}

/** Signs `userId` in as a user, for checks of what happens to them afterwards. */
function signInAs(userId: string): string {
  const token = `test-token-${userId}`;
  tokenVerifier.accept(token, {
    userId,
    email: `${userId}@example.com`,
    emailVerified: true,
    isAdmin: false,
  });
  return `Bearer ${token}`;
}

const activityRow = z.object({
  admin_id: z.string(),
  action: z.string(),
  target_user_id: z.string().nullable(),
});

/** The activity log, oldest first. */
function activityLog(): Promise<z.output<typeof activityRow>[]> {
  return database.many(
    sql`SELECT admin_id, action, target_user_id FROM admin_activity_logs ORDER BY performed_at, id`,
    activityRow,
  );
}

const COUNT_QUERIES = {
  users: sql`SELECT count(*)::integer AS count FROM users`,
  incidents: sql`SELECT count(*)::integer AS count FROM incidents`,
  journeys: sql`SELECT count(*)::integer AS count FROM journeys`,
  failedSyncRequests: sql`SELECT count(*)::integer AS count FROM failed_sync_requests`,
};

async function countRows(table: keyof typeof COUNT_QUERIES): Promise<number> {
  const queries = COUNT_QUERIES;
  return (await database.one(queries[table], z.object({ count: z.int() })))?.count ?? 0;
}

/**
 * A user with every kind of data the server holds: a journey, an incident with a location
 * and typed details, a trusted contact, an alert, a voice session and a profile backup.
 */
async function insertUserWithFullData(): Promise<{ userId: string }> {
  const user = await insertUser(database, {
    name: 'Ayesha Khan',
    phone_number: PHONE_NUMBER,
    fcm_token: 'fcm-token-of-ayesha',
  });
  await insertConsent(database, user.id, { profile_backup_enabled: true });
  await insertProfileBackup(database, user.id);
  await insertJourney(database, user.id, { destination_name: 'Secret Destination Street' });
  const incident = await insertIncident(database, user.id);
  await insertEvidence(database, incident.id, { latitude: 33.6844, longitude: 73.0479 });
  await insertEvidence(database, incident.id, { ...TEXT_DETAIL, text: 'Secret incident detail' });
  const contact = await insertActiveTrustedContact(database, user.id, {
    link: { contact_name: 'Sara Contact', phone_number: '+923009876543' },
  });
  await insertEmergencyAlert(database, incident.id, contact.id, {
    status: 'successful',
    attempt_count: 1,
  });
  await insertVoiceSession(database, incident.id, user.id);
  return { userId: user.id };
}

describe('Admin API access (CON-5, SED-3)', () => {
  const endpoints = [
    ['GET', '/users'],
    ['PATCH', '/users/firebase-uid-someone'],
    ['DELETE', '/users/firebase-uid-someone'],
    ['GET', '/health'],
    ['GET', '/stats'],
    ['GET', '/security-logs'],
    ['GET', '/activity-log'],
    ['GET', '/defaults'],
    ['PUT', '/defaults'],
  ] as const;

  it.each(endpoints)(
    'SED-3 refuses %s %s to a user without the admin claim (403), logs it, and does nothing',
    async (method, path) => {
      const send = {
        GET: () => request(app).get(`${ADMIN_PATH}${path}`),
        PATCH: () => request(app).patch(`${ADMIN_PATH}${path}`).send({}),
        DELETE: () => request(app).delete(`${ADMIN_PATH}${path}`),
        PUT: () => request(app).put(`${ADMIN_PATH}${path}`).send({}),
      }[method];

      const response = await send().set('Authorization', USER);

      expect(response.status).toBe(403);
      expect(securityEvents.events).toEqual([
        expect.objectContaining({ type: 'unauthorized_request' }),
      ]);
      expect(await activityLog()).toEqual([]);
    },
  );

  it('SEC-1 refuses an admin request without a token (401)', async () => {
    const response = await request(app).get(`${ADMIN_PATH}/users`);

    expect(response.status).toBe(401);
  });

  it('A2.5 lets only the admin dashboard call the admin API from a browser (CORS)', async () => {
    const fromDashboard = await request(app)
      .options(`${ADMIN_PATH}/users`)
      .set('Origin', TEST_ADMIN_DASHBOARD_ORIGIN)
      .set('Access-Control-Request-Method', 'GET')
      .set('Access-Control-Request-Headers', 'authorization');
    const fromElsewhere = await request(app)
      .options(`${ADMIN_PATH}/users`)
      .set('Origin', 'https://attacker.example.net')
      .set('Access-Control-Request-Method', 'GET');

    expect(fromDashboard.headers['access-control-allow-origin']).toBe(TEST_ADMIN_DASHBOARD_ORIGIN);
    expect(fromElsewhere.headers['access-control-allow-origin']).not.toBe(
      'https://attacker.example.net',
    );
  });
});

describe('PRV-1 CON-15 what admins can see', () => {
  it('PRV-1 CON-15 SED-9 no admin response contains a location, journey, incident text, contact details or a full phone number', async () => {
    const { userId } = await insertUserWithFullData();
    await insertSecurityLog(database, { user_id: userId, endpoint: 'GET /api/v1/me' });

    const responses = await Promise.all([
      adminGet('/users'),
      adminGet(`/users?search=ayesha`),
      adminGet('/health'),
      adminGet('/stats'),
      adminGet('/security-logs'),
      adminGet('/activity-log'),
      adminGet('/defaults'),
      patchUser(userId, { accountStatus: 'suspended' }),
    ]);

    const everything = responses.map((response) => response.text).join('\n');
    expect(responses.map((response) => response.status)).toEqual([
      200, 200, 200, 200, 200, 200, 200, 200,
    ]);
    for (const secret of [
      PHONE_NUMBER,
      '3001234567',
      '33.6844',
      '73.0479',
      'Secret Destination',
      'Secret incident detail',
      'Sara Contact',
      '9876543',
      'fcm-token-of-ayesha',
      'encrypted-profile',
    ]) {
      expect(everything).not.toContain(secret);
    }
    expect(everything).toContain('****4567');
  });
});

describe('API-27 GET /admin/users', () => {
  it('API-27 PRV-1 lists users with the permitted fields only, the phone masked to the last 4 digits', async () => {
    const user = await insertUser(database, { phone_number: PHONE_NUMBER, fcm_token: 'token' });

    const response = await adminGet('/users');

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      {
        id: user.id,
        name: 'Ayesha Khan',
        email: user.email,
        maskedPhone: '****4567',
        registeredAt: expect.any(String) as unknown,
        accountStatus: 'active',
        lastActiveAt: expect.any(String) as unknown,
        platform: 'android',
        appVersion: '1.0.0',
      },
    ]);
  });

  it('API-27 searches names and email addresses, ignoring case', async () => {
    const ayesha = await insertUser(database, { name: 'Ayesha Khan' });
    const bilal = await insertUser(database, { name: 'Bilal Ahmed', email: 'bilal@uni.edu.pk' });

    const byName = await adminGet('/users?search=AYESHA');
    const byEmail = await adminGet('/users?search=uni.edu');

    expect((byName.body as { id: string }[]).map((found) => found.id)).toEqual([ayesha.id]);
    expect((byEmail.body as { id: string }[]).map((found) => found.id)).toEqual([bilal.id]);
  });

  it('SED-8 treats the search text literally, not as a pattern', async () => {
    await insertUser(database, { name: 'Ayesha Khan' });

    const response = await adminGet('/users?search=%25');

    expect(response.body).toEqual([]);
  });

  it('API-27 shows 50 users a page, newest first', async () => {
    const users = [];
    for (let index = 0; index < 51; index += 1) {
      users.push(await insertUser(database));
    }
    const oldest = users[0]?.id ?? '';
    await database.execute(
      sql`UPDATE users SET registered_at = now() - interval '1 day' WHERE id = ${oldest}`,
    );

    const firstPage = await adminGet('/users');
    const secondPage = await adminGet('/users?page=2');

    expect(firstPage.body).toHaveLength(50);
    expect(secondPage.body).toEqual([expect.objectContaining({ id: oldest })]);
  });

  it.each(['page=0', 'page=two', 'page=10001', 'search='])(
    'SED-8 refuses the query %s (400)',
    async (query) => {
      const response = await adminGet(`/users?${query}`);

      expect(response.status).toBe(400);
      expect(await activityLog()).toEqual([]);
    },
  );

  it('SED-9 records the view in the activity log', async () => {
    await adminGet('/users');

    expect(await activityLog()).toEqual([
      { admin_id: TEST_ADMIN.userId, action: 'view_users', target_user_id: null },
    ]);
  });
});

describe('API-28 PATCH /admin/users/{id}', () => {
  it('API-28 suspends an account; the user is then refused (403) and it is logged', async () => {
    const user = await insertUser(database);

    const response = await patchUser(user.id, { accountStatus: 'suspended' });

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({ id: user.id, accountStatus: 'suspended' });
    expect(
      (await request(app).get('/api/v1/me').set('Authorization', signInAs(user.id))).status,
    ).toBe(403);
    expect(await activityLog()).toEqual([
      { admin_id: TEST_ADMIN.userId, action: 'suspend_user', target_user_id: user.id },
    ]);
  });

  it('API-28 reactivates a suspended account, and the user can use the app again', async () => {
    const user = await insertUser(database, { account_status: 'suspended' });

    const response = await patchUser(user.id, { accountStatus: 'active' });

    expect(response.body).toMatchObject({ accountStatus: 'active' });
    expect(
      (await request(app).get('/api/v1/me').set('Authorization', signInAs(user.id))).status,
    ).toBe(200);
    expect(await activityLog()).toEqual([
      { admin_id: TEST_ADMIN.userId, action: 'reactivate_user', target_user_id: user.id },
    ]);
  });

  it('API-28 refuses an unknown user (404) and logs no action', async () => {
    const response = await patchUser('firebase-uid-nobody', { accountStatus: 'suspended' });

    expect(response.status).toBe(404);
    expect(response.body).toEqual({ error: { code: 'NOT_FOUND', message: 'No such user.' } });
    expect(await activityLog()).toEqual([]);
  });

  it.each([[{ accountStatus: 'deleted' }], [{}]])(
    'API-28 refuses the body %j (400)',
    async (body) => {
      const user = await insertUser(database);

      const response = await patchUser(user.id, body);

      expect(response.status).toBe(400);
    },
  );
});

describe('API-29 DELETE /admin/users/{id}', () => {
  it('API-29 deletes the Firebase account and every record of the user (204)', async () => {
    const { userId } = await insertUserWithFullData();

    const response = await deleteUser(userId);

    expect(response.status).toBe(204);
    expect(services.signInAccounts.deletedUserIds).toEqual([userId]);
    expect(await countRows('users')).toBe(1);
    expect(await countRows('incidents')).toBe(0);
    expect(await countRows('journeys')).toBe(0);
    expect(await activityLog()).toEqual([
      { admin_id: TEST_ADMIN.userId, action: 'delete_user', target_user_id: userId },
    ]);
  });

  it('API-29 refuses an unknown user (404) and deletes nothing', async () => {
    const response = await deleteUser('firebase-uid-nobody');

    expect(response.status).toBe(404);
    expect(services.signInAccounts.deletedUserIds).toEqual([]);
  });

  it('API-29 keeps the user when the Firebase account cannot be deleted (500), so it can be retried', async () => {
    const user = await insertUser(database);
    services.signInAccounts.failure = new Error('Firebase is unreachable');

    const failed = await deleteUser(user.id);
    services.signInAccounts.failure = undefined;
    const retried = await deleteUser(user.id);

    expect(failed.status).toBe(500);
    expect(retried.status).toBe(204);
    expect(await countRows('users')).toBe(0);
  });
});

describe('API-30 GET /admin/health', () => {
  it('API-30 AVL-1 reports the status of the API, database, signaling and TURN server', async () => {
    const turn = services.healthProbes.find((probe) => probe.component === 'turn');
    if (turn) {
      turn.state = 'down';
    }

    const response = await adminGet('/health');

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      checkedAt: '2026-12-03T10:00:00.000Z',
      components: [
        { name: 'api', status: 'up' },
        { name: 'database', status: 'up' },
        { name: 'signaling', status: 'up' },
        { name: 'turn', status: 'down' },
      ],
    });
    expect(await activityLog()).toEqual([expect.objectContaining({ action: 'view_health' })]);
  });
});

describe('API-31 GET /admin/stats', () => {
  async function insertAlerts(): Promise<void> {
    const user = await insertUser(database);
    const incident = await insertIncident(database, user.id);
    const contact = await insertActiveTrustedContact(database, user.id);
    const sms = { channel: 'sms', alert_id: null };
    await insertEmergencyAlert(database, incident.id, contact.id, { ...sms });
    await insertEmergencyAlert(database, incident.id, contact.id, {
      ...sms,
      status: 'successful',
      attempt_count: 1,
    });
    await insertEmergencyAlert(database, incident.id, contact.id, {
      ...sms,
      status: 'successful',
      attempt_count: 3,
    });
    await insertEmergencyAlert(database, incident.id, contact.id, {
      ...sms,
      status: 'failed',
      attempt_count: 2,
    });
    await insertVoiceSession(database, incident.id, user.id, { outcome: 'connected' });
    await insertVoiceSession(database, incident.id, user.id, { outcome: 'failed' });
    await insertVoiceSession(database, incident.id, user.id, { outcome: 'connected' });
  }

  it('API-31 gives totals of alerts, voice session outcomes and failed sync requests', async () => {
    await insertAlerts();
    await request(app).put('/api/v1/journeys/not-a-uuid').set('Authorization', USER);
    await request(app).put('/api/v1/me/preferences').set('Authorization', USER).send({});
    await vi.waitFor(async () => {
      expect(await countRows('failedSyncRequests')).toBe(2);
    });

    const response = await adminGet('/stats');

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      alerts: { sent: 3, successful: 2, failed: 1, retried: 2 },
      voiceSessions: { connected: 2, failed: 1 },
      failedSyncRequests: 2,
    });
    expect(await activityLog()).toEqual([expect.objectContaining({ action: 'view_stats' })]);
  });

  it('API-31 counts only what falls in the period', async () => {
    await insertAlerts();
    await database.execute(sql`UPDATE emergency_alerts SET created_at = '2026-11-01T12:00:00Z'`);
    await database.execute(sql`UPDATE voice_sessions SET started_at = '2026-11-20T12:00:00Z'`);

    const november = await adminGet('/stats?from=2026-11-01T00:00:00Z&to=2026-11-10T00:00:00Z');
    const lateNovember = await adminGet('/stats?from=2026-11-15T00:00:00Z');

    expect(november.body).toMatchObject({
      alerts: { sent: 3 },
      voiceSessions: { connected: 0, failed: 0 },
    });
    expect(lateNovember.body).toMatchObject({
      alerts: { sent: 0 },
      voiceSessions: { connected: 2, failed: 1 },
    });
  });

  it.each([
    ['from=2026-12-02T00:00:00Z&to=2026-12-01T00:00:00Z', 'query.to'],
    ['from=yesterday', 'query.from'],
    ['from=yesterday&to=2026-12-01T00:00:00Z', 'query.from'],
    ['to=2026-12-01', 'query.to'],
  ])('SED-8 refuses the period %s (400)', async (query, field) => {
    const response = await adminGet(`/stats?${query}`);

    expect(response.status).toBe(400);
    expect(response.body).toEqual({
      error: {
        code: 'VALIDATION_FAILED',
        message: `The request has missing or invalid fields: ${field}`,
      },
    });
  });
});

describe('API-32 GET /admin/security-logs', () => {
  it('API-32 SEC-8 lists the entries of the last 90 days, newest first', async () => {
    await insertSecurityLog(database, { endpoint: 'GET /api/v1/old' });
    await insertSecurityLog(database, { endpoint: 'GET /api/v1/older' });
    await insertSecurityLog(database, { endpoint: 'GET /api/v1/expired' });
    await database.execute(sql`
      UPDATE security_logs SET occurred_at = now() - make_interval(days => CASE endpoint
        WHEN 'GET /api/v1/old' THEN 1 WHEN 'GET /api/v1/older' THEN 2 ELSE 91 END)`);
    await insertSecurityLog(database, {
      event_type: 'unauthorized_request',
      user_id: 'firebase-uid-someone',
      endpoint: 'GET /api/v1/new',
    });

    const response = await adminGet('/security-logs');

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      {
        id: expect.any(String) as unknown,
        eventType: 'unauthorized_request',
        userId: 'firebase-uid-someone',
        endpoint: 'GET /api/v1/new',
        occurredAt: expect.any(String) as unknown,
      },
      expect.objectContaining({ endpoint: 'GET /api/v1/old', userId: null }),
      expect.objectContaining({ endpoint: 'GET /api/v1/older' }),
    ]);
    expect(await activityLog()).toEqual([
      expect.objectContaining({ action: 'view_security_logs' }),
    ]);
  });

  it('API-32 filters by period and pages the list', async () => {
    await insertSecurityLog(database);
    await database.execute(
      sql`UPDATE security_logs SET occurred_at = date_trunc('second', now()) - interval '3 days'`,
    );
    const daysAgo = (days: number): string =>
      new Date(Date.now() - days * 86_400_000).toISOString();

    const inPeriod = await adminGet(`/security-logs?from=${daysAgo(4)}&to=${daysAgo(2)}`);
    const afterIt = await adminGet(`/security-logs?from=${daysAgo(0)}`);
    const beforeIt = await adminGet(`/security-logs?to=${daysAgo(4)}`);
    const secondPage = await adminGet('/security-logs?page=2');

    expect(inPeriod.body).toHaveLength(1);
    expect(afterIt.body).toEqual([]);
    expect(beforeIt.body).toEqual([]);
    expect(secondPage.body).toEqual([]);
  });

  it('API-32 includes both ends of the period, which may be the same moment', async () => {
    await insertSecurityLog(database);
    await database.execute(
      sql`UPDATE security_logs SET occurred_at = date_trunc('second', now()) - interval '3 days'`,
    );
    const [entry] = (await adminGet('/security-logs')).body as { occurredAt: string }[];
    const moment = entry?.occurredAt ?? '';

    const response = await adminGet(`/security-logs?from=${moment}&to=${moment}`);

    expect(response.status).toBe(200);
    expect(response.body).toEqual([expect.objectContaining({ occurredAt: moment })]);
  });
});

describe('API-33 GET /admin/activity-log', () => {
  it('API-33 shows 50 entries a page', async () => {
    await database.execute(sql`
      INSERT INTO admin_activity_logs (admin_id, action, performed_at)
      SELECT ${TEST_ADMIN.userId}, 'suspend_user', now() - make_interval(hours => hour)
        FROM generate_series(1, 50) AS hour`);

    const firstPage = await adminGet('/activity-log');
    const secondPage = await adminGet('/activity-log?page=2');

    expect(firstPage.body).toHaveLength(50);
    expect(secondPage.body).toEqual([
      expect.objectContaining({ action: 'suspend_user' }),
      expect.objectContaining({ action: 'suspend_user' }),
    ]);
  });

  it('API-33 lists the admin actions of the last 90 days, newest first, this view included', async () => {
    await insertAdminActivityLog(database, { action: 'expired_action' });
    await database.execute(
      sql`UPDATE admin_activity_logs SET performed_at = now() - interval '91 days'`,
    );
    await insertAdminActivityLog(database, { action: 'suspend_user', target_user_id: 'uid-1' });
    await database.execute(sql`
      UPDATE admin_activity_logs SET performed_at = now() - interval '1 hour'
       WHERE action = 'suspend_user'`);

    const response = await adminGet('/activity-log');

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      {
        id: expect.any(String) as unknown,
        adminId: TEST_ADMIN.userId,
        action: 'view_activity_log',
        targetUserId: null,
        performedAt: expect.any(String) as unknown,
      },
      expect.objectContaining({ action: 'suspend_user', targetUserId: 'uid-1' }),
    ]);
  });
});

describe('API-34 and API-35 /admin/defaults', () => {
  /** The test database keeps system_defaults between tests, so the seeded values come back. */
  afterEach(async () => {
    await database.execute(sql`
      UPDATE system_defaults SET updated_by = NULL, value = CASE key
        WHEN 'safety_check_timeout_seconds' THEN '60'
        WHEN 'route_deviation_meters' THEN '100'
        WHEN 'delay_threshold_minutes' THEN '10'
        ELSE '15' END`);
  });

  const NEW_DEFAULTS = {
    safetyCheckTimeoutSeconds: 90,
    routeDeviationMeters: 150,
    delayThresholdMinutes: 15,
    lowBatteryPercent: 20,
  };

  it('API-34 BR-2 returns the system defaults', async () => {
    const response = await adminGet('/defaults');

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      safetyCheckTimeoutSeconds: 60,
      routeDeviationMeters: 100,
      delayThresholdMinutes: 10,
      lowBatteryPercent: 15,
    });
    expect(await activityLog()).toEqual([expect.objectContaining({ action: 'view_defaults' })]);
  });

  it('API-35 BR-2 changes the defaults; users who kept the defaults get the new ones', async () => {
    await insertUser(database, {
      id: TEST_USER.userId,
      email: TEST_USER.email,
      low_battery_percent: 30,
    });

    const response = await putDefaults(NEW_DEFAULTS);
    const me = await request(app).get('/api/v1/me').set('Authorization', USER);

    expect(response.status).toBe(200);
    expect(response.body).toEqual(NEW_DEFAULTS);
    expect((me.body as { preferences: object }).preferences).toEqual({
      ...NEW_DEFAULTS,
      lowBatteryPercent: 30,
    });
    expect(await activityLog()).toEqual([
      { admin_id: TEST_ADMIN.userId, action: 'change_defaults', target_user_id: null },
    ]);
    const updatedBy = await database.many(
      sql`SELECT DISTINCT updated_by FROM system_defaults`,
      z.object({ updated_by: z.string().nullable() }),
    );
    expect(updatedBy).toEqual([{ updated_by: TEST_ADMIN.userId }]);
  });

  it.each([
    ['safetyCheckTimeoutSeconds', 14],
    ['routeDeviationMeters', 1001],
    ['delayThresholdMinutes', 4.5],
    ['lowBatteryPercent', undefined],
  ])('API-35 A5 refuses %s = %s (400) and changes nothing', async (field, value) => {
    const response = await putDefaults({ ...NEW_DEFAULTS, [field]: value });

    expect(response.status).toBe(400);
    expect((await adminGet('/defaults')).body).toMatchObject({ safetyCheckTimeoutSeconds: 60 });
  });
});
