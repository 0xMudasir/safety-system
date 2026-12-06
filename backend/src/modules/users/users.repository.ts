import { z } from 'zod';
import { ADMIN_PAGE_SIZE, MASKED_PHONE } from '../../config/constants.ts';
import type { SignedInUser } from '../../core/auth/signed-in-user.ts';
import type { QueryRunner } from '../../db/query-runner.ts';
import { sql } from '../../db/sql.ts';
import type { SafetyPreferences } from '../system-defaults/system-defaults.model.ts';
import {
  AccountStatus,
  Language,
  Platform,
  type AdminUserQuery,
  type AdminUserView,
  type Consent,
  type OwnPreferences,
  type Profile,
  type ProfileInput,
} from './users.model.ts';

const accountStatusRow = z.object({ account_status: z.enum(AccountStatus) });

const profileRow = z.object({
  id: z.string(),
  name: z.string(),
  email: z.string(),
  phone_number: z.string(),
  language: z.enum(Language),
  platform: z.enum(Platform),
  app_version: z.string(),
  registered_at: z.date(),
});

const ownPreferencesRow = z.object({
  safety_check_timeout_seconds: z.int().nullable(),
  route_deviation_meters: z.int().nullable(),
  delay_threshold_minutes: z.int().nullable(),
  low_battery_percent: z.int().nullable(),
});

const savedPreferencesRow = z.object({
  safety_check_timeout_seconds: z.int(),
  route_deviation_meters: z.int(),
  delay_threshold_minutes: z.int(),
  low_battery_percent: z.int(),
});

const pushTokenRow = z.object({ id: z.string(), fcm_token: z.string() });

const nameRow = z.object({ id: z.string(), name: z.string() });

const consentRow = z.object({
  onboarding_confirmed_at: z.date(),
  profile_backup_enabled: z.boolean(),
});

const adminUserRow = z.object({
  id: z.string(),
  name: z.string(),
  email: z.string(),
  masked_phone: z.string(),
  registered_at: z.date(),
  account_status: z.enum(AccountStatus),
  last_active_at: z.date(),
  platform: z.enum(Platform),
  app_version: z.string(),
});

function toAdminUserView(row: z.output<typeof adminUserRow>): AdminUserView {
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    maskedPhone: row.masked_phone,
    registeredAt: row.registered_at,
    accountStatus: row.account_status,
    lastActiveAt: row.last_active_at,
    platform: row.platform,
    appVersion: row.app_version,
  };
}

function toProfile(row: z.output<typeof profileRow>): Profile {
  return {
    id: row.id,
    name: row.name,
    email: row.email,
    phoneNumber: row.phone_number,
    language: row.language,
    platform: row.platform,
    appVersion: row.app_version,
    registeredAt: row.registered_at,
  };
}

function toConsent(row: z.output<typeof consentRow>): Consent {
  return {
    onboardingConfirmedAt: row.onboarding_confirmed_at,
    profileBackupEnabled: row.profile_backup_enabled,
  };
}

/** A registered user: the profile and their own preference values. */
export interface StoredUser {
  readonly profile: Profile;
  readonly ownPreferences: OwnPreferences;
}

/** SQL for the users and consents tables (SRS 4.4 User, Consent). */
export class UsersRepository {
  private readonly database: QueryRunner;

  constructor(database: QueryRunner) {
    this.database = database;
  }

  /** The account's status, or undefined when the user has not registered a profile yet. */
  async findAccountStatus(userId: string): Promise<AccountStatus | undefined> {
    const row = await this.database.one(
      sql`SELECT account_status FROM users WHERE id = ${userId}`,
      accountStatusRow,
    );
    return row?.account_status;
  }

