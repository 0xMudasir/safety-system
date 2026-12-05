import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../src/db/sql.ts';
import { LogRetentionJob } from '../../src/jobs/log-retention.job.ts';
import { buildTestServices } from '../support/build-test-services.ts';
import { insertAdminActivityLog, insertSecurityLog } from '../support/database/fixtures.ts';
import { useTestDatabase } from '../support/database/use-test-database.ts';
import { RecordingLogger } from '../support/recording-logger.ts';

const database = useTestDatabase();

const countRow = z.object({ count: z.int() });

async function remaining(): Promise<Record<string, number>> {
  const [securityLogs, adminActivityLogs, failedSyncRequests] = await Promise.all([
    database.one(sql`SELECT count(*)::integer AS count FROM security_logs`, countRow),
    database.one(sql`SELECT count(*)::integer AS count FROM admin_activity_logs`, countRow),
    database.one(sql`SELECT count(*)::integer AS count FROM failed_sync_requests`, countRow),
  ]);
  return {
    securityLogs: securityLogs?.count ?? -1,
    adminActivityLogs: adminActivityLogs?.count ?? -1,
    failedSyncRequests: failedSyncRequests?.count ?? -1,
  };
}

/** One entry of each kind 91 days old, and two 89 days old, so keeping the wrong ones shows. */
async function insertEntries(): Promise<void> {
  for (const age of ['91 days', '89 days', '89 days']) {
    await insertSecurityLog(database);
    await insertAdminActivityLog(database);
    await database.execute(sql`INSERT INTO failed_sync_requests DEFAULT VALUES`);
    await database.execute(sql`UPDATE security_logs SET occurred_at = now() - ${age}::interval
                                WHERE occurred_at > now() - interval '1 minute'`);
    await database.execute(sql`UPDATE admin_activity_logs SET performed_at = now() - ${age}::interval
                                WHERE performed_at > now() - interval '1 minute'`);
    await database.execute(sql`UPDATE failed_sync_requests SET failed_at = now() - ${age}::interval
                                WHERE failed_at > now() - interval '1 minute'`);
  }
}

function buildJob(logger: RecordingLogger): LogRetentionJob {
  const services = buildTestServices(database);
  return new LogRetentionJob({
    securityLogsService: services.securityLogsService,
    adminService: services.adminService,
    failedSyncRequestsService: services.failedSyncRequestsService,
    logger,
  });
}

describe('LogRetentionJob (SRS 4.4 Storage and Retention, SED-18)', () => {
  it('SED-18 runs once a day, at 03:00 UTC', () => {
    expect(buildJob(new RecordingLogger()).schedule).toBe('0 3 * * *');
  });

  it('SED-18 deletes the log entries older than 90 days and keeps the rest', async () => {
    await insertEntries();
    const logger = new RecordingLogger();

    await buildJob(logger).run();

    expect(await remaining()).toEqual({
      securityLogs: 2,
      adminActivityLogs: 2,
      failedSyncRequests: 2,
    });
    expect(logger.entries).toEqual([
      {
        level: 'info',
        message: 'Expired log entries deleted',
        context: { securityLogs: 1, adminActivityLogs: 1, failedSyncRequests: 1 },
      },
    ]);
  });
});
