import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { RiskEventOutcome, RiskEventReason } from './risk-events.model.ts';
import { putRiskEventRequest } from './risk-events.schemas.ts';

/** API-11 (MNT-3). */
export const riskEventsOperations: readonly ApiOperation[] = [
  {
    id: 'API-11',
    method: HttpMethod.PUT,
    path: ApiRoute.RISK_EVENT,
    summary: 'Sync a risk event and its safety-check outcome',
    tag: 'Risk events',
    access: ApiAccess.USER,
    request: putRiskEventRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The risk event.',
      body: z.strictObject({
        id: z.uuid(),
        journeyId: z.uuid().nullable(),
        incidentId: z.uuid().nullable(),
        reason: z.enum(RiskEventReason),
        occurredAt: timestampResponse,
        outcome: z.enum(RiskEventOutcome),
        respondedAt: timestampResponse.nullable(),
      }),
    },
  },
];
