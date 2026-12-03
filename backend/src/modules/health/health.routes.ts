import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import type { HealthController } from './health.controller.ts';

/** API-01 needs no sign-in token (SRS 5.3). */
export function createHealthRouter(controller: HealthController): Router {
  const router = Router();
  router.get(ApiRoute.HEALTH, controller.getHealth);
  return router;
}
