import { randomUUID } from 'node:crypto';
import request from 'supertest';
import { beforeEach, describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import { IncidentsRepository } from '../../../src/modules/incidents/incidents.repository.ts';
import { IncidentsService } from '../../../src/modules/incidents/incidents.service.ts';
import { JourneysController } from '../../../src/modules/journeys/journeys.controller.ts';
import { JourneysRepository } from '../../../src/modules/journeys/journeys.repository.ts';
import { createJourneysRouter } from '../../../src/modules/journeys/journeys.routes.ts';
import { JourneysService } from '../../../src/modules/journeys/journeys.service.ts';
import { RiskEventsController } from '../../../src/modules/risk-events/risk-events.controller.ts';
import { RiskEventsRepository } from '../../../src/modules/risk-events/risk-events.repository.ts';
import { createRiskEventsRouter } from '../../../src/modules/risk-events/risk-events.routes.ts';
import { RiskEventsService } from '../../../src/modules/risk-events/risk-events.service.ts';
import { SystemDefaultsRepository } from '../../../src/modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from '../../../src/modules/system-defaults/system-defaults.service.ts';
import { UsersRepository } from '../../../src/modules/users/users.repository.ts';
import { UsersService } from '../../../src/modules/users/users.service.ts';
import { TEST_USER, TestToken } from '../../support/auth/fake-token-verifier.ts';
import { buildTestApp, type TestApp } from '../../support/build-test-app.ts';
import {
  insertIncident,
  insertJourney,
  insertUser,
  type UserRow,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;
const STRANGER_TOKEN = 'test-token-stranger';
const STRANGER = `Bearer ${STRANGER_TOKEN}`;
const OCCURRED_AT = '2026-12-03T10:00:00.000Z';
const RESPONDED_AT = '2026-12-03T10:00:40.000Z';

interface ErrorBody {
  error: { code: string; message: string };
}

let app: TestApp['app'];
let securityEvents: TestApp['securityEvents'];
let owner: UserRow;
let stranger: UserRow;
let journeyId: string;
let incidentId: string;

/** A route deviation on the owner's journey, still waiting for the user's answer. */
function pendingDeviation(): object {
  return {
    journeyId,
    incidentId: null,
    reason: 'route_deviation',
    occurredAt: OCCURRED_AT,
    outcome: 'pending',
    respondedAt: null,
  };
}

/**
 * The real services on the test database; only Firebase is faked. The owner has a synced
 * journey and incident.
 */
beforeEach(async () => {
  const usersService = new UsersService(
    new UsersRepository(database),
    new SystemDefaultsService(new SystemDefaultsRepository(database)),
  );
  const journeysService = new JourneysService(new JourneysRepository(database), usersService);
  const riskEventsService = new RiskEventsService(
    new RiskEventsRepository(database),
    usersService,
    journeysService,
    new IncidentsService(new IncidentsRepository(database)),
  );
  const testApp = buildTestApp({
    userRouters: [
      createJourneysRouter(new JourneysController(journeysService)),
      createRiskEventsRouter(new RiskEventsController(riskEventsService)),
    ],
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
  journeyId = (await insertJourney(database, owner.id)).id;
  incidentId = (await insertIncident(database, owner.id)).id;
});

function putRiskEvent(
  id: string,
  body: object = pendingDeviation(),
  authorization = OWNER,
): request.Test {
  return request(app)
    .put(`/api/v1/risk-events/${id}`)
    .set('Authorization', authorization)
    .send(body);
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

const riskEventRow = z.object({ user_id: z.string(), outcome: z.string() });

async function readRiskEvents(): Promise<z.output<typeof riskEventRow>[]> {
  return database.many(sql`SELECT user_id, outcome FROM risk_events`, riskEventRow);
}

describe('API-11 PUT /risk-events/{id}', () => {
  it('API-11 stores a pending safety check for a route deviation on the journey (200, FR-19)', async () => {
    const id = randomUUID();

    const response = await putRiskEvent(id);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...pendingDeviation() });
    expect(await readRiskEvents()).toEqual([{ user_id: owner.id, outcome: 'pending' }]);
  });

  it("FR-5 BR-13 records the user's answer on the same risk event", async () => {
    const id = randomUUID();
    await putRiskEvent(id);
    const answered = { ...pendingDeviation(), outcome: 'safe', respondedAt: RESPONDED_AT };

    const response = await putRiskEvent(id, answered);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...answered });
    expect(await readRiskEvents()).toEqual([{ user_id: owner.id, outcome: 'safe' }]);
  });

  it('REL-5 BR-13 stores a resent risk event once and answers it the same way', async () => {
    const id = randomUUID();
    const first = await putRiskEvent(id);

    const resent = await putRiskEvent(id);

    expect(resent.status).toBe(200);
    expect(resent.body).toEqual(first.body);
    expect(await readRiskEvents()).toHaveLength(1);
  });

  it('FR-6 records no response and the emergency it led to', async () => {
    const id = randomUUID();
    const escalated = { ...pendingDeviation(), incidentId, outcome: 'no_response' };

    const response = await putRiskEvent(id, escalated);

    expect(response.status).toBe(200);
    expect(response.body).toEqual({ id, ...escalated });
  });

  it('FR-5 stores a risk-threshold safety check that has no journey', async () => {
    const body = {
      ...pendingDeviation(),
      journeyId: null,
      reason: 'risk_threshold',
      outcome: 'help',
      respondedAt: RESPONDED_AT,
    };

    const response = await putRiskEvent(randomUUID(), body);

    expect(response.status).toBe(200);
    expect(response.body).toMatchObject({ journeyId: null, reason: 'risk_threshold' });
  });

  it('FR-21 syncs a journey and then its journey delay, in the order the phone made them', async () => {
    const newJourneyId = randomUUID();
    const journey = await request(app)
      .put(`/api/v1/journeys/${newJourneyId}`)
      .set('Authorization', OWNER)
      .send({
        destinationName: 'Centaurus Mall',
        destinationLatitude: 33.7077,
        destinationLongitude: 73.0498,
        startedAt: '2026-12-03T09:30:00.000Z',
        endedAt: null,
        status: 'active',
      });

    const response = await putRiskEvent(randomUUID(), {
      ...pendingDeviation(),
      journeyId: newJourneyId,
      reason: 'journey_delay',
    });

    expect(journey.status).toBe(200);
    expect(response.status).toBe(200);
  });

  it('API-11 refuses a risk event whose journey is not synced yet (400) and stores nothing', async () => {
    const response = await putRiskEvent(randomUUID(), {
      ...pendingDeviation(),
      journeyId: randomUUID(),
    });

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: 'Sync the journey of this risk event first (PUT /journeys/{id}).',
    });
    expect(await readRiskEvents()).toEqual([]);
  });

  it('API-11 refuses a risk event whose incident is not synced yet (400) and stores nothing', async () => {
    const response = await putRiskEvent(randomUUID(), {
      ...pendingDeviation(),
      incidentId: randomUUID(),
      outcome: 'no_response',
    });

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      'Sync the incident of this risk event first (PUT /incidents/{id}).',
    );
    expect(await readRiskEvents()).toEqual([]);
  });

  it("SED-2 refuses a link to another user's journey (403), logs it once and stores nothing", async () => {
    const id = randomUUID();
    const strangersJourney = await insertJourney(database, stranger.id);

    const response = await putRiskEvent(id, {
      ...pendingDeviation(),
      journeyId: strangersJourney.id,
    });

    expect(response.status).toBe(403);
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: owner.id,
        endpoint: `PUT /api/v1/risk-events/${id}`,
      },
    ]);
    expect(await readRiskEvents()).toEqual([]);
  });

  it("SED-2 refuses a link to another user's incident (403) and stores nothing", async () => {
    const strangersIncident = await insertIncident(database, stranger.id);

    const response = await putRiskEvent(randomUUID(), {
      ...pendingDeviation(),
      incidentId: strangersIncident.id,
      outcome: 'no_response',
    });

    expect(response.status).toBe(403);
    expect(await readRiskEvents()).toEqual([]);
  });

  it("SED-2 refuses another user's risk event ID (403) and changes nothing", async () => {
    const id = randomUUID();
    await putRiskEvent(id);

    const response = await putRiskEvent(
      id,
      { ...pendingDeviation(), journeyId: null, reason: 'risk_threshold' },
      STRANGER,
    );

    expect(response.status).toBe(403);
    expect(securityEvents.events).toHaveLength(1);
    expect(await readRiskEvents()).toEqual([{ user_id: owner.id, outcome: 'pending' }]);
  });

  it.each([
    ['reason', 'speeding'],
    ['reason', undefined],
    ['outcome', 'ignored'],
    ['occurredAt', 'yesterday'],
    ['journeyId', 'journey-1'],
    ['incidentId', undefined],
    ['respondedAt', undefined],
  ])('API-11 refuses %s = %j (400) and stores nothing', async (field, value) => {
    const response = await putRiskEvent(randomUUID(), withField(pendingDeviation(), field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: `The request has missing or invalid fields: body.${field}`,
    });
    expect(await readRiskEvents()).toEqual([]);
  });

  it.each([
    ['a route deviation without its journey', { journeyId: null }, 'journeyId'],
    [
      'a journey delay without its journey',
      { journeyId: null, reason: 'journey_delay' },
      'journeyId',
    ],
    ['a safe answer without its time', { outcome: 'safe' }, 'respondedAt'],
    ['a call for help without its time', { outcome: 'help' }, 'respondedAt'],
    [
      'no response with a response time',
      { outcome: 'no_response', respondedAt: RESPONDED_AT },
      'respondedAt',
    ],
    ['a pending check with a response time', { respondedAt: RESPONDED_AT }, 'respondedAt'],
    [
      'an answer before the check started',
      { outcome: 'safe', respondedAt: '2026-12-03T09:59:00.000Z' },
      'respondedAt',
    ],
  ])('FR-5 refuses %s (400)', async (_case, changes, field) => {
    const response = await putRiskEvent(randomUUID(), { ...pendingDeviation(), ...changes });

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      `The request has missing or invalid fields: body.${field}`,
    );
    expect(await readRiskEvents()).toEqual([]);
  });

  it('API-11 refuses an ID that is not a UUID (400)', async () => {
    const response = await putRiskEvent('risk-event-1');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toContain('params.id');
  });

  it('API-11 needs the profile first (400)', async () => {
    await database.execute(sql`DELETE FROM users WHERE id = ${stranger.id}`);

    const response = await putRiskEvent(
      randomUUID(),
      { ...pendingDeviation(), journeyId: null, reason: 'risk_threshold' },
      STRANGER,
    );

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('Create the profile first (PUT /me).');
  });

  it('SEC-1 API-11 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .put(`/api/v1/risk-events/${randomUUID()}`)
      .send(pendingDeviation());

    expect(response.status).toBe(401);
    expect(await readRiskEvents()).toEqual([]);
  });
});
