import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { createUserRouters } from '../../../src/container.ts';
import { LogLevel } from '../../../src/core/logging/logger.ts';
import { sql } from '../../../src/db/sql.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { buildTestServices, type TestServices } from '../../support/build-test-services.ts';
import {
  insertActiveTrustedContact,
  insertTrustedContact,
  insertUser,
  type UserRow,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;
const STARTED_AT = '2026-12-03T10:00:00.000Z';
const ENDED_AT = '2026-12-03T10:20:00.000Z';
const LATER_END = '2026-12-03T11:00:00.000Z';

const ACTIVE_INCIDENT = { trigger: 'manual', startedAt: STARTED_AT, endedAt: null };
const ENDED_INCIDENT = { ...ACTIVE_INCIDENT, endedAt: ENDED_AT };

const LOCATION = {
  type: 'location',
  locationAvailable: true,
  latitude: 33.6844,
  longitude: 73.0479,
  accuracyMeters: 12.5,
  recordedAt: '2026-12-03T10:00:05.000Z',
};
const NO_LOCATION = {
  type: 'location',
  locationAvailable: false,
  latitude: null,
  longitude: null,
  accuracyMeters: null,
  recordedAt: '2026-12-03T10:00:35.000Z',
};
const DETAIL = {
  type: 'text_detail',
  text: 'A white car followed me from the market.',
  recordedAt: '2026-12-03T10:05:00.000Z',
};

/** Phones of the owner's contacts; only the first two are selected for SOS sharing. */
const SARA_PHONE = 'push-token-sara';
const BILAL_PHONE = 'push-token-bilal';
const OMAR_PHONE = 'push-token-omar';

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let tokenVerifier: TestApp['tokenVerifier'];
let securityEvents: TestApp['securityEvents'];
let services: TestServices;
let owner: UserRow;
let stranger: string;
let strangerUserId: string;

/**
 * The real services, wired as in production, on the test database; Firebase and the push
 * service are faked. The owner has contacts in every state, and a stranger has one too.
 */
beforeEach(async () => {
  services = buildTestServices(database);
  const testApp = buildTestApp({
    userRouters: createUserRouters(services),
    accountStanding: services.usersService,
  });
  app = testApp.app;
  tokenVerifier = testApp.tokenVerifier;
  securityEvents = testApp.securityEvents;

  owner = await insertUser(database, {
    id: TEST_USER.userId,
    email: TEST_USER.email,
    name: 'Ayesha Khan',
  });
  await insertActiveTrustedContact(database, owner.id, { user: { fcm_token: SARA_PHONE } });
  await insertActiveTrustedContact(database, owner.id, { user: { fcm_token: BILAL_PHONE } });
  await insertActiveTrustedContact(database, owner.id, {
    user: { fcm_token: OMAR_PHONE },
    link: { sos_sharing: false },
  });
  await insertActiveTrustedContact(database, owner.id, { user: { fcm_token: null } });
  await insertTrustedContact(database, owner.id, { status: 'invite_pending' });

  strangerUserId = (await insertUser(database)).id;
  stranger = signInAs(strangerUserId);
  await insertActiveTrustedContact(database, strangerUserId, {
    user: { fcm_token: 'push-token-of-the-strangers-contact' },
  });
});

function signInAs(userId: string): string {
  const token = `test-token-${userId}`;
  tokenVerifier.accept(token, { ...TEST_USER, userId, email: `${userId}@example.com` });
  return `Bearer ${token}`;
}

function putIncident(
  id: string,
  body: object = ACTIVE_INCIDENT,
  authorization = OWNER,
): request.Test {
  return request(app).put(`/api/v1/incidents/${id}`).set('Authorization', authorization).send(body);
}

function putEvidence(
  incidentId: string,
  evidenceId: string,
  body: object,
  authorization = OWNER,
): request.Test {
  return request(app)
    .put(`/api/v1/incidents/${incidentId}/evidence/${evidenceId}`)
    .set('Authorization', authorization)
    .send(body);
}

function listIncidents(authorization = OWNER): request.Test {
  return request(app).get('/api/v1/incidents').set('Authorization', authorization);
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

/** The phones that were told the user is safe, sorted. */
function phonesToldSafe(): string[] {
  return services.pushSender.messages.map((message) => message.deviceToken).sort();
}

async function countRows(table: 'incidents' | 'evidence'): Promise<number> {
  const query =
    table === 'incidents'
      ? sql`SELECT count(*)::integer AS count FROM incidents`
      : sql`SELECT count(*)::integer AS count FROM evidence`;
  const row = await database.one(query, z.object({ count: z.number() }));
  return row?.count ?? 0;
}

describe('API-12 PUT /incidents/{id}', () => {
  it('API-12 stores a new active incident and returns it (200, FR-36)', async () => {
    const id = randomUUID();

    const response = await putIncident(id);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...ACTIVE_INCIDENT });
    expect(services.pushSender.messages).toEqual([]);
  });

  it('REL-5 BR-13 stores a resent incident once and answers it the same way', async () => {
    const id = randomUUID();
    const first = await putIncident(id);

    const resent = await putIncident(id);

    expect(resent.body).toEqual(first.body);
    expect(await countRows('incidents')).toBe(1);
  });

  it('FR-1 records the end and tells the active contacts selected for SOS sharing that the user is safe', async () => {
    const id = randomUUID();
    await putIncident(id);

    const response = await putIncident(id, ENDED_INCIDENT);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...ENDED_INCIDENT });
    expect(phonesToldSafe()).toEqual([BILAL_PHONE, SARA_PHONE]);
    expect(services.pushSender.messages[0]).toMatchObject({
      event: 'user_safe',
      data: { incidentId: id, ownerName: 'Ayesha Khan' },
    });
  });

  it('FR-1 sends the "user is safe" push only once, however often the end is resent', async () => {
    const id = randomUUID();
    await putIncident(id, ENDED_INCIDENT);

    await putIncident(id, ENDED_INCIDENT);
    await putIncident(id, ENDED_INCIDENT);

    expect(phonesToldSafe()).toEqual([BILAL_PHONE, SARA_PHONE]);
  });

  it('FR-1 sends the "user is safe" push only once when two requests end the incident together', async () => {
    const id = randomUUID();
    await putIncident(id);

    const responses = await Promise.all([
      putIncident(id, ENDED_INCIDENT),
      putIncident(id, ENDED_INCIDENT),
    ]);

    expect(responses.map((response) => response.status)).toEqual([200, 200]);
    expect(phonesToldSafe()).toEqual([BILAL_PHONE, SARA_PHONE]);
  });

  it('FR-1 tells the contacts when an incident first arrives already ended (synced after being offline)', async () => {
    const response = await putIncident(randomUUID(), ENDED_INCIDENT);

    expect(response.status).toBe(200);
    expect(phonesToldSafe()).toEqual([BILAL_PHONE, SARA_PHONE]);
  });

  it('FR-1 sets the end once: a later, different end or a stale active copy changes nothing', async () => {
    const id = randomUUID();
    await putIncident(id, ENDED_INCIDENT);

    const laterEnd = await putIncident(id, { ...ENDED_INCIDENT, endedAt: LATER_END });
    const staleCopy = await putIncident(id, ACTIVE_INCIDENT);

    expect(laterEnd.body).toEqual({ id, ...ENDED_INCIDENT });
    expect(staleCopy.body).toEqual({ id, ...ENDED_INCIDENT });
  });

  it('API-12 keeps the trigger and start the incident was created with', async () => {
    const id = randomUUID();
    await putIncident(id);

    const response = await putIncident(id, {
      ...ACTIVE_INCIDENT,
      trigger: 'hardware',
      startedAt: '2026-12-03T09:00:00.000Z',
    });

    expect(response.body).toEqual({ id, ...ACTIVE_INCIDENT });
  });

  it('BR-14 still records the end when a push is refused, and logs a warning without the token', async () => {
    const id = randomUUID();
    services.pushSender.refuse(SARA_PHONE);

    const response = await putIncident(id, ENDED_INCIDENT);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...ENDED_INCIDENT });
    expect(phonesToldSafe()).toEqual([BILAL_PHONE]);
    const warnings = services.logger.entriesAt(LogLevel.WARN);
    expect(warnings).toEqual([
      {
        level: LogLevel.WARN,
        message: 'Some "user is safe" pushes were not sent',
        context: expect.objectContaining({ incidentId: id, failed: 1, sent: 1 }) as object,
      },
    ]);
    expect(JSON.stringify(warnings[0]?.context)).not.toContain(SARA_PHONE);
  });

  it("SED-2 refuses another user's incident ID (403), logs it once and changes nothing", async () => {
    const id = randomUUID();
    await putIncident(id);

    const response = await putIncident(id, ENDED_INCIDENT, stranger);

    expect(response.status).toBe(403);
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: strangerUserId,
        endpoint: `PUT /api/v1/incidents/${id}`,
      },
    ]);
    expect(services.pushSender.messages).toEqual([]);
    expect((await listIncidents()).body).toMatchObject([{ id, endedAt: null }]);
  });

  it.each([
    ['trigger', 'panic'],
    ['trigger', undefined],
    ['startedAt', 'yesterday'],
    ['endedAt', undefined],
    ['endedAt', '2026-12-03T09:59:59.000Z'],
  ])('API-12 refuses %s = %j (400) and stores nothing', async (field, value) => {
    const response = await putIncident(randomUUID(), withField(ACTIVE_INCIDENT, field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: `The request has missing or invalid fields: body.${field}`,
    });
    expect(await countRows('incidents')).toBe(0);
  });

  it('API-12 refuses an ID that is not a UUID (400)', async () => {
    const response = await putIncident('incident-1');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('params.id');
  });

  it('API-12 needs the profile first (400)', async () => {
    await database.execute(sql`DELETE FROM users WHERE id = ${strangerUserId}`);

    const response = await putIncident(randomUUID(), ACTIVE_INCIDENT, stranger);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-1 API-12 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .put(`/api/v1/incidents/${randomUUID()}`)
      .send(ACTIVE_INCIDENT);

    expect(response.status).toBe(401);
  });
});

