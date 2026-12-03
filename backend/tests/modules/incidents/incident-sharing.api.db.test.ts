import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { createUserRouters } from '../../../src/container.ts';
import { sql } from '../../../src/db/sql.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { buildTestServices } from '../../support/build-test-services.ts';
import {
  insertActiveTrustedContact,
  insertTrustedContact,
  insertUser,
  type TrustedContactRow,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;
const INCIDENT = { trigger: 'manual', startedAt: '2026-12-03T10:00:00.000Z', endedAt: null };
const DETAIL = {
  type: 'text_detail',
  text: 'A white car followed me from the market.',
  recordedAt: '2026-12-03T10:05:00.000Z',
};

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let tokenVerifier: TestApp['tokenVerifier'];
let securityEvents: TestApp['securityEvents'];
let incidentId: string;
/** An active contact of the owner, and the same person signed in on their own phone. */
let sara: TrustedContactRow;
let asSara: string;
/** Another active contact of the owner, never selected for the incident. */
let asBilal: string;
let pendingContact: TrustedContactRow;
/** Another user, with an active contact of their own. */
let stranger: string;
let strangersContact: TrustedContactRow;

/**
 * The real services, wired as in production, on the test database; Firebase is faked.
 * The owner (Ayesha) has an incident with a detail, two active contacts and a pending one;
 * a stranger has a contact of their own.
 */
beforeEach(async () => {
  const services = buildTestServices(database);
  const testApp = buildTestApp({
    userRouters: createUserRouters(services),
    accountStanding: services.usersService,
  });
  app = testApp.app;
  tokenVerifier = testApp.tokenVerifier;
  securityEvents = testApp.securityEvents;

  const owner = await insertUser(database, {
    id: TEST_USER.userId,
    email: TEST_USER.email,
    name: 'Ayesha Khan',
  });
  sara = await insertActiveTrustedContact(database, owner.id);
  asSara = signInAs(contactUserIdOf(sara));
  asBilal = signInAs(contactUserIdOf(await insertActiveTrustedContact(database, owner.id)));
  pendingContact = await insertTrustedContact(database, owner.id);
  const strangerUserId = (await insertUser(database)).id;
  stranger = signInAs(strangerUserId);
  strangersContact = await insertActiveTrustedContact(database, strangerUserId);

  incidentId = randomUUID();
  await request(app)
    .put(`/api/v1/incidents/${incidentId}`)
    .set('Authorization', OWNER)
    .send(INCIDENT);
  await request(app)
    .put(`/api/v1/incidents/${incidentId}/evidence/${randomUUID()}`)
    .set('Authorization', OWNER)
    .send(DETAIL);
});

function contactUserIdOf(contact: TrustedContactRow): string {
  if (contact.contact_user_id === null) {
    throw new Error('An active contact has an account');
  }
  return contact.contact_user_id;
}

function signInAs(userId: string): string {
  const token = `test-token-${userId}`;
  tokenVerifier.accept(token, { ...TEST_USER, userId, email: `${userId}@example.com` });
  return `Bearer ${token}`;
}

function share(contactId: string, id = incidentId, authorization = OWNER): request.Test {
  return request(app)
    .put(`/api/v1/incidents/${id}/shares/${contactId}`)
    .set('Authorization', authorization);
}

function stopSharing(contactId: string, id = incidentId, authorization = OWNER): request.Test {
  return request(app)
    .delete(`/api/v1/incidents/${id}/shares/${contactId}`)
    .set('Authorization', authorization);
}

function sharedWith(authorization: string): request.Test {
  return request(app).get('/api/v1/shared-incidents').set('Authorization', authorization);
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

async function countShares(): Promise<number> {
  const row = await database.one(
    sql`SELECT count(*)::integer AS count FROM incident_shares`,
    z.object({ count: z.number() }),
  );
  return row?.count ?? 0;
}

describe('API-15 PUT /incidents/{id}/shares/{contactId}', () => {
  it('FR-40 shares the incident with an active trusted contact (200)', async () => {
    const response = await share(sara.id);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      incidentId,
      contactId: sara.id,
      sharedAt: expect.stringMatching(/Z$/) as string,
    });
  });

  it('BR-13 sharing again keeps the first share', async () => {
    const first = await share(sara.id);

    const again = await share(sara.id);

    expect(again.status).toBe(200);
    expect(again.body).toEqual(first.body);
    expect(await countShares()).toBe(1);
  });

  it('FR-40 refuses a contact who has not accepted the invite yet (400)', async () => {
    const response = await share(pendingContact.id);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Only an active trusted contact can see an incident.');
    expect(await countShares()).toBe(0);
  });

  it("FR-40 refuses a person who is not one of the user's trusted contacts (403)", async () => {
    const response = await share(strangersContact.id);

    expect(response.status).toBe(403);
    expect(securityEvents.events).toHaveLength(1);
    expect(await countShares()).toBe(0);
  });

  it("SED-2 refuses to share another user's incident, even with one's own contact (403)", async () => {
    const response = await share(strangersContact.id, incidentId, stranger);

    expect(response.status).toBe(403);
    expect(await countShares()).toBe(0);
  });

  it.each([
    ['incident', () => share(sara.id, randomUUID()), 'No such incident.'],
    ['contact', () => share(randomUUID()), 'No such trusted contact.'],
  ])('API-15 answers 404 for an unknown %s', async (_record, send, message) => {
    const response = await send();

    expect(response.status).toBe(404);
    expect(errorOf(response).message).toBe(message);
  });

  it('API-15 refuses IDs that are not UUIDs (400)', async () => {
    const response = await share('contact-1', 'incident-1');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('params.id, params.contactId');
  });

  it('SEC-1 API-15 refuses a request without a token (401)', async () => {
    const response = await request(app).put(`/api/v1/incidents/${incidentId}/shares/${sara.id}`);

    expect(response.status).toBe(401);
  });
});

