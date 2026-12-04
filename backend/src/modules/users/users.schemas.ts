import { z } from 'zod';
import { TextLimit } from '../../config/constants.ts';
import {
  e164PhoneNumber,
  noParams,
  noQuery,
  requiredText,
  safetyPreferences,
  utcTimestamp,
} from '../../core/validation/request-fields.ts';
import { Language, Platform } from './users.model.ts';

/** API-03 PUT /me: profile and current device (FR-53). */
export const putProfileRequest = z.object({
  params: noParams,
  query: noQuery,
  body: z.object({
    name: requiredText(TextLimit.PERSON_NAME),
    phoneNumber: e164PhoneNumber,
    language: z.enum(Language),
    fcmToken: requiredText(TextLimit.FCM_TOKEN).nullable(),
    platform: z.enum(Platform),
    appVersion: requiredText(TextLimit.APP_VERSION),
  }),
});
export type PutProfileRequest = z.output<typeof putProfileRequest>;

/**
 * API-04 PUT /me/preferences (FR-51): all four values, each within its DECISIONS A5
 * range. An empty value is not saved (FR-51).
 */
export const putPreferencesRequest = z.object({
  params: noParams,
  query: noQuery,
  body: safetyPreferences,
});
export type PutPreferencesRequest = z.output<typeof putPreferencesRequest>;

/** API-05 PUT /me/consent: onboarding confirmation and the backup choice (FR-50, FR-57). */
export const putConsentRequest = z.object({
  params: noParams,
  query: noQuery,
  body: z.object({
    onboardingConfirmedAt: utcTimestamp,
    profileBackupEnabled: z.boolean(),
  }),
});
export type PutConsentRequest = z.output<typeof putConsentRequest>;
