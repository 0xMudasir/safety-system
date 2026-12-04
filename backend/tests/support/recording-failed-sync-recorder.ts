import type { FailedSyncRecorder } from '../../src/core/http/failed-sync-counter.ts';

/** Counts the failed sync requests in memory. */
export class RecordingFailedSyncRecorder implements FailedSyncRecorder {
  failures = 0;

  recordFailure(): Promise<void> {
    this.failures += 1;
    return Promise.resolve();
  }
}
