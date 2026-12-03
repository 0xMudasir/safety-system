import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import type { IncidentShare } from './incidents.model.ts';

const shareRow = z.object({
  incident_id: z.string(),
  trusted_contact_id: z.string(),
  shared_at: z.date(),
});

function toShare(row: z.output<typeof shareRow>): IncidentShare {
  return {
    incidentId: row.incident_id,
    contactId: row.trusted_contact_id,
    sharedAt: row.shared_at,
  };
}

/** SQL for the incident_shares table (SRS 4.4 IncidentShare). */
export class IncidentSharesRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async find(incidentId: string, contactId: string): Promise<IncidentShare | undefined> {
    const row = await this.database.one(
      sql`
        SELECT * FROM incident_shares
        WHERE incident_id = ${incidentId} AND trusted_contact_id = ${contactId}
      `,
      shareRow,
    );
    return row && toShare(row);
  }

  /** Shares the incident, now. Sharing it again keeps the first time (BR-13). */
  async create(incidentId: string, contactId: string): Promise<void> {
    await this.database.execute(sql`
      INSERT INTO incident_shares (incident_id, trusted_contact_id)
      VALUES (${incidentId}, ${contactId})
      ON CONFLICT (incident_id, trusted_contact_id) DO NOTHING
    `);
  }

  async delete(incidentId: string, contactId: string): Promise<void> {
    await this.database.execute(sql`
      DELETE FROM incident_shares
      WHERE incident_id = ${incidentId} AND trusted_contact_id = ${contactId}
    `);
  }

  /** The shares of all the user's incidents, oldest first. */
  async listByUser(userId: string): Promise<IncidentShare[]> {
    const rows = await this.database.many(
      sql`
        SELECT incident_shares.* FROM incident_shares
        JOIN incidents ON incidents.id = incident_shares.incident_id
        WHERE incidents.user_id = ${userId}
        ORDER BY incident_shares.shared_at, incident_shares.trusted_contact_id
      `,
      shareRow,
    );
    return rows.map(toShare);
  }
}
