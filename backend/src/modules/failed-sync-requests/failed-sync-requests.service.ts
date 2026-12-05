import type { FailedSyncRecorder } from '../../core/http/failed-sync-counter.ts';
import type { TimePeriod } from '../../core/time-period.ts';
import type { FailedSyncRequestsRepository } from './failed-sync-requests.repository.ts';

/**
 * The sync requests that failed (API-31, DECISIONS B-4 option a): PUTs from the app that
 * the backend answered with a 4xx or 5xx status. Only their time is kept.
 */
export class FailedSyncRequestsService implements FailedSyncRecorder {
  private readonly repository: FailedSyncRequestsRepository;

  constructor(repository: FailedSyncRequestsRepository) {
    this.repository = repository;
  }

  recordFailure(): Promise<void> {
    return this.repository.insert();
  }

  /** API-31: the total for the admin statistics. */
  count(period: TimePeriod): Promise<number> {
    return this.repository.count(period);
  }

  /** The daily retention job: deletes failures older than `days`, like the logs (D-020). */
  deleteExpired(days: number): Promise<number> {
    return this.repository.deleteExpired(days);
  }
}
