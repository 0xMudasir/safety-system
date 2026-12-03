import { z } from 'zod';
import { E164_PHONE_NUMBER_PATTERN } from '../../config/constants.ts';

/*
 * Field schemas shared by the modules' request schemas, so every endpoint checks the same
 * formats (CLAUDE.md §4 item 13, SRS 4.6 Input Validation).
 */

/** A phone number in E.164 format, for example +923001234567. */
export const e164PhoneNumber = z.string().regex(E164_PHONE_NUMBER_PATTERN);

/** An ISO 8601 timestamp in UTC (ending in Z), read as a Date. */
export const utcTimestamp = z.iso.datetime().transform((value) => new Date(value));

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
