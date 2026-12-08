import { randomUUID } from 'node:crypto';
import { beforeEach, describe, expect, it } from 'vitest';
import {
  AlertStatus,
  PushFailureReason,
} from '../../../src/modules/emergency-alerts/emergency-alerts.model.ts';
import { EmergencyAlertsRepository } from '../../../src/modules/emergency-alerts/emergency-alerts.repository.ts';
import {
  insertActiveTrustedContact,
  insertIncident,
  insertUser,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';
import { sql } from '../../../src/db/sql.ts';

const database = useTestDatabase();
const repository = new EmergencyAlertsRepository(database);

let incidentId: string;
let contactId: string;

beforeEach(async () => {
  const owner = await insertUser(database);
  incidentId = (await insertIncident(database, owner.id)).id;
  contactId = (await insertActiveTrustedContact(database, owner.id)).id;
});

/** An SMS alert from the phone to the contact (API-19), with [status]. */
async function smsSent(status: AlertStatus): Promise<string> {
  const id = randomUUID();
  await repository.saveSms(id, {
    incidentId,
    trustedContactId: contactId,
    status,
    attemptCount: 1,
    lastAttemptAt: new Date('2026-12-03T10:00:10.000Z'),
    failureReason: status === AlertStatus.SUCCESSFUL ? null : 'sms_not_sent',
  });
  return id;
}

async function storedPushAlert(): Promise<unknown> {
  const [alert] = await repository.listContactAlerts(incidentId, [contactId]);
  return alert;
}

describe('EmergencyAlertsRepository push attempts (API-18, FR-25, FR-27)', () => {
  it('FR-27 keeps the result of the newest attempt when an older attempt finishes last', async () => {
    const olderRequest = randomUUID();
    const newerRequest = randomUUID();
    const olderAttempt = await repository.startPushAttempt(incidentId, contactId, olderRequest);
    const newerAttempt = await repository.startPushAttempt(incidentId, contactId, newerRequest);
    expect(newerAttempt).toBe(olderAttempt);

    await repository.finishPushAttempt(newerAttempt ?? '', newerRequest, null);
    await repository.finishPushAttempt(
      olderAttempt ?? '',
      olderRequest,
      PushFailureReason.PUSH_REFUSED,
    );

    expect(await storedPushAlert()).toMatchObject({
      status: 'successful',
      attemptCount: 2,
      failureReason: null,
    });
  });

  it('API-18 FR-25 starts no attempt for the same request or after a delivered alert', async () => {
    const request = randomUUID();
    const attempt = await repository.startPushAttempt(incidentId, contactId, request);
    await repository.finishPushAttempt(attempt ?? '', request, null);

    await expect(repository.startPushAttempt(incidentId, contactId, request)).resolves.toBe(
      undefined,
    );
    await expect(
      repository.startPushAttempt(incidentId, contactId, randomUUID()),
    ).resolves.toBeUndefined();
    expect(await storedPushAlert()).toMatchObject({ status: 'successful', attemptCount: 1 });
  });

  it('FR-25 starts no push to a contact an SMS from the phone already reached', async () => {
    const sms = await smsSent(AlertStatus.SUCCESSFUL);

    await expect(
      repository.startPushAttempt(incidentId, contactId, randomUUID()),
    ).resolves.toBeUndefined();
    expect(await repository.listContactAlerts(incidentId, [contactId])).toEqual([
      expect.objectContaining({ id: sms, channel: 'sms', status: 'successful' }),
    ]);
  });

  it('FR-25 still pushes to a contact whose SMS failed, and lists the push alert', async () => {
    await smsSent(AlertStatus.FAILED);

    const attempt = await repository.startPushAttempt(incidentId, contactId, randomUUID());

    expect(attempt).toBeDefined();
    expect(await storedPushAlert()).toMatchObject({ id: attempt, channel: 'push' });
  });

  it('FR-27 lists the alert that reached the contact: an SMS after a failed push, a push before an SMS', async () => {
    const request = randomUUID();
    const push = await repository.startPushAttempt(incidentId, contactId, request);
    await repository.finishPushAttempt(push ?? '', request, PushFailureReason.NO_DEVICE_TOKEN);
    const sms = await smsSent(AlertStatus.SUCCESSFUL);
    expect(await storedPushAlert()).toMatchObject({ id: sms, channel: 'sms' });

    await database.execute(
      sql`UPDATE emergency_alerts SET status = 'successful' WHERE id = ${push ?? ''}`,
    );

    expect(await storedPushAlert()).toMatchObject({ id: push, channel: 'push' });
  });
});