describe('API-13 PUT /incidents/{id}/evidence/{evidenceId}', () => {
  let incidentId: string;

  beforeEach(async () => {
    incidentId = randomUUID();
    await putIncident(incidentId);
  });

  it('FR-36 stores a location with its accuracy (200)', async () => {
    const id = randomUUID();

    const response = await putEvidence(incidentId, id, LOCATION);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, incidentId, ...LOCATION });
  });

  it('FR-36 records that location services could not give a location', async () => {
    const id = randomUUID();

    const response = await putEvidence(incidentId, id, NO_LOCATION);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, incidentId, ...NO_LOCATION });
  });

  it('FR-38 stores a typed detail without the spaces around it, during or after the emergency', async () => {
    const id = randomUUID();
    await putIncident(incidentId, ENDED_INCIDENT);

    const response = await putEvidence(incidentId, id, { ...DETAIL, text: `  ${DETAIL.text}  ` });

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, incidentId, ...DETAIL });
  });

  it('BR-13 stores resent evidence once, and stored evidence never changes', async () => {
    const id = randomUUID();
    await putEvidence(incidentId, id, DETAIL);

    const resent = await putEvidence(incidentId, id, { ...DETAIL, text: 'Changed text' });

    expect(resent.status).toBe(200);
    expect(resent.body).toEqual({ id, incidentId, ...DETAIL });
    expect(await countRows('evidence')).toBe(1);
  });

  it.each([
    ['an empty detail', { ...DETAIL, text: '   ' }, 'text'],
    ['a detail without text', { type: 'text_detail', recordedAt: DETAIL.recordedAt }, 'text'],
    ['a photo, which FR-38 does not accept', { ...DETAIL, type: 'photo' }, 'type'],
    ['an available location without coordinates', { ...LOCATION, latitude: null }, 'latitude'],
    [
      'an unavailable location with coordinates',
      { ...NO_LOCATION, longitude: 73.0479 },
      'longitude',
    ],
    ['a negative accuracy', { ...LOCATION, accuracyMeters: -1 }, 'accuracyMeters'],
    ['a latitude out of range', { ...LOCATION, latitude: 91 }, 'latitude'],
    ['a time that is not UTC', { ...LOCATION, recordedAt: '2026-12-03 10:00' }, 'recordedAt'],
  ])('FR-38 refuses %s (400) and stores nothing', async (_case, body, field) => {
    const response = await putEvidence(incidentId, randomUUID(), body);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      `The request has missing or invalid fields: body.${field}`,
    );
    expect(await countRows('evidence')).toBe(0);
  });

  it('API-13 answers 404 for an incident the server does not have', async () => {
    const response = await putEvidence(randomUUID(), randomUUID(), DETAIL);

    expect(response.status).toBe(404);
    expect(errorOf(response)).toEqual({ code: 'NOT_FOUND', message: 'No such incident.' });
  });

  it("SED-2 refuses evidence for another user's incident (403) and stores nothing", async () => {
    const response = await putEvidence(incidentId, randomUUID(), DETAIL, stranger);

    expect(response.status).toBe(403);
    expect(securityEvents.events).toHaveLength(1);
    expect(await countRows('evidence')).toBe(0);
  });

  it('API-13 refuses an evidence ID already used for another of the user’s incidents (400)', async () => {
    const id = randomUUID();
    const otherIncidentId = randomUUID();
    await putIncident(otherIncidentId);
    await putEvidence(otherIncidentId, id, DETAIL);

    const response = await putEvidence(incidentId, id, DETAIL);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('This evidence ID belongs to another incident.');
  });

  it("SED-2 refuses an evidence ID that belongs to another user's incident (403)", async () => {
    const id = randomUUID();
    await putEvidence(incidentId, id, DETAIL);
    const strangersIncidentId = randomUUID();
    await putIncident(strangersIncidentId, ACTIVE_INCIDENT, stranger);

    const response = await putEvidence(strangersIncidentId, id, DETAIL, stranger);

    expect(response.status).toBe(403);
  });

  it('API-13 refuses an evidence ID that is not a UUID (400)', async () => {
    const response = await putEvidence(incidentId, 'evidence-1', DETAIL);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('params.evidenceId');
  });

  it('SEC-1 API-13 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .put(`/api/v1/incidents/${incidentId}/evidence/${randomUUID()}`)
      .send(DETAIL);

    expect(response.status).toBe(401);
  });
});

