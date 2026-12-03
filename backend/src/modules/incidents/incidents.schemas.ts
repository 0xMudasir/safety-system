import { z } from 'zod';
import { TextLimit } from '../../config/constants.ts';
import {
  latitude,
  longitude,
  noQuery,
  requiredText,
  utcTimestamp,
} from '../../core/validation/request-fields.ts';
import { EvidenceType, IncidentTrigger } from './incidents.model.ts';

/** IDs generated on the phone (BR-13). */
const incidentParams = z.object({ id: z.uuid() });
const evidenceParams = z.object({ id: z.uuid(), evidenceId: z.uuid() });
const shareParams = z.object({ id: z.uuid(), contactId: z.uuid() });

/**
 * API-12 PUT /incidents/{id} (FR-1, FR-36, FR-39). An incident never ends before it starts;
 * the database checks the same rule.
 */
export const putIncidentRequest = z.object({
  params: incidentParams,
  query: noQuery,
  body: z
    .object({
      trigger: z.enum(IncidentTrigger),
      startedAt: utcTimestamp,
      endedAt: utcTimestamp.nullable(),
    })
    .refine(
      (incident) =>
        incident.endedAt === null || incident.endedAt.getTime() >= incident.startedAt.getTime(),
      { path: ['endedAt'] },
    ),
});
export type PutIncidentRequest = z.output<typeof putIncidentRequest>;

/** The coordinate fields, present exactly when locationAvailable is true (FR-36). */
const LOCATION_FIELDS = ['latitude', 'longitude', 'accuracyMeters'] as const;

const locationEvidence = z
  .object({
    type: z.literal(EvidenceType.LOCATION),
    locationAvailable: z.boolean(),
    latitude: latitude.nullable(),
    longitude: longitude.nullable(),
    accuracyMeters: z.number().min(0).nullable(),
    recordedAt: utcTimestamp,
  })
  .superRefine((location, context) => {
    for (const field of LOCATION_FIELDS) {
      if ((location[field] !== null) !== location.locationAvailable) {
        context.addIssue({
          code: 'custom',
          path: [field],
          message: 'Set exactly when locationAvailable is true',
        });
      }
    }
  });

/** Typed text only, never empty (FR-38: photos, audio and video are not accepted). */
const textDetailEvidence = z.object({
  type: z.literal(EvidenceType.TEXT_DETAIL),
  text: requiredText(TextLimit.INCIDENT_DETAIL),
  recordedAt: utcTimestamp,
});

/** API-13 PUT /incidents/{id}/evidence/{evidenceId} (FR-36, FR-38, FR-39). */
export const putEvidenceRequest = z.object({
  params: evidenceParams,
  query: noQuery,
  body: z.discriminatedUnion('type', [locationEvidence, textDetailEvidence]),
});
export type PutEvidenceRequest = z.output<typeof putEvidenceRequest>;

/** API-15 PUT and API-16 DELETE /incidents/{id}/shares/{contactId}; no body (FR-40, FR-54). */
export const incidentShareRequest = z.object({
  params: shareParams,
  query: noQuery,
  body: z.unknown(),
});
export type IncidentShareRequest = z.output<typeof incidentShareRequest>;
