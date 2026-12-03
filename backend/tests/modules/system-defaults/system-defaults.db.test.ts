import { describe, expect, it } from 'vitest';
import { sql } from '../../../src/db/sql.ts';
import { SystemDefaultsRepository } from '../../../src/modules/system-defaults/system-defaults.repository.ts';
import { SystemDefaultsService } from '../../../src/modules/system-defaults/system-defaults.service.ts';
import {
  inRolledBackTransaction,
  useTestDatabase,
} from '../../support/database/use-test-database.ts';

const database = useTestDatabase();

describe('SystemDefaultsService (BR-2, SRS 4.4 SystemDefaults)', () => {
  it('BR-2 reads the seeded defaults of DECISIONS A5.1 to A5.4', async () => {
    const service = new SystemDefaultsService(new SystemDefaultsRepository(database));

    expect(await service.getSafetyPreferenceDefaults()).toEqual({
      safetyCheckTimeoutSeconds: 60,
      routeDeviationMeters: 100,
      delayThresholdMinutes: 10,
      lowBatteryPercent: 15,
    });
  });

  it('BR-2 reads a default an admin has changed', async () => {
    await inRolledBackTransaction(database, async (transaction) => {
      await transaction.execute(
        sql`UPDATE system_defaults SET value = '90' WHERE key = 'safety_check_timeout_seconds'`,
      );
      const service = new SystemDefaultsService(new SystemDefaultsRepository(transaction));

      expect((await service.getSafetyPreferenceDefaults()).safetyCheckTimeoutSeconds).toBe(90);
    });
  });

  it('BR-2 fails loudly when a default row is missing', async () => {
    await inRolledBackTransaction(database, async (transaction) => {
      await transaction.execute(sql`DELETE FROM system_defaults WHERE key = 'low_battery_percent'`);
      const service = new SystemDefaultsService(new SystemDefaultsRepository(transaction));

      await expect(service.getSafetyPreferenceDefaults()).rejects.toThrow(/low_battery_percent/);
    });
  });
});