describe('API-14 GET /incidents', () => {
  it('API-14 lists the user’s incidents newest first, each with its evidence and shares (FR-41, FR-54)', async () => {
    const olderId = randomUUID();
    const newerId = randomUUID();
    await putIncident(olderId, { ...ENDED_INCIDENT, trigger: 'safety_check' });
    await putIncident(newerId, { ...ACTIVE_INCIDENT, startedAt: LATER_END });
    const detailId = randomUUID();
    const locationId = randomUUID();
    await putEvidence(olderId, detailId, DETAIL);
    await putEvidence(olderId, locationId, LOCATION);
    const sara = await insertActiveTrustedContact(database, owner.id);
    const share = await request(app)
      .put(`/api/v1/incidents/${olderId}/shares/${sara.id}`)
      .set('Authorization', OWNER);

    const response = await listIncidents();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      { id: newerId, ...ACTIVE_INCIDENT, startedAt: LATER_END, evidence: [], shares: [] },
      {
        id: olderId,
        ...ENDED_INCIDENT,
        trigger: 'safety_check',
        evidence: [
          { id: locationId, incidentId: olderId, ...LOCATION },
          { id: detailId, incidentId: olderId, ...DETAIL },
        ],
        shares: [{ contactId: sara.id, sharedAt: (share.body as { sharedAt: string }).sharedAt }],
      },
    ]);
  });

  it('BR-11 lists only the signed-in user’s own incidents', async () => {
    await putIncident(randomUUID(), ACTIVE_INCIDENT, stranger);

    const response = await listIncidents();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([]);
  });

  it('SEC-1 API-14 refuses a request without a token (401)', async () => {
    const response = await request(app).get('/api/v1/incidents');

    expect(response.status).toBe(401);
  });
});
