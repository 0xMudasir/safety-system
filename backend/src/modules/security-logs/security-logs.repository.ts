import type { SecurityEvent } from '../../core/auth/security-event.ts';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';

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
}
