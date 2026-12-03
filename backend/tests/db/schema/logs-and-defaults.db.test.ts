import { describe, expect, it } from 'vitest';
import { z } from 'zod';
import { sql } from '../../../src/db/sql.ts';
import { insertAdminActivityLog, insertSecurityLog } from '../../support/database/fixtures.ts';
import {
  inRolledBackTransaction,
  PostgresErrorCode,
  useTestDatabase,
} from '../../support/database/use-test-database.ts';

const defaultRow = z.object({ key: z.string(), value: z.string(), updated_by: z.null() });

describe('security_logs, admin_activity_logs and system_defaults tables', () => {
  const database = useTestDatabase();

  function setDefault(key: string, value: string): Promise<number> {
    return database.execute(
      sql`UPDATE system_defaults SET value = ${value}, updated_by = ${'firebase-uid-admin'}
          WHERE key = ${key}`,
    );
  }

  it('SEC-8 records only the two security event types', async () => {
    await expect(insertSecurityLog(database)).resolves.toBeUndefined();
    await expect(
      insertSecurityLog(database, { event_type: 'unauthorized_request', user_id: 'firebase-uid' }),
    ).resolves.toBeUndefined();
    await expect(insertSecurityLog(database, { event_type: 'login_failed' })).rejects.toMatchObject(
      { code: PostgresErrorCode.CHECK_VIOLATION, constraint: 'security_logs_event_type_check' },
    );
    await expect(insertSecurityLog(database, { endpoint: ' ' })).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'security_logs_endpoint_not_blank',
    });
  });

  it('SED-9 records admin actions and rejects a blank action', async () => {
    await expect(insertAdminActivityLog(database)).resolves.toBeUndefined();
    await expect(insertAdminActivityLog(database, { action: '' })).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'admin_activity_logs_action_not_blank',
    });
  });

  it('BR-2 seeds the default values of DECISIONS A5 (FR-46: 15 % low battery)', async () => {
    const rows = await database.many(
      sql`SELECT key, value, updated_by FROM system_defaults ORDER BY key`,
      defaultRow,
    );

    expect(rows).toEqual([
      { key: 'delay_threshold_minutes', value: '10', updated_by: null },
      { key: 'low_battery_percent', value: '15', updated_by: null },
      { key: 'route_deviation_meters', value: '100', updated_by: null },
      { key: 'safety_check_timeout_seconds', value: '60', updated_by: null },
    ]);
  });

  // Allowed ranges from DECISIONS A5.1 to A5.4, the same as on users.
  it.each([
    ['safety_check_timeout_seconds', 15, 300],
    ['route_deviation_meters', 50, 1000],
    ['delay_threshold_minutes', 5, 120],
    ['low_battery_percent', 5, 50],
  ])('API-35 accepts %s from %i to %i only', async (key, minimum, maximum) => {
    await inRolledBackTransaction(database, async (transaction) => {
      for (const value of [minimum, maximum]) {
        await transaction.execute(
          sql`UPDATE system_defaults SET value = ${String(value)} WHERE key = ${key}`,
        );
      }
    });

    for (const value of [String(minimum - 1), String(maximum + 1), '', 'ten', '1.5', '-20']) {
      await expect(setDefault(key, value)).rejects.toMatchObject({
        code: PostgresErrorCode.CHECK_VIOLATION,
        constraint: 'system_defaults_value_in_range',
      });
    }
  });

  it('BR-2 accepts only the four default settings', async () => {
    const insertUnknownKey = database.execute(
      sql`INSERT INTO system_defaults (key, value) VALUES (${'location_interval_seconds'}, ${'15'})`,
    );

    await expect(insertUnknownKey).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint: 'system_defaults_key_check',
    });
  });
});
