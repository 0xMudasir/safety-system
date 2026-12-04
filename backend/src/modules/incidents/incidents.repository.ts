import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import {
  IncidentTrigger,
  type Incident,
  type IncidentInput,
  type StoredIncident,
} from './incidents.model.ts';

const incidentRow = z.object({
  id: z.string(),
  trigger: z.enum(IncidentTrigger),
  started_at: z.date(),
  ended_at: z.date().nullable(),
});

const storedIncidentRow = incidentRow.extend({ user_id: z.string() });

const ownerRow = z.object({ user_id: z.string() });

function toIncident(row: z.output<typeof incidentRow>): Incident {
  return {
    id: row.id,
    trigger: row.trigger,
    startedAt: row.started_at,
    endedAt: row.ended_at,
  };
}

function toStoredIncident(row: z.output<typeof storedIncidentRow>): StoredIncident {
  return { ...toIncident(row), ownerUserId: row.user_id };
}

/** SQL for the incidents table (SRS 4.4 Incident). */
export class IncidentsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async findOwnerId(id: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`SELECT user_id FROM incidents WHERE id = ${id}`,
      ownerRow,
    );
    return row?.user_id;
  }

  /** The incident with its owner, or undefined if the server doesn't have it. */
  async findById(id: string): Promise<StoredIncident | undefined> {
    const row = await this.database.one(
      sql`SELECT * FROM incidents WHERE id = ${id}`,
      storedIncidentRow,
    );
    return row && toStoredIncident(row);
  }

  /** The user's own incident, or undefined. */
  async findOwn(userId: string, id: string): Promise<Incident | undefined> {
    const row = await this.database.one(
      sql`SELECT * FROM incidents WHERE id = ${id} AND user_id = ${userId}`,
      incidentRow,
    );
    return row && toIncident(row);
  }

  /**
   * Creates the incident without an end. The trigger and start never change, so a resend
   * leaves the stored incident as it is (BR-13).
   */
  async create(userId: string, id: string, incident: IncidentInput): Promise<void> {
    await this.database.execute(sql`
      INSERT INTO incidents (id, user_id, trigger, started_at)
      VALUES (${id}, ${userId}, ${incident.trigger}, ${incident.startedAt})
      ON CONFLICT (id) DO NOTHING
    `);
  }

  /**
   * Records the end of the user's incident once (CLAUDE.md §4 item 4). True only for the
   * call that set it, so exactly one request goes on to tell the contacts, even when two
   * arrive at the same time.
   */
  async end(userId: string, id: string, endedAt: Date): Promise<boolean> {
    const changed = await this.database.execute(sql`
      UPDATE incidents SET ended_at = ${endedAt}
      WHERE id = ${id} AND user_id = ${userId} AND ended_at IS NULL
    `);
    return changed === 1;
  }

  /** The user's incidents, newest first. */
  async listByUser(userId: string): Promise<Incident[]> {
    const rows = await this.database.many(
      sql`SELECT * FROM incidents WHERE user_id = ${userId} ORDER BY started_at DESC, id`,
      incidentRow,
    );
    return rows.map(toIncident);
  }

  /** Incidents shared through any of these trusted-contact links, newest first, each once. */
  async listSharedThrough(linkIds: readonly string[]): Promise<StoredIncident[]> {
    const rows = await this.database.many(
      sql`
        SELECT DISTINCT incidents.* FROM incidents
        JOIN incident_shares ON incident_shares.incident_id = incidents.id
        WHERE incident_shares.trusted_contact_id = ANY(${linkIds}::uuid[])
        ORDER BY incidents.started_at DESC, incidents.id
      `,
      storedIncidentRow,
    );
    return rows.map(toStoredIncident);
  }

  /** The incidents of these users that haven't ended, newest first. */
  async listActiveByUsers(userIds: readonly string[]): Promise<StoredIncident[]> {
    const rows = await this.database.many(
      sql`
        SELECT * FROM incidents
        WHERE user_id = ANY(${userIds}::text[]) AND ended_at IS NULL
        ORDER BY started_at DESC, id
      `,
      storedIncidentRow,
    );
    return rows.map(toStoredIncident);
  }
}
