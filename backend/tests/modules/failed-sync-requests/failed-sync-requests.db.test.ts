import { describe, expect, it } from 'vitest';
import { sql } from '../../../src/db/sql.ts';
import { FailedSyncRequestsRepository } from '../../../src/modules/failed-sync-requests/failed-sync-requests.repository.ts';
import { FailedSyncRequestsService } from '../../../src/modules/failed-sync-requests/failed-sync-requests.service.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const service = new FailedSyncRequestsService(new FailedSyncRequestsRepository(database));

const ALL_TIME = { from: null, to: null };

async function recordFailureAt(failedAt: string): Promise<void> {
  await database.execute(sql`INSERT INTO failed_sync_requests (failed_at) VALUES (${failedAt})`);
}

describe('FailedSyncRequestsService (API-31, DECISIONS B-4)', () => {
  it('API-31 counts each recorded failure', async () => {
    await service.recordFailure();
    await service.recordFailure();

    expect(await service.count(ALL_TIME)).toBe(2);
  });

  it('API-31 counts none before any failure', async () => {
    expect(await service.count(ALL_TIME)).toBe(0);
  });

  it('API-31 counts only the failures in the period, both ends included', async () => {
    await recordFailureAt('2026-11-01T00:00:00Z');
    await recordFailureAt('2026-11-10T00:00:00Z');
    await recordFailureAt('2026-11-20T00:00:00Z');

    const from = new Date('2026-11-01T00:00:00Z');
    const to = new Date('2026-11-10T00:00:00Z');

    expect(await service.count({ from, to })).toBe(2);
    expect(await service.count({ from: to, to: null })).toBe(2);
    expect(await service.count({ from: null, to: from })).toBe(1);
  });
});
