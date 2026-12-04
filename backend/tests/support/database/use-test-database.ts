import { afterAll, beforeEach, inject } from 'vitest';
import { createDatabase, type Database } from '../../../src/db/database.ts';
import { sql } from '../../../src/db/sql.ts';
import { RecordingLogger } from '../recording-logger.ts';

/** SQLSTATE codes PostgreSQL returns for broken constraints and lock timeouts. */
export const PostgresErrorCode = {
  NOT_NULL_VIOLATION: '23502',
  FOREIGN_KEY_VIOLATION: '23503',
  UNIQUE_VIOLATION: '23505',
  CHECK_VIOLATION: '23514',
  LOCK_NOT_AVAILABLE: '55P03',
} as const;

/**
 * Connects a test file to the migrated test database and empties every table before
 * each test. The seeded system_defaults rows are kept; tests that change them roll back.
 */
export function useTestDatabase(): Database {
  const database = createDatabase(inject('testDatabaseUrl'), new RecordingLogger());

  beforeEach(async () => {
    // Every user-owned table empties through ON DELETE CASCADE from users.
    await database.execute(
      sql`TRUNCATE users, security_logs, admin_activity_logs, failed_sync_requests CASCADE`,
    );
  });

  afterAll(async () => {
    await database.close();
  });

  return database;
}

class RollbackRequested extends Error {}

/** Runs `work` in a transaction that is always rolled back, leaving the data unchanged. */
export async function inRolledBackTransaction(
  database: Database,
  work: Parameters<Database['transaction']>[0],
): Promise<void> {
  try {
    await database.transaction(async (transaction) => {
      await work(transaction);
      throw new RollbackRequested();
    });
  } catch (error) {
    if (!(error instanceof RollbackRequested)) {
      throw error;
    }
  }
}
