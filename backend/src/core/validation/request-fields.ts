import { z } from 'zod';
import {
  COORDINATE_RANGES,
  E164_PHONE_NUMBER_PATTERN,
  SAFETY_PREFERENCE_RANGES,
} from '../../config/constants.ts';

/*
 * Field schemas shared by the modules' request schemas, so every endpoint checks the same
 * formats (CLAUDE.md §4 item 13, SRS 4.6 Input Validation).
 */

/** A phone number in E.164 format, for example +923001234567. */
export const e164PhoneNumber = z.string().regex(E164_PHONE_NUMBER_PATTERN);

/** An ISO 8601 timestamp in UTC (ending in Z), read as a Date. */
export const utcTimestamp = z.iso.datetime().transform((value) => new Date(value));

/** A latitude in decimal degrees, -90 to 90. */
export const latitude = z
  .number()
  .min(COORDINATE_RANGES.latitude.min)
  .max(COORDINATE_RANGES.latitude.max);

/** A longitude in decimal degrees, -180 to 180. */
export const longitude = z
  .number()
  .min(COORDINATE_RANGES.longitude.min)
  .max(COORDINATE_RANGES.longitude.max);

/** How accurate a location is, in metres (CLAUDE.md §4 item 13). */
export const accuracyMeters = z.number().min(0);

/** The fields of a location; a request has all of them or, without a location, none. */
export const LOCATION_FIELDS = ['latitude', 'longitude', 'accuracyMeters'] as const;

/** Text that is not blank once trimmed, stored trimmed. */
export function requiredText(maxLength: number): z.ZodString {
  return z.string().trim().min(1).max(maxLength);
}

/** A whole number within `range` (both ends included). */
export function integerInRange(range: { readonly min: number; readonly max: number }): z.ZodInt {
  return z.int().min(range.min).max(range.max);
}

/** An endpoint that takes no path parameters or query string. */
export const noParams = z.object({});
export const noQuery = z.object({});

/**
 * The four safety preferences, each within its DECISIONS A5 range: a user's own values
 * (API-04, FR-51) and the system defaults (API-35, BR-2) have the same shape.
 */
export const safetyPreferences = z.object({
  safetyCheckTimeoutSeconds: integerInRange(SAFETY_PREFERENCE_RANGES.safetyCheckTimeoutSeconds),
  routeDeviationMeters: integerInRange(SAFETY_PREFERENCE_RANGES.routeDeviationMeters),
  delayThresholdMinutes: integerInRange(SAFETY_PREFERENCE_RANGES.delayThresholdMinutes),
  lowBatteryPercent: integerInRange(SAFETY_PREFERENCE_RANGES.lowBatteryPercent),
});
