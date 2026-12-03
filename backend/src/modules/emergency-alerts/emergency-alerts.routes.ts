import { Router } from 'express';
import { ApiRoute } from '../../config/constants.ts';
import { validateRequest } from '../../core/http/validate-request.ts';
import type { EmergencyAlertsController } from './emergency-alerts.controller.ts';
import {
  listIncidentAlertsRequest,
  postPushAlertsRequest,
  putSmsAlertRequest,
} from './emergency-alerts.schemas.ts';

/** API-18 to API-21. Mounted with the user routers, so each needs a user token (SRS 5.3). */
export function createEmergencyAlertsRouter(controller: EmergencyAlertsController): Router {
  const router = Router();
  router.post(
    ApiRoute.INCIDENT_ALERTS,
    validateRequest(postPushAlertsRequest, controller.postPushAlerts),
  );
  router.get(
    ApiRoute.INCIDENT_ALERTS,
    validateRequest(listIncidentAlertsRequest, controller.listIncidentAlerts),
  );
  router.put(ApiRoute.EMERGENCY_ALERT, validateRequest(putSmsAlertRequest, controller.putSmsAlert));
  router.get(ApiRoute.EMERGENCIES, controller.listEmergencies);
  return router;
}
