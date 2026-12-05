import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { JourneyStatus } from './journeys.model.ts';
import { putJourneyRequest } from './journeys.schemas.ts';

/** API-10 (MNT-3). */
export const journeysOperations: readonly ApiOperation[] = [
  {
    id: 'API-10',
    method: HttpMethod.PUT,
    path: ApiRoute.JOURNEY,
    summary: 'Sync a journey summary',
    tag: 'Journeys',
    access: ApiAccess.USER,
    request: putJourneyRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The journey summary; the route and location trail stay on the phone.',
      body: z.strictObject({
        id: z.uuid(),
        destinationName: z.string(),
        destinationLatitude: z.number(),
        destinationLongitude: z.number(),
        startedAt: timestampResponse,
        endedAt: timestampResponse.nullable(),
        status: z.enum(JourneyStatus),
      }),
    },
  },
];
