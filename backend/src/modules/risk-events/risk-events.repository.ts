import { z } from 'zod';
import { requireRow, type QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import {
  RiskEventOutcome,
  RiskEventReason,
  type RiskEvent,
  type RiskEventInput,
} from './risk-events.model.ts';

const riskEventRow = z.object({
  id: z.string(),
  journey_id: z.string().nullable(),
  incident_id: z.string().nullable(),
  reason: z.enum(RiskEventReason),
  occurred_at: z.date(),
  outcome: z.enum(RiskEventOutcome),
  responded_at: z.date().nullable(),
});

const ownerRow = z.object({ user_id: z.string() });

function toRiskEvent(row: z.output<typeof riskEventRow>): RiskEvent {
  return {
    id: row.id,
    journeyId: row.journey_id,
    incidentId: row.incident_id,
    reason: row.reason,
    occurredAt: row.occurred_at,
    outcome: row.outcome,
    respondedAt: row.responded_at,
  };
}

/** SQL for the risk_events table (SRS 4.4 RiskEvent). */
export class RiskEventsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async findOwnerId(id: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`SELECT user_id FROM risk_events WHERE id = ${id}`,
      ownerRow,
    );
    return row?.user_id;
  }

  /**
   * Creates the risk event, or overwrites it with the latest outcome (BR-13). The
   * overwrite applies only to the user's own row, so another account's event never changes.
   */
  async save(userId: string, id: string, riskEvent: RiskEventInput): Promise<RiskEvent> {
    const row = await this.database.one(
      sql`
        INSERT INTO risk_events (
          id, user_id, journey_id, incident_id, reason, occurred_at, outcome, responded_at
        ) VALUES (
          ${id}, ${userId}, ${riskEvent.journeyId}, ${riskEvent.incidentId}, ${riskEvent.reason},
          ${riskEvent.occurredAt}, ${riskEvent.outcome}, ${riskEvent.respondedAt}
        )
        ON CONFLICT (id) DO UPDATE SET
          journey_id = EXCLUDED.journey_id,
          incident_id = EXCLUDED.incident_id,
          reason = EXCLUDED.reason,
          occurred_at = EXCLUDED.occurred_at,
          outcome = EXCLUDED.outcome,
          responded_at = EXCLUDED.responded_at
        WHERE risk_events.user_id = EXCLUDED.user_id
        RETURNING *
      `,
      riskEventRow,
    );
    return toRiskEvent(requireRow(row, 'Saving the risk event'));
  }
}