  /** The user, or undefined when no profile has been registered yet. */
  async findUser(userId: string): Promise<StoredUser | undefined> {
    const row = await this.database.one(
      sql`
        SELECT id, name, email, phone_number, language, platform, app_version, registered_at,
               safety_check_timeout_seconds, route_deviation_meters, delay_threshold_minutes,
               low_battery_percent
        FROM users
        WHERE id = ${userId}
      `,
      profileRow.extend(ownPreferencesRow.shape),
    );
    if (row === undefined) {
      return undefined;
    }
    return {
      profile: toProfile(row),
      ownPreferences: {
        safetyCheckTimeoutSeconds: row.safety_check_timeout_seconds,
        routeDeviationMeters: row.route_deviation_meters,
        delayThresholdMinutes: row.delay_threshold_minutes,
        lowBatteryPercent: row.low_battery_percent,
      },
    };
  }

  /**
   * Updates a registered profile and its device; undefined when there is none yet. Registration
   * time and preferences are kept; the email is always the one from the sign-in token. A push
   * token belongs to one phone, so it leaves any other user it was saved for (D-030).
   */
  async updateProfile(user: SignedInUser, input: ProfileInput): Promise<Profile | undefined> {
    const row = await this.database.one(
      sql`
        WITH moved_token AS (
          UPDATE users SET fcm_token = NULL
           WHERE fcm_token = ${input.fcmToken} AND id <> ${user.id}
             AND EXISTS (SELECT 1 FROM users WHERE id = ${user.id})
        )
        UPDATE users SET
          name = ${input.name},
          email = ${user.email},
          phone_number = ${input.phoneNumber},
          language = ${input.language},
          fcm_token = ${input.fcmToken},
          platform = ${input.platform},
          app_version = ${input.appVersion},
          last_active_at = now()
         WHERE id = ${user.id}
        RETURNING id, name, email, phone_number, language, platform, app_version, registered_at
      `,
      profileRow,
    );
    return row && toProfile(row);
  }

  /**
   * Registers the user; a second registration at the same moment updates the first. The push
   * token leaves any other user it was saved for, as in `updateProfile`.
   */
  async registerProfile(user: SignedInUser, input: ProfileInput): Promise<Profile> {
    const row = await this.database.one(
      sql`
        WITH moved_token AS (
          UPDATE users SET fcm_token = NULL
           WHERE fcm_token = ${input.fcmToken} AND id <> ${user.id}
        )
        INSERT INTO users (id, name, email, phone_number, language, fcm_token, platform, app_version)
        VALUES (${user.id}, ${input.name}, ${user.email}, ${input.phoneNumber}, ${input.language},
                ${input.fcmToken}, ${input.platform}, ${input.appVersion})
        ON CONFLICT (id) DO UPDATE SET
          name = EXCLUDED.name,
          email = EXCLUDED.email,
          phone_number = EXCLUDED.phone_number,
          language = EXCLUDED.language,
          fcm_token = EXCLUDED.fcm_token,
          platform = EXCLUDED.platform,
          app_version = EXCLUDED.app_version,
          last_active_at = now()
        RETURNING id, name, email, phone_number, language, platform, app_version, registered_at
      `,
      profileRow,
    );
    if (row === undefined) {
      throw new Error('Saving the profile returned no row');
    }
    return toProfile(row);
  }

  /** Stores all four values as the user's own. Undefined when there is no profile yet. */
  async savePreferences(
    userId: string,
    preferences: SafetyPreferences,
  ): Promise<SafetyPreferences | undefined> {
    const row = await this.database.one(
      sql`
        UPDATE users SET
          safety_check_timeout_seconds = ${preferences.safetyCheckTimeoutSeconds},
          route_deviation_meters = ${preferences.routeDeviationMeters},
          delay_threshold_minutes = ${preferences.delayThresholdMinutes},
          low_battery_percent = ${preferences.lowBatteryPercent}
        WHERE id = ${userId}
        RETURNING safety_check_timeout_seconds, route_deviation_meters, delay_threshold_minutes,
                  low_battery_percent
      `,
      savedPreferencesRow,
    );
    return (
      row && {
        safetyCheckTimeoutSeconds: row.safety_check_timeout_seconds,
        routeDeviationMeters: row.route_deviation_meters,
        delayThresholdMinutes: row.delay_threshold_minutes,
        lowBatteryPercent: row.low_battery_percent,
      }
    );
  }

