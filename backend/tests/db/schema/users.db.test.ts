import { describe, expect, it } from 'vitest';
import { insertConsent, insertUser, type UserRow } from '../../support/database/fixtures.ts';
import { PostgresErrorCode, useTestDatabase } from '../../support/database/use-test-database.ts';

describe('users and consents tables', () => {
  const database = useTestDatabase();

  it('FR-53 stores a profile whose safety preferences fall back to the system defaults', async () => {
    await expect(insertUser(database)).resolves.toMatchObject({
      safety_check_timeout_seconds: null,
      low_battery_percent: null,
    });
  });

  it.each<[string, Partial<UserRow>, string]>([
    [
      'a phone number without the country code',
      { phone_number: '03001234567' },
      'users_phone_number_e164',
    ],
    ['a phone number with spaces', { phone_number: '+92 300 1234567' }, 'users_phone_number_e164'],
    [
      'a phone number longer than 15 digits',
      { phone_number: '+9230012345678901' },
      'users_phone_number_e164',
    ],
    ['a blank name', { name: '  \t ' }, 'users_name_not_blank'],
    ['a blank Firebase UID', { id: ' ' }, 'users_id_not_blank'],
    ['an unknown account status', { account_status: 'deleted' }, 'users_account_status_check'],
    ['a language other than English or Urdu', { language: 'fr' }, 'users_language_check'],
    ['a platform other than Android or iOS', { platform: 'web' }, 'users_platform_check'],
  ])('FR-53 rejects %s', async (_description, overrides, constraint) => {
    await expect(insertUser(database, overrides)).rejects.toMatchObject({
      code: PostgresErrorCode.CHECK_VIOLATION,
      constraint,
    });
  });

  it('FR-53 allows one account per email address, ignoring letter case', async () => {
    await insertUser(database, { email: 'ayesha@example.com' });

    await expect(insertUser(database, { email: 'Ayesha@Example.com' })).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'users_email_unique',
    });
  });

  // Allowed ranges from DECISIONS A5.1 to A5.4.
  it.each<[keyof UserRow, number, number, string]>([
    ['safety_check_timeout_seconds', 15, 300, 'users_safety_check_timeout_seconds_range'],
    ['route_deviation_meters', 50, 1000, 'users_route_deviation_meters_range'],
    ['delay_threshold_minutes', 5, 120, 'users_delay_threshold_minutes_range'],
    ['low_battery_percent', 5, 50, 'users_low_battery_percent_range'],
  ])('FR-51 accepts %s from %i to %i only', async (column, minimum, maximum, constraint) => {
    await expect(insertUser(database, { [column]: minimum })).resolves.toBeDefined();
    await expect(insertUser(database, { [column]: maximum })).resolves.toBeDefined();

    for (const outOfRange of [minimum - 1, maximum + 1]) {
      await expect(insertUser(database, { [column]: outOfRange })).rejects.toMatchObject({
        code: PostgresErrorCode.CHECK_VIOLATION,
        constraint,
      });
    }
  });

  it('FR-57 keeps one consent record per user', async () => {
    const user = await insertUser(database);
    await insertConsent(database, user.id);

    await expect(insertConsent(database, user.id)).rejects.toMatchObject({
      code: PostgresErrorCode.UNIQUE_VIOLATION,
      constraint: 'consents_pkey',
    });
  });

  it('FR-57 rejects consent for an unknown user', async () => {
    await expect(insertConsent(database, 'no-such-user')).rejects.toMatchObject({
      code: PostgresErrorCode.FOREIGN_KEY_VIOLATION,
    });
  });
});
