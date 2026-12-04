import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { VoiceController } from './voice.controller.ts';
import { putVoiceSessionRequest } from './voice.schemas.ts';

/** API-22 and API-23. Mounted with the user routers, so each needs a user token (SRS 5.3). */
export function createVoiceRouter(controller: VoiceController): Router {
  const router = Router();
  router.get(ApiRoute.TURN_CREDENTIALS, controller.getTurnCredentials);
  router.put(
    ApiRoute.VOICE_SESSION,
    validateRequest(putVoiceSessionRequest, controller.putVoiceSession),
  );
  return router;
}
