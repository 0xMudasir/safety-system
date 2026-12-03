import { z } from 'zod';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import type { SafetyPreferences } from './system-defaults.model.ts';

/** The system_defaults key of each preference (SRS 4.4 SystemDefaults). */
const SYSTEM_DEFAULT_KEY = {
  safetyCheckTimeoutSeconds: 'safety_check_timeout_seconds',
  routeDeviationMeters: 'route_deviation_meters',
  delayThresholdMinutes: 'delay_threshold_minutes',
  lowBatteryPercent: 'low_battery_percent',
} as const satisfies Record<keyof SafetyPreferences, string>;

/** Values are whole numbers stored as text (SRS 4.4). */
const systemDefaultRow = z.object({ key: z.string(), value: z.coerce.number().int() });

/** SQL for the system_defaults table. */
export class SystemDefaultsRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** The default of every safety preference. A missing row is a data error and throws. */
  async findSafetyPreferenceDefaults(): Promise<SafetyPreferences> {
    const rows = await this.database.many(
      sql`SELECT key, value FROM system_defaults`,
      systemDefaultRow,
    );
    const valueOf = (key: string): number => {
      const row = rows.find((candidate) => candidate.key === key);
      if (row === undefined) {
        throw new Error(`system_defaults has no row for ${key}`);
      }
      return row.value;
    };
    return {
      safetyCheckTimeoutSeconds: valueOf(SYSTEM_DEFAULT_KEY.safetyCheckTimeoutSeconds),
      routeDeviationMeters: valueOf(SYSTEM_DEFAULT_KEY.routeDeviationMeters),
      delayThresholdMinutes: valueOf(SYSTEM_DEFAULT_KEY.delayThresholdMinutes),
      lowBatteryPercent: valueOf(SYSTEM_DEFAULT_KEY.lowBatteryPercent),
    };
  }
}
