import { randomUUID } from 'node:crypto';
import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import {
  RiskEventOutcome,
  RiskEventReason,
  type RiskEventInput,
} from '../../../src/modules/risk-events/risk-events.model.ts';
import { RiskEventsRepository } from '../../../src/modules/risk-events/risk-events.repository.ts';
import { insertUser, LATER, STARTED_AT } from '../../support/database/fixtures.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const repository = new RiskEventsRepository(database);

const PENDING_RISK: RiskEventInput = {
  journeyId: null,
  incidentId: null,
  reason: RiskEventReason.RISK_THRESHOLD,
  occurredAt: STARTED_AT,
  outcome: RiskEventOutcome.PENDING,
  respondedAt: null,
};

describe('RiskEventsRepository.save (BR-13, SED-2)', () => {
  it("SED-2 never overwrites another user's risk event, even if the service check is bypassed", async () => {
    const owner = await insertUser(database);
    const stranger = await insertUser(database);
    const id = randomUUID();
    await repository.save(owner.id, id, PENDING_RISK);

    const overwrite = repository.save(stranger.id, id, {
      ...PENDING_RISK,
      outcome: RiskEventOutcome.SAFE,
      respondedAt: LATER,
    });

    await expect(overwrite).rejects.toThrow('Saving the risk event returned no row');
    const stored = await database.one(
      sql`SELECT user_id, outcome FROM risk_events WHERE id = ${id}`,
      z.object({ user_id: z.string(), outcome: z.string() }),
    );
    expect(stored).toEqual({ user_id: owner.id, outcome: 'pending' });
  });
});