  /** The consent record, or undefined before onboarding is confirmed. */
  async findConsent(userId: string): Promise<Consent | undefined> {
    const row = await this.database.one(
      sql`
        SELECT onboarding_confirmed_at, profile_backup_enabled
        FROM consents
        WHERE user_id = ${userId}
      `,
      consentRow,
    );
    return row && toConsent(row);
  }

  /** Creates or replaces the consent record. Undefined when there is no profile yet. */
  async saveConsent(userId: string, consent: Consent): Promise<Consent | undefined> {
    const row = await this.database.one(
      sql`
        INSERT INTO consents (user_id, onboarding_confirmed_at, profile_backup_enabled)
        SELECT id, ${consent.onboardingConfirmedAt}, ${consent.profileBackupEnabled}
        FROM users
        WHERE id = ${userId}
        ON CONFLICT (user_id) DO UPDATE SET
          onboarding_confirmed_at = EXCLUDED.onboarding_confirmed_at,
          profile_backup_enabled = EXCLUDED.profile_backup_enabled
        RETURNING onboarding_confirmed_at, profile_backup_enabled
      `,
      consentRow,
    );
    return row && toConsent(row);
  }

  /**
   * API-27: one page of users, newest first, optionally only those whose name or email
   * contains the search text (ignoring case). The phone number is masked here, in SQL,
   * so the full number never reaches the admin code (PRV-1).
   */
  async listForAdmin(query: AdminUserQuery): Promise<AdminUserView[]> {
    const rows = await this.database.many(
      sql`
        SELECT id, name, email,
               ${MASKED_PHONE.PREFIX} || right(phone_number, ${MASKED_PHONE.VISIBLE_DIGITS}) AS masked_phone,
               registered_at, account_status, last_active_at, platform, app_version
          FROM users
         WHERE ${query.search}::text IS NULL
            OR strpos(lower(name), lower(${query.search})) > 0
            OR strpos(lower(email), lower(${query.search})) > 0
         ORDER BY registered_at DESC, id
         LIMIT ${ADMIN_PAGE_SIZE} OFFSET ${(query.page - 1) * ADMIN_PAGE_SIZE}
      `,
      adminUserRow,
    );
    return rows.map(toAdminUserView);
  }

  /** API-28: suspends or reactivates the account. Undefined when there is no such user. */
  async setAccountStatus(
    userId: string,
    accountStatus: AccountStatus,
  ): Promise<AdminUserView | undefined> {
    const row = await this.database.one(
      sql`
        UPDATE users SET account_status = ${accountStatus}
         WHERE id = ${userId}
        RETURNING id, name, email,
                  ${MASKED_PHONE.PREFIX} || right(phone_number, ${MASKED_PHONE.VISIBLE_DIGITS}) AS masked_phone,
                  registered_at, account_status, last_active_at, platform, app_version
      `,
      adminUserRow,
    );
    return row && toAdminUserView(row);
  }

  /** API-29: deletes the user; their data goes with them through ON DELETE CASCADE. */
  async delete(userId: string): Promise<void> {
    await this.database.execute(sql`DELETE FROM users WHERE id = ${userId}`);
  }

  /** The name of each of these users, by user ID. */
  async findNames(userIds: readonly string[]): Promise<Map<string, string>> {
    const rows = await this.database.many(
      sql`SELECT id, name FROM users WHERE id = ANY(${userIds}::text[])`,
      nameRow,
    );
    return new Map(rows.map((row) => [row.id, row.name]));
  }

  /** The push token of each of these users whose phone has one, by user ID. */
  async findPushTokens(userIds: readonly string[]): Promise<Map<string, string>> {
    const rows = await this.database.many(
      sql`
        SELECT id, fcm_token FROM users
        WHERE id = ANY(${userIds}::text[]) AND fcm_token IS NOT NULL
      `,
      pushTokenRow,
    );
    return new Map(rows.map((row) => [row.id, row.fcm_token]));
  }
}
