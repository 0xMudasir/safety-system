import { z } from 'zod';
import { requireRow, type QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import { JourneyStatus, type Journey, type JourneySummary } from './journeys.model.ts';

const journeyRow = z.object({
  id: z.string(),
  destination_name: z.string(),
  destination_latitude: z.number(),
  destination_longitude: z.number(),
  started_at: z.date(),
  ended_at: z.date().nullable(),
  status: z.enum(JourneyStatus),
});

const ownerRow = z.object({ user_id: z.string() });

function toJourney(row: z.output<typeof journeyRow>): Journey {
  return {
    id: row.id,
    destinationName: row.destination_name,
    destinationLatitude: row.destination_latitude,
    destinationLongitude: row.destination_longitude,
    startedAt: row.started_at,
    endedAt: row.ended_at,
    status: row.status,
  };
}

/** SQL for the journeys table (SRS 4.4 Journey; the summary only). */
export class JourneysRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  async findOwnerId(id: string): Promise<string | undefined> {
    const row = await this.database.one(
      sql`SELECT user_id FROM journeys WHERE id = ${id}`,
      ownerRow,
    );
    return row?.user_id;
  }

  /**
   * Creates the journey, or overwrites it with the latest summary (BR-13). The overwrite
   * applies only to the user's own row, so another account's journey never changes.
   */
  async save(userId: string, id: string, journey: JourneySummary): Promise<Journey> {
    const row = await this.database.one(
      sql`
        INSERT INTO journeys (
          id, user_id, destination_name, destination_latitude, destination_longitude,
          started_at, ended_at, status
        ) VALUES (
          ${id}, ${userId}, ${journey.destinationName}, ${journey.destinationLatitude},
          ${journey.destinationLongitude}, ${journey.startedAt}, ${journey.endedAt},
          ${journey.status}
        )
        ON CONFLICT (id) DO UPDATE SET
          destination_name = EXCLUDED.destination_name,
          destination_latitude = EXCLUDED.destination_latitude,
          destination_longitude = EXCLUDED.destination_longitude,
          started_at = EXCLUDED.started_at,
          ended_at = EXCLUDED.ended_at,
          status = EXCLUDED.status
        WHERE journeys.user_id = EXCLUDED.user_id
        RETURNING *
      `,
      journeyRow,
    );
    return toJourney(requireRow(row, 'Saving the journey'));
  }
}
