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
  insertIncident,
  insertTrustedContact,
  insertUser,
  LATER,
  type TrustedContactRow,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { withField } from '../../support/request-body.ts';

const database = useTestDatabase();

const OWNER = `Bearer ${TestToken.USER}`;

const LOCATION = { latitude: 33.6844, longitude: 73.0479, accuracyMeters: 12.5 };
const NO_LOCATION = { latitude: null, longitude: null, accuracyMeters: null };

/** Phones of the owner's contacts. Omar is not selected for SOS sharing. */
const SARA_PHONE = 'push-token-sara';
const BILAL_PHONE = 'push-token-bilal';
const OMAR_PHONE = 'push-token-omar';

const SMS_ALERT = {
  channel: 'sms',
  status: 'retrying',
  attemptCount: 1,
  lastAttemptAt: '2026-12-03T10:00:10.000Z',
  failureReason: 'no_cellular_service',
};

interface ErrorBody {
  error: { code: string; message: string };
}

interface ContactAlertStatus {
  trustedContactId: string;
  emergencyAlertId: string;
  status: string;
}

interface EmergencyAlert {
  id: string;
  trustedContactId: string;
  channel: string;
  status: string;
  attemptCount: number;
  failureReason: string | null;
}

let app: TestApp['app'];
let tokenVerifier: TestApp['tokenVerifier'];
let securityEvents: TestApp['securityEvents'];
let services: TestServices;
let incidentId: string;
/** Selected for SOS sharing, with phones that receive pushes. */
let sara: TrustedContactRow;
let bilal: TrustedContactRow;
/** Selected for SOS sharing, but the phone has no push token yet. */
let noor: TrustedContactRow;
let strangerUserId: string;
let stranger: string;
let strangersIncidentId: string;
let strangersContact: TrustedContactRow;

/**
 * The real services on the test database; Firebase and the push service are faked. The
 * owner has an active emergency and contacts in every state; a stranger has their own.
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

  const owner = await insertUser(database, {
    id: TEST_USER.userId,
    email: TEST_USER.email,
    name: 'Ayesha Khan',
  });
  incidentId = (await insertIncident(database, owner.id)).id;
  sara = await insertActiveTrustedContact(database, owner.id, { user: { fcm_token: SARA_PHONE } });
  bilal = await insertActiveTrustedContact(database, owner.id, {
    user: { fcm_token: BILAL_PHONE },
  });
  noor = await insertActiveTrustedContact(database, owner.id, { user: { fcm_token: null } });
  await insertActiveTrustedContact(database, owner.id, {
    user: { fcm_token: OMAR_PHONE },
    link: { sos_sharing: false },
  });
  await insertTrustedContact(database, owner.id, { status: 'invite_pending' });

  strangerUserId = (await insertUser(database)).id;
  stranger = signInAs(strangerUserId);
  strangersIncidentId = (await insertIncident(database, strangerUserId)).id;
  strangersContact = await insertActiveTrustedContact(database, strangerUserId, {
    user: { fcm_token: 'push-token-of-the-strangers-contact' },
  });
});

function signInAs(userId: string): string {
  const token = `test-token-${userId}`;
  tokenVerifier.accept(token, { ...TEST_USER, userId, email: `${userId}@example.com` });
  return `Bearer ${token}`;
}

function postAlerts(body: object, incident = incidentId, authorization = OWNER): request.Test {
  return request(app)
    .post(`/api/v1/incidents/${incident}/alerts`)
    .set('Authorization', authorization)
    .send(body);
}

function newAlert(location: object = LOCATION): object {
  return { alertId: randomUUID(), ...location };
}

function listAlerts(incident = incidentId, authorization = OWNER): request.Test {
  return request(app)
    .get(`/api/v1/incidents/${incident}/alerts`)
    .set('Authorization', authorization);
}

function putSmsAlert(id: string, body: object, authorization = OWNER): request.Test {
  return request(app)
    .put(`/api/v1/emergency-alerts/${id}`)
    .set('Authorization', authorization)
    .send(body);
}

function smsAlertTo(contact: TrustedContactRow, incident = incidentId): object {
  return { incidentId: incident, trustedContactId: contact.id, ...SMS_ALERT };
}

function errorOf(response: request.Response): ErrorBody['error'] {
  return (response.body as ErrorBody).error;
}

/** The phones that got an emergency alert push, sorted. */
function phonesAlerted(): string[] {
  return services.pushSender.messages.map((message) => message.deviceToken).sort();
}

