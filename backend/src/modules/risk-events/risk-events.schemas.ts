import { z } from 'zod';
import { noQuery, utcTimestamp } from '../../core/validation/request-fields.ts';
import {
  ANSWERED_OUTCOMES,
  JOURNEY_REASONS,
  RiskEventOutcome,
  RiskEventReason,
} from './risk-events.model.ts';

/**
 * API-11 PUT /risk-events/{id}: a risk event and its safety-check outcome, with an ID
 * generated on the phone (FR-5, FR-19, FR-21, BR-13). A journey anomaly names its
 * journey; an answered check (safe or help) has its response time, and no other outcome
 * has one; nobody answers before the check starts. The database checks the same rules.
 */
export const putRiskEventRequest = z.object({
  params: z.object({ id: z.uuid() }),
  query: noQuery,
  body: z
    .object({
      journeyId: z.uuid().nullable(),
      incidentId: z.uuid().nullable(),
      reason: z.enum(RiskEventReason),
      occurredAt: utcTimestamp,
      outcome: z.enum(RiskEventOutcome),
      respondedAt: utcTimestamp.nullable(),
    })
    .refine((event) => !JOURNEY_REASONS.includes(event.reason) || event.journeyId !== null, {
      path: ['journeyId'],
    })
    .refine((event) => ANSWERED_OUTCOMES.includes(event.outcome) === (event.respondedAt !== null), {
      path: ['respondedAt'],
    })
    .refine(
      (event) =>
        event.respondedAt === null || event.respondedAt.getTime() >= event.occurredAt.getTime(),
      { path: ['respondedAt'] },
    ),
});
export type PutRiskEventRequest = z.output<typeof putRiskEventRequest>;
