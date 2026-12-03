import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';

const ownerRow = z.object({ user_id: z.string() });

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
}
