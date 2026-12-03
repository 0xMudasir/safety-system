import { z } from 'zod';
import type { QueryRunner } from '../../../src/db/query-runner.ts';
import { sql } from '../../../src/db/sql.ts';

const securityLogRow = z.object({
  event_type: z.string(),
  user_id: z.string().nullable(),
  endpoint: z.string(),
  occurred_at: z.date(),
});
export type SecurityLogRow = z.output<typeof securityLogRow>;

/** Every security_logs row, oldest first. */
export function readSecurityLogs(database: QueryRunner): Promise<SecurityLogRow[]> {
  return database.many(
    sql`SELECT event_type, user_id, endpoint, occurred_at FROM security_logs ORDER BY occurred_at`,
    securityLogRow,
  );
}
