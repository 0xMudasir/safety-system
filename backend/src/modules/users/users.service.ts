import type { AccountStanding } from '../../core/auth/authentication.ts';
import type { SignedInUser } from '../../core/auth/signed-in-user.ts';
import { AppError } from '../../core/errors/app-error.ts';
import { ErrorCode } from '../../core/errors/error-code.ts';
import { ErrorMessage } from '../../core/errors/error-message.ts';
import type { SignInAccounts } from '../../integrations/auth/sign-in-accounts.ts';
import type { SafetyPreferences } from '../system-defaults/system-defaults.model.ts';
import type { SystemDefaultsService } from '../system-defaults/system-defaults.service.ts';
import {
  AccountStatus,
  type AdminUserQuery,
  type AdminUserView,
  type Consent,
  type Me,
  type OwnPreferences,
  type Profile,
  type ProfileInput,
} from './users.model.ts';
import type { UsersRepository } from './users.repository.ts';

/** A user who has not registered yet has no own values. */
const NO_OWN_PREFERENCES: OwnPreferences = {
  safetyCheckTimeoutSeconds: null,
  routeDeviationMeters: null,
  delayThresholdMinutes: null,
  lowBatteryPercent: null,
};

/** BR-2: each preference is the user's own value, or the system default if they have none. */
export function withDefaults(own: OwnPreferences, defaults: SafetyPreferences): SafetyPreferences {
  return {
    safetyCheckTimeoutSeconds: own.safetyCheckTimeoutSeconds ?? defaults.safetyCheckTimeoutSeconds,
    routeDeviationMeters: own.routeDeviationMeters ?? defaults.routeDeviationMeters,
    delayThresholdMinutes: own.delayThresholdMinutes ?? defaults.delayThresholdMinutes,
    lowBatteryPercent: own.lowBatteryPercent ?? defaults.lowBatteryPercent,
  };
}

/**
 * Preferences, consent and everything the user syncs belong to a profile, so the profile
 * comes first (API-03).
 */
function profileRequired(): AppError {
  return new AppError(ErrorCode.VALIDATION_FAILED, ErrorMessage.PROFILE_REQUIRED);
}

/** Business rules for user accounts (SRS 4.4 User and Consent; API-02 to API-05). */
export class UsersService implements AccountStanding {
  private readonly repository: UsersRepository;
  private readonly systemDefaults: SystemDefaultsService;
  private readonly signInAccounts: SignInAccounts;

  constructor(
    repository: UsersRepository,
    systemDefaults: SystemDefaultsService,
    signInAccounts: SignInAccounts,
  ) {
    this.repository = repository;
    this.systemDefaults = systemDefaults;
    this.signInAccounts = signInAccounts;
  }

  /**
   * A suspended account is refused on every user endpoint (API-28). A user who has not
   * registered a profile yet is not suspended: API-03 is how they register.
   */
  async isSuspended(userId: string): Promise<boolean> {
    return (await this.repository.findAccountStatus(userId)) === AccountStatus.SUSPENDED;
  }

  /** The registered profile, or undefined before API-03. Other modules ask for it here. */
  async findProfile(userId: string): Promise<Profile | undefined> {
    return (await this.repository.findUser(userId))?.profile;
  }

  /** The registered profile; without one, other modules refuse to store records (400). */
  async requireProfile(userId: string): Promise<Profile> {
    const profile = await this.findProfile(userId);
    if (profile === undefined) {
      throw profileRequired();
    }
    return profile;
  }

  /** Whether the user has registered a profile; admins act only on registered users. */
  async exists(userId: string): Promise<boolean> {
    return (await this.repository.findAccountStatus(userId)) !== undefined;
  }

  /** API-27: one page of users as admins see them, with masked phone numbers (PRV-1). */
  listForAdmin(query: AdminUserQuery): Promise<AdminUserView[]> {
    return this.repository.listForAdmin(query);
  }

  /** API-28: suspends or reactivates the account; undefined when there is no such user. */
  setAccountStatus(
    userId: string,
    accountStatus: AccountStatus,
  ): Promise<AdminUserView | undefined> {
    return this.repository.setAccountStatus(userId, accountStatus);
  }

  /** API-29: deletes the user and all of their data on the server. */
  deleteUser(userId: string): Promise<void> {
    return this.repository.delete(userId);
  }

  /** The name of each of these users, by user ID, to show contacts whose emergency it is. */
  findNames(userIds: readonly string[]): Promise<ReadonlyMap<string, string>> {
    return this.repository.findNames(userIds);
  }

  /** The push token of each of these users whose phone has one, by user ID (FCM). */
  findPushTokens(userIds: readonly string[]): Promise<ReadonlyMap<string, string>> {
    return this.repository.findPushTokens(userIds);
  }

  /** API-02: the profile, preferences with defaults applied (BR-2) and consent. */
  async getMe(userId: string): Promise<Me> {
    const [user, defaults, consent] = await Promise.all([
      this.repository.findUser(userId),
      this.systemDefaults.getSafetyPreferenceDefaults(),
      this.repository.findConsent(userId),
    ]);
    return {
      profile: user?.profile ?? null,
      preferences: withDefaults(user?.ownPreferences ?? NO_OWN_PREFERENCES, defaults),
      consent: consent ?? null,
    };
  }

  /**
   * API-03: updates the profile and current device, or registers the user (FR-53). A token
   * outlives its account by up to an hour, so a user is registered only while their sign-in
   * account exists: a deleted account (API-29) is never re-created (401).
   */
  async saveProfile(user: SignedInUser, input: ProfileInput): Promise<Profile> {
    const updated = await this.repository.updateProfile(user, input);
    if (updated !== undefined) {
      return updated;
    }
    if (!(await this.signInAccounts.exists(user.id))) {
      throw new AppError(ErrorCode.UNAUTHENTICATED, ErrorMessage.ACCOUNT_DELETED);
    }
    return this.repository.registerProfile(user, input);
  }

  /** API-04: the four values become the user's own (FR-51). */
  async savePreferences(
    userId: string,
    preferences: SafetyPreferences,
  ): Promise<SafetyPreferences> {
    const saved = await this.repository.savePreferences(userId, preferences);
    if (saved === undefined) {
      throw profileRequired();
    }
    return saved;
  }

  /**
   * API-05: records the onboarding confirmation and the backup choice (FR-50, FR-57).
   * Deleting the server copy when backup is turned off is API-26 (B10).
   */
  async saveConsent(userId: string, consent: Consent): Promise<Consent> {
    const saved = await this.repository.saveConsent(userId, consent);
    if (saved === undefined) {
      throw profileRequired();
    }
    return saved;
  }
}
