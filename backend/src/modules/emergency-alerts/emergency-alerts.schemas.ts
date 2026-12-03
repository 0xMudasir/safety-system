import { z } from 'zod';
import { MAX_DATABASE_INTEGER, TextLimit } from '../../config/constants.ts';
import {
  accuracyMeters,
  LOCATION_FIELDS,
  latitude,
  longitude,
  noQuery,
  requiredText,
  utcTimestamp,
} from '../../core/validation/request-fields.ts';
import { AlertChannel, AlertStatus, STATUSES_AFTER_FAILURE } from './emergency-alerts.model.ts';

/** IDs generated on the phone (BR-13). */
const idParams = z.object({ id: z.uuid() });

/** API-18 POST /incidents/{id}/alerts (FR-22, FR-24, FR-26). */
export const postPushAlertsRequest = z.object({
  params: idParams,
  query: noQuery,
  body: z
    .object({
      alertId: z.uuid(),
      latitude: latitude.nullable(),
      longitude: longitude.nullable(),
      accuracyMeters: accuracyMeters.nullable(),
    })
    // All location fields, or none when the phone has no location yet.
    .superRefine((alert, context) => {
      const missing = LOCATION_FIELDS.filter((field) => alert[field] === null);
      if (missing.length === LOCATION_FIELDS.length) {
        return;
      }
      for (const field of missing) {
        context.addIssue({
          code: 'custom',
          path: [field],
          message: 'Set every location field, or none',
        });
      }
    }),
});
export type PostPushAlertsRequest = z.output<typeof postPushAlertsRequest>;

/**
 * API-19 PUT /emergency-alerts/{id} (FR-23, FR-25, FR-27). The status must fit the
 * attempts: an attempt has a time, a result needs an attempt, and only a failed or
 * retrying alert has a failure reason.
 */
export const putSmsAlertRequest = z.object({
  params: idParams,
  query: noQuery,
  body: z
    .object({
      incidentId: z.uuid(),
      trustedContactId: z.uuid(),
      channel: z.literal(AlertChannel.SMS),
      status: z.enum(AlertStatus),
      attemptCount: z.int().min(0).max(MAX_DATABASE_INTEGER),
      lastAttemptAt: utcTimestamp.nullable(),
      failureReason: requiredText(TextLimit.ALERT_FAILURE_REASON).nullable(),
    })
    .refine((alert) => (alert.attemptCount === 0) === (alert.lastAttemptAt === null), {
      path: ['lastAttemptAt'],
    })
    .refine((alert) => alert.status === AlertStatus.PENDING || alert.attemptCount > 0, {
      path: ['attemptCount'],
    })
    .refine(
      (alert) => alert.failureReason === null || STATUSES_AFTER_FAILURE.includes(alert.status),
      { path: ['failureReason'] },
    ),
});
export type PutSmsAlertRequest = z.output<typeof putSmsAlertRequest>;

/** API-20 GET /incidents/{id}/alerts (FR-27). */
export const listIncidentAlertsRequest = z.object({
  params: idParams,
  query: noQuery,
  body: z.unknown(),
});
export type ListIncidentAlertsRequest = z.output<typeof listIncidentAlertsRequest>;
