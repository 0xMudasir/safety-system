import { z } from 'zod';
import type { TimePeriod } from '../../core/time-period.ts';
import { requireRow, type QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import {
  VoiceSessionOutcome,
  type VoiceSession,
  type VoiceSessionInput,
  type VoiceSessionTotals,
} from './voice.model.ts';

const sessionRow = z.object({
  id: z.string(),
  incident_id: z.string(),
  started_by: z.string(),
  started_at: z.date(),
  ended_at: z.date().nullable(),
  outcome: z.enum(VoiceSessionOutcome),
});

const starterRow = z.object({ started_by: z.string() });

const totalsRow = z.object({ connected: z.int(), failed: z.int() });

function toVoiceSession(row: z.output<typeof sessionRow>): VoiceSession {
  return {
    id: row.id,
    incidentId: row.incident_id,
    startedBy: row.started_by,
    startedAt: row.started_at,
    endedAt: row.ended_at,
    outcome: row.outcome,
  };
}

/** SQL for the voice_sessions table (SRS 4.4 VoiceSession). It never holds audio (PRV-2). */
export class VoiceSessionsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** The user who started the session, or undefined if the server doesn't have it. */
  async findStarterId(id: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`SELECT started_by FROM voice_sessions WHERE id = ${id}`,
      starterRow,
    );
    return row?.started_by;
  }

  /**
   * Stores the session or its new times and outcome; the latest sync wins (BR-13). An
   * existing ID changes only when it is the same user's session of the same incident;
   * undefined when it isn't.
   */
  async save(
    startedBy: string,
    id: string,
    session: VoiceSessionInput,
  ): Promise<VoiceSession | undefined> {
    const row = await this.database.one(
      sql`
        INSERT INTO voice_sessions (id, incident_id, started_by, started_at, ended_at, outcome)
        VALUES (
          ${id}, ${session.incidentId}, ${startedBy}, ${session.startedAt}, ${session.endedAt},
          ${session.outcome}
        )
        ON CONFLICT (id) DO UPDATE SET
          started_at = EXCLUDED.started_at,
          ended_at = EXCLUDED.ended_at,
          outcome = EXCLUDED.outcome
        WHERE voice_sessions.started_by = EXCLUDED.started_by
          AND voice_sessions.incident_id = EXCLUDED.incident_id
        RETURNING *
      `,
      sessionRow,
    );
    return row && toVoiceSession(row);
  }

  /** API-31: the outcomes of the sessions started in the period. */
  async countOutcomes(period: TimePeriod): Promise<VoiceSessionTotals> {
    const row = await this.database.one(
      sql`
        SELECT count(*) FILTER (WHERE outcome = ${VoiceSessionOutcome.CONNECTED})::integer AS connected,
               count(*) FILTER (WHERE outcome = ${VoiceSessionOutcome.FAILED})::integer AS failed
          FROM voice_sessions
         WHERE (${period.from}::timestamptz IS NULL OR started_at >= ${period.from})
           AND (${period.to}::timestamptz IS NULL OR started_at <= ${period.to})
      `,
      totalsRow,
    );
    return requireRow(row, 'Counting the voice sessions');
  }
}
