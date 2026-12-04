import { createHmac, randomUUID } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { createUserRouters } from '../../../src/container.ts';
import { sql } from '../../../src/db/sql.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { buildTestServices, TEST_TURN } from '../../support/build-test-services.ts';
import {
  insertActiveTrustedContact,
  insertIncident,
  insertUser,
  LATER,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;
const STARTED_AT = '2026-12-03T10:01:00.000Z';
const ENDED_AT = '2026-12-03T10:04:30.000Z';

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let tokenVerifier: TestApp['tokenVerifier'];
let securityEvents: TestApp['securityEvents'];
let incidentId: string;
/** An active contact authorized for SOS voice, and one who is not. */
let sara: string;
let bilal: string;
let strangerUserId: string;
let stranger: string;

/** The real services on the test database; Firebase is faked and the clock is fixed. */
beforeEach(async () => {
  const services = buildTestServices(database);
  const testApp = buildTestApp({
    userRouters: createUserRouters(services),
    accountStanding: services.usersService,
  });
  app = testApp.app;
  tokenVerifier = testApp.tokenVerifier;
  securityEvents = testApp.securityEvents;

  const owner = await insertUser(database, { id: TEST_USER.userId, email: TEST_USER.email });
  incidentId = (await insertIncident(database, owner.id)).id;
  const saraLink = await insertActiveTrustedContact(database, owner.id);
  const bilalLink = await insertActiveTrustedContact(database, owner.id, {
    link: { voice_authorized: false },
  });
  sara = signInAs(saraLink.contact_user_id ?? '');
  bilal = signInAs(bilalLink.contact_user_id ?? '');
  strangerUserId = (await insertUser(database)).id;
  stranger = signInAs(strangerUserId);
});

function signInAs(userId: string): string {
  const token = `test-token-${userId}`;
  tokenVerifier.accept(token, { ...TEST_USER, userId, email: `${userId}@example.com` });
  return `Bearer ${token}`;
}

function getTurnCredentials(authorization = OWNER): request.Test {
  return request(app).get('/api/v1/voice/turn-credentials').set('Authorization', authorization);
}

function session(overrides: object = {}): object {
  return { incidentId, startedAt: STARTED_AT, endedAt: null, outcome: 'connected', ...overrides };
}

function putSession(id: string, body: object, authorization = OWNER): request.Test {
  return request(app)
    .put(`/api/v1/voice-sessions/${id}`)
    .set('Authorization', authorization)
    .send(body);
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

async function countSessions(): Promise<number> {
  const row = await database.one(
    sql`SELECT count(*)::integer AS count FROM voice_sessions`,
    z.object({ count: z.number() }),
  );
  return row?.count ?? 0;
}

describe('API-22 GET /voice/turn-credentials', () => {
  it('API-22 FR-29 gives a signed-in user TURN credentials that expire in one hour (200, A5.11)', async () => {
    const response = await getTurnCredentials();

    expect(response.status).toBe(200);
    const username = `1796295600:${TEST_USER.userId}`;
    expect(response.body).toEqual({
      urls: TEST_TURN.urls,
      username,
      credential: createHmac('sha1', TEST_TURN.sharedSecret).update(username).digest('base64'),
      expiresAt: '2026-12-03T11:00:00.000Z',
    });
  });

  it('SED-10 never sends the TURN shared secret', async () => {
    const response = await getTurnCredentials();

    expect(response.text).not.toContain(TEST_TURN.sharedSecret);
  });

  it('SEC-1 API-22 refuses a request without a token (401)', async () => {
    const response = await request(app).get('/api/v1/voice/turn-credentials');

    expect(response.status).toBe(401);
    expect(response.text).not.toContain('credential');
  });
});

describe('API-23 PUT /voice-sessions/{id}', () => {
  it('API-23 FR-28 records a voice session the user started in their emergency (200)', async () => {
    const id = randomUUID();

    const response = await putSession(id, session());

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, startedBy: TEST_USER.userId, ...session() });
  });

  it('FR-33 BR-13 records the end and the outcome of the same session', async () => {
    const id = randomUUID();
    await putSession(id, session());

    const response = await putSession(id, session({ endedAt: ENDED_AT, outcome: 'failed' }));

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({ id, endedAt: ENDED_AT, outcome: 'failed' });
    expect(await countSessions()).toBe(1);
  });

  it('FR-31 records a session a contact authorized for SOS voice started', async () => {
    const response = await putSession(randomUUID(), session(), sara);

    expect(response.status).toBe(200);
  });

  it('API-23 records a session after the emergency has ended', async () => {
    const ended = await insertIncident(database, TEST_USER.userId, { ended_at: LATER });

    const response = await putSession(randomUUID(), session({ incidentId: ended.id }));

    expect(response.status).toBe(200);
  });

  it('PRV-2 keeps only the times and the outcome, never audio', async () => {
    const id = randomUUID();

    const response = await putSession(id, { ...session(), audio: 'UklGRiQAAABXQVZF' });

    expect(response.body).toEqual({ id, startedBy: TEST_USER.userId, ...session() });
    expect(JSON.stringify(response.body)).not.toContain('UklGR');
  });

  it("FR-29 refuses a contact who isn't authorized for SOS voice (403) and logs it once", async () => {
    const response = await putSession(randomUUID(), session(), bilal);

    expect(response.status).toBe(403);
    expect(errorOf(response).message).toBe(
      'Only the user and their contacts authorized for SOS voice can use this session.',
    );
    expect(securityEvents.events).toEqual([
      expect.objectContaining({ type: 'unauthorized_request' }),
    ]);
    expect(await countSessions()).toBe(0);
  });

  it("SED-2 refuses a session for someone else's incident (403)", async () => {
    const response = await putSession(randomUUID(), session(), stranger);

    expect(response.status).toBe(403);
    expect(await countSessions()).toBe(0);
  });

  it("SED-2 refuses another user's session ID (403) and changes nothing", async () => {
    const id = randomUUID();
    await putSession(id, session(), sara);

    const response = await putSession(id, session({ outcome: 'failed' }));

    expect(response.status).toBe(403);
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: TEST_USER.userId,
        endpoint: `PUT /api/v1/voice-sessions/${id}`,
      },
    ]);
  });

  it('API-23 refuses a session whose incident is not synced yet (400)', async () => {
    const response = await putSession(randomUUID(), session({ incidentId: randomUUID() }));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      'Sync the incident of this voice session first (PUT /incidents/{id}).',
    );
  });

  it('API-23 refuses a session ID already used for another incident (400)', async () => {
    const id = randomUUID();
    await putSession(id, session());
    const other = await insertIncident(database, TEST_USER.userId);

    const response = await putSession(id, session({ incidentId: other.id }));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('This voice session ID belongs to another incident.');
  });

  it.each([
    ['incidentId', 'incident-1'],
    ['startedAt', 'yesterday'],
    ['endedAt', undefined],
    ['endedAt', '2026-12-03T10:00:59.000Z'],
    ['outcome', 'recorded'],
  ])('API-23 refuses %s = %j (400) and stores nothing', async (field, value) => {
    const response = await putSession(randomUUID(), withField(session(), field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      `The request has missing or invalid fields: body.${field}`,
    );
    expect(await countSessions()).toBe(0);
  });

  it('SEC-1 API-23 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .put(`/api/v1/voice-sessions/${randomUUID()}`)
      .send(session());

    expect(response.status).toBe(401);
  });
});
