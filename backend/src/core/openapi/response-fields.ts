import { z } from 'zod';
import { ErrorCode } from '../errors/error-code.ts';

/**
 * Schemas of the JSON the API answers with, for its documentation (MNT-3). Objects are
 * strict: an answer with a field the documentation doesn't list fails the API tests.
 */

/** A time in ISO 8601 UTC, as JSON writes a Date (CLAUDE.md §4 item 13). */
export const timestampResponse = z.iso.datetime();

/** Every error: `{ "error": { "code", "message" } }` (SRS 5.3). */
export const errorResponse = z.strictObject({
  error: z.strictObject({ code: z.enum(ErrorCode), message: z.string() }),
});

/** A location with coordinates, as contacts see the user's latest one (FR-24). */
export const latestLocationResponse = z.strictObject({
  latitude: z.number(),
  longitude: z.number(),
  accuracyMeters: z.number(),
  recordedAt: timestampResponse,
});
