import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { createUserRouters } from '../../../src/container.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp } from '../../support/build-test-app.ts';
import { buildTestServices } from '../../support/build-test-services.ts';
import {
  insertEvidence,
  insertIncident,
  insertTrustedContact,
  insertUser,
  LATER,
  STARTED_AT,
  TEXT_DETAIL,
  type IncidentRow,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();

/** The signed-in user is the trusted contact. */
const CONTACT = `Bearer ${TestToken.USER}`;

const FIRST_FIX = { latitude: 33.6844, longitude: 73.0479, accuracy_meters: 12.5 };
const NEWEST_FIX = { latitude: 33.7, longitude: 73.05, accuracy_meters: 8 };
const NO_FIX = {
  location_available: false,
  latitude: null,
  longitude: null,
  accuracy_meters: null,
};

let app: ReturnType<typeof buildTestApp>['app'];

/**
 * The real services on the test database. Each owner below has the signed-in user as an
 * active trusted contact, with SOS sharing as given.
 */
beforeEach(async () => {
  const services = buildTestServices(database);
  app = buildTestApp({
    userRouters: createUserRouters(services),
    accountStanding: services.usersService,
  }).app;
  await insertUser(database, { id: TEST_USER.userId, email: TEST_USER.email, name: 'Sara' });
});

async function ownerWithContact(name: string, sosSharing = true): Promise<string> {
  const owner = await insertUser(database, { name });
  await insertTrustedContact(database, owner.id, {
    contact_user_id: TEST_USER.userId,
    status: 'active',
    accepted_at: STARTED_AT,
    sos_sharing: sosSharing,
  });
  return owner.id;
}

function listEmergencies(authorization = CONTACT): request.Test {
  return request(app).get('/api/v1/emergencies').set('Authorization', authorization);
}

function at(minutes: number): Date {
  return new Date(STARTED_AT.getTime() + minutes * 60_000);
}

describe('API-21 GET /emergencies', () => {
  it('API-21 FR-24 shows a contact the emergency of a user who selected them, with the latest location only (200)', async () => {
    const ownerId = await ownerWithContact('Ayesha Khan');
    const incident = await insertIncident(database, ownerId);
    await insertEvidence(database, incident.id, { ...FIRST_FIX, recorded_at: at(1) });
    await insertEvidence(database, incident.id, { ...NEWEST_FIX, recorded_at: at(2) });
    await insertEvidence(database, incident.id, { ...TEXT_DETAIL, recorded_at: at(3) });

    const response = await listEmergencies();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([
      {
        userName: 'Ayesha Khan',
        incidentId: incident.id,
        startedAt: STARTED_AT.toISOString(),
        latestLocation: {
          latitude: NEWEST_FIX.latitude,
          longitude: NEWEST_FIX.longitude,
          accuracyMeters: NEWEST_FIX.accuracy_meters,
          recordedAt: at(2).toISOString(),
        },
      },
    ]);
    expect(JSON.stringify(response.body)).not.toContain(String(TEXT_DETAIL.text));
  });

  it('FR-24 keeps the last known location when the newest location is unavailable', async () => {
    const ownerId = await ownerWithContact('Ayesha Khan');
    const incident = await insertIncident(database, ownerId);
    await insertEvidence(database, incident.id, { ...FIRST_FIX, recorded_at: at(1) });
    await insertEvidence(database, incident.id, { ...NO_FIX, recorded_at: at(2) });

    const response = await listEmergencies();

    expect(response.body).toEqual([
      expect.objectContaining({
        latestLocation: expect.objectContaining({
          latitude: FIRST_FIX.latitude,
          recordedAt: at(1).toISOString(),
        }) as object,
      }),
    ]);
  });

  it('API-21 shows an emergency before any location arrives, with latestLocation null', async () => {
    const ownerId = await ownerWithContact('Ayesha Khan');
    const incident = await insertIncident(database, ownerId);
    await insertEvidence(database, incident.id, { ...NO_FIX });

    const response = await listEmergencies();

    expect(response.body).toEqual([expect.objectContaining({ latestLocation: null })]);
  });

  it('API-21 lists the emergencies of several users, newest first, without ended ones', async () => {
    const ayesha = await ownerWithContact('Ayesha Khan');
    const hina = await ownerWithContact('Hina Malik');
    const older: IncidentRow = await insertIncident(database, ayesha);
    const newer = await insertIncident(database, hina, { started_at: at(5) });
    await insertIncident(database, ayesha, { started_at: at(10), ended_at: LATER });

    const response = await listEmergencies();

    expect(response.body).toEqual([
      expect.objectContaining({ userName: 'Hina Malik', incidentId: newer.id }),
      expect.objectContaining({ userName: 'Ayesha Khan', incidentId: older.id }),
    ]);
  });

  it('BR-7 hides the emergency of a user who did not select the contact for SOS sharing', async () => {
    const ownerId = await ownerWithContact('Ayesha Khan', false);
    await insertIncident(database, ownerId);

    const response = await listEmergencies();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([]);
  });

  it("BR-7 hides the emergencies of users who don't have the signed-in user as a contact", async () => {
    const otherOwner = await insertUser(database);
    await insertIncident(database, otherOwner.id);

    const response = await listEmergencies();

    expect(response.body).toEqual([]);
  });

  it('SEC-1 API-21 refuses a request without a token (401)', async () => {
    const response = await request(app).get('/api/v1/emergencies');

    expect(response.status).toBe(401);
  });
});
