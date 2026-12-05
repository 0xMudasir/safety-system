import { z } from 'zod';
import type { TimePeriod } from '../../core/time-period.ts';
import { requireRow, type QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';

const countRow = z.object({ count: z.int() });

/** SQL for the failed_sync_requests table (API-31, DECISIONS D-020). */
export class FailedSyncRequestsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** failed_at is set by the database clock. */
  async insert(): Promise<void> {
    await this.database.execute(sql`INSERT INTO failed_sync_requests DEFAULT VALUES`);
  }

  /** How many sync requests failed in the period. */
  async count(period: TimePeriod): Promise<number> {
    const row = await this.database.one(
      sql`
        SELECT count(*)::integer AS count
          FROM failed_sync_requests
         WHERE (${period.from}::timestamptz IS NULL OR failed_at >= ${period.from})
           AND (${period.to}::timestamptz IS NULL OR failed_at <= ${period.to})
      `,
      countRow,
    );
    return requireRow(row, 'Counting the failed sync requests').count;
  }

  /** Deletes the failures older than `days` (SRS 4.4 deleteExpired); returns how many. */
  deleteExpired(days: number): Promise<number> {
    return this.database.execute(
      sql`DELETE FROM failed_sync_requests WHERE failed_at < now() - make_interval(days => ${days})`,
    );
  }
}