function byContact<Alert extends { trustedContactId: string }>(alerts: Alert[]): Alert[] {
  return alerts.toSorted((first, second) =>
    first.trustedContactId.localeCompare(second.trustedContactId),
  );
}

function statuses(response: request.Response): ContactAlertStatus[] {
  return byContact(response.body as ContactAlertStatus[]);
}

async function storedAlerts(): Promise<EmergencyAlert[]> {
  return byContact((await listAlerts()).body as EmergencyAlert[]);
}

function alertOf(alerts: EmergencyAlert[], contact: TrustedContactRow): EmergencyAlert {
  const alert = alerts.find((candidate) => candidate.trustedContactId === contact.id);
  if (alert === undefined) {
    throw new Error(`No alert to ${contact.contact_name}`);
  }
  return alert;
}

async function countAlerts(): Promise<number> {
  const row = await database.one(
    sql`SELECT count(*)::integer AS count FROM emergency_alerts`,
    z.object({ count: z.number() }),
  );
  return row?.count ?? 0;
}

describe('API-18 POST /incidents/{id}/alerts', () => {
  it('API-18 FR-22 BR-6 pushes the alert to each active contact selected for SOS sharing, and to no one else (200)', async () => {
    const response = await postAlerts(newAlert());

    expect(response.status).toBe(200);
    expect(phonesAlerted()).toEqual([BILAL_PHONE, SARA_PHONE]);
    expect(services.pushSender.messages[0]).toEqual({
      deviceToken: expect.any(String) as string,
      event: 'emergency_alert',
      data: {
        incidentId,
        ownerName: 'Ayesha Khan',
        latitude: '33.6844',
        longitude: '73.0479',
        accuracyMeters: '12.5',
      },
    });
    const stored = await storedAlerts();
    expect(statuses(response)).toEqual(
      byContact([
        {
          trustedContactId: sara.id,
          emergencyAlertId: alertOf(stored, sara).id,
          status: 'successful',
        },
        {
          trustedContactId: bilal.id,
          emergencyAlertId: alertOf(stored, bilal).id,
          status: 'successful',
        },
        { trustedContactId: noor.id, emergencyAlertId: alertOf(stored, noor).id, status: 'failed' },
      ]),
    );
  });

  it('FR-27 SED-12 stores a refused push as failed with its reason; FR-26 the other contacts still get theirs', async () => {
    services.pushSender.refuse(SARA_PHONE);

    const response = await postAlerts(newAlert());

    expect(response.status).toBe(200);
    expect(phonesAlerted()).toEqual([BILAL_PHONE]);
    const stored = await storedAlerts();
    expect(alertOf(stored, sara)).toMatchObject({
      channel: 'push',
      status: 'failed',
      attemptCount: 1,
      failureReason: 'push_refused',
    });
    expect(alertOf(stored, noor)).toMatchObject({
      status: 'failed',
      failureReason: 'no_device_token',
    });
    expect(alertOf(stored, bilal)).toMatchObject({ status: 'successful', failureReason: null });
  });

  it('SED-12 logs the failed pushes at WARN with counts and reasons, never the phone token', async () => {
    services.pushSender.refuse(SARA_PHONE);

    await postAlerts(newAlert());

    const warnings = services.logger.entriesAt(LogLevel.WARN);
    expect(warnings).toEqual([
      {
        level: LogLevel.WARN,
        message: 'Some emergency alert pushes were not sent',
        context: expect.objectContaining({
          incidentId,
          failed: 2,
          reasons: expect.arrayContaining(['push_refused', 'no_device_token']) as string[],
        }) as object,
      },
    ]);
    expect(JSON.stringify(warnings[0]?.context)).not.toContain(SARA_PHONE);
  });

  it('API-18 REL-5 sends nothing again when the same alertId is resent, and answers the same way', async () => {
    const alert = newAlert();
    const first = await postAlerts(alert);

    const resent = await postAlerts(alert);

    expect(resent.status).toBe(200);
    expect(statuses(resent)).toEqual(statuses(first));
    expect(phonesAlerted()).toEqual([BILAL_PHONE, SARA_PHONE]);
    expect(await countAlerts()).toBe(3);
  });

  it('API-18 does not try a failed push again for the same alertId', async () => {
    const alert = newAlert();
    services.pushSender.refuse(SARA_PHONE);
    await postAlerts(alert);
    services.pushSender.allow(SARA_PHONE);

    const resent = await postAlerts(alert);

    expect(phonesAlerted()).toEqual([BILAL_PHONE]);
    expect(statuses(resent)).toContainEqual(
      expect.objectContaining({ trustedContactId: sara.id, status: 'failed' }),
    );
  });

  it('API-18 sends once when the same request arrives twice at the same time', async () => {
    const alert = newAlert();

    const responses = await Promise.all([postAlerts(alert), postAlerts(alert)]);

    expect(responses.map((response) => response.status)).toEqual([200, 200]);
    expect(phonesAlerted()).toEqual([BILAL_PHONE, SARA_PHONE]);
  });

  it('FR-25 retries only the failed contacts for a new alertId and never sends a delivered alert again', async () => {
    services.pushSender.refuse(SARA_PHONE);
    const first = await postAlerts(newAlert());
    services.pushSender.allow(SARA_PHONE);

    const retry = await postAlerts(newAlert());

    expect(phonesAlerted()).toEqual([BILAL_PHONE, SARA_PHONE]);
    expect(statuses(retry).map(({ emergencyAlertId }) => emergencyAlertId)).toEqual(
      statuses(first).map(({ emergencyAlertId }) => emergencyAlertId),
    );
    const stored = await storedAlerts();
    expect(alertOf(stored, sara)).toMatchObject({
      status: 'successful',
      attemptCount: 2,
      failureReason: null,
    });
    expect(alertOf(stored, bilal)).toMatchObject({ status: 'successful', attemptCount: 1 });
    expect(alertOf(stored, noor)).toMatchObject({ status: 'failed', attemptCount: 2 });
  });

  it('FR-25 does not push to a contact an SMS from the phone already reached, and answers with that SMS alert', async () => {
    const smsId = randomUUID();
    await putSmsAlert(smsId, {
      ...smsAlertTo(sara),
      status: 'successful',
      failureReason: null,
    });

    const response = await postAlerts(newAlert());

    expect(response.status).toBe(200);
    expect(phonesAlerted()).toEqual([BILAL_PHONE]);
    expect(statuses(response).find(({ trustedContactId }) => trustedContactId === sara.id)).toEqual(
      { trustedContactId: sara.id, emergencyAlertId: smsId, status: 'successful' },
    );
    const toSara = (await storedAlerts()).filter((alert) => alert.trustedContactId === sara.id);
    expect(toSara.map((alert) => alert.channel)).toEqual(['sms']);
  });

  it('FR-25 still pushes to a contact whose SMS from the phone failed', async () => {
    await putSmsAlert(randomUUID(), smsAlertTo(sara));

    await postAlerts(newAlert());

    expect(phonesAlerted()).toEqual([BILAL_PHONE, SARA_PHONE]);
  });

  it('FR-24 sends the alert without a location when the phone has none yet', async () => {
    const response = await postAlerts(newAlert(NO_LOCATION));

    expect(response.status).toBe(200);
    expect(services.pushSender.messages[0]?.data).toEqual({
      incidentId,
      ownerName: 'Ayesha Khan',
    });
  });

  it('FR-22 FR-26 refuses an alert when no active contact is selected for SOS sharing (400 NO_SELECTED_CONTACTS)', async () => {
    const userId = (await insertUser(database)).id;
    const incident = await insertIncident(database, userId);
    await insertActiveTrustedContact(database, userId, { link: { sos_sharing: false } });
    await insertTrustedContact(database, userId, { status: 'invite_pending' });

    const response = await postAlerts(newAlert(), incident.id, signInAs(userId));

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'NO_SELECTED_CONTACTS',
      message: 'No active trusted contact is selected for SOS sharing.',
    });
    expect(services.pushSender.messages).toEqual([]);
    expect(await countAlerts()).toBe(0);
  });

  it('FR-22 refuses an alert for an emergency that has ended (400) and sends nothing', async () => {
    const ended = await insertIncident(database, TEST_USER.userId, { ended_at: LATER });

    const response = await postAlerts(newAlert(), ended.id);

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: 'This emergency has already ended.',
    });
    expect(services.pushSender.messages).toEqual([]);
  });

  it('API-18 refuses an unknown incident (404)', async () => {
    const response = await postAlerts(newAlert(), randomUUID());

    expect(response.status).toBe(404);
    expect(errorOf(response).code).toBe('NOT_FOUND');
  });

  it("SED-2 refuses another user's incident (403), logs it once and sends nothing", async () => {
    const response = await postAlerts(newAlert(), incidentId, stranger);

    expect(response.status).toBe(403);
    expect(securityEvents.events).toEqual([
      {
        type: 'unauthorized_request',
        userId: strangerUserId,
        endpoint: `POST /api/v1/incidents/${incidentId}/alerts`,
      },
    ]);
    expect(services.pushSender.messages).toEqual([]);
    expect(await countAlerts()).toBe(0);
  });

  it.each([
    ['alertId', 'alert-1'],
    ['alertId', undefined],
    ['latitude', 90.5],
    ['longitude', undefined],
    ['accuracyMeters', -1],
    ['latitude', null],
    ['accuracyMeters', null],
  ])('API-18 refuses %s = %j (400) and sends nothing', async (field, value) => {
    const response = await postAlerts(withField(newAlert(), field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response)).toEqual({
      code: 'VALIDATION_FAILED',
      message: `The request has missing or invalid fields: body.${field}`,
    });
    expect(services.pushSender.messages).toEqual([]);
  });

  it('API-18 refuses an incident ID that is not a UUID (400)', async () => {
    const response = await postAlerts(newAlert(), 'incident-1');

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('The request has missing or invalid fields: params.id');
  });

  it('SEC-1 API-18 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .post(`/api/v1/incidents/${incidentId}/alerts`)
      .send(newAlert());

    expect(response.status).toBe(401);
    expect(services.pushSender.messages).toEqual([]);
  });
});

