import { randomUUID } from 'node:crypto';
import { beforeEach, describe, expect, it } from 'vitest';
import { PushFailureReason } from '../../../src/modules/emergency-alerts/emergency-alerts.model.ts';
import { EmergencyAlertsRepository } from '../../../src/modules/emergency-alerts/emergency-alerts.repository.ts';
import {
  insertActiveTrustedContact,
  insertIncident,
  insertUser,
} from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const repository = new EmergencyAlertsRepository(database);

let incidentId: string;
let contactId: string;

beforeEach(async () => {
  const owner = await insertUser(database);
  incidentId = (await insertIncident(database, owner.id)).id;
  contactId = (await insertActiveTrustedContact(database, owner.id)).id;
});

async function storedPushAlert(): Promise<unknown> {
  const [alert] = await repository.listPushAlerts(incidentId, [contactId]);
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
});
