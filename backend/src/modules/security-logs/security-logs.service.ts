import { SECURITY_LOG_ENDPOINT_MAX_LENGTH } from '../../config/constants.ts';
import type { SecurityEvent, SecurityEventRecorder } from '../../core/auth/security-event.ts';
import type { LogPageQuery } from '../../core/time-period.ts';
import type { SecurityLogEntry } from './security-logs.model.ts';
import type { SecurityLogsRepository } from './security-logs.repository.ts';

/**
 * The security log (SEC-8, SED-1 to SED-3): failed sign-ins and refused requests, kept
 * 90 days and readable only by admins.
 */
export class SecurityLogsService implements SecurityEventRecorder {
  private readonly repository: SecurityLogsRepository;

  constructor(repository: SecurityLogsRepository) {
    this.repository = repository;
  }

  /** Stores one entry. An endpoint longer than the limit is cut, since any path can be sent. */
  async record(event: SecurityEvent): Promise<void> {
    await this.repository.insert({
      ...event,
      endpoint: event.endpoint.slice(0, SECURITY_LOG_ENDPOINT_MAX_LENGTH),
    });
  }

  /** API-32: one page of the last 90 days of entries, newest first. */
  list(query: LogPageQuery): Promise<SecurityLogEntry[]> {
    return this.repository.list(query);
  }

  /** The daily retention job: deletes entries older than `days` (SRS 4.4, SED-18). */
  deleteExpired(days: number): Promise<number> {
    return this.repository.deleteExpired(days);
  }
}