describe('API-19 PUT /emergency-alerts/{id}', () => {
  it('API-19 FR-23 stores the status of an SMS alert the phone sent (200)', async () => {
    const id = randomUUID();

    const response = await putSmsAlert(id, smsAlertTo(sara));

    expect(response.status).toBe(200);
    expect(response.body).toEqual({
      id,
      incidentId,
      trustedContactId: sara.id,
      ...SMS_ALERT,
      createdAt: expect.any(String) as string,
    });
  });

  it('FR-25 BR-13 keeps the latest status the phone syncs for the same SMS alert', async () => {
    const id = randomUUID();
    await putSmsAlert(id, smsAlertTo(sara));

    const response = await putSmsAlert(id, {
      ...smsAlertTo(sara),
      status: 'successful',
      attemptCount: 2,
      lastAttemptAt: '2026-12-03T10:00:40.000Z',
      failureReason: null,
    });

    expect(response.status).toBe(200);
    expect(await storedAlerts()).toEqual([
      expect.objectContaining({ id, status: 'successful', attemptCount: 2, failureReason: null }),
    ]);
  });

  it('FR-23 stores an SMS alert next to a failed push alert to the same contact', async () => {
    services.pushSender.refuse(SARA_PHONE);
    await postAlerts(newAlert());

    const response = await putSmsAlert(randomUUID(), smsAlertTo(sara));

    expect(response.status).toBe(200);
    const toSara = (await storedAlerts()).filter((alert) => alert.trustedContactId === sara.id);
    expect(toSara.map((alert) => alert.channel).sort()).toEqual(['push', 'sms']);
  });

  it('API-19 refuses an SMS alert whose incident is not synced yet (400) and stores nothing', async () => {
    const response = await putSmsAlert(randomUUID(), smsAlertTo(sara, randomUUID()));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      'Sync the incident of this alert first (PUT /incidents/{id}).',
    );
    expect(await countAlerts()).toBe(0);
  });

  it('API-19 refuses an SMS alert whose contact is not synced yet (400) and stores nothing', async () => {
    const response = await putSmsAlert(randomUUID(), {
      ...smsAlertTo(sara),
      trustedContactId: randomUUID(),
    });

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      'Sync the trusted contact of this alert first (PUT /contacts/{id}).',
    );
    expect(await countAlerts()).toBe(0);
  });

  it("SED-2 refuses an SMS alert for another user's incident (403) and logs it once", async () => {
    const response = await putSmsAlert(randomUUID(), smsAlertTo(sara, strangersIncidentId));

    expect(response.status).toBe(403);
    expect(securityEvents.events).toHaveLength(1);
    expect(await countAlerts()).toBe(0);
  });

  it("SED-2 refuses an SMS alert to another user's contact (403)", async () => {
    const response = await putSmsAlert(randomUUID(), smsAlertTo(strangersContact));

    expect(response.status).toBe(403);
    expect(await countAlerts()).toBe(0);
  });

  it("SED-2 refuses another user's alert ID (403) and changes nothing", async () => {
    const id = randomUUID();
    await putSmsAlert(id, smsAlertTo(strangersContact, strangersIncidentId), stranger);

    const response = await putSmsAlert(id, { ...smsAlertTo(sara), status: 'failed' });

    expect(response.status).toBe(403);
    const strangersAlerts = await listAlerts(strangersIncidentId, stranger);
    expect(strangersAlerts.body).toEqual([expect.objectContaining({ id, status: 'retrying' })]);
  });

  it('API-19 refuses the ID of a push alert (400) and leaves the push alert as it is', async () => {
    const pushed = statuses(await postAlerts(newAlert()));
    const saraPush = pushed.find((status) => status.trustedContactId === sara.id);

    const response = await putSmsAlert(saraPush?.emergencyAlertId ?? '', smsAlertTo(sara));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe('This alert ID is already used for another alert.');
    expect(alertOf(await storedAlerts(), sara)).toMatchObject({
      channel: 'push',
      status: 'successful',
    });
  });

  it('API-19 refuses an SMS alert ID already used for another contact (400)', async () => {
    const id = randomUUID();
    await putSmsAlert(id, smsAlertTo(sara));

    const response = await putSmsAlert(id, smsAlertTo(bilal));

    expect(response.status).toBe(400);
    expect(await storedAlerts()).toEqual([
      expect.objectContaining({ id, trustedContactId: sara.id }),
    ]);
  });

  it.each([
    ['incidentId', 'incident-1'],
    ['trustedContactId', undefined],
    ['channel', 'push'],
    ['status', 'delivered'],
    ['attemptCount', -1],
    ['attemptCount', 1.5],
    ['attemptCount', 2_147_483_648],
    ['lastAttemptAt', null],
    ['lastAttemptAt', 'yesterday'],
    ['failureReason', ''],
    ['failureReason', 'x'.repeat(501)],
  ])('API-19 refuses %s = %j (400) and stores nothing', async (field, value) => {
    const response = await putSmsAlert(randomUUID(), withField(smsAlertTo(sara), field, value));

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      `The request has missing or invalid fields: body.${field}`,
    );
    expect(await countAlerts()).toBe(0);
  });

  it.each([
    [
      'a time without an attempt',
      { status: 'pending', attemptCount: 0, failureReason: null },
      'lastAttemptAt',
    ],
    [
      'a result without an attempt',
      { status: 'successful', attemptCount: 0, lastAttemptAt: null, failureReason: null },
      'attemptCount',
    ],
    ['a failure reason on a delivered SMS', { status: 'successful' }, 'failureReason'],
    ['a failure reason on a pending SMS', { status: 'pending' }, 'failureReason'],
  ])('FR-27 refuses %s (400)', async (_description, change, field) => {
    const response = await putSmsAlert(randomUUID(), { ...smsAlertTo(sara), ...change });

    expect(response.status).toBe(400);
    expect(errorOf(response).message).toBe(
      `The request has missing or invalid fields: body.${field}`,
    );
  });

  it('FR-27 stores an SMS alert that is still waiting for its first attempt', async () => {
    const response = await putSmsAlert(randomUUID(), {
      ...smsAlertTo(sara),
      status: 'pending',
      attemptCount: 0,
      lastAttemptAt: null,
      failureReason: null,
    });

    expect(response.status).toBe(200);
  });

  it('SEC-1 API-19 refuses a request without a token (401)', async () => {
    const response = await request(app)
      .put(`/api/v1/emergency-alerts/${randomUUID()}`)
      .send(smsAlertTo(sara));

    expect(response.status).toBe(401);
  });
});

