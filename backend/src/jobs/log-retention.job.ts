import { JobSchedule, LOG_RETENTION_DAYS } from '../config/constants.ts';
import type { Logger } from '../core/logging/logger.ts';
import type { AdminService } from '../modules/admin/admin.service.ts';
import type { FailedSyncRequestsService } from '../modules/failed-sync-requests/failed-sync-requests.service.ts';
import type { SecurityLogsService } from '../modules/security-logs/security-logs.service.ts';
import type { Job } from './job.ts';

export interface LogRetentionJobDependencies {
  readonly securityLogsService: Pick<SecurityLogsService, 'deleteExpired'>;
  readonly adminService: Pick<AdminService, 'deleteExpiredActivityLogs'>;
  readonly failedSyncRequestsService: Pick<FailedSyncRequestsService, 'deleteExpired'>;
  readonly logger: Logger;
}

/**
 * Once a day, deletes the security log, admin activity log and failed sync request entries
 * older than 90 days (SRS 4.4 Storage and Retention, SED-18, DECISIONS D-020).
 */
export class LogRetentionJob implements Job {
  readonly name = 'log-retention';
  readonly schedule = JobSchedule.LOG_RETENTION;
  private readonly dependencies: LogRetentionJobDependencies;

  constructor(dependencies: LogRetentionJobDependencies) {
    this.dependencies = dependencies;
  }

  async run(): Promise<void> {
    const { securityLogsService, adminService, failedSyncRequestsService, logger } =
      this.dependencies;
    const [securityLogs, adminActivityLogs, failedSyncRequests] = await Promise.all([
      securityLogsService.deleteExpired(LOG_RETENTION_DAYS),
      adminService.deleteExpiredActivityLogs(LOG_RETENTION_DAYS),
      failedSyncRequestsService.deleteExpired(LOG_RETENTION_DAYS),
    ]);
    logger.info('Expired log entries deleted', {
      securityLogs,
      adminActivityLogs,
      failedSyncRequests,
    });
  }
}
