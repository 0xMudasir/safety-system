import { z } from 'zod';
import { ADMIN_PAGE_SIZE, LOG_RETENTION_DAYS } from '../../config/constants.ts';
import { SecurityEventType, type SecurityEvent } from '../../core/auth/security-event.ts';
import type { LogPageQuery } from '../../core/time-period.ts';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import type { SecurityLogEntry } from './security-logs.model.ts';

const entryRow = z.object({
  id: z.string(),
  event_type: z.enum(SecurityEventType),
  user_id: z.string().nullable(),
  endpoint: z.string(),
  occurred_at: z.date(),
});

/** SQL for the security_logs table (SRS 4.4 SecurityLog). */
export class SecurityLogsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** occurred_at is set by the database clock. */
  async insert(event: SecurityEvent): Promise<void> {
    await this.database.execute(sql`
      INSERT INTO security_logs (event_type, user_id, endpoint)
      VALUES (${event.type}, ${event.userId ?? null}, ${event.endpoint})
    `);
  }

  /**
   * API-32: one page of the entries of the last 90 days within the period, newest first.
   * Older entries are never shown, even before the daily cleanup deletes them.
   */
  async list(query: LogPageQuery): Promise<SecurityLogEntry[]> {
    const rows = await this.database.many(
      sql`
        SELECT id, event_type, user_id, endpoint, occurred_at
          FROM security_logs
         WHERE occurred_at >= now() - make_interval(days => ${LOG_RETENTION_DAYS})
           AND (${query.period.from}::timestamptz IS NULL OR occurred_at >= ${query.period.from})
           AND (${query.period.to}::timestamptz IS NULL OR occurred_at <= ${query.period.to})
         ORDER BY occurred_at DESC, id
         LIMIT ${ADMIN_PAGE_SIZE} OFFSET ${(query.page - 1) * ADMIN_PAGE_SIZE}
      `,
      entryRow,
    );
    return rows.map((row) => ({
      id: row.id,
      eventType: row.event_type,
      userId: row.user_id,
      endpoint: row.endpoint,
      occurredAt: row.occurred_at,
    }));
  }

  /** Deletes the entries older than `days` (SRS 4.4 deleteExpired); returns how many. */
  deleteExpired(days: number): Promise<number> {
    return this.database.execute(
      sql`DELETE FROM security_logs WHERE occurred_at < now() - make_interval(days => ${days})`,
    );
  }
}