describe('API-20 GET /incidents/{id}/alerts', () => {
  it('API-20 FR-27 lists every alert of the incident, push and SMS, with status, attempts and reason (200)', async () => {
    services.pushSender.refuse(SARA_PHONE);
    await postAlerts(newAlert());
    const smsId = randomUUID();
    await putSmsAlert(smsId, smsAlertTo(sara));

    const response = await listAlerts();

    expect(response.status).toBe(200);
    const alerts = response.body as EmergencyAlert[];
    expect(alerts).toHaveLength(4);
    expect(alerts.at(-1)).toEqual({
      id: smsId,
      incidentId,
      trustedContactId: sara.id,
      ...SMS_ALERT,
      createdAt: expect.any(String) as string,
    });
    expect(alerts.slice(0, -1)).toEqual(
      Array.from(
        { length: 3 },
        () =>
          expect.objectContaining({
            incidentId,
            channel: 'push',
            attemptCount: 1,
            lastAttemptAt: expect.any(String) as string,
          }) as object,
      ),
    );
  });

  it('API-20 lists nothing for an incident without alerts (200 [])', async () => {
    const response = await listAlerts();

    expect(response.status).toBe(200);
    expect(response.body).toEqual([]);
  });

  it('API-20 refuses an unknown incident (404)', async () => {
    const response = await listAlerts(randomUUID());

    expect(response.status).toBe(404);
  });

  it("SED-2 refuses another user's incident (403) and logs it once", async () => {
    await postAlerts(newAlert());

    const response = await listAlerts(incidentId, stranger);

    expect(response.status).toBe(403);
    expect(securityEvents.events).toHaveLength(1);
  });

  it('SEC-1 API-20 refuses a request without a token (401)', async () => {
    const response = await request(app).get(`/api/v1/incidents/${incidentId}/alerts`);

    expect(response.status).toBe(401);
  });
});
