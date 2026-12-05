import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { safetyPreferencesResponse } from '../system-defaults/system-defaults.openapi.ts';
import { AccountStatus, Language, Platform } from './users.model.ts';
import { putConsentRequest, putPreferencesRequest, putProfileRequest } from './users.schemas.ts';

const TAG = 'Account';

const profileResponse = z.strictObject({
  id: z.string(),
  name: z.string(),
  email: z.string(),
  phoneNumber: z.string(),
  language: z.enum(Language),
  platform: z.enum(Platform),
  appVersion: z.string(),
  registeredAt: timestampResponse,
});

const consentResponse = z.strictObject({
  onboardingConfirmedAt: timestampResponse,
  profileBackupEnabled: z.boolean(),
});

/** A user as admins see them (API-27, API-28): the phone masked to the last 4 digits. */
export const adminUserResponse = z.strictObject({
  id: z.string(),
  name: z.string(),
  email: z.string(),
  maskedPhone: z.string(),
  registeredAt: timestampResponse,
  accountStatus: z.enum(AccountStatus),
  lastActiveAt: timestampResponse,
  platform: z.enum(Platform),
  appVersion: z.string(),
});

/** API-02 to API-05 (MNT-3). */
export const usersOperations: readonly ApiOperation[] = [
  {
    id: 'API-02',
    method: HttpMethod.GET,
    path: ApiRoute.ME,
    summary: 'Get the profile, preferences and consent',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'Profile and consent are null until created; preferences include defaults.',
      body: z.strictObject({
        profile: profileResponse.nullable(),
        preferences: safetyPreferencesResponse,
        consent: consentResponse.nullable(),
      }),
    },
  },
  {
    id: 'API-03',
    method: HttpMethod.PUT,
    path: ApiRoute.ME,
    summary: 'Register, or update the profile and device',
    tag: TAG,
    access: ApiAccess.USER,
    request: putProfileRequest,
    success: { status: HttpStatus.OK, description: 'The profile.', body: profileResponse },
  },
  {
    id: 'API-04',
    method: HttpMethod.PUT,
    path: ApiRoute.ME_PREFERENCES,
    summary: 'Set the safety preferences',
    tag: TAG,
    access: ApiAccess.USER,
    request: putPreferencesRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The preferences.',
      body: safetyPreferencesResponse,
    },
  },
  {
    id: 'API-05',
    method: HttpMethod.PUT,
    path: ApiRoute.ME_CONSENT,
    summary: 'Record the onboarding confirmation and backup choice',
    tag: TAG,
    access: ApiAccess.USER,
    request: putConsentRequest,
    success: { status: HttpStatus.OK, description: 'The consent.', body: consentResponse },
  },
];
