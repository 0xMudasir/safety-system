import type { SafetyPreferences } from '../system-defaults/system-defaults.model.ts';

/** SRS 4.4 User.accountStatus. Admins suspend and reactivate accounts (API-28). */
export const AccountStatus = {
  ACTIVE: 'active',
  SUSPENDED: 'suspended',
} as const;
export type AccountStatus = (typeof AccountStatus)[keyof typeof AccountStatus];

/** SRS 4.4 User.language: the app and its SMS text are in English or Urdu (UI-6). */
export const Language = {
  ENGLISH: 'en',
  URDU: 'ur',
} as const;
export type Language = (typeof Language)[keyof typeof Language];

/** SRS 4.4 User.platform. */
export const Platform = {
  ANDROID: 'android',
  IOS: 'ios',
} as const;
export type Platform = (typeof Platform)[keyof typeof Platform];

/** Profile and device details the app sends (API-03). The email comes from the token. */
export interface ProfileInput {
  readonly name: string;
  readonly phoneNumber: string;
  readonly language: Language;
  /** Null when the phone has no push token yet. */
  readonly fcmToken: string | null;
  readonly platform: Platform;
  readonly appVersion: string;
}

/** A registered profile as the API returns it. The push token stays on the server. */
export interface Profile {
  readonly id: string;
  readonly name: string;
  readonly email: string;
  readonly phoneNumber: string;
  readonly language: Language;
  readonly platform: Platform;
  readonly appVersion: string;
  readonly registeredAt: Date;
}

/** The user's own preference values; null means "use the system default" (BR-2). */
export type OwnPreferences = { readonly [Key in keyof SafetyPreferences]: number | null };

/** SRS 4.4 Consent (FR-50, FR-57). */
export interface Consent {
  readonly onboardingConfirmedAt: Date;
  readonly profileBackupEnabled: boolean;
}

/** API-02: everything the app needs after signing in, for example on a new phone. */
export interface Me {
  /** Null until the user creates the profile with API-03. */
  readonly profile: Profile | null;
  /** Always complete: the user's own values, with system defaults for the rest. */
  readonly preferences: SafetyPreferences;
  /** Null until onboarding is confirmed with API-05. */
  readonly consent: Consent | null;
}

/**
 * A user as admins see them (API-27, PRV-1): account details only, with the phone number
 * masked to the last 4 digits. No preferences, push token, consent or anything else.
 */
export interface AdminUserView {
  readonly id: string;
  readonly name: string;
  readonly email: string;
  readonly maskedPhone: string;
  readonly registeredAt: Date;
  readonly accountStatus: AccountStatus;
  readonly lastActiveAt: Date;
  readonly platform: Platform;
  readonly appVersion: string;
}

/** API-27: an optional search of names and email addresses, and the page to show. */
export interface AdminUserQuery {
  readonly search: string | null;
  readonly page: number;
}
