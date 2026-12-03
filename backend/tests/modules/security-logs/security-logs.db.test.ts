import { describe, expect, it } from 'vitest';
import { SECURITY_LOG_ENDPOINT_MAX_LENGTH } from '../../../src/config/constants.ts';
import { SecurityLogsRepository } from '../../../src/modules/security-logs/security-logs.repository.ts';
import { SecurityLogsService } from '../../../src/modules/security-logs/security-logs.service.ts';
import { readSecurityLogs } from '../../support/database/security-log-rows.ts';
import { useTestDatabase } from '../../support/database/use-test-database.ts';

const database = useTestDatabase();
const service = new SecurityLogsService(new SecurityLogsRepository(database));

describe('SecurityLogsService (SEC-8, SRS 4.4 SecurityLog)', () => {
  it('SEC-8 stores an unauthorized request with the user, endpoint and time', async () => {
    const before = new Date();

    await service.record({
      type: 'unauthorized_request',
      userId: 'firebase-uid-user',
      endpoint: 'GET /api/v1/admin/users',
    });

    const rows = await readSecurityLogs(database);
    expect(rows).toHaveLength(1);
    expect(rows[0]).toMatchObject({
      event_type: 'unauthorized_request',
      user_id: 'firebase-uid-user',
      endpoint: 'GET /api/v1/admin/users',
    });
    expect(rows[0]?.occurred_at.getTime()).toBeGreaterThanOrEqual(before.getTime() - 1000);
  });

  it('SED-1 stores an invalid token without a user, since none was verified', async () => {
    await service.record({ type: 'invalid_token', userId: undefined, endpoint: 'GET /api/v1/me' });

    const rows = await readSecurityLogs(database);
    expect(rows).toHaveLength(1);
    expect(rows[0]?.user_id).toBeNull();
  });

  it('SEC-8 cuts a very long endpoint to the limit', async () => {
    const longPath = `GET /api/v1/contacts/${'x'.repeat(5_000)}`;

    await service.record({ type: 'invalid_token', userId: undefined, endpoint: longPath });

    const rows = await readSecurityLogs(database);
    expect(rows[0]?.endpoint).toBe(longPath.slice(0, SECURITY_LOG_ENDPOINT_MAX_LENGTH));
  });
});
