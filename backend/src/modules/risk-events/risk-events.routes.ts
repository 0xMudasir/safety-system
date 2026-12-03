import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { RiskEventsController } from './risk-events.controller.ts';
import { putRiskEventRequest } from './risk-events.schemas.ts';

/** API-11. Mounted with the user routers, so it needs a user token (SRS 5.3). */
export function createRiskEventsRouter(controller: RiskEventsController): Router {
  const router = Router();
  router.put(ApiRoute.RISK_EVENT, validateRequest(putRiskEventRequest, controller.putRiskEvent));
  return router;
}
