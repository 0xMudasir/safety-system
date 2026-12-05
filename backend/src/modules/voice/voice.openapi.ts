import { z } from 'zod';
import { ApiRoute } from '../../config/constants.ts';
import { HttpStatus } from '../../core/http/http-status.ts';
import { ApiAccess, HttpMethod, type ApiOperation } from '../../core/openapi/api-operation.ts';
import { timestampResponse } from '../../core/openapi/response-fields.ts';
import { VoiceSessionOutcome } from './voice.model.ts';
import { putVoiceSessionRequest } from './voice.schemas.ts';

const TAG = 'SOS voice';

/** API-22 and API-23 (MNT-3). */
export const voiceOperations: readonly ApiOperation[] = [
  {
    id: 'API-22',
    method: HttpMethod.GET,
    path: ApiRoute.TURN_CREDENTIALS,
    summary: 'Get short-lived TURN credentials',
    tag: TAG,
    access: ApiAccess.USER,
    success: {
      status: HttpStatus.OK,
      description: 'Credentials for the TURN relay, valid for 1 hour.',
      body: z.strictObject({
        urls: z.array(z.string()),
        username: z.string(),
        credential: z.string(),
        expiresAt: timestampResponse,
      }),
    },
  },
  {
    id: 'API-23',
    method: HttpMethod.PUT,
    path: ApiRoute.VOICE_SESSION,
    summary: 'Sync a voice session record (never audio)',
    tag: TAG,
    access: ApiAccess.USER,
    request: putVoiceSessionRequest,
    success: {
      status: HttpStatus.OK,
      description: 'The voice session.',
      body: z.strictObject({
        id: z.uuid(),
        incidentId: z.uuid(),
        startedAt: timestampResponse,
        endedAt: timestampResponse.nullable(),
        outcome: z.enum(VoiceSessionOutcome),
        startedBy: z.string(),
      }),
    },
  },
];
