import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import { JourneysController } from '../../../src/modules/journeys/journeys.controller.ts';
import { JourneysRepository } from '../../../src/modules/journeys/journeys.repository.ts';
import { createJourneysRouter } from '../../../src/modules/journeys/journeys.routes.ts';
import { JourneysService } from '../../../src/modules/journeys/journeys.service.ts';
import { SystemDefaultsRepository } from '../../../src/modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from '../../../src/modules/system-defaults/system-defaults.service.ts';
import { UsersRepository } from '../../../src/modules/users/users.repository.ts';
import { UsersService } from '../../../src/modules/users/users.service.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import { insertUser, type UserRow } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;
const STRANGER_TOKEN = 'test-token-stranger';

const ACTIVE_JOURNEY = {
  destinationName: 'Air University, Islamabad',
  destinationLatitude: 33.7139,
  destinationLongitude: 73.0249,
  startedAt: '2026-12-03T10:00:00.000Z',
  endedAt: null,
  status: 'active',
};

const ENDED_JOURNEY = {
  ...ACTIVE_JOURNEY,
  endedAt: '2026-12-03T10:30:00.000Z',
  status: 'ended',
};

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let securityEvents: TestApp['securityEvents'];
let owner: UserRow;
let stranger: UserRow;

/** The real users and journeys services on the test database; only Firebase is faked. */
beforeEach(async () => {
  const usersService = new UsersService(
    new UsersRepository(database),
    new SystemDefaultsService(new SystemDefaultsRepository(database)),
  );
  const journeysService = new JourneysService(new JourneysRepository(database), usersService);
  const testApp = buildTestApp({
    userRouters: [createJourneysRouter(new JourneysController(journeysService))],
    accountStanding: usersService,
  });
  app = testApp.app;
  securityEvents = testApp.securityEvents;

  owner = await insertUser(database, { id: TEST_USER.userId, email: TEST_USER.email });
  stranger = await insertUser(database);
  testApp.tokenVerifier.accept(STRANGER_TOKEN, {
    ...TEST_USER,
    userId: stranger.id,
    email: stranger.email,
  });
});

function putJourney(
  id: string,
  body: object = ACTIVE_JOURNEY,
  authorization = OWNER,
): request.Test {
  return request(app).put(`/api/v1/journeys/${id}`).set('Authorization', authorization).send(body);
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

const journeyRow = z.object({
  user_id: z.string(),
  status: z.string(),
  ended_at: z.date().nullable(),
});

async function readJourneys(): Promise<z.output<typeof journeyRow>[]> {
  return database.many(sql`SELECT user_id, status, ended_at FROM journeys`, journeyRow);
}

describe('API-10 PUT /journeys/{id}', () => {
  it('API-10 stores a new journey summary for the signed-in user and returns it (200, FR-21)', async () => {
    const id = randomUUID();

    const response = await putJourney(id);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...ACTIVE_JOURNEY });
    expect(await readJourneys()).toEqual([{ user_id: owner.id, status: 'active', ended_at: null }]);
  });

  it('REL-5 BR-13 stores a resent journey once and answers it the same way', async () => {
    const id = randomUUID();
    const first = await putJourney(id);

    const resent = await putJourney(id);

    expect(resent.status).toBe(200);
    expect(resent.body).toEqual(first.body);
    expect(await readJourneys()).toHaveLength(1);
  });

  it('FR-14 records the end of the journey on the same record', async () => {
    const id = randomUUID();
    await putJourney(id);

    const response = await putJourney(id, ENDED_JOURNEY);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...ENDED_JOURNEY });
    expect(await readJourneys()).toEqual([
      { user_id: owner.id, status: 'ended', ended_at: new Date(ENDED_JOURNEY.endedAt) },
    ]);
  });

  it('FR-21 keeps only the summary: a route or location trail sent along is not stored or returned', async () => {
    const id = randomUUID();

    const response = await putJourney(id, {
      ...ACTIVE_JOURNEY,
      plannedRoute: 'encoded-route',
      locationTrail: [{ latitude: 33.7, longitude: 73.0 }],
    });

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...ACTIVE_JOURNEY });
  });

  it('API-10 accepts coordinates at the ends of their ranges', async () => {
    const body = { ...ACTIVE_JOURNEY, destinationLatitude: -90, destinationLongitude: 180 };

    const response = await putJourney(randomUUID(), body);

    expect(response.status).toBe(200);
  });

  it("SED-2 refuses another user's journey ID (403), logs it once and changes nothing", async () => {
    const id = randomUUID();
    await putJourney(id);

    const response = await putJourney(id, ENDED_JOURNEY, `Bearer ${STRANGER_TOKEN}`);

    expect(response.status).toBe(403);
    expect(errorOf(response).code).toBe('FORBIDDEN');
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: stranger.id,
        endpoint: `PUT /api/v1/journeys/${id}`,
      },
    ]);
    expect(await readJourneys()).toEqual([{ user_id: owner.id, status: 'active', ended_at: null }]);
  });

  it.each([
    ['destinationName', '   '],
    ['destinationName', undefined],
    ['destinationLatitude', 90.5],
    ['destinationLatitude', '33.7139'],
    ['destinationLongitude', -180.5],
    ['startedAt', '2026-12-03 10:00'],
    ['startedAt', '2026-12-03T15:00:00+05:00'],
    ['endedAt', undefined],
    ['status', 'paused'],
  ])('API-10 refuses %s = %j (400) and stores nothing', async (field, value) => {
    const response = await putJourney(randomUUID(), withField(ACTIVE_JOURNEY, field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: `The request has missing or invalid fields: body.${field}`,
    });
    expect(await readJourneys()).toEqual([]);
  });

  it.each([
    ['an ended journey without its end time', { ...ENDED_JOURNEY, endedAt: null }],
    ['an active journey with an end time', { ...ACTIVE_JOURNEY, endedAt: ENDED_JOURNEY.endedAt }],
    [
      'a journey that ends before it starts',
      { ...ENDED_JOURNEY, endedAt: '2026-12-03T09:30:00.000Z' },
    ],
  ])('FR-14 refuses %s (400, body.endedAt)', async (_case, body) => {
    const response = await putJourney(randomUUID(), body);

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      'The request has missing or invalid fields: body.endedAt',
    );
    expect(await readJourneys()).toEqual([]);
  });

  it('API-10 refuses an ID that is not a UUID (400)', async () => {
    const response = await putJourney('journey-1');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('params.id');
  });

  it('API-10 needs the profile first (400)', async () => {
    await database.execute(sql`DELETE FROM users WHERE id = ${owner.id}`);

    const response = await putJourney(randomUUID());

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-1 API-10 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .put(`/api/v1/journeys/${randomUUID()}`)
      .send(ACTIVE_JOURNEY);

    expect(response.status).toBe(401);
    expect(await readJourneys()).toEqual([]);
  });
});
