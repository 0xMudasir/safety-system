import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { JourneysController } from './journeys.controller.ts';
import { putJourneyRequest } from './journeys.schemas.ts';

/** API-10. Mounted with the user routers, so it needs a user token (SRS 5.3). */
export function createJourneysRouter(controller: JourneysController): Router {
  const router = Router();
  router.put(ApiRoute.JOURNEY, validateRequest(putJourneyRequest, controller.putJourney));
  return router;
}
