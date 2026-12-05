import { z } from 'zod';
import { ADMIN_PAGE_SIZE, LOG_RETENTION_DAYS } from '../../config/constants.ts';
import type { LogPageQuery } from '../../core/time-period.ts';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import { AdminAction, type AdminActivityEntry } from './admin.model.ts';

const entryRow = z.object({
  id: z.string(),
  admin_id: z.string(),
  action: z.enum(AdminAction),
  target_user_id: z.string().nullable(),
  performed_at: z.date(),
});

/** SQL for the admin_activity_logs table (SRS 4.4 AdminActivityLog, SED-9). */
export class AdminActivityLogsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** performed_at is set by the database clock. */
  async insert(adminId: string, action: AdminAction, targetUserId: string | null): Promise<void> {
    await this.database.execute(sql`
      INSERT INTO admin_activity_logs (admin_id, action, target_user_id)
      VALUES (${adminId}, ${action}, ${targetUserId})
    `);
  }

  /** API-33: one page of the entries of the last 90 days within the period, newest first. */
  async list(query: LogPageQuery): Promise<AdminActivityEntry[]> {
    const rows = await this.database.many(
      sql`
        SELECT id, admin_id, action, target_user_id, performed_at
          FROM admin_activity_logs
         WHERE performed_at >= now() - make_interval(days => ${LOG_RETENTION_DAYS})
           AND (${query.period.from}::timestamptz IS NULL OR performed_at >= ${query.period.from})
           AND (${query.period.to}::timestamptz IS NULL OR performed_at <= ${query.period.to})
         ORDER BY performed_at DESC, id
         LIMIT ${ADMIN_PAGE_SIZE} OFFSET ${(query.page - 1) * ADMIN_PAGE_SIZE}
      `,
      entryRow,
    );
    return rows.map((row) => ({
      id: row.id,
      adminId: row.admin_id,
      action: row.action,
      targetUserId: row.target_user_id,
      performedAt: row.performed_at,
    }));
  }

  /** Deletes the entries older than `days` (SRS 4.4 deleteExpired); returns how many. */
  deleteExpired(days: number): Promise<number> {
    return this.database.execute(
      sql`DELETE FROM admin_activity_logs WHERE performed_at < now() - make_interval(days => ${days})`,
    );
  }
}