describe('API-16 DELETE /incidents/{id}/shares/{contactId}', () => {
  it('FR-54 stops sharing (204), so the contact no longer sees the incident (SEC-3)', async () => {
    await share(sara.id);

    const response = await stopSharing(sara.id);

    expect(response.status).toBe(204);
    expect((await sharedWith(asSara)).body).toEqual([]);
  });

  it('BR-13 stopping a share that is already gone succeeds (204)', async () => {
    const response = await stopSharing(sara.id);

    expect(response.status).toBe(204);
  });

  it("SED-2 refuses to change another user's incident (403) and keeps the share", async () => {
    await share(sara.id);

    const response = await stopSharing(strangersContact.id, incidentId, stranger);

    expect(response.status).toBe(403);
    expect(await countShares()).toBe(1);
  });

  it.each([
    ['incident', () => stopSharing(sara.id, randomUUID())],
    ['contact', () => stopSharing(randomUUID())],
  ])('API-16 answers 404 for an unknown %s', async (_record, send) => {
    const response = await send();

    expect(response.status).toBe(404);
  });

  it('SEC-1 API-16 refuses a request without a token (401)', async () => {
    const response = await request(app).delete(`/api/v1/incidents/${incidentId}/shares/${sara.id}`);

    expect(response.status).toBe(401);
  });
});

describe('API-17 GET /shared-incidents', () => {
  it("FR-40 shows a selected contact the incident with the owner's name and its details", async () => {
    await share(sara.id);

    const response = await sharedWith(asSara);

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      {
        id: incidentId,
        ownerName: 'Ayesha Khan',
        ...INCIDENT,
        evidence: [{ id: expect.any(String) as string, incidentId, ...DETAIL }],
      },
    ]);
  });

  it('FR-40 shows nothing to a contact who was not selected (SEC-7)', async () => {
    await share(sara.id);

    const response = await sharedWith(asBilal);

    expect(response.status).toBe(200);
    expect(response.body).toEqual([]);
  });

  it('FR-40 lists an incident once, even when it reaches the contact through two links', async () => {
    await share(sara.id);
    const secondLink = await insertTrustedContact(database, TEST_USER.userId, {
      contact_user_id: contactUserIdOf(sara),
      status: 'active',
      accepted_at: new Date('2026-12-03T10:30:00.000Z'),
    });
    await share(secondLink.id);

    const response = await sharedWith(asSara);

    expect((response.body as unknown[]).length).toBe(1);
  });

  it('FR-40 lets a contact see a shared incident but not change it (403)', async () => {
    await share(sara.id);

    const addDetail = await request(app)
      .put(`/api/v1/incidents/${incidentId}/evidence/${randomUUID()}`)
      .set('Authorization', asSara)
      .send(DETAIL);
    const endIt = await request(app)
      .put(`/api/v1/incidents/${incidentId}`)
      .set('Authorization', asSara)
      .send({ ...INCIDENT, endedAt: '2026-12-03T10:20:00.000Z' });

    expect(addDetail.status).toBe(403);
    expect(endIt.status).toBe(403);
  });

  it('FR-52 a removed contact no longer sees the incidents shared with them', async () => {
    await share(sara.id);
    await request(app).delete(`/api/v1/contacts/${sara.id}`).set('Authorization', OWNER);

    const response = await sharedWith(asSara);

    expect(response.body).toEqual([]);
  });

  it('SEC-1 API-17 refuses a request without a token (401)', async () => {
    const response = await request(app).get('/api/v1/shared-incidents');

    expect(response.status).toBe(401);
  });
});
