import { z } from 'zod';
import { TextLimit } from '../../config/constants.ts';
import {
  latitude,
  longitude,
  noQuery,
  requiredText,
  utcTimestamp,
} from '../../core/validation/request-fields.ts';
import { JourneyStatus } from './journeys.model.ts';

/**
 * API-10 PUT /journeys/{id}: the journey summary, with an ID generated on the phone
 * (FR-14, FR-21, BR-13). An ended journey has its end time and an active one has none,
 * and a journey never ends before it starts. The database checks the same rules.
 */
export const putJourneyRequest = z.object({
  params: z.object({ id: z.uuid() }),
  query: noQuery,
  body: z
    .object({
      destinationName: requiredText(TextLimit.DESTINATION_NAME),
      destinationLatitude: latitude,
      destinationLongitude: longitude,
      startedAt: utcTimestamp,
      endedAt: utcTimestamp.nullable(),
      status: z.enum(JourneyStatus),
    })
    .refine((journey) => (journey.status === JourneyStatus.ENDED) === (journey.endedAt !== null), {
      path: ['endedAt'],
    })
    .refine(
      (journey) =>
        journey.endedAt === null || journey.endedAt.getTime() >= journey.startedAt.getTime(),
      { path: ['endedAt'] },
    ),
});
export type PutJourneyRequest = z.output<typeof putJourneyRequest>;
